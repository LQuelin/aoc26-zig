//! By convention, root.zig is the root source file when making a package.
const std = @import("std");

const HashMap = std.hash_map.StringHashMap(u32);

fn lessThan(context: void, a: HashMap.Entry, b: HashMap.Entry) std.math.Order {
    _ = context;
    return std.math.order(a.value_ptr.*, b.value_ptr.*);
}

pub fn day_1_1(input: []u8, gpa: std.mem.Allocator) ![]u8 {
    var iter = std.mem.tokenizeScalar(u8, input, '\n');
    var hash_map: HashMap = .init(gpa);
    defer hash_map.deinit();

    while (iter.next()) |token| {
        const result = try hash_map.getOrPutValue(token, 0);
        result.value_ptr.* += 1;
    }

    var h_iter = hash_map.iterator();
    var min_heap: std.PriorityQueue(HashMap.Entry, void, lessThan) = .initContext({});
    defer min_heap.deinit(gpa);
    try min_heap.ensureTotalCapacity(gpa, 3);

    // min heap algorithm
    while (h_iter.next()) |entry| {
        if (min_heap.count() < 3) {
            try min_heap.push(gpa, entry);
        } else if (min_heap.peek().?.value_ptr.* < entry.value_ptr.*) {
            _ = min_heap.pop();
            try min_heap.push(gpa, entry);
        }
    }

    var m_iter = min_heap.iterator();
    var prod: u32 = 1;
    while (m_iter.next()) |entry| {
        prod *= try std.fmt.parseInt(u32, entry.key_ptr.*, 10);
    }

    return try std.fmt.allocPrint(gpa, "{d}", .{prod});
}

fn moreThan(context: void, a: HashMap.Entry, b: HashMap.Entry) std.math.Order {
    _ = context;
    return std.math.order(b.value_ptr.*, a.value_ptr.*);
}

pub fn day_1_2(input: []u8, gpa: std.mem.Allocator) ![]u8 {
    var iter = std.mem.tokenizeScalar(u8, input, '\n');
    var hash_map: HashMap = .init(gpa);
    defer hash_map.deinit();

    while (iter.next()) |token| {
        const result = try hash_map.getOrPutValue(token, 0);
        result.value_ptr.* += 1;
    }

    var h_iter = hash_map.iterator();
    var max_heap: std.PriorityQueue(HashMap.Entry, void, moreThan) = .initContext({});
    defer max_heap.deinit(gpa);
    try max_heap.ensureTotalCapacity(gpa, 3);

    // max heap algorithm
    while (h_iter.next()) |entry| {
        if (max_heap.count() < 3) {
            try max_heap.push(gpa, entry);
        } else if (max_heap.peek().?.value_ptr.* > entry.value_ptr.*) {
            _ = max_heap.pop();
            try max_heap.push(gpa, entry);
        }
    }

    var m_iter = max_heap.iterator();
    var prod: u32 = 1;
    while (m_iter.next()) |entry| {
        prod *= try std.fmt.parseInt(u32, entry.key_ptr.*, 10);
    }

    return try std.fmt.allocPrint(gpa, "{d}", .{prod});
}

pub fn day_2_1(input: []u8, gpa: std.mem.Allocator) ![]u8 {
    // input is stack of instruction
    // ic is instruction counter
    // increment position until instruction matches waypoint
    // exit when out of instructions
    const waypoints: []const u8 = "roygbv";
    var pos: usize = 0;
    var ic: usize = 0;
    var distance: u32 = 0;
    while (true) {
        // out of valid instructions
        if (std.mem.indexOfScalar(u8, waypoints, input[ic]) == null) break;
        distance += 1;
        pos += 1;
        pos = pos % 6;
        if (waypoints[pos] == input[ic]) ic += 1;
        // out of instructions
        if (ic == input.len) break;
    }

    return try std.fmt.allocPrint(gpa, "{d}", .{distance});
}

pub fn day_2_2(input: []u8, gpa: std.mem.Allocator) ![]u8 {
    var hash_map: std.AutoHashMap(u8, u32) = .init(gpa);
    defer hash_map.deinit();

    const waypoints: []const u8 = "rvbgyo";
    for (input) |instruction| {
        if (std.mem.indexOfScalar(u8, waypoints, instruction) == null) continue;
        const result = try hash_map.getOrPutValue(instruction, 0);
        result.value_ptr.* += 1;
    }

    var new_instructions: std.ArrayList(u8) = try .initCapacity(gpa, input.len);
    defer new_instructions.deinit(gpa);

    for (waypoints) |waypoint| {
        const opt_val = hash_map.get(waypoint);
        if (opt_val == null) continue;
        try new_instructions.appendNTimes(gpa, waypoint, hash_map.get(waypoint).?);
    }

    const output = try day_2_1(new_instructions.items, gpa);
    return output;
}
