const std = @import("std");
const spore_bridge = @import("spore_bridge.zig");
const hypha_channel = @import("hypha_channel.zig");

pub const TopologyNode = struct {
    id: u64,
    label: []const u8,
    x: usize,
    y: usize,
    bridge: ?*spore_bridge.SporeBridge,
};

pub const TopologyEdge = struct {
    a: usize,
    b: usize,
    link: *hypha_channel.HyphaChannel,
};

pub const Topology = struct {
    nodes: []TopologyNode,
    edges: []TopologyEdge,
};

pub fn asciiRender(top: *const Topology, out: anytype, highlight_loops: bool) !void {
    var grid: [15][37]u8 = undefined;
    for (grid) |*row| @memset(row, ' ');

    // Draw nodes
    for (top.nodes, 0..) |n, i| {
        grid[n.y][n.x] = 'O';
        // Write label (up to 6 chars)
        const lab = if (n.label.len > 6) n.label[0..6] else n.label;
        for (lab, 0..) |c, j| if (n.x + 2 + j < 37) grid[n.y][n.x + 2 + j] = c;
    }

    // Draw links
    for (top.edges) |e| {
        const na = top.nodes[e.a];
        const nb = top.nodes[e.b];

        // Compute direction (horizontal, vertical, diag)
        const dx = @as(i32, nb.x) - @as(i32, na.x);
        const dy = @as(i32, nb.y) - @as(i32, na.y);

        var cx = na.x;
        var cy = na.y;
        const steps = std.math.max(std.math.absInt(dx), std.math.absInt(dy));
        const sx: i32 = if (dx == 0) 0 else dx / std.math.absInt(dx);
        const sy: i32 = if (dy == 0) 0 else dy / std.math.absInt(dy);
        var state_char: u8 = '-';
        var blocked = false;

        // STP visualization: block if either end's bridge reports port blocking to the other
        if (na.bridge) |ba| {
            const p = findPortTo(ba, nb.id);
            if (p) |pi| if (pi.state == .Blocking) blocked = true;
        }
        if (nb.bridge) |bb| {
            const p = findPortTo(bb, na.id);
            if (p) |pi| if (pi.state == .Blocking) blocked = true;
        }
        if (blocked) state_char = 'x';
        else if (highlight_loops) state_char = '=';

        for (1..steps) |s| {
            cx = na.x + sx * @intCast(i32, s);
            cy = na.y + sy * @intCast(i32, s);
            if (cx < 37 and cy < 15)
                grid[cy][cx] = state_char;
        }
    }

    // Output grid
    try out.print("\n", .{});
    for (grid) |row| {
        try out.print("{s}\n", .{row[0..row.len]});
    }
}

// Helper: find port to neighbor_id on this bridge
fn findPortTo(bridge: *spore_bridge.SporeBridge, neighbor_id: u64) ?*spore_bridge.PortInfo {
    for (bridge.ports) |*p| {
        if (p.neighbor_bridge_id == neighbor_id) return p;
    }
    return null;
}

pub fn buildExampleMesh(alloc: std.mem.Allocator) !Topology {
    // Layout: hexagon
    //      0
    //     / \
    //   1     5
    //   |     |
    //   2-----4
    //     \  /
    //      3
    var nodes = try alloc.alloc(TopologyNode, 6);
    nodes[0] = .{ .id = 10, .label = "A", .x = 17, .y = 1, .bridge = null };
    nodes[1] = .{ .id = 11, .label = "B", .x = 4, .y = 5, .bridge = null };
    nodes[2] = .{ .id = 12, .label = "C", .x = 2, .y = 12, .bridge = null };
    nodes[3] = .{ .id = 13, .label = "D", .x = 17, .y = 14, .bridge = null };
    nodes[4] = .{ .id = 14, .label = "E", .x = 31, .y = 12, .bridge = null };
    nodes[5] = .{ .id = 15, .label = "F", .x = 31, .y = 5, .bridge = null };

    var channels = try alloc.alloc(hypha_channel.HyphaChannel, 9);
    channels[0] = hypha_channel.HyphaChannel.init(nodes[0].id, nodes[1].id, 0);
    channels[1] = hypha_channel.HyphaChannel.init(nodes[1].id, nodes[2].id, 0);
    channels[2] = hypha_channel.HyphaChannel.init(nodes[2].id, nodes[3].id, 0);
    channels[3] = hypha_channel.HyphaChannel.init(nodes[3].id, nodes[4].id, 0);
    channels[4] = hypha_channel.HyphaChannel.init(nodes[4].id, nodes[5].id, 0);
    channels[5] = hypha_channel.HyphaChannel.init(nodes[5].id, nodes[0].id, 0);
    channels[6] = hypha_channel.HyphaChannel.init(nodes[1].id, nodes[3].id, 0);
    channels[7] = hypha_channel.HyphaChannel.init(nodes[3].id, nodes[5].id, 0);
    channels[8] = hypha_channel.HyphaChannel.init(nodes[2].id, nodes[4].id, 0);

    var edges = try alloc.alloc(TopologyEdge, 9);
    edges[0] = .{ .a = 0, .b = 1, .link = &channels[0] };
    edges[1] = .{ .a = 1, .b = 2, .link = &channels[1] };
    edges[2] = .{ .a = 2, .b = 3, .link = &channels[2] };
    edges[3] = .{ .a = 3, .b = 4, .link = &channels[3] };
    edges[4] = .{ .a = 4, .b = 5, .link = &channels[4] };
    edges[5] = .{ .a = 5, .b = 0, .link = &channels[5] };
    edges[6] = .{ .a = 1, .b = 3, .link = &channels[6] };
    edges[7] = .{ .a = 3, .b = 5, .link = &channels[7] };
    edges[8] = .{ .a = 2, .b = 4, .link = &channels[8] };

    return Topology{
        .nodes = nodes,
        .edges = edges,
    };
}
