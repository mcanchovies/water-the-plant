// this is ai genned bc i haven't looked into the build system myself yet
const std = @import("std");

const Target = struct {
    query: std.Target.Query,
    label: []const u8,
};

const targets = [_]Target{
    .{
        .query = .{ .cpu_arch = .x86_64, .os_tag = .linux, .abi = .gnu },
        .label = "linux-x86_64",
    },
    .{
        .query = .{ .cpu_arch = .aarch64, .os_tag = .linux, .abi = .gnu },
        .label = "linux-aarch64",
    },
    .{
        .query = .{ .cpu_arch = .x86_64, .os_tag = .windows },
        .label = "windows-x86_64",
    },
    .{
        .query = .{ .cpu_arch = .aarch64, .os_tag = .windows, .abi = .gnu },
        .label = "windows-aarch64",
    },
    .{
        .query = .{ .cpu_arch = .x86_64, .os_tag = .macos },
        .label = "macos-x86_64",
    },
    .{
        .query = .{ .cpu_arch = .aarch64, .os_tag = .macos },
        .label = "macos-aarch64",
    },
};

pub fn build(b: *std.Build) !void {
    for (targets) |target| {
        const executable_name = try std.fmt.allocPrint(
            b.allocator,
            "water-the-plant-{s}",
            .{target.label},
        );

        const exe = b.addExecutable(.{
            .name = executable_name,
            .root_module = b.createModule(.{
                .root_source_file = b.path("src/main.zig"),
                .target = b.resolveTargetQuery(target.query),
                .optimize = .ReleaseFast,
            }),
        });

        b.installArtifact(exe);
    }
}
