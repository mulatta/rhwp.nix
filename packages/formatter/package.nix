{ lib, pkgs }:

pkgs.treefmt.withConfig {
  settings = {
    tree-root-file = "flake.nix";
    excludes = [
      "*.lock"
      "*.patch"
      ".gitignore"
      "LICENSE"
    ];
    formatter = {
      deadnix = {
        command = lib.getExe pkgs.deadnix;
        options = [ "--edit" ];
        includes = [ "*.nix" ];
      };
      keep-sorted = {
        command = lib.getExe pkgs.keep-sorted;
        includes = [ "*" ];
      };
      nixfmt = {
        command = lib.getExe pkgs.nixfmt;
        includes = [ "*.nix" ];
      };
      ruff-check = {
        command = lib.getExe pkgs.ruff;
        options = [
          "check"
          "--fix"
        ];
        includes = [
          "*.py"
          "*.pyi"
        ];
      };
      ruff-format = {
        command = lib.getExe pkgs.ruff;
        options = [ "format" ];
        includes = [
          "*.py"
          "*.pyi"
        ];
      };
      statix = {
        command = pkgs.writeShellScript "statix-fix" ''
          for file in "$@"; do
            ${lib.getExe pkgs.statix} fix "$file"
          done
        '';
        includes = [ "*.nix" ];
      };
      yamlfmt = {
        command = lib.getExe pkgs.yamlfmt;
        includes = [
          "*.yaml"
          "*.yml"
        ];
      };
    };
  };
}
