{
  self,
  pkgs,
  ...
}:
{
  services.nextcloud = {
    enable = true;
    hostName = "localhost";
    config = {
      dbtype = "sqlite";
    };
    # Map appid -> derivation. linkFarm exposes $out at nix-apps/rhwpviewer.
    extraApps = {
      rhwpviewer = self.packages.${pkgs.stdenv.hostPlatform.system}.rhwp-nextcloud;
    };
    extraAppsEnable = true;
  };

  # Listen on all interfaces so VM port forwarding and NixOS tests can reach it.
  services.nginx.virtualHosts."localhost".listen = [
    {
      addr = "0.0.0.0";
      port = 80;
    }
  ];

  networking.firewall.allowedTCPPorts = [ 80 ];

  system.stateVersion = "25.11";
}
