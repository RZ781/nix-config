{ pkgs, ... }: {
    systemPath = with pkgs; [
        sway
        seatd
        swaylock
        swayidle
    ];
    dinit.services.seatd = {
        type = "process";
        command = "${pkgs.seatd}/bin/seatd -g _seatd";
        restart = "true";
        log-type = "buffer";
        depends-on = [ "core-deps" ];
    };
    dinit.services.opengl-symlink = {
        type = "scripted";
        command = "${pkgs.coreutils}/bin/ln -s ${pkgs.mesa} /run/opengl-driver";
        restart = "false";
        log-type = "buffer";
        depends-on = [ "core-deps" ];
    };
}
