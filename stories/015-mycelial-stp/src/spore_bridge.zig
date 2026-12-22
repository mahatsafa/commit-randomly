const std = @import("std");
const bpdu = @import("bpdu.zig");

/// Enumeration describing the current knowledge of the bridge.
pub const RootElection = struct {
    root_id: u64,
    root_path_cost: u32,
    root_port: ?u16, // Local port ID (not hypha ID)
};

/// Port state (initial: Listening; only Blocking and Forwarding implemented for step 4).
pub const PortState = enum(u2) { Blocking, Listening, Learning, Forwarding };

/// Each port connects to a neighbor via a hypha link.
pub const PortInfo = struct {
    port_id: u16,
    neighbor_bridge_id: u64,
    state: PortState,
    path_cost: u32,
};

/// Main fungal bridge node structure.
pub const SporeBridge = struct {
    bridge_id: u64,
    ports: []PortInfo,
    root_id: u64,
    root_path_cost: u32,
    root_port: ?u16, // The port through which best BPDU was received
    // Record of last BPDU sent for debugging
    last_sent_bpdu: ?bpdu.BPDU,

    pub fn init(bridge_id: u64, ports: []PortInfo) SporeBridge {
        return .{
            .bridge_id = bridge_id,
            .ports = ports,
            .root_id = bridge_id,
            .root_path_cost = 0,
            .root_port = null,
            .last_sent_bpdu = null,
        };
    }

    /// Called when a BPDU is received on a port. Returns true if bridge updates its root.
    pub fn receiveBPDU(self: *SporeBridge, port_id: u16, msg: bpdu.BPDU) bool {
        // Only configuration BPDUs (bpdu_type==0) are processed.
        if (msg.bpdu_type != 0) return false;

        // Compute total path cost if going through this neighbor.
        const cost_via_neighbor = msg.root_path_cost + self.portCost(port_id);

        // Three-way comparison: root_id, cost, bridge_id as tiebreaker.
        const better =
            (msg.root_id < self.root_id)
            or (msg.root_id == self.root_id and cost_via_neighbor < self.root_path_cost)
            or (msg.root_id == self.root_id and cost_via_neighbor == self.root_path_cost and msg.bridge_id < self.bridge_id);

        if (better) {
            self.root_id = msg.root_id;
            self.root_path_cost = cost_via_neighbor;
            self.root_port = port_id;
            return true;
        }

        // If not better, but received BPDU matches our current best, keep root_port updated.
        if (msg.root_id == self.root_id and cost_via_neighbor == self.root_path_cost and msg.bridge_id == self.bridge_id) {
            self.root_port = port_id;
        }

        return false;
    }

    /// Returns port cost for given port_id.
    pub fn portCost(self: *SporeBridge, port_id: u16) u32 {
        for (self.ports) |p| {
            if (p.port_id == port_id) return p.path_cost;
        }
        // Default if port not found
        return 9999;
    }

    /// Builds a configuration BPDU to send out on a given port.
    pub fn buildBPDU(self: *SporeBridge, port_id: u16) bpdu.BPDU {
        const p = self.findPort(port_id) orelse @panic("Invalid port_id");
        return bpdu.BPDU{
            .protocol_id = 0x0000,
            .version = 0x00,
            .bpdu_type = 0x00,
            .flags = 0, // No TCN, Proposal etc for now
            .root_id = self.root_id,
            .root_path_cost = self.root_path_cost,
            .bridge_id = self.bridge_id,
            .port_id = p.port_id,
            .message_age_tenths = 0,
            .max_age_tenths = 200,
            .hello_time_tenths = 20,
            .forward_delay_tenths = 40,
        };
    }

    fn findPort(self: *SporeBridge, port_id: u16) ?*PortInfo {
        for (self.ports) |*p| {
            if (p.port_id == port_id) return p;
        }
        return null;
    }
};

