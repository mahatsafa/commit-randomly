const std = @import("std");

/// 802.1D/STP Configuration BPDU (simplified for our fungal network)
pub const BPDU = packed struct {
    protocol_id: u16,          // Always 0x0000
    version: u8,               // Always 0x00
    bpdu_type: u8,             // 0x00 = Configuration
    flags: u8,                 // Bitfield: TC, Proposal, etc
    root_id: u64,              // Elected root bridge ID
    root_path_cost: u32,       // Path cost to root
    bridge_id: u64,            // Sending bridge ID
    port_id: u16,              // Sending port ID
    message_age_tenths: u16,   // in 1/10s
    max_age_tenths: u16,       // in 1/10s
    hello_time_tenths: u16,    // in 1/10s
    forward_delay_tenths: u16, // in 1/10s

    /// Serializes this BPDU struct into a byte buffer.
    pub fn serialize(self: *const BPDU, out: []u8) !usize {
        if (out.len < Self.serializedLen()) return error.BufferTooSmall;
        var fbs = std.io.fixedBufferStream(out);
        try fbs.writer().writeInt(u16, self.protocol_id, .Big);
        try fbs.writer().writeByte(self.version);
        try fbs.writer().writeByte(self.bpdu_type);
        try fbs.writer().writeByte(self.flags);
        try fbs.writer().writeInt(u64, self.root_id, .Big);
        try fbs.writer().writeInt(u32, self.root_path_cost, .Big);
        try fbs.writer().writeInt(u64, self.bridge_id, .Big);
        try fbs.writer().writeInt(u16, self.port_id, .Big);
        try fbs.writer().writeInt(u16, self.message_age_tenths, .Big);
        try fbs.writer().writeInt(u16, self.max_age_tenths, .Big);
        try fbs.writer().writeInt(u16, self.hello_time_tenths, .Big);
        try fbs.writer().writeInt(u16, self.forward_delay_tenths, .Big);
        return fbs.pos;
    }

    /// Parses a BPDU struct from a byte buffer.
    pub fn deserialize(buf: []const u8) !BPDU {
        if (buf.len < Self.serializedLen()) return error.BufferTooSmall;
        var fbs = std.io.fixedBufferStream(buf);
        const protocol_id = try fbs.reader().readInt(u16, .Big);
        const version = try fbs.reader().readByte();
        const bpdu_type = try fbs.reader().readByte();
        const flags = try fbs.reader().readByte();
        const root_id = try fbs.reader().readInt(u64, .Big);
        const root_path_cost = try fbs.reader().readInt(u32, .Big);
        const bridge_id = try fbs.reader().readInt(u64, .Big);
        const port_id = try fbs.reader().readInt(u16, .Big);
        const message_age_tenths = try fbs.reader().readInt(u16, .Big);
        const max_age_tenths = try fbs.reader().readInt(u16, .Big);
        const hello_time_tenths = try fbs.reader().readInt(u16, .Big);
        const forward_delay_tenths = try fbs.reader().readInt(u16, .Big);

        return BPDU{
            .protocol_id = protocol_id,
            .version = version,
            .bpdu_type = bpdu_type,
            .flags = flags,
            .root_id = root_id,
            .root_path_cost = root_path_cost,
            .bridge_id = bridge_id,
            .port_id = port_id,
            .message_age_tenths = message_age_tenths,
            .max_age_tenths = max_age_tenths,
            .hello_time_tenths = hello_time_tenths,
            .forward_delay_tenths = forward_delay_tenths,
        };
    }

    pub fn serializedLen() usize {
        return 2 + 1 + 1 + 1 + 8 + 4 + 8 + 2 + 2 + 2 + 2 + 2;
    }
};

test "BPDU serialize/deserialize roundtrip" {
    var bpdu = BPDU{
        .protocol_id = 0x0000,
        .version = 0x00,
        .bpdu_type = 0x00,
        .flags = 0b00000001,
        .root_id = 0x1234,
        .root_path_cost = 42,
        .bridge_id = 0xBEEF,
        .port_id = 7,
        .message_age_tenths = 20,
        .max_age_tenths = 200,
        .hello_time_tenths = 20,
        .forward_delay_tenths = 40,
    };

    var buf: [BPDU.serializedLen()]u8 = undefined;
    const n = try bpdu.serialize(&buf);
    try std.testing.expectEqual(@as(usize, BPDU.serializedLen()), n);

    const decoded = try BPDU.deserialize(&buf);
    try std.testing.expectEqual(bpdu.protocol_id, decoded.protocol_id);
    try std.testing.expectEqual(bpdu.root_id, decoded.root_id);
    try std.testing.expectEqual(bpdu.bridge_id, decoded.bridge_id);
    try std.testing.expectEqual(bpdu.port_id, decoded.port_id);
    try std.testing.expectEqual(bpdu.forward_delay_tenths, decoded.forward_delay_tenths);
}
