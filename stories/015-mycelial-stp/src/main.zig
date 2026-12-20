const std = @import("std");
const crc8 = @import("crc8.zig");
const spore_frame = @import("spore_frame.zig");

pub fn main() !void {
    const stdout = std.io.getStdOut().writer();

    const payload = "HYPHAE_INIT";
    const frame = try spore_frame.SporeFrame.init(0x0000000000000001, 0x0000000000000002, .bpdu, payload);

    try stdout.print("SporeFrame initialized successfully.\n", .{});
    try stdout.print("  Preamble     : 0x{X}\n", .{frame.header.preamble});
    try stdout.print("  Src Spore ID : {d}\n", .{frame.header.src_spore_id});
    try stdout.print("  Dst Spore ID : {d}\n", .{frame.header.dst_spore_id});
    try stdout.print("  Message Type : {s}\n", .{@tagName(frame.header.msg_type)});
    try stdout.print("  Payload Len  : {d}\n", .{frame.header.payload_len});
    try stdout.print("  Checksum     : 0x{X:0>2}\n", .{frame.checksum});
    try stdout.print("  Frame Valid  : {}\n", .{frame.isValid()});
}

test {
    _ = crc8;
    _ = spore_frame;
}
