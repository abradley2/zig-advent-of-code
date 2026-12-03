const std = @import("std");
const lib = @import("lib");
const Allocator = std.mem.Allocator;

test "Part One" {
    var output_buffer: [1024]u8 = undefined;
    var output: std.Io.Writer = .fixed(&output_buffer);

    try partOne(std.testing.allocator, &output, "obbvb");
    try std.testing.expectEqualStrings("16", output.buffered());
}

const track: []const u8 = "roygbvroygbv";

pub fn trackDistance(from_position: u8, to_position: u8) usize {
    const current_index = std.mem.indexOfScalar(u8, track, from_position).?;
    return std.mem.indexOfScalar(u8, track[current_index..], to_position).?;
}

pub fn partOne(_: Allocator, output_writer: *std.Io.Writer, input: []const u8) !void {
    var dist: usize = 0;

    var current_position: u8 = 'r';

    for (input) |next_position| {
        if (next_position == current_position) {
            dist += 6;
            continue;
        }

        dist += trackDistance(current_position, next_position);
        current_position = next_position;
    }

    try output_writer.print("{d}", .{dist});
}

test "Part Two" {
    {
        var output_buffer: [1024]u8 = undefined;
        var output: std.Io.Writer = .fixed(&output_buffer);

        try partTwo(std.testing.allocator, &output, "roygbvroygbvroygbv");
        try std.testing.expectEqualStrings("103", output.buffered());
    }

    {
        var output_buffer: [1024]u8 = undefined;
        var output: std.Io.Writer = .fixed(&output_buffer);

        try partTwo(std.testing.allocator, &output, "rrbbyy");
        try std.testing.expectEqualStrings("32", output.buffered());
    }

    {
        var output_buffer: [1024]u8 = undefined;
        var output: std.Io.Writer = .fixed(&output_buffer);

        try partTwo(std.testing.allocator, &output, "rvvvbg");
        try std.testing.expectEqualStrings("33", output.buffered());
    }
}

const priority = "rvbgyo";

pub fn nextPosition(current_position: u8, input: []const u8) u8 {
    var next_position_index = std.mem.indexOfScalar(u8, priority, current_position).? + 1;

    while (next_position_index < priority.len) : (next_position_index += 1) {
        const next_position_char = priority[next_position_index];
        if (std.mem.containsAtLeastScalar(u8, input, next_position_char, 1)) {
            return priority[next_position_index];
        }
    }

    return 0;
}

pub fn partTwo(_: Allocator, output_writer: *std.Io.Writer, input: []const u8) !void {
    var dist: usize = 0;

    var position: u8 = 'r';
    while (position != 0) {
        const num_positions = std.mem.countScalar(u8, input, position);
        if (num_positions == 0) continue;

        dist += (num_positions - 1) * 6;
        const next_position = nextPosition(position, input);
        if (next_position != 0) {
            dist += trackDistance(position, next_position);
            position = next_position;
            continue;
        }

        break;
    }

    try output_writer.print("{d}", .{dist + 6});
}

pub fn main(init: std.process.Init) !void {
    const solution: lib.Solution = .{ .part_one = partOne, .part_two = partTwo };
    try lib.solve(init.gpa, init.io, init.minimal.args, solution, @embedFile("input.txt"));
}
