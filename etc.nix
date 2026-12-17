{
    pkgs,
    lib,
    config,
    ...
}:
let
    treeType = lib.types.attrsOf (lib.types.either lib.types.str treeType);
    prependStringToKeys =
        string: attrs:
        lib.mergeAttrsList (lib.mapAttrsToList (name: value: { "${string}/${name}" = value; }) attrs);
    flattenTree =
        tree:
        let
            nested = lib.filterAttrs (name: value: builtins.isAttrs value) tree;
            flat = lib.filterAttrs (name: value: !builtins.isAttrs value) tree;
            nestedFlattened = lib.mapAttrsToList (
                name: value: prependStringToKeys name (flattenTree value)
            ) nested;
        in
        flat // lib.mergeAttrsList nestedFlattened;
in
{
    options.etc = {
        textFiles = lib.mkOption { type = treeType; };
        symlinks = lib.mkOption { type = treeType; };
        packages = lib.mkOption { type = lib.types.listOf lib.types.package; };
    };
    config = {
        etc.packages =
            let
                files = lib.mapAttrsToList (
                    filename: contents:
                    pkgs.writeTextFile {
                        name = "etc-text-file";
                        text = contents;
                        destination = "/etc/" + filename;
                    }
                ) (flattenTree config.etc.textFiles);
                symlinks = pkgs.linkFarm "etc-symlinks" (
                    lib.mapAttrsToList (name: path: {
                        inherit path;
                        name = "etc/" + name;
                    }) (flattenTree config.etc.symlinks)
                );
            in
            files ++ [ symlinks ];
        defaultPackages.etc = pkgs.buildEnv {
            name = "etc";
            paths = config.etc.packages;
        };
    };
}
