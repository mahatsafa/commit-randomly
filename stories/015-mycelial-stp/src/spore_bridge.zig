const std = @import("std");
const bpdu = @import("bpdu.zig");

pub const PortState = enum(u2) { Blocking, Listening, Learning, Forwarding };

pub const PortInfo = struct {
    port_id: u16,
    neighbor_bridge_id: u64,
    state: PortState,
    path_cost: u32,
    listening_timer: u16 = 0,
    learning_timer: u16 = 0,

    pub fn resetState(self: *PortInfo, state: PortState, timing: *const PortTiming) void {
        self.state = state;
        switch (state) {
            .Blocking => {
                self.listening_timer = 0;
                self.learning_timer = 0;
            },
            .Listening => {
                self.listening_timer = timing.forward_delay_tenths;
                self.learning_timer = 0;
            },
            .Learning => {
                self.listening_timer = 0;
                self.learning_timer = timing.forward_delay_tenths;
            },
            .Forwarding => {
                self.listening_timer = 0;
                self.learning_timer = 0;
            },
        }
    }
};

pub const PortTiming = struct {
    max_age_tenths: u16 = 200,      // 20 seconds
    hello_time_tenths: u16 = 20,    // 2 seconds
    forward_delay_tenths: u16 = 40, // 4 seconds
};

pub const SporeBridge = struct {
    bridge_id: u64,
    ports: []PortInfo,
    root_id: u64,
    root_path_cost: u32,
    root_port: ?u16,
    last_sent_bpdu: ?bpdu.BPDU,
    timing: PortTiming = .{},
    topology_change: bool = false, // Set on link break

    pub fn init(bridge_id: u64, ports: []PortInfo) SporeBridge {
        return .{
            .bridge_id = bridge_id,
            .ports = ports,
            .root_id = bridge_id,
            .root_path_cost = 0,
            .root_port = null,
            .last_sent_bpdu = null,
            .timing = .{},
            .topology_change = false,
        };
    }

    pub fn receiveBPDU(self: *SporeBridge, port_id: u16, msg: bpdu.BPDU) bool {
        if (msg.bpdu_type == 0x03) {
            // TCN BPDU received: real implementation should propagate up toward root
            // For now, mark topology change seen
            self.topology_change = true;
            return false;
        }
        if (msg.bpdu_type != 0) return false;
        const cost_via_neighbor = msg.root_path_cost + self.portCost(port_id);

        const better =
            (msg.root_id < self.root_id)
            or (msg.root_id == self.root_id and cost_via_neighbor < self.root_path_cost)
            or (msg.root_id == self.root_id and cost_via_neighbor == self.root_path_cost and msg.bridge_id < self.bridge_id);

        if (better) {
            self.root_id = msg.root_id;
            self.root_path_cost = cost_via_neighbor;
            self.root_port = port_id;

            for (self.ports) |*p| {
                if (p.port_id == port_id) {
                    p.resetState(.Listening, &self.timing);
                } else {
                    p.resetState(.Blocking, &self.timing);
                }
            }

            return true;
        }

        if (msg.root_id == self.root_id and cost_via_neighbor == self.root_path_cost and msg.bridge_id == self.bridge_id) {
            self.root_port = port_id;
        }

        return false;
    }

    pub fn buildBPDU(self: *SporeBridge, port_id: u16) bpdu.BPDU {
        const p = self.findPort(port_id) orelse @panic("Invalid port_id");
        return bpdu.BPDU{
            .protocol_id = 0x0000,
            .version = 0x00,
            .bpdu_type = 0x00,
            .flags = if (self.topology_change) 0b00000001 else 0,
            .root_id = self.root_id,
            .root_path_cost = self.root_path_cost,
            .bridge_id = self.bridge_id,
            .port_id = p.port_id,
            .message_age_tenths = 0,
            .max_age_tenths = self.timing.max_age_tenths,
            .hello_time_tenths = self.timing.hello_time_tenths,
            .forward_delay_tenths = self.timing.forward_delay_tenths,
        };
    }

    /// Call when a port's link is lost; will trigger TCN BPDU propagation.
    pub fn notifyPortDown(self: *SporeBridge, port_id: u16) void {
        // Find the port and mark it as blocking (link down)
        if (self.findPort(port_id)) |p| {
            p.resetState(.Blocking, &self.timing);
        }
        // Set topology change flag, send TCN BPDUs on all designated ports (except broken one)
        self.topology_change = true;
        self.sendTCN(port_id);
    }

    /// Simulate sending TCN BPDUs to all ports except the one that broke.
    pub fn sendTCN(self: *SporeBridge, except_port_id: u16) void {
        const tcn_bpdu = bpdu.BPDU{
            .protocol_id = 0x0000,
            .version = 0x00,
            .bpdu_type = 0x03, // IEEE 802.1D TCN BPDU type
            .flags = 0,
            .root_id = self.root_id,
            .root_path_cost = self.root_path_cost,
            .bridge_id = self.bridge_id,
            .port_id = 0, // Not relevant for TCN
            .message_age_tenths = 0,
            .max_age_tenths = self.timing.max_age_tenths,
            .hello_time_tenths = self.timing.hello_time_tenths,
            .forward_delay_tenths = self.timing.forward_delay_tenths,
        };

        // This is a placeholder for message-passing to neighbors.
        for (self.ports) |p| {
            if (p.port_id != except_port_id and p.state != .Blocking) {
                // In a real simulation, this would enqueue/send the TCN BPDU to the neighbor.
                // For now, print a debug message.
                std.debug.print("Bridge {d} sending TCN BPDU on port {d} to neighbor {d}\n", .{self.bridge_id, p.port_id, p.neighbor_bridge_id});
                _ = tcn_bpdu;
            }
        }
    }

    fn findPort(self: *SporeBridge, port_id: u16) ?*PortInfo {
        for (self.ports) |*p| {
            if (p.port_id == port_id) return p;
        }
        return null;
    }

    pub fn portCost(self: *SporeBridge, port_id: u16) u32 {
        for (self.ports) |p| {
            if (p.port_id == port_id) return p.path_cost;
        }
        return 9999;
    }

    pub fn tick(self: *SporeBridge) void {
        for (self.ports) |*p| {
            switch (p.state) {
                .Blocking => {},
                .Listening => {
                    if (p.listening_timer > 0) {
                        p.listening_timer -= 1;
                        if (p.listening_timer == 0) {
                            p.resetState(.Learning, &self.timing);
                        }
                    }
                },
                .Learning => {
                    if (p.learning_timer > 0) {
                        p.learning_timer -= 1;
                        if (p.learning_timer == 0) {
                            p.resetState(.Forwarding, &self.timing);
                        }
                    }
                },
                .Forwarding => {},
            }
        }
    }
};

