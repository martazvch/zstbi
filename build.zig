const std = @import("std");

pub fn build(b: *std.Build) void {
    const options = b.addOptions();

    const pgn_only = b.option(bool, "pgn-only", "defines STBI_PNG_ONLY macro") orelse false;
    options.addOption(bool, "png_only", pgn_only);

    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    var zstbi_lib = b.addLibrary(.{
        .name = "zstbi",
        .root_module = b.addModule("zstbi", .{
            .target = target,
            .optimize = optimize,
            .link_libc = true,
        }),
        .linkage = .static,
    });
    zstbi_lib.root_module.addCSourceFile(.{
        .file = b.path("src/stb_image.h"),
        .language = .c,
    });
    zstbi_lib.root_module.addIncludePath(b.path("src/"));
    zstbi_lib.root_module.addCMacro("STB_IMAGE_IMPLEMENTATION", "");

    if (pgn_only) {
        zstbi_lib.root_module.addCMacro("STBI_ONLY_PGN", "");
    }

    zstbi_lib.installHeadersDirectory(b.path("src"), ".", .{});
    b.installArtifact(zstbi_lib);
}
