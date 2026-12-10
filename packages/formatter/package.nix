{ lib, pkgs }:

pkgs.treefmt.withConfig {
  settings = {
    tree-root-file = "flake.nix";
    excludes = [
      "*.lock"
      "*.patch"
      ".gitignore"
      "LICENSE"
      "rhwp-nextcloud/package-lock.json"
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
      php-cs-fixer = {
        command = lib.getExe pkgs.php83Packages.php-cs-fixer;
        options = [
          "fix"
          "--config"
          "./rhwp-nextcloud/.php-cs-fixer.php"
        ];
        includes = [ "rhwp-nextcloud/*.php" ];
      };
      prettier = {
        command = lib.getExe pkgs.prettier;
        options = [ "--write" ];
        includes = map (ext: "rhwp-nextcloud/*.${ext}") [
          "css"
          "html"
          "js"
          "json"
          "md"
        ];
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
      xmllint = {
        command = lib.getExe (
          pkgs.writeShellApplication {
            name = "xmllint-format";
            runtimeInputs = [
              pkgs.diffutils
              pkgs.libxml2
            ];
            text = ''
              temp=$(mktemp)
              trap 'rm "$temp"' EXIT
              for file in "$@"; do
                xmllint --format "$file" --output "$temp"
                cmp -s "$file" "$temp" || cp "$temp" "$file"
              done
            '';
          }
        );
        includes = [ "rhwp-nextcloud/*.xml" ];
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
