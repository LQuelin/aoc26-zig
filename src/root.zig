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

const day3_grid_size = 141;

fn delta_max(i: usize, j: usize) usize {
    return @min(day3_grid_size - i, day3_grid_size - j);
}

// a square verifies
// map[i,j]==map[i,j+delta]==map[i+delta,j]==map[i+delta,j+delta]
// delta can't exceed the bounds
// if iterating over i,j,deltas[i,j] we should be fine
// is there a cleverer way ?
pub fn day_3_1(input: []u8, gpa: std.mem.Allocator) ![]u8 {
    // Constructing the grid
    var grid: [day3_grid_size][day3_grid_size]bool = undefined;
    var i: usize = 0;
    var j: usize = 0;

    // input is txt file
    // chars are . for false # for true
    loop: for (input) |char| {
        switch (char) {
            '.' => {
                grid[i][j] = false;
                j += 1;
            },
            '#' => {
                grid[i][j] = true;
                j += 1;
            },
            else => {},
        }
        if (j == day3_grid_size) {
            i += 1;
            j = 0;
        }
        if (i == day3_grid_size) break :loop;
    }

    std.debug.assert(i == day3_grid_size);
    std.debug.assert(j == 0);

    // find all squares one by one
    // a better way would be a sieve where we remember which cell was visited
    // and don't bother visiting pre visited cell
    var sqr_counter: u32 = 0;
    for (0..day3_grid_size) |a| {
        for (0..day3_grid_size) |b| {
            for (1..delta_max(a, b)) |delta| {
                if (grid[a][b] and grid[a + delta][b + delta] and grid[a + delta][b] and grid[a][b + delta]) sqr_counter += 1;
            }
        }
    }

    return try std.fmt.allocPrint(gpa, "{d}", .{sqr_counter});
}

pub fn day_3_2(input: []u8, gpa: std.mem.Allocator) ![]u8 {
    // Constructing the grid
    var grid: [day3_grid_size][day3_grid_size]bool = undefined;
    var i: usize = 0;
    var j: usize = 0;

    // input is txt file
    // chars are . for false # for true
    loop: for (input) |char| {
        switch (char) {
            '.' => {
                grid[i][j] = false;
                j += 1;
            },
            '#' => {
                grid[i][j] = true;
                j += 1;
            },
            else => {},
        }
        if (j == day3_grid_size) {
            i += 1;
            j = 0;
        }
        if (i == day3_grid_size) break :loop;
    }

    std.debug.assert(i == day3_grid_size);
    std.debug.assert(j == 0);

    // find all squares one by one
    // a better way would be a sieve where we remember which cell was visited
    // and don't bother visiting pre visited cell
    var sqr_counter: u32 = 0;
    for (0..day3_grid_size) |a| {
        for (0..day3_grid_size) |b| {
            for (1..delta_max(a, b)) |delta| {
                for (0..delta) |rot| {
                    if (grid[a][b + rot] and grid[a + delta][b + delta - rot] and grid[a + delta - rot][b] and grid[a + rot][b + delta]) sqr_counter += 1;
                }
            }
        }
    }

    return try std.fmt.allocPrint(gpa, "{d}", .{sqr_counter});
}

// All possible rotations ?
// #.#
// ...
// #.#

// .#.
// #.#
// .#.
//
// #...#
// .....
// .....
// .....
// #...#
//
// given the outline of the square the points may be anywhere on the outline
// the max rotation is just the length of a side - 1

// goal is to find an series of instruction
// such that slice of the barcode equate the instruction
// ? is a wild card
// fold the barcode with slices of 1, check all equal (len ops)
// equivalent to
// fold the barcode with slices of 2, check all equal (2xlen//2ops) pad with wildcards

