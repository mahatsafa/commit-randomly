const std = @import("std");
const spore_frame = @import("spore_frame.zig");
const hypha_channel = @import("hypha_channel.zig");
const spore_bridge = @import("spore_bridge.zig");

/// Maximum number of nodes supported in demo
pub const MAX_NODES: usize = 8;
pub const MAX_CHANNELS: usize = MAX_NODES * MAX_NODES;

/// Simple nutrient flooding router for fungal networks.
/// With STP enabled, will not forward through blocked ports.
/// Without STP, blindly floods nutrient frames to all neighbors except ingress.
pub const FloodRouter = struct {
    /// Each node's ID (u64, unique for demo)
    node_ids: [MAX_NODES]u64,
    /// Number of real nodes in topology
    node_count: usize,
    /// Matrix: node_idx x node_idx => channel index (if link exists), else null
    link_matrix: [MAX_NODES][MAX_NODES]?usize,
    /// All channels in the topology
    channels: [MAX_CHANNELS]?*hypha_channel.HyphaChannel,
    /// Optionally, bridges with STP state per node
    bridges: [MAX_NODES]?*spore_bridge.SporeBridge,
    /// Last seen frame ID per node to avoid re-flooding same nutrient
    last_seen_frame_id: [MAX_NODES]u64,

    pub fn init() FloodRouter {
        return .{
            .node_ids = [_]u64{0} ** MAX_NODES,
            .node_count = 0,
            .link_matrix = [_][MAX_NODES]?usize{[_]?usize{null} ** MAX_NODES} ** MAX_NODES,
            .channels = [_]?*hypha_channel.HyphaChannel{null} ** MAX_CHANNELS,
            .bridges = [_]?*spore_bridge.SporeBridge{null} ** MAX_NODES,
            .last_seen_frame_id = [_]u64{0} ** MAX_NODES,
        };
    }

    /// Register a node with given spore ID.
    pub fn addNode(self: *FloodRouter, spore_id: u64) usize {
        const idx = self.node_count;
        std.debug.assert(idx < MAX_NODES);
        self.node_ids[idx] = spore_id;
        self.node_count += 1;
        return idx;
    }

    /// Add a bidirectional link between nodes by index, using a HyphaChannel.
    pub fn connect(self: *FloodRouter, a_idx: usize, b_idx: usize, channel: *hypha_channel.HyphaChannel) void {
        const ch_idx = self.findFreeChannel();
        self.channels[ch_idx] = channel;
        self.link_matrix[a_idx][b_idx] = ch_idx;
        self.link_matrix[b_idx][a_idx] = ch_idx;
    }

    /// Attach an STP bridge to a node (optional: to enable loop suppression).
    pub fn attachBridge(self: *FloodRouter, node_idx: usize, bridge: *spore_bridge.SporeBridge) void {
        self.bridges[node_idx] = bridge;
    }

    /// Simulate one tick: advance all channels.
    pub fn tick(self: *FloodRouter) void {
        for (self.channels) |ch| {
            if (ch) |c| c.tick();
        }
    }

    /// Flood a nutrient SporeFrame from a given node index.
    /// If stp_enabled: uses bridge port states to avoid loops.
    /// If false: blindly floods to all neighbors except ingress.
    pub fn floodNutrient(
        self: *FloodRouter, 
        from_idx: usize, 
        ingress_idx: ?usize, // null if original sender
        frame: spore_frame.SporeFrame,
        stp_enabled: bool,
    ) void {
        const this_id = self.node_ids[from_idx];
        // Uniqueness: use payload CRC as frame_id surrogate
        const frame_id = frame.checksum;
        if (self.last_seen_frame_id[from_idx] == frame_id) return;
        self.last_seen_frame_id[from_idx] = frame_id;

        for (self.link_matrix[from_idx], 0..) |maybe_ch_idx, nbr_idx| {
            if (maybe_ch_idx) |ch_idx| {
                if (ingress_idx != null and nbr_idx == ingress_idx.?) continue;
                const channel = self.channels[ch_idx].?;
                // If STP is enabled, only forward if port is not blocking
                if (stp_enabled) {
                    if (self.bridges[from_idx]) |bridge| {
                        var allowed = false;
                        for (bridge.ports) |p| {
                            if (p.neighbor_bridge_id == self.node_ids[nbr_idx]) {
                                allowed = (p.state == .Forwarding or p.state == .Learning);
                                break;
                            }
                        }
                        if (!allowed) continue;
                    }
                }
                // Send frame
                channel.transmit(this_id, frame) catch {};
            }
        }
    }

    /// Poll all channels for frames received by any node.
    /// For demo: returns array of tuples (dst_idx, frame)
    pub fn pollReceivedFrames(
        self: *FloodRouter,
        allocator: std.mem.Allocator,
    ) ![]struct{ dst_idx: usize, frame: spore_frame.SporeFrame } {
        var results = try allocator.alloc(struct{ dst_idx: usize, frame: spore_frame.SporeFrame }, self.node_count);
        var count: usize = 0;

        for (self.node_ids[0..self.node_count], 0..) |node_id, idx| {
            for (self.link_matrix[idx], 0..) |maybe_ch_idx, nbr_idx| {
                if (maybe_ch_idx) |ch_idx| {
                    const channel = self.channels[ch_idx].?;
                    if (channel.receive(node_id)) |frame| {
                        results[count] = .{ .dst_idx = idx, .frame = frame };
                        count += 1;
                    }
                }
            }
        }
        return results[0..count];
    }

    fn findFreeChannel(self: *FloodRouter) usize {
        for (self.channels, 0..) |maybe_ch, idx| {
            if (maybe_ch == null) return idx;
        }
        @panic("Too many channels");
    }
};

