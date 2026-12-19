const std = @import("std");

pub const POLY_SMBUS: u8 = 0x07;

pub fn compute(data: []const u8) u8 {
    var crc: u8 = 0x00;
    for (data) |byte| {
        crc ^= byte;
        var i: usize = 0;
        while (i < 8) : (i += 1) {
            const msb = (crc & 0x80) != 0;
            crc = @truncate(@as(u16, crc) << 1);
            if (msb) {
                crc ^= POLY_SMBUS;
            }
        }
    }
    return crc;
}

test "crc8 computation SMBus standard" {
    const sample = "123456789";
    const result = compute(sample);
    try std.testing.expectEqual(@as(u8, 0xF4), result);
}
