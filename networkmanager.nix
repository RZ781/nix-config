{ pkgs, lib, ... }: {
    options = { };
    config = {
        dinit.services.NetworkManager = {
            type = "process";
            command = "${pkgs.networkmanager}/bin/NetworkManager -d";
            log-type = "buffer";
            log-buffer-size = "1048576";
            restart = "true";
            depends-on = [
                "core-deps"
                "dbusd"
            ];
        };
        systemPath = [ pkgs.networkmanager ];
    };
}