const SteppedIter = struct {
    const Self = @This();
    pos: usize = 0,
    data: []const u8,
    step: usize,

    fn init(data: []const u8, step: usize, start_pos: usize) Self {
        return .{ .data = data, .step = step, .pos = start_pos };
    }

    fn next(self: *Self) ?u8 {
        if (self.pos >= self.data.len) {
            return null;
        } else {
            const ret = self.data[self.pos];
            self.pos += self.step;
            return ret;
        }
    }
};

fn barcode_axis_folds(barcode_iter: anytype) bool {
    const info = @typeInfo(@TypeOf(barcode_iter));
    if (info != .pointer) @compileError("Pass pointer to iterator");
    var acc_char: u8 = '?';
    while (barcode_iter.next()) |char| {
        if (char != '?') {
            if (acc_char == '?') {
                acc_char = char;
            } else if (char != acc_char) {
                return false;
            }
        }
    }
    return true;
}

fn barcode_folds_in_n(barcode: []const u8, n: usize) bool {
    var acc: bool = true;
    for (0..n) |start| {
        var iter: SteppedIter = .init(barcode, n, start);
        acc = acc and barcode_axis_folds(&iter);
    }
    return acc;
}

fn min_instr(barcode: []const u8) usize {
    for (1..barcode.len + 1) |step| {
        if (barcode_folds_in_n(barcode, step)) return step;
    }
    return barcode.len;
}

pub fn day_4_1(input: []u8, gpa: std.mem.Allocator) ![]u8 {
    var iter = std.mem.tokenizeScalar(u8, input, '\n');
    var acc: usize = 0;

    while (iter.next()) |barcode| {
        acc += min_instr(barcode);
    }

    return try std.fmt.allocPrint(gpa, "{d}", .{acc});
}

fn removeWhitespaceInPlace(buf: []u8) []u8 {
    var write_idx: usize = 0;
    for (buf) |c| {
        if (!std.ascii.isWhitespace(c) and c != 0) {
            buf[write_idx] = c;
            write_idx += 1;
        }
    }
    return buf[0..write_idx];
}

pub fn day_4_2(input: []u8, gpa: std.mem.Allocator) ![]u8 {
    const barcode: []u8 = removeWhitespaceInPlace(input);
    const acc: usize = min_instr(barcode);
    return try std.fmt.allocPrint(gpa, "{d}", .{acc});
}

// make instruction operating on u32
// create a table of pointers to the functions ?
// create an array of function pointers
// a int set of the results
// for each 3 or lower among n combinations possible
// execute instructions
// store set
// reduce over set ?

const AllocError = std.mem.Allocator.Error;

fn append_4(_: std.mem.Allocator, a: u64) AllocError!u64 {
    return a * 10 + 4;
}

fn append_7(_: std.mem.Allocator, a: u64) AllocError!u64 {
    return a * 10 + 7;
}

fn oct(gpa: std.mem.Allocator, a: u64) AllocError!u64 {
    var octal: std.ArrayList(u64) = try .initCapacity(gpa, 4);
    defer octal.deinit(gpa);
    var b = a;
    while (b != 0) {
        try octal.append(gpa, b % 8);
        b = b / 8;
    }
    var output: u64 = 0;
    for (0..octal.items.len) |i| {
        output = output * 10 + octal.items[octal.items.len - 1 - i];
    }
    return output;
}

fn mult_6(_: std.mem.Allocator, a: u64) AllocError!u64 {
    return a * 6;
}

fn mult_9(_: std.mem.Allocator, a: u64) AllocError!u64 {
    return a * 9;
}

fn div_2(_: std.mem.Allocator, a: u64) AllocError!u64 {
    return a / 2;
}

fn repl_x_by_y(gpa: std.mem.Allocator, a: u64, x: u64, y: u64) AllocError!u64 {
    if (x == 0 and a == 0) {
        //edge case
        return y;
    }
    var decimal: std.ArrayList(u64) = try .initCapacity(gpa, 4);
    defer decimal.deinit(gpa);
    var b = a;
    while (b != 0) {
        var num = b % 10;
        if (num == x) num = y;
        try decimal.append(gpa, num);
        b = b / 10;
    }
    var output: u64 = 0;
    for (0..decimal.items.len) |i| {
        output = output * 10 + decimal.items[decimal.items.len - 1 - i];
    }
    return output;
}

