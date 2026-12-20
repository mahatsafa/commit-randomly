const std = @import("std");
const crc8 = @import("crc8.zig");
const bpdu = @import("bpdu.zig");

pub const PREAMBLE_MAGIC: u16 = 0xFC7C;
pub const MAX_PAYLOAD_SIZE: usize = 256;

pub const MessageType = enum(u8) {
    bpdu = 0x01,
    nutrient = 0x02,
    tcn = 0x03,
};

pub const Header = packed struct {
    preamble: u16,
    src_spore_id: u64,
    dst_spore_id: u64,
    msg_type: MessageType,
    payload_len: u16,
};

pub const SporeFrame = struct {
    header: Header,
    payload: [MAX_PAYLOAD_SIZE]u8,
    checksum: u8,

    pub fn init(src_id: u64, dst_id: u64, msg_type: MessageType, payload: []const u8) !SporeFrame {
        if (payload.len > MAX_PAYLOAD_SIZE) {
            return error.PayloadTooLarge;
        }

        var frame = SporeFrame{
            .header = .{
                .preamble = PREAMBLE_MAGIC,
                .src_spore_id = src_id,
                .dst_spore_id = dst_id,
                .msg_type = msg_type,
                .payload_len = @intCast(payload.len),
            },
            .payload = [_]u8{0} ** MAX_PAYLOAD_SIZE,
            .checksum = 0,
        };

        @memcpy(frame.payload[0..payload.len], payload);
        frame.checksum = frame.calculateChecksum();
        return frame;
    }

    pub fn calculateChecksum(self: *const SporeFrame) u8 {
        var buffer: [@sizeOf(Header) + MAX_PAYLOAD_SIZE]u8 = undefined;
        const header_bytes = std.mem.asBytes(&self.header);
        @memcpy(buffer[0..header_bytes.len], header_bytes);
        @memcpy(buffer[header_bytes.len .. header_bytes.len + self.header.payload_len], self.payload[0..self.header.payload_len]);

        return crc8.compute(buffer[0 .. header_bytes.len + self.header.payload_len]);
    }

    pub fn isValid(self: *const SporeFrame) bool {
        if (self.header.preamble != PREAMBLE_MAGIC) return false;
        if (self.header.payload_len > MAX_PAYLOAD_SIZE) return false;
        return self.checksum == self.calculateChecksum();
    }

    /// Utility: Create a BPDU frame for sending.
    pub fn fromBPDU(src_id: u64, dst_id: u64, bpdu_msg: *const bpdu.BPDU) !SporeFrame {
        var buf: [bpdu.BPDU.serializedLen()]u8 = undefined;
        _ = try bpdu_msg.serialize(&buf);
        return try SporeFrame.init(src_id, dst_id, .bpdu, buf[0..bpdu.BPDU.serializedLen()]);
    }

    /// Utility: If this frame contains a BPDU, parse it.
    pub fn toBPDU(self: *const SporeFrame) !bpdu.BPDU {
        if (self.header.msg_type != .bpdu)
            return error.NotBPDU;
        if (self.header.payload_len < bpdu.BPDU.serializedLen())
            return error.PayloadTooSmall;
        return bpdu.BPDU.deserialize(self.payload[0..self.header.payload_len]);
    }
};

test "spore frame creation and validation" {
    const payload = "MYCELIUM_PULSE";
    const frame = try SporeFrame.init(0x1001, 0x2002, .nutrient, payload);

    try std.testing.expect(frame.isValid());
    try std.testing.expectEqual(@as(u16, @intCast(payload.len)), frame.header.payload_len);
    try std.testing.expectEqual(MessageType.nutrient, frame.header.msg_type);
}

test "spore frame BPDU encode/decode" {
    var msg = bpdu.BPDU{
        .protocol_id = 0,
        .version = 0,
        .bpdu_type = 0,
        .flags = 0,
        .root_id = 0xA,
        .root_path_cost = 1,
        .bridge_id = 0xB,
        .port_id = 42,
        .message_age_tenths = 15,
        .max_age_tenths = 20,
        .hello_time_tenths = 20,
        .forward_delay_tenths = 35,
    };
    const f = try SporeFrame.fromBPDU(0x1, 0x2, &msg);
    try std.testing.expect(f.isValid());
    const decoded = try f.toBPDU();
    try std.testing.expectEqual(msg.port_id, decoded.port_id);
    try std.testing.expectEqual(msg.forward_delay_tenths, decoded.forward_delay_tenths);
}
