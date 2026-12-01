{ config, pkgs, inputs, ... }:
let
  unstable = import inputs.nixpkgs-unstable {
    system = pkgs.system;
  };
  # GTK4/WebKit app: needs the host's Mesa/EGL stack, like ghostty.
  netbird-ui = config.lib.nixGL.wrap unstable.netbird-ui;
in
{
  home.packages = [
    # 25.05 ships netbird 0.43, too old for current management servers.
    unstable.netbird
    netbird-ui
  ];

  # The UI is tray-only: start it at login so the icon is always there.
  xdg.autostart = {
    enable = true;
    entries = [ "${netbird-ui}/share/applications/netbird.desktop" ];
  };

  # The daemon must run as root, which home-manager can't manage on Ubuntu.
  # This unit is copied once into /etc/systemd/system (see readme):
  # `systemctl link` refuses it because home-manager makes it a symlink.
  # It runs the binary through the profile symlink, so updates don't need
  # a new copy.
  xdg.configFile."netbird/netbird.service".text = ''
    [Unit]
    Description=NetBird client daemon (installed by home-manager)
    After=network.target

    [Service]
    ExecStart=${config.home.profileDirectory}/bin/netbird service run
    Restart=always
    # nixpkgs moves the daemon socket to /var/run/netbird/sock (the CLI and
    # UI look there too); systemd must create that directory.
    RuntimeDirectory=netbird

    [Install]
    WantedBy=multi-user.target
  '';
}
