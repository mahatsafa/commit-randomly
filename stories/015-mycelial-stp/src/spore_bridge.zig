const std = @import("std");
const bpdu = @import("bpdu.zig");

pub const PortState = enum(u2) { Blocking, Listening, Learning, Forwarding };

pub const PortInfo = struct {
    port_id: u16,
    neighbor_bridge_id: u64,
    state: PortState,
    path_cost: u32,
    // Timers (in ticks, assume 1 tick = 100ms)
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

    pub fn init(bridge_id: u64, ports: []PortInfo) SporeBridge {
        return .{
            .bridge_id = bridge_id,
            .ports = ports,
            .root_id = bridge_id,
            .root_path_cost = 0,
            .root_port = null,
            .last_sent_bpdu = null,
            .timing = .{},
        };
    }

    pub fn receiveBPDU(self: *SporeBridge, port_id: u16, msg: bpdu.BPDU) bool {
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

            // Step 5: trigger state changes (all ports except root_port go Blocking, root_port to Listening)
            for (self.ports) |*p| {
                if (p.port_id == port_id) {
                    p.resetState(.Listening, &self.timing);
                } else {
                    p.resetState(.Blocking, &self.timing);
                }
            }

            return true;
        }

        // If not better, but received BPDU matches our current best, keep root_port updated.
        if (msg.root_id == self.root_id and cost_via_neighbor == self.root_path_cost and msg.bridge_id == self.bridge_id) {
            self.root_port = port_id;
        }

        return false;
    }

    pub fn portCost(self: *SporeBridge, port_id: u16) u32 {
        for (self.ports) |p| {
            if (p.port_id == port_id) return p.path_cost;
        }
        return 9999;
    }

    pub fn buildBPDU(self: *SporeBridge, port_id: u16) bpdu.BPDU {
        const p = self.findPort(port_id) orelse @panic("Invalid port_id");
        return bpdu.BPDU{
            .protocol_id = 0x0000,
            .version = 0x00,
            .bpdu_type = 0x00,
            .flags = 0,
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

    fn findPort(self: *SporeBridge, port_id: u16) ?*PortInfo {
        for (self.ports) |*p| {
            if (p.port_id == port_id) return p;
        }
        return null;
    }

    /// Drive port state machines for all ports, called every simulation tick.
    pub fn tick(self: *SporeBridge) void {
        for (self.ports) |*p| {
            switch (p.state) {
                .Blocking => {}, // Remains until reconfigured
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
                .Forwarding => {}, // Runs until reconfigured
            }
        }
    }
};

test "port state transitions: Listening -> Learning -> Forwarding" {
    var ports = [_]PortInfo{
        .{ .port_id = 1, .neighbor_bridge_id = 2, .state = .Listening, .path_cost = 2 },
        .{ .port_id = 2, .neighbor_bridge_id = 3, .state = .Blocking, .path_cost = 2 },
    };
    var bridge = SporeBridge.init(1, ports[0..]);
    bridge.timing = .{ .forward_delay_tenths = 4 };

    // Only port 1 should transition
    var p = &bridge.ports[0];
    p.resetState(.Listening, &bridge.timing);
    std.testing.expectEqual(PortState.Listening, p.state) catch unreachable;
    std.testing.expectEqual(@as(u16, 4), p.listening_timer) catch unreachable;

    // 4 ticks: Listening -> Learning
    bridge.tick(); bridge.tick(); bridge.tick();
    std.testing.expectEqual(PortState.Listening, p.state) catch unreachable;
    bridge.tick();
    std.testing.expectEqual(PortState.Learning, p.state) catch unreachable;

    // 4 more ticks: Learning -> Forwarding
    bridge.tick(); bridge.tick(); bridge.tick();
    std.testing.expectEqual(PortState.Learning, p.state) catch unreachable;
    bridge.tick();
    std.testing.expectEqual(PortState.Forwarding, p.state) catch unreachable;
}

test "port state: BPDU triggers state reset" {
    var ports = [_]PortInfo{
        .{ .port_id = 1, .neighbor_bridge_id = 2, .state = .Forwarding, .path_cost = 1 },
        .{ .port_id = 2, .neighbor_bridge_id = 3, .state = .Forwarding, .path_cost = 2 },
    };
    var bridge = SporeBridge.init(1, ports[0..]);
    bridge.timing = .{ .forward_delay_tenths = 2 };

    // Simulate a BPDU that causes port 1 to be root port; all others should go Blocking
    var bpdu_msg = bpdu.BPDU{
        .protocol_id = 0, .version = 0, .bpdu_type = 0, .flags = 0,
        .root_id = 0, .root_path_cost = 0, .bridge_id = 2, .port_id = 10,
        .message_age_tenths = 0, .max_age_tenths = 200, .hello_time_tenths = 20, .forward_delay_tenths = 2,
    };
    _ = bridge.receiveBPDU(1, bpdu_msg);
    std.testing.expectEqual(PortState.Listening, bridge.ports[0].state) catch unreachable;
    std.testing.expectEqual(2, bridge.ports[0].listening_timer) catch unreachable;
    std.testing.expectEqual(PortState.Blocking, bridge.ports[1].state) catch unreachable;
}

test "blocking port never transitions" {
    var ports = [_]PortInfo{
        .{ .port_id = 1, .neighbor_bridge_id = 2, .state = .Blocking, .path_cost = 1 },
    };
    var bridge = SporeBridge.init(1, ports[0..]);
    for (0..100) |_| bridge.tick();
    std.testing.expectEqual(PortState.Blocking, bridge.ports[0].state) catch unreachable;
}
