const std = @import("std");
const lib = @import("lib");
const Allocator = std.mem.Allocator;
const ArrayList = std.ArrayList;
const IntMap = std.AutoHashMap(u32, u16);

const sample_input =
    \\57
    \\57
    \\55
    \\57
    \\76
    \\78
    \\57
    \\45
    \\43
    \\78
    \\43
    \\76
    \\43
    \\78
    \\57
    \\45
    \\57
    \\76
    \\43
    \\43
    \\76
;

test "Part One" {
    var output_buffer: [1024]u8 = undefined;
    var output: std.Io.Writer = .fixed(&output_buffer);

    try partOne(std.testing.allocator, &output, sample_input);
    try std.testing.expectEqualStrings("186276", output.buffered());
}

pub fn partOne(allocator: Allocator, output_writer: *std.Io.Writer, input: []const u8) !void {
    var nums: ArrayList(u32) = .empty;
    defer nums.deinit(allocator);
    try nums.ensureTotalCapacity(allocator, 3_000);

    var input_iter = std.mem.tokenizeScalar(u8, input, '\n');
    while (input_iter.next()) |line| {
        const line_num = try nums.addOne(allocator);
        line_num.* = try std.fmt.parseInt(u32, line, 10);
    }

    var num_map: IntMap = .init(allocator);
    defer num_map.deinit();
    try num_map.ensureTotalCapacity(@intCast(nums.items.len));

    for (nums.items) |num| {
        const existing_count = num_map.get(num) orelse 0;
        const next_count = existing_count + 1;
        num_map.putAssumeCapacity(num, next_count);
    }

    var maximums: [3]u32 = undefined;
    for (0..3) |idx| {
        var local_maximum: struct { u32, u16 } = .{ 0, 0 };
        var num_map_iter = num_map.iterator();
        while (num_map_iter.next()) |num_map_entry| {
            const local_max_count = local_maximum.@"1";
            if (num_map_entry.value_ptr.* > local_max_count) {
                local_maximum = .{ num_map_entry.key_ptr.*, num_map_entry.value_ptr.* };
            }
        }

        _ = num_map.remove(local_maximum.@"0");
        maximums[idx] = local_maximum.@"0";
    }

    var output: u64 = 1;
    for (maximums) |max| {
        output = output * @as(u64, @intCast(max));
    }

    try output_writer.print("{d}", .{output});
}

test "Part Two" {
    var output_buffer: [1024]u8 = undefined;
    var output: std.Io.Writer = .fixed(&output_buffer);

    try partTwo(std.testing.allocator, &output, sample_input);
    try std.testing.expectEqualStrings("193050", output.buffered());
}

pub fn partTwo(allocator: Allocator, output_writer: *std.Io.Writer, input: []const u8) !void {
    var nums: ArrayList(u32) = .empty;
    defer nums.deinit(allocator);
    try nums.ensureTotalCapacity(allocator, 3_000);

    var input_iter = std.mem.tokenizeScalar(u8, input, '\n');
    while (input_iter.next()) |line| {
        const line_num = try nums.addOne(allocator);
        line_num.* = try std.fmt.parseInt(u32, line, 10);
    }

    var num_map: IntMap = .init(allocator);
    defer num_map.deinit();
    try num_map.ensureTotalCapacity(@intCast(nums.items.len));

    for (nums.items) |num| {
        const existing_count = num_map.get(num) orelse 0;
        const next_count = existing_count + 1;
        num_map.putAssumeCapacity(num, next_count);
    }

    var minimums: [3]u32 = undefined;
    for (0..3) |idx| {
        var local_minimum: struct { u32, u16 } = .{ 0, 0 };
        var num_map_iter = num_map.iterator();
        while (num_map_iter.next()) |num_map_entry| {
            const local_min_count = local_minimum.@"1";
            if (num_map_entry.value_ptr.* < local_min_count or local_min_count == 0) {
                local_minimum = .{ num_map_entry.key_ptr.*, num_map_entry.value_ptr.* };
            }
        }

        _ = num_map.remove(local_minimum.@"0");
        minimums[idx] = local_minimum.@"0";
    }

    var output: u64 = 1;
    for (minimums) |min| {
        output = output * @as(u64, @intCast(min));
    }

    try output_writer.print("{d}", .{output});
}

pub fn main(init: std.process.Init) !void {
    const solution: lib.Solution = .{ .part_one = partOne, .part_two = partTwo };
    try lib.solve(init.gpa, init.io, init.minimal.args, solution, @embedFile("input.txt"));
}
