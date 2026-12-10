{ pkgs, devShell }:
_: {
  onSchedule.update-rhwp-source = {
    when = {
      hour = 3;
      minute = 23;
    };
    outputs.effects.update-rhwp-source =
      pkgs.runCommand "effect-update-rhwp-source"
        {
          __nixbot_effect_checkout = true;
          nativeBuildInputs = devShell.nativeBuildInputs ++ [
            pkgs.cacert
            pkgs.jq
          ];
          secretsMap = builtins.toJSON { git.type = "GitToken"; };
        }
        ''
          set -euo pipefail
          export HOME=/build/home
          mkdir -p "$HOME"
          export NIX_CONFIG="experimental-features = nix-command flakes"
          GH_TOKEN=$(jq -r '.git.data.token' "$HERCULES_CI_SECRETS_JSON")
          export GH_TOKEN
          git config --global user.name "mulatta-nixbot[bot]"
          git config --global user.email "353212200+mulatta-nixbot[bot]@users.noreply.github.com"
          git config --global safe.directory '*'
          cd "$NIXBOT_EFFECT_CHECKOUT"

          GITHUB_OUTPUT=$HOME/update-output
          export GITHUB_OUTPUT
          python3 packages/source/update.py
          . "$GITHUB_OUTPUT"
          if [ "$updated" = true ]; then
            python3 .github/ci/create_pr.py "$old_version" "$new_version"
          fi
        '';
  };
}
