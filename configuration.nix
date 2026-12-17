{
    pkgs,
    lib,
    config,
    ...
}:
{
    imports = [
        ./wayland.nix
        ./base-system.nix
        ./etc.nix
        ./dinit.nix
        ./networkmanager.nix
        ./dbus.nix
    ];
    options = {
        outputs.packages.x86_64-linux = lib.mkOption { type = lib.types.attrsOf lib.types.package; };
        systemPath = lib.mkOption { type = lib.types.listOf lib.types.package; };
        defaultPackages = lib.mkOption { type = lib.types.attrsOf lib.types.package; };
    };
    config = {
        defaultPackages = {
            systemPath = pkgs.buildEnv {
                name = "system-path";
                paths = config.systemPath;
            };
            activate = pkgs.writeTextFile {
                name = "activate";
                text = ''
                    #!/bin/bash
                    sudo ln -sfn ${config.defaultPackages.etc}/etc/dinit.d /etc/dinit.d
                    sudo ln -sfn ${config.defaultPackages.etc}/etc/dinit /etc/dinit
                '';
                executable = true;
            };
        };
        outputs.packages.x86_64-linux = config.defaultPackages // {
            default = pkgs.linkFarm "system" config.defaultPackages;
        };
        etc.symlinks = {
            zoneinfo = "${pkgs.tzdata}/share/zoneinfo/Europe/London";
        };
        etc.textFiles = rec {
            hostname = "nix\n";
            issue = "Nix \\r (\\n) (\\l)\n\n";
            bashrc = ''
                # Nix
                if [ -e '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh' ]; then
                    . '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh'
                fi
                # End Nix
            '';
            "bash.bashrc" = bashrc;
        };
        etc.packages = [ pkgs.networkmanager ];
        dinit = {
            environment.PATH = "${config.defaultPackages.systemPath}/bin";
            services = {
                boot = {
                    type = "internal";
                    depends-on = [ "core-deps" ];
                    waits-for = [
                        "getty@tty1"
                        "getty@tty2"
                        "getty@tty3"
                        "getty@tty4"
                        "getty@tty5"
                        "getty@tty6"
                        "NetworkManager"
                        "seatd"
                        "nix-daemon"
                        "opengl-symlink"
                    ];
                };
                getty = {
                    type = "process";
                    command = "/busybox getty 0 $1 -l /login";
                    log-type = "buffer";
                    restart = "true";
                    depends-on = [ "core-deps" ];
                };
                nix-daemon = {
                    type = "process";
                    command = "/nix/var/nix/profiles/default/bin/nix-daemon";
                    restart = "true";
                    log-type = "buffer";
                    depends-on = [ "core-deps" ];
                };
                core-deps = {
                    type = "internal";
                    depends-on = [
                        "udev-settle"
                        "sysctl-modprobe"
                        "mount"
                    ];
                };
                udev-trigger = {
                    type = "scripted";
                    command = "${pkgs.eudev}/bin/udevadm trigger --action=add";
                    restart = "false";
                    log-type = "buffer";
                    depends-on = [ "udevd" ];
                };
                udev-settle = {
                    type = "scripted";
                    command = "${pkgs.eudev}/bin/udevadm settle";
                    restart = "false";
                    log-type = "buffer";
                    depends-on = [ "udev-trigger" ];
                };
                udevd = {
                    type = "process";
                    command = "${pkgs.eudev}/bin/udevd --ready-notify=3";
                    ready-notification = "pipefd:3";
                    log-type = "buffer";
                    restart = "false";
                    depends-on = [ "mount" ];
                };
                sysctl-modprobe = {
                    type = "scripted";
                    command = "${pkgs.procps}/bin/sysctl -w kernel.modprobe=/home/test/result/bin/modprobe";
                    restart = "false";
                    log-type = "buffer";
                    depends-on = [ "mount" ];
                };
                mount = {
                    type = "scripted";
                    command = "${pkgs.util-linux}/bin/mount -a";
                    restart = "false";
                    log-type = "buffer";
                };
                recovery = {
                    type = "process";
                    command = "/bin/bash";
                    options = [ "runs-on-console" ];
                    restart = "true";
                };
            };
        };
    };
}
