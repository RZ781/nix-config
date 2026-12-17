{
    pkgs,
    lib,
    config,
    ...
}:
{
    options.dinit = {
        services = lib.mkOption {
            type = lib.types.attrsOf (
                lib.types.attrsOf (lib.types.either lib.types.str (lib.types.listOf lib.types.str))
            );
        };
        environment = lib.mkOption { type = lib.types.attrsOf lib.types.str; };
    };
    config.etc.textFiles =
        let
            makeEnvLine = name: value: "${name}=${value}\n";
            envFile = builtins.concatStringsSep "" (lib.mapAttrsToList makeEnvLine config.dinit.environment);
            makeServiceLine = name: value: "${name}: ${value}\n";
            makeServiceAttr =
                name: value:
                if builtins.isList value then
                    builtins.concatStringsSep "" (builtins.map (makeServiceLine name) value)
                else
                    "${name} = ${value}\n";
            makeServiceFile =
                name: attrs: builtins.concatStringsSep "" (lib.mapAttrsToList makeServiceAttr attrs);
            serviceFiles = lib.mapAttrs makeServiceFile config.dinit.services;
        in
        {
            "dinit.d" = serviceFiles;
            dinit.environment = envFile;
        };
}