fn repl_1_by_9(gpa: std.mem.Allocator, a: u64) AllocError!u64 {
    return try repl_x_by_y(gpa, a, 1, 9);
}

fn repl_0_by_9(gpa: std.mem.Allocator, a: u64) AllocError!u64 {
    return try repl_x_by_y(gpa, a, 0, 9);
}

fn bksp(_: std.mem.Allocator, a: u64) AllocError!u64 {
    return a / 10;
}

// [*6] [4] [oct] [7] [bksp] [*9] [1->9] [/2] [0->9]

pub fn day_5_1(_: []u8, gpa: std.mem.Allocator) ![]u8 {
    const instructions: [9]fn (std.mem.Allocator, u64) AllocError!u64 = .{
        mult_6,
        append_4,
        oct,
        append_7,
        bksp,
        mult_9,
        repl_1_by_9,
        div_2,
        repl_0_by_9,
    };

    var result_set: std.AutoHashMap(u64, void) = .init(gpa);
    defer result_set.deinit();

    inline for (instructions) |instruction| {
        const in: u64 = 0;
        try result_set.put(try instruction(gpa, in), {});
    }

    inline for (instructions) |instr1| {
        inline for (instructions) |instr2| {
            const in: u64 = 0;
            const a: u64 = try instr1(gpa, in);
            const out: u64 = try instr2(gpa, a);
            try result_set.put(out, {});
        }
    }

    inline for (instructions) |instr1| {
        inline for (instructions) |instr2| {
            inline for (instructions) |instr3| {
                const in: u64 = 0;
                const a: u64 = try instr1(gpa, in);
                const b: u64 = try instr2(gpa, a);

                const out: u64 = try instr3(gpa, b);
                try result_set.put(out, {});
            }
        }
    }

    var iter = result_set.iterator();

    var acc: u64 = 0;
    while (iter.next()) |out| {
        acc += out.key_ptr.*;
    }
    return try std.fmt.allocPrint(gpa, "{d}", .{acc});
}

pub fn day_5_2(_: []u8, gpa: std.mem.Allocator) ![]u8 {
    // starting from zero
    // make graph of result
    // a node is either
    // unexplored
    // explored
    // a fixed point
    // we have to keep going until all nodes are explored or fixed point
    //
    // stack based view
    // starting from the unexplored stack zero
    // pop
    // get set of values
    // add zero to explored set
    // check set of explored nodes
    // add nodes that aren't in the set of explored nodes to the explore stack
    // pop the stack
    // when the stack is empty
    // the explored set is the set of values
    const instructions: [9]fn (std.mem.Allocator, u64) AllocError!u64 = .{
        mult_6,
        append_4,
        oct,
        append_7,
        bksp,
        mult_9,
        repl_1_by_9,
        div_2,
        repl_0_by_9,
    };

    var explore_stack: std.ArrayList(u64) = try .initCapacity(gpa, 10);
    defer explore_stack.deinit(gpa);
    try explore_stack.append(gpa, 0);
    var explored_set: std.AutoHashMap(u64, void) = .init(gpa);
    defer explored_set.deinit();

    while (explore_stack.pop()) |val| {
        try explored_set.put(val, {});
        inline for (instructions) |instruction| {
            var new_val = try instruction(gpa, val);
            if (new_val > 9999) new_val = val;
            if (explored_set.get(new_val) == null) {
                try explore_stack.append(gpa, new_val);
            }
        }
    }

    var iter = explored_set.iterator();

    var acc: u64 = 0;
    while (iter.next()) |out| {
        acc += out.key_ptr.*;
    }
    return try std.fmt.allocPrint(gpa, "{d}", .{acc});
}
