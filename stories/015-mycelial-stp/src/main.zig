const std = @import("std");
const crc8 = @import("crc8.zig");
const spore_frame = @import("spore_frame.zig");
const hypha_channel = @import("hypha_channel.zig");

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

    var channel = hypha_channel.HyphaChannel.init(1, 2, 2);
    try channel.transmit(1, frame);
    try stdout.print("\nTransmitted frame across HyphaChannel (delay=2 ticks).\n", .{});
    try stdout.print("  Tick 0 receive attempt: {}\n", .{channel.receive(2) != null});
    channel.tick();
    channel.tick();
    const recv = channel.receive(2);
    try stdout.print("  Tick 2 receive attempt: {}\n", .{recv != null});
}

test {
    _ = crc8;
    _ = spore_frame;
    _ = hypha_channel;
}
