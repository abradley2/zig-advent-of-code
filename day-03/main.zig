const std = @import("std");
const lib = @import("lib");
const Allocator = std.mem.Allocator;
const ArrayList = std.ArrayList;

const SquareIter: type = struct {
    x_pos: usize = 0,
    y_pos: usize = 0,
    size: usize = 0,

    square: ?[4]Coords = null,

    input: []const u8,
    grid_width: usize,
    grid_height: usize,

    pub const Coords: type = struct {
        col: usize = 0,
        row: usize = 0,
    };

    pub fn init(allocator: Allocator, input: []const u8) error{OutOfMemory}!SquareIter {
        var grid_width: usize = 0;
        var grid_height: usize = 0;
        var lines = std.mem.splitScalar(u8, input, '\n');

        var flat_input: ArrayList(u8) = try .initCapacity(allocator, input.len);
        while (lines.next()) |line| {
            grid_height += 1;
            if (grid_width == 0) grid_width = line.len;
            flat_input.appendSliceAssumeCapacity(line);
        }

        return SquareIter{
            .input = try flat_input.toOwnedSlice(allocator),
            .grid_width = grid_width,
            .grid_height = grid_height,
        };
    }

    pub fn deinit(iter: *SquareIter, allocator: Allocator) void {
        allocator.free(iter.input);
    }

    fn inBounds(iter: *SquareIter) bool {
        return iter.x_pos + iter.size < iter.grid_width and iter.y_pos + iter.size < iter.grid_height;
    }

    fn advance(iter: *SquareIter) bool {
        iter.size += 1;
        if (!inBounds(iter)) {
            iter.size = 1;
            iter.x_pos += 1;
            if (iter.x_pos >= iter.grid_width - 1) {
                iter.x_pos = 0;
                iter.y_pos += 1;
                if (iter.y_pos >= iter.grid_height - 1) {
                    return false;
                }
            }
        }
        return true;
    }

    fn origin(iter: *const SquareIter) usize {
        return (iter.y_pos * iter.grid_width) + iter.x_pos;
    }

    fn xCorner(iter: *const SquareIter) usize {
        return origin(iter) + iter.size;
    }
    fn yCorner(iter: *const SquareIter) usize {
        return origin(iter) + (iter.size * iter.grid_width);
    }
    fn xyCorner(iter: *const SquareIter) usize {
        return origin(iter) + (iter.size * iter.grid_width) + iter.size;
    }

    pub fn next(iter: *SquareIter) bool {
        if (!advance(iter)) {
            return false;
        }

        iter.square = null;

        const corner = origin(iter);
        if (iter.input[corner] != '#') return true;

        const x_corner = xCorner(iter);
        if (iter.input[x_corner] != '#') return true;

        const y_corner = yCorner(iter);
        if (iter.input[y_corner] != '#') return true;

        const xy_corner = xyCorner(iter);
        if (iter.input[xy_corner] != '#') return true;

        iter.square = [4]Coords{
            .{},
            .{},
            .{},
            .{},
        };

        return true;
    }
};

const sample_input =
    \\#.#.#
    \\.....
    \\#.#.#
    \\.....
    \\#.#.#
;

const sample_input_two =
    \\#####
    \\#####
    \\#####
    \\#####
    \\#####
;

const sample_input_three =
    \\#...#..
    \\.......
    \\..#...#
    \\.......
    \\#...#..
    \\.......
    \\..#...#
;

test "Part One" {
    {
        var output_buffer: [1024]u8 = undefined;
        var output: std.Io.Writer = .fixed(&output_buffer);

        try partOne(std.testing.allocator, &output, sample_input);
        try std.testing.expectEqualStrings("5", output.buffered());
    }
    {
        var output_buffer: [1024]u8 = undefined;
        var output: std.Io.Writer = .fixed(&output_buffer);

        try partOne(std.testing.allocator, &output, sample_input_two);
        try std.testing.expectEqualStrings("30", output.buffered());
    }
    {
        var output_buffer: [1024]u8 = undefined;
        var output: std.Io.Writer = .fixed(&output_buffer);

        try partOne(std.testing.allocator, &output, sample_input_three);
        try std.testing.expectEqualStrings("2", output.buffered());
    }
}

pub fn partOne(allocator: Allocator, output_writer: *std.Io.Writer, input: []const u8) !void {
    var square_count: usize = 0;
    var iter: SquareIter = try .init(allocator, input);
    defer iter.deinit(allocator);

    while (iter.next()) {
        if (iter.square != null) {
            square_count += 1;
        }
    }

    try output_writer.print("{d}", .{square_count});
}

test "Part Two" {
    var output_buffer: [1024]u8 = undefined;
    var output: std.Io.Writer = .fixed(&output_buffer);

    try partTwo(std.testing.allocator, &output, sample_input);
    // try std.testing.expectEqualStrings("<expected>", output.buffered());
}

pub fn partTwo(_: Allocator, output_writer: *std.Io.Writer, input: []const u8) !void {
    _ = input;
    try output_writer.print("Not Implemented", .{});
}

pub fn main(init: std.process.Init) !void {
    const solution: lib.Solution = .{ .part_one = partOne, .part_two = partTwo };
    try lib.solve(init.gpa, init.io, init.minimal.args, solution, @embedFile("input.txt"));
}
