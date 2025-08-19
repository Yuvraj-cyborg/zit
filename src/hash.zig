const std = @import("std");

pub fn sha1Hex(allocator: std.mem.Allocator, data: []const u8) ![]u8 {
    var hasher = std.crypto.hash.Sha1.init(.{});
    hasher.update(data);
    var digest: [20]u8 = undefined;
    hasher.final(&digest);

    const hex_len = 40;
    const hex_buf = try allocator.alloc(u8, hex_len);

    var i: usize = 0;
    while (i < 20) : (i += 1) {
        const b = digest[i];
        hex_buf[i * 2] = nibbleToHex(b >> 4);
        hex_buf[i * 2 + 1] = nibbleToHex(b & 0xF);
    }
    return hex_buf;
}

fn nibbleToHex(n: u8) u8 {
    if (n < 10) return '0' + n;
    return 'a' + (n - 10);
}
