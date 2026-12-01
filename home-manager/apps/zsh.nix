{ config, pkgs, ... }:
{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    autocd = true;
    shellAliases = {
      ll = "ls -lah";
      cat = "bat";
      switch-home-manager = "home-manager switch --flake ~/nix/#$USER && source ~/.zshrc";
      eset-status = "sudo systemctl status eea.service";
      eset-stop = "sudo systemctl stop eea.service && sudo systemctl stop eraagent.service";
      eset-start = "sudo systemctl start eea.service  && sudo systemctl start eraagent.service";
      # switch-nix = "sudo nixos-rebuild switch --flake /home/bsuttor/nixos#default";
      # clean-nix = "sudo nixos-collect-garbage --delete-older-than 15d";
      # k = "kubecolor"; # k is used by kubectl plugin
      rg = "rg --color=always -L --no-ignore --smart-case";
    };
    history = {
      size = 1000000;
      path = "${config.xdg.dataHome}/zsh/history";
    };
    oh-my-zsh = {
      enable = true;
      plugins = [ "git" "sudo" "docker" "docker-compose" "kubectl" "fzf" "colorize" "emoji" "helm" "opentofu" "virtualenv"];
      # Kept for its git_prompt_info colors; PROMPT itself is set below.
      theme = "robbyrussell";
    };
    initContent = ''
      # Duration of the last command, shown when it took 5 s or more.
      zmodload zsh/datetime
      autoload -Uz add-zsh-hook
      __prompt_preexec() { __prompt_cmd_start=$EPOCHSECONDS }
      __prompt_precmd() {
        __prompt_took=""
        [[ -n $__prompt_cmd_start ]] || return
        local d=$(( EPOCHSECONDS - __prompt_cmd_start ))
        unset __prompt_cmd_start
        (( d >= 5 )) || return
        local h=$(( d / 3600 )) m=$(( d % 3600 / 60 )) s=$(( d % 60 ))
        __prompt_took="took "
        (( h )) && __prompt_took+="''${h}h"
        (( h || m )) && __prompt_took+="''${m}m"
        __prompt_took+="''${s}s "
      }
      add-zsh-hook preexec __prompt_preexec
      add-zsh-hook precmd __prompt_precmd

      ZSH_THEME_VIRTUALENV_PREFIX="%F{green}("
      ZSH_THEME_VIRTUALENV_SUFFIX=")%f "

      # Line 1: [user@host over SSH] dir git [venv] [nix-shell] [jobs] [exit code] [duration] time
      # Line 2: arrow (red after a failed command), then the command.
      PROMPT='%F{magenta}''${SSH_CONNECTION:+%n@%m }%f%F{cyan}%~%f $(git_prompt_info)$(virtualenv_prompt_info)''${IN_NIX_SHELL:+%F{blue\}[nix-shell]%f }%(1j.%F{yellow}⚙%j%f .)%(?..%F{red}✘ %?%f )%F{yellow}''${__prompt_took}%f%F{242}%D{%H:%M:%S}%f
      %(?.%B%F{green}.%B%F{red})➜%f%b '
    '';
  };
  programs.bash.enable = true;
  programs.bash.initExtra = ''
      $HOME/.nix-profile/bin/zsh
  '';
  # users.defaultUserShell = pkgs.zsh;

}
