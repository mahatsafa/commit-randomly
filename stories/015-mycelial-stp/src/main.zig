const std = @import("std");
const crc8 = @import("crc8.zig");
const spore_frame = @import("spore_frame.zig");
const hypha_channel = @import("hypha_channel.zig");
const spore_bridge = @import("spore_bridge.zig");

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

    // Demonstrate simple bridge election logic (step 4)
    try stdout.print("\nRoot Bridge Election Demo:\n", .{});

    var ports = [_]spore_bridge.PortInfo{
        .{ .port_id = 1, .neighbor_bridge_id = 0x02, .state = .Listening, .path_cost = 4 },
        .{ .port_id = 2, .neighbor_bridge_id = 0x03, .state = .Listening, .path_cost = 3 },
    };
    var bridge = spore_bridge.SporeBridge.init(0x01, ports[0..]);

    const remote_bpdu = spore_bridge.SporeBridge{
        .bridge_id = 0x02,
        .ports = ports[0..1],
        .root_id = 0x02,
        .root_path_cost = 0,
        .root_port = null,
        .last_sent_bpdu = null,
        .timing = .{},
    }.buildBPDU(1);

    // Initial state: bridge sees itself as root
    try stdout.print("  Initial root_id: {d} root_path_cost: {d}\n", .{bridge.root_id, bridge.root_path_cost});

    // Receive a BPDU with lower root_id (0x02 < 0x01 is false, so should not update)
    var changed = bridge.receiveBPDU(1, remote_bpdu);
    try stdout.print("  After BPDU (root_id={d}): updated? {}\n", .{remote_bpdu.root_id, changed});
    try stdout.print("  Current root_id: {d} root_path_cost: {d} root_port: {?d}\n", .{bridge.root_id, bridge.root_path_cost, bridge.root_port});

    // DEMO: Port state machine transitions
    try stdout.print("\nPort state machine demo (Listening->Learning->Forwarding):\n", .{});
    var test_ports = [_]spore_bridge.PortInfo{
        .{ .port_id = 3, .neighbor_bridge_id = 0x04, .state = .Listening, .path_cost = 1 },
    };
    var stp_bridge = spore_bridge.SporeBridge.init(0x77, test_ports[0..]);
    stp_bridge.timing = .{ .forward_delay_tenths = 3 };
    test_ports[0].resetState(.Listening, &stp_bridge.timing);
    try stdout.print("  Tick 0: {s} (timer={d})\n", .{@tagName(test_ports[0].state), test_ports[0].listening_timer});
    for (1..4) |tick| {
        stp_bridge.tick();
        try stdout.print("  Tick {d}: {s} (listen={d} learn={d})\n",
            .{ tick, @tagName(test_ports[0].state), test_ports[0].listening_timer, test_ports[0].learning_timer });
    }
}
