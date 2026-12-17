{
    description = "Nix system flake";

    inputs = {
        nixpkgs.url = "https://channels.nixos.org/nixpkgs-26.11/nixexprs.tar.zst";
    };

    outputs =
        { nixpkgs, ... }:
        (nixpkgs.lib.evalModules {
            modules = [ ./configuration.nix ];
            specialArgs = {
                pkgs = nixpkgs.legacyPackages.x86_64-linux;
            };
        }).config.outputs;
}
