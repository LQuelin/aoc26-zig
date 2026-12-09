const std = @import("std");
const Io = std.Io;

const aoc26 = @import("aoc26");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const gpa = init.gpa;

    // Stdout is for the actual output of your application, for example if you
    // are implementing gzip, then only the compressed bytes should be sent to
    // stdout, not any debugging messages.
    var stdout_buffer: [1024]u8 = undefined;
    var stdout_file_writer: Io.File.Writer = .init(.stdout(), io, &stdout_buffer);
    const stdout_writer = &stdout_file_writer.interface;

    const info = @typeInfo(aoc26).@"struct";
    const cwd = std.Io.Dir.cwd();

    try stdout_writer.print("Advent of Code 2026 - Outputs:\n\n", .{});

    inline for (info.decl_names) |name| {
        switch (comptime isFnSolver(name)) {
            .yes => |coords| {
                const day, const part = coords;
                const decl = @field(aoc26, name);

                if (@typeInfo(@TypeOf(decl)) != .@"fn") {
                    std.debug.print("field {name} is not a function, skipping ...\n", .{name});
                } else {
                    var path_buf: [64]u8 = undefined;
                    const path = try std.fmt.bufPrint(&path_buf, "inputs/{d}-{d}.txt", .{ day, part });

                    const input = try cwd.readFileAlloc(io, path, gpa, .unlimited);
                    defer gpa.free(input);

                    const output = try decl(input, gpa);
                    defer gpa.free(output);

                    try stdout_writer.print("Day {d} Part {d}:\n---\n{s}\n---\n\n", .{ day, part, output });
                }
            },
            .no => {},
        }
    }

    try stdout_writer.flush();
}

const Solver = union(enum) {
    yes: struct { i32, i32 },
    no: void,
};

/// Checks if `name` matches "day_<1-2 digits>_<1-2 digits>" (e.g., "day_1_1", "day_25_2")
fn isFnSolver(comptime name: []const u8) Solver {
    if (!std.mem.startsWith(u8, name, "day_")) return .no;

    var it = std.mem.splitScalar(u8, name["day_".len..], '_');
    const first = it.next() orelse return .no;
    const second = it.next() orelse return .no;

    // Ensure there are no trailing underscores (e.g. "day_1_2_3")
    if (it.next() != null) return .no;

    const day = std.fmt.parseInt(i32, first, 10) catch return .no;
    const part = std.fmt.parseInt(i32, second, 10) catch return .no;

    return .{ .yes = .{ day, part } };
}