test "topology change triggers TCN BPDU on port down" {
    var ports = [_]PortInfo{
        .{ .port_id = 1, .neighbor_bridge_id = 2, .state = .Forwarding, .path_cost = 1 },
        .{ .port_id = 2, .neighbor_bridge_id = 3, .state = .Forwarding, .path_cost = 2 },
    };
    var bridge = SporeBridge.init(1, ports[0..]);
    bridge.timing = .{ .forward_delay_tenths = 3 };

    bridge.notifyPortDown(1);
    std.testing.expectEqual(true, bridge.topology_change) catch unreachable;
    std.testing.expectEqual(PortState.Blocking, bridge.ports[0].state) catch unreachable;
}

test "receive TCN BPDU marks topology_change" {
    var ports = [_]PortInfo{
        .{ .port_id = 1, .neighbor_bridge_id = 2, .state = .Forwarding, .path_cost = 1 },
    };
    var bridge = SporeBridge.init(5, ports[0..]);
    const tcn = bpdu.BPDU{
        .protocol_id = 0x0000,
        .version = 0x00,
        .bpdu_type = 0x03,
        .flags = 0,
        .root_id = 999,
        .root_path_cost = 1,
        .bridge_id = 11,
        .port_id = 0,
        .message_age_tenths = 0,
        .max_age_tenths = 200,
        .hello_time_tenths = 20,
        .forward_delay_tenths = 40,
    };
    _ = bridge.receiveBPDU(1, tcn);
    std.testing.expect(bridge.topology_change) catch unreachable;
}
