const std = @import("std");
const spore_frame = @import("spore_frame.zig");

pub const MAX_IN_FLIGHT: usize = 32;

pub const DelayedFrame = struct {
    frame: spore_frame.SporeFrame,
    ready_tick: u64,
};

pub const HyphaChannel = struct {
    endpoint_a: u64,
    endpoint_b: u64,
    latency_ticks: u64,
    enabled: bool,
    current_tick: u64,

    a_to_b: [MAX_IN_FLIGHT]?DelayedFrame,
    b_to_a: [MAX_IN_FLIGHT]?DelayedFrame,

    pub fn init(endpoint_a: u64, endpoint_b: u64, latency_ticks: u64) HyphaChannel {
        return .{
            .endpoint_a = endpoint_a,
            .endpoint_b = endpoint_b,
            .latency_ticks = latency_ticks,
            .enabled = true,
            .current_tick = 0,
            .a_to_b = [_]?DelayedFrame{null} ** MAX_IN_FLIGHT,
            .b_to_a = [_]?DelayedFrame{null} ** MAX_IN_FLIGHT,
        };
    }

    pub fn transmit(self: *HyphaChannel, src_id: u64, frame: spore_frame.SporeFrame) !void {
        if (!self.enabled) return error.LinkDown;

        const ready_tick = self.current_tick + self.latency_ticks;
        const entry = DelayedFrame{ .frame = frame, .ready_tick = ready_tick };

        if (src_id == self.endpoint_a) {
            try pushQueue(&self.a_to_b, entry);
        } else if (src_id == self.endpoint_b) {
            try pushQueue(&self.b_to_a, entry);
        } else {
            return error.InvalidEndpoint;
        }
    }

    pub fn receive(self: *HyphaChannel, node_id: u64) ?spore_frame.SporeFrame {
        if (!self.enabled) return null;

        if (node_id == self.endpoint_b) {
            return popReady(&self.a_to_b, self.current_tick);
        } else if (node_id == self.endpoint_a) {
            return popReady(&self.b_to_a, self.current_tick);
        }
        return null;
    }

    pub fn tick(self: *HyphaChannel) void {
        self.current_tick += 1;
    }

    pub fn setEnabled(self: *HyphaChannel, enabled: bool) void {
        self.enabled = enabled;
    }

    pub fn setLatency(self: *HyphaChannel, latency_ticks: u64) void {
        self.latency_ticks = latency_ticks;
    }

    fn pushQueue(queue: *[MAX_IN_FLIGHT]?DelayedFrame, item: DelayedFrame) !void {
        for (queue) |*slot| {
            if (slot.* == null) {
                slot.* = item;
                return;
            }
        }
        return error.ChannelFull;
    }

    fn popReady(queue: *[MAX_IN_FLIGHT]?DelayedFrame, current_tick: u64) ?spore_frame.SporeFrame {
        var earliest_idx: ?usize = null;
        var min_tick: u64 = std.math.maxInt(u64);

        for (queue, 0..) |slot, i| {
            if (slot) |item| {
                if (item.ready_tick <= current_tick and item.ready_tick < min_tick) {
                    min_tick = item.ready_tick;
                    earliest_idx = i;
                }
            }
        }

        if (earliest_idx) |idx| {
            const frame = queue[idx].?.frame;
            queue[idx] = null;
            return frame;
        }

        return null;
    }
};

test "hypha channel delayed delivery" {
    var channel = HyphaChannel.init(1, 2, 3);
    const frame = try spore_frame.SporeFrame.init(1, 2, .nutrient, "GLUCOSE");

    try channel.transmit(1, frame);

    try std.testing.expect(channel.receive(2) == null);

    channel.tick();
    try std.testing.expect(channel.receive(2) == null);

    channel.tick();
    try std.testing.expect(channel.receive(2) == null);

    channel.tick();
    const rx = channel.receive(2);
    try std.testing.expect(rx != null);
    try std.testing.expect(rx.?.isValid());
}

test "hypha channel link down drops transmission" {
    var channel = HyphaChannel.init(10, 20, 1);
    channel.setEnabled(false);

    const frame = try spore_frame.SporeFrame.init(10, 20, .bpdu, "BPDU");
    try std.testing.expectError(error.LinkDown, channel.transmit(10, frame));
}
