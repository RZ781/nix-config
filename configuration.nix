{pkgs, lib, config, ...}: {
    imports = [
        ./wayland.nix
        ./base-system.nix
    ];
    options = {
        outputs.packages.x86_64-linux.default = lib.mkOption {type = lib.types.package;};
        packages = lib.mkOption {type = lib.types.listOf lib.types.package;};
    };
    config = {
        outputs.packages.x86_64-linux.default = pkgs.buildEnv {
            name = "packages";
            paths = config.packages;
        };
    };
}
