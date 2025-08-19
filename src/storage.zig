const std = @import("std");

pub const Storage = struct {
    allocator: std.mem.Allocator,
    cwd: std.fs.Dir,

    pub fn init(self: *Storage) !void {
        _ = self.cwd.makeDir(".zit") catch |err| if (err != error.PathAlreadyExists) return err;
        _ = self.cwd.makeDir(".zit/objects") catch |err| if (err != error.PathAlreadyExists) return err;

        var head_file = try self.cwd.createFile(".zit/HEAD", .{});
        defer head_file.close();
        try head_file.writeAll("");

        var index_file = try self.cwd.createFile(".zit/index", .{});
        defer index_file.close();
        try index_file.writeAll("");
    }

    pub fn writeObject(self: *Storage, hash: []const u8, data: []const u8) !void {
        const prefix = hash[0..2];
        const suffix = hash[2..];

        const dir_path = try std.fs.path.join(self.allocator, &[_][]const u8{ ".zit/objects", prefix });
        defer self.allocator.free(dir_path);
        _ = self.cwd.makeDir(dir_path) catch |err| if (err != error.PathAlreadyExists) return err;

        const obj_path = try std.fs.path.join(self.allocator, &[_][]const u8{ dir_path, suffix });
        defer self.allocator.free(obj_path);

        var obj_file = try self.cwd.createFile(obj_path, .{});
        defer obj_file.close();
        try obj_file.writeAll(data);
    }

    pub fn updateIndex(self: *Storage, filename: []const u8, hash: []const u8) !void {
        var index_file = try self.cwd.openFile(".zit/index", .{ .mode = .read_write });
        defer index_file.close();
        const entry = try std.fmt.allocPrint(self.allocator, "{s} {s}\n", .{ filename, hash });
        defer self.allocator.free(entry);
        try index_file.writeAll(entry);
    }
};
