const std = @import("std");
const crc8 = @import("crc8.zig");
const spore_frame = @import("spore_frame.zig");
const hypha_channel = @import("hypha_channel.zig");
const spore_bridge = @import("spore_bridge.zig");
const flood_router = @import("flood_router.zig");
const ascii_visualizer = @import("ascii_visualizer.zig");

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

    // DEMO: Nutrient flood, with and without STP (step 7)
    try stdout.print("\nNutrient Flood Broadcast Storm Demo:\n", .{});

    // Build small triangle mesh with and without STP
    var flood = flood_router.FloodRouter.init();
    const idA: u64 = 100;
    const idB: u64 = 200;
    const idC: u64 = 300;
    const a = flood.addNode(idA);
    const b = flood.addNode(idB);
    const c = flood.addNode(idC);

    var cab = hypha_channel.HyphaChannel.init(idA, idB, 0);
    var cbc = hypha_channel.HyphaChannel.init(idB, idC, 0);
    var cca = hypha_channel.HyphaChannel.init(idC, idA, 0);
    flood.connect(a, b, &cab);
    flood.connect(b, c, &cbc);
    flood.connect(c, a, &cca);

    // All ports forwarding (no STP = storm)
    try stdout.print("  [NO STP] Flooding nutrient from node A (should loop)\n", .{});
    const nframe = try spore_frame.SporeFrame.init(idA, 0xFFFFFFFFFFFFFFFF, .nutrient, "GLUCOSE");
    flood.last_seen_frame_id = [_]u64{0} ** flood_router.MAX_NODES;
    flood.floodNutrient(a, null, nframe, false);
    flood.tick();
    var gpa = std.heap.page_allocator;
    var received = try flood.pollReceivedFrames(gpa);
    for (received) |r| {
        try stdout.print("    Node {} received nutrient frame (checksum=0x{X})\n", .{flood.node_ids[r.dst_idx], r.frame.checksum});
    }

    // Simulate STP: block link from A->C
    var f_portsA = [_]spore_bridge.PortInfo{
        .{ .port_id = 1, .neighbor_bridge_id = idB, .state = .Forwarding, .path_cost = 1 },
        .{ .port_id = 2, .neighbor_bridge_id = idC, .state = .Blocking, .path_cost = 1 },
    };
    var f_portsB = [_]spore_bridge.PortInfo{
        .{ .port_id = 1, .neighbor_bridge_id = idA, .state = .Forwarding, .path_cost = 1 },
        .{ .port_id = 2, .neighbor_bridge_id = idC, .state = .Forwarding, .path_cost = 1 },
    };
    var f_portsC = [_]spore_bridge.PortInfo{
        .{ .port_id = 1, .neighbor_bridge_id = idB, .state = .Forwarding, .path_cost = 1 },
        .{ .port_id = 2, .neighbor_bridge_id = idA, .state = .Forwarding, .path_cost = 1 },
    };
    var f_bridgeA = spore_bridge.SporeBridge.init(idA, f_portsA[0..]);
    var f_bridgeB = spore_bridge.SporeBridge.init(idB, f_portsB[0..]);
    var f_bridgeC = spore_bridge.SporeBridge.init(idC, f_portsC[0..]);
    flood.attachBridge(a, &f_bridgeA);
    flood.attachBridge(b, &f_bridgeB);
    flood.attachBridge(c, &f_bridgeC);

    flood.last_seen_frame_id = [_]u64{0} ** flood_router.MAX_NODES;
    try stdout.print("  [WITH STP] Flooding nutrient from node A (should NOT loop)\n", .{});
    flood.floodNutrient(a, null, nframe, true);
    flood.tick();
    received = try flood.pollReceivedFrames(gpa);
    for (received) |r| {
        try stdout.print("    Node {} received nutrient frame (checksum=0x{X})\n", .{flood.node_ids[r.dst_idx], r.frame.checksum});
    }

    // ===== ASCII Topology Visualizer DEMO =====
    try stdout.print("\nASCII Topology Visualizer Demo (6-node mesh):\n", .{});
    var alloc = std.heap.page_allocator;
    var topo = try ascii_visualizer.buildExampleMesh(alloc);

    // Simulate bridges on all nodes, with some links blocked (STP)
    var portsA = [_]spore_bridge.PortInfo{
        .{ .port_id = 1, .neighbor_bridge_id = 11, .state = .Forwarding, .path_cost = 1 },
        .{ .port_id = 2, .neighbor_bridge_id = 15, .state = .Forwarding, .path_cost = 1 },
    };
    var portsB = [_]spore_bridge.PortInfo{
        .{ .port_id = 1, .neighbor_bridge_id = 10, .state = .Forwarding, .path_cost = 1 },
        .{ .port_id = 2, .neighbor_bridge_id = 12, .state = .Forwarding, .path_cost = 1 },
        .{ .port_id = 3, .neighbor_bridge_id = 13, .state = .Blocking, .path_cost = 1 },
    };
    var portsC = [_]spore_bridge.PortInfo{
        .{ .port_id = 1, .neighbor_bridge_id = 11, .state = .Forwarding, .path_cost = 1 },
        .{ .port_id = 2, .neighbor_bridge_id = 13, .state = .Forwarding, .path_cost = 1 },
        .{ .port_id = 3, .neighbor_bridge_id = 14, .state = .Forwarding, .path_cost = 1 },
    };
    var portsD = [_]spore_bridge.PortInfo{
        .{ .port_id = 1, .neighbor_bridge_id = 12, .state = .Forwarding, .path_cost = 1 },
        .{ .port_id = 2, .neighbor_bridge_id = 14, .state = .Forwarding, .path_cost = 1 },
        .{ .port_id = 3, .neighbor_bridge_id = 11, .state = .Blocking, .path_cost = 1 },
        .{ .port_id = 4, .neighbor_bridge_id = 15, .state = .Forwarding, .path_cost = 1 },
    };
    var portsE = [_]spore_bridge.PortInfo{
        .{ .port_id = 1, .neighbor_bridge_id = 13, .state = .Forwarding, .path_cost = 1 },
        .{ .port_id = 2, .neighbor_bridge_id = 15, .state = .Forwarding, .path_cost = 1 },
        .{ .port_id = 3, .neighbor_bridge_id = 12, .state = .Forwarding, .path_cost = 1 },
    };
    var portsF = [_]spore_bridge.PortInfo{
        .{ .port_id = 1, .neighbor_bridge_id = 14, .state = .Forwarding, .path_cost = 1 },
        .{ .port_id = 2, .neighbor_bridge_id = 10, .state = .Forwarding, .path_cost = 1 },
    };
    var bridgeA = spore_bridge.SporeBridge.init(10, portsA[0..]);
    var bridgeB = spore_bridge.SporeBridge.init(11, portsB[0..]);
    var bridgeC = spore_bridge.SporeBridge.init(12, portsC[0..]);
    var bridgeD = spore_bridge.SporeBridge.init(13, portsD[0..]);
    var bridgeE = spore_bridge.SporeBridge.init(14, portsE[0..]);
    var bridgeF = spore_bridge.SporeBridge.init(15, portsF[0..]);
    topo.nodes[0].bridge = &bridgeA;
    topo.nodes[1].bridge = &bridgeB;
    topo.nodes[2].bridge = &bridgeC;
    topo.nodes[3].bridge = &bridgeD;
    topo.nodes[4].bridge = &bridgeE;
    topo.nodes[5].bridge = &bridgeF;

    try stdout.print("  STP enabled (blocked = 'x'):\n", .{});
    try ascii_visualizer.asciiRender(&topo, stdout, false);

    // Now, set all ports to forwarding and highlight loops ("storm" case)
    for (topo.nodes) |*n| if (n.bridge) |b| for (b.ports) |*p| p.state = .Forwarding;
    try stdout.print("  STP disabled (loops = '='):\n", .{});
    try ascii_visualizer.asciiRender(&topo, stdout, true);

    // Note: further CLI features and dynamic simulation to come.
}
