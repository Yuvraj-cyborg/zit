const std = @import("std");
const Storage = @import("storage.zig").Storage;
const Commands = @import("commands.zig");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const args = try std.process.argsAlloc(allocator);
    defer std.process.argsFree(allocator, args);

    if (args.len < 2) {
        std.debug.print("Usage: zit <command> [options]\n", .{});
        return;
    }

    const cwd = std.fs.cwd();

    var storage = Storage{
        .allocator = allocator,
        .cwd = cwd,
    };

    const cmd = args[1];

    if (std.mem.eql(u8, cmd, "init")) {
        try Commands.initCommand(&storage);
    } else if (std.mem.eql(u8, cmd, "add")) {
        if (args.len < 3) {
            std.debug.print("Usage: zit add <file>\n", .{});
            return;
        }
        try Commands.addCommand(&storage, allocator, args[2]);
    } else {
        std.debug.print("Unknown command: {s}\n", .{cmd});
    }
}
