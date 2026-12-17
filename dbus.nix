{
    pkgs,
    lib,
    config,
    ...
}:
{
    options = { };
    config = {
        dinit.services = {
            dbusd = {
                type = "process";
                command = "${pkgs.dbus}/bin/dbus-daemon --system --nofork --nopidfile --print-address=4";
                ready-notification = "pipefd:4";
                smooth-recovery = "yes";
                log-type = "buffer";
                depends-on = [
                    "mkdir-run-dbus"
                    "core-deps"
                ];
            };
            mkdir-run-dbus = {
                type = "scripted";
                command = "${pkgs.coreutils}/bin/mkdir -p /run/dbus";
                restart = "false";
                log-type = "buffer";
                depends-on = [ "core-deps" ];
            };
        };
        systemPath = [ pkgs.dbus ];
    };
}
