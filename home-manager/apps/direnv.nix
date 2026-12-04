{ config, pkgs, ... }:
let
  nix-repos-update = pkgs.writeShellApplication {
    name = "nix-repos-update";
    runtimeInputs = with pkgs; [ config.programs.direnv.package git findutils gnugrep coreutils ];
    # No errexit: the script checks each command's status itself.
    bashOptions = [ "nounset" "pipefail" ];
    text = builtins.readFile ./nix-repos-update.sh;
  };
in
{
  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };

  home.packages = [ nix-repos-update ];
}
