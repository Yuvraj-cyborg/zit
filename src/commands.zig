const std = @import("std");
const Storage = @import("storage.zig").Storage;
const Hash = @import("hash.zig");

pub fn initCommand(storage: *Storage) !void {
    try storage.init();
    std.debug.print("Initialized empty zit repository in .zit/\n", .{});
}

pub fn addCommand(storage: *Storage, allocator: std.mem.Allocator, filename: []const u8) !void {
    const file = try storage.cwd.openFile(filename, .{});
    defer file.close();

    const stat = try file.stat();
    const size = stat.size;
    const buffer = try allocator.alloc(u8, size);
    defer allocator.free(buffer);

    _ = try file.readAll(buffer);

    const hash_buf = try Hash.sha1Hex(allocator, buffer);
    defer allocator.free(hash_buf);

    try storage.writeObject(hash_buf, buffer);
    try storage.updateIndex(filename, hash_buf);

    std.debug.print("Added file: {s} as {s}\n", .{ filename, hash_buf });
}