test "root bridge election: lower bridge id wins" {
    var ports = [_]PortInfo{
        .{ .port_id = 1, .neighbor_bridge_id = 0x200, .state = .Listening, .path_cost = 2 },
        .{ .port_id = 2, .neighbor_bridge_id = 0x300, .state = .Listening, .path_cost = 2 },
    };
    var bridge = SporeBridge.init(0x100, ports[0..]);

    // Simulate a BPDU from a lower root (0x050) via port 1
    var msg = bpdu.BPDU{
        .protocol_id = 0, .version = 0, .bpdu_type = 0, .flags = 0,
        .root_id = 0x050, .root_path_cost = 1, .bridge_id = 0x200,
        .port_id = 10, .message_age_tenths = 0,
        .max_age_tenths = 200, .hello_time_tenths = 20, .forward_delay_tenths = 40,
    };

    const changed = bridge.receiveBPDU(1, msg);
    std.testing.expect(changed) catch unreachable;
    std.testing.expectEqual(@as(u64, 0x050), bridge.root_id) catch unreachable;
    std.testing.expectEqual(@as(u32, 3), bridge.root_path_cost) catch unreachable; // 1+2
    std.testing.expectEqual(@as(?u16, 1), bridge.root_port) catch unreachable;
}

test "root bridge election: tiebreak by cost/bridge id" {
    var ports = [_]PortInfo{
        .{ .port_id = 1, .neighbor_bridge_id = 0x200, .state = .Listening, .path_cost = 2 },
    };
    var bridge = SporeBridge.init(0x100, ports[0..]);

    // Simulate a BPDU with same root_id but lower path cost
    var msg_better_cost = bpdu.BPDU{
        .protocol_id = 0, .version = 0, .bpdu_type = 0, .flags = 0,
        .root_id = 0x100, .root_path_cost = 0, .bridge_id = 0x200,
        .port_id = 10, .message_age_tenths = 0,
        .max_age_tenths = 200, .hello_time_tenths = 20, .forward_delay_tenths = 40,
    };

    const changed = bridge.receiveBPDU(1, msg_better_cost);
    std.testing.expect(changed) catch unreachable;
    std.testing.expectEqual(@as(u32, 2), bridge.root_path_cost) catch unreachable;
    std.testing.expectEqual(@as(?u16, 1), bridge.root_port) catch unreachable;

    // Now a BPDU with same cost but lower bridge_id
    var bridge2 = SporeBridge.init(0x300, ports[0..]);
    var msg_tiebreak = bpdu.BPDU{
        .protocol_id = 0, .version = 0, .bpdu_type = 0, .flags = 0,
        .root_id = 0x100, .root_path_cost = 2, .bridge_id = 0x200,
        .port_id = 10, .message_age_tenths = 0,
        .max_age_tenths = 200, .hello_time_tenths = 20, .forward_delay_tenths = 40,
    };
    const changed2 = bridge2.receiveBPDU(1, msg_tiebreak);
    std.testing.expect(changed2) catch unreachable;
    std.testing.expectEqual(@as(u64, 0x100), bridge2.root_id) catch unreachable;
    std.testing.expectEqual(@as(u32, 4), bridge2.root_path_cost) catch unreachable;
    std.testing.expectEqual(@as(?u16, 1), bridge2.root_port) catch unreachable;
}

test "ignores non-superior BPDUs" {
    var ports = [_]PortInfo{
        .{ .port_id = 1, .neighbor_bridge_id = 0x222, .state = .Listening, .path_cost = 1 },
    };
    var bridge = SporeBridge.init(0x111, ports[0..]);

    // A BPDU with worse root_id
    var msg = bpdu.BPDU{
        .protocol_id = 0, .version = 0, .bpdu_type = 0, .flags = 0,
        .root_id = 0x222, .root_path_cost = 2, .bridge_id = 0x333,
        .port_id = 5, .message_age_tenths = 0,
        .max_age_tenths = 200, .hello_time_tenths = 20, .forward_delay_tenths = 40,
    };
    const changed = bridge.receiveBPDU(1, msg);
    std.testing.expect(!changed) catch unreachable;
    std.testing.expectEqual(@as(u64, 0x111), bridge.root_id) catch unreachable;
    std.testing.expectEqual(@as(u32, 0), bridge.root_path_cost) catch unreachable;
}