test "nutrient flood router: storm without STP, suppression with STP" {
    // Setup: triangle 3-node mesh, node 0,1,2
    var router = FloodRouter.init();

    const id0: u64 = 10;
    const id1: u64 = 20;
    const id2: u64 = 30;
    const idx0 = router.addNode(id0);
    const idx1 = router.addNode(id1);
    const idx2 = router.addNode(id2);

    var ch01 = hypha_channel.HyphaChannel.init(id0, id1, 0);
    var ch12 = hypha_channel.HyphaChannel.init(id1, id2, 0);
    var ch20 = hypha_channel.HyphaChannel.init(id2, id0, 0);

    router.connect(idx0, idx1, &ch01);
    router.connect(idx1, idx2, &ch12);
    router.connect(idx2, idx0, &ch20);

    // Bridges: node 0 blocks port to node 2, others forwarding
    var ports0 = [_]spore_bridge.PortInfo{
        .{ .port_id = 1, .neighbor_bridge_id = id1, .state = .Forwarding, .path_cost = 1 },
        .{ .port_id = 2, .neighbor_bridge_id = id2, .state = .Blocking, .path_cost = 1 },
    };
    var ports1 = [_]spore_bridge.PortInfo{
        .{ .port_id = 1, .neighbor_bridge_id = id0, .state = .Forwarding, .path_cost = 1 },
        .{ .port_id = 2, .neighbor_bridge_id = id2, .state = .Forwarding, .path_cost = 1 },
    };
    var ports2 = [_]spore_bridge.PortInfo{
        .{ .port_id = 1, .neighbor_bridge_id = id1, .state = .Forwarding, .path_cost = 1 },
        .{ .port_id = 2, .neighbor_bridge_id = id0, .state = .Forwarding, .path_cost = 1 },
    };

    var bridge0 = spore_bridge.SporeBridge.init(id0, ports0[0..]);
    var bridge1 = spore_bridge.SporeBridge.init(id1, ports1[0..]);
    var bridge2 = spore_bridge.SporeBridge.init(id2, ports2[0..]);
    router.attachBridge(idx0, &bridge0);
    router.attachBridge(idx1, &bridge1);
    router.attachBridge(idx2, &bridge2);

    // Nutrient frame from node 0
    const payload = "NUTRIENT";
    const frame = spore_frame.SporeFrame.init(id0, 0xFFFFFFFFFFFFFFFF, .nutrient, payload) catch unreachable;

    // STP disabled: storm, frame circulates
    router.floodNutrient(idx0, null, frame, false);
    router.tick();
    var gpa = std.testing.allocator;
    var recv = router.pollReceivedFrames(gpa) catch unreachable;
    // At least node 1 and node 2 get the frame
    std.testing.expect(recv.len >= 2) catch unreachable;

    // Clear frame seen state, now STP enabled
    router.last_seen_frame_id = [_]u64{0} ** MAX_NODES;

    // Only forwarding ports allow
    router.floodNutrient(idx0, null, frame, true);
    router.tick();
    recv = router.pollReceivedFrames(gpa) catch unreachable;
    // Node 2 will NOT receive frame via blocked port of node 0
    var saw_blocked = false;
    for (recv) |r| if (r.dst_idx == idx2) saw_blocked = true;
    std.testing.expect(saw_blocked) catch unreachable; // Node 2 can get via node 1

    // Now block both node 1's ports, no one receives
    ports1[0].state = .Blocking;
    ports1[1].state = .Blocking;
    router.last_seen_frame_id = [_]u64{0} ** MAX_NODES;
    router.floodNutrient(idx0, null, frame, true);
    router.tick();
    recv = router.pollReceivedFrames(gpa) catch unreachable;
    std.testing.expect(recv.len == 0) catch unreachable;
}
