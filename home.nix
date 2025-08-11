{ config, pkgs, lib, ... }:

let
  nixvim = import (builtins.fetchGit {
    url = "https://github.com/nix-community/nixvim.git";
    ref = "nixos-25.05";
  });
in
{
  imports = [
    nixvim.homeModules.nixvim
  ];

  # Home Manager needs a bit of information about you and the
  # paths it should manage.
  home.username = "me";
  home.homeDirectory = "/home/me";

  # This value determines the Home Manager release that your
  # configuration is compatible with. This helps avoid breakage
  # when a new Home Manager release introduces backwards
  # incompatible changes.
  #
  # You can update Home Manager without changing this value. See
  # the Home Manager release notes for a list of state version
  # changes in each release.
  home.stateVersion = "25.05";

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  programs.git = {
    enable = true;
    userName = "writeblankspace";
    userEmail = "75297066+writeblankspace@users.noreply.github.com";

    aliases = {
      graph = "-c core.pager='less -SRF' log --graph --all --decorate --abbrev-commit --relative-date";
    };

    extraConfig = {
      init = { defaultBranch = "main"; };
      credential.helper = "${ pkgs.git.override { withLibsecret = true; } }/bin/git-credential-libsecret";
      safe = { directory = "/etc/nixos"; };
    };
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    shellAliases = {
      ls = "eza --icons";
      "_ls" = "command ls";
    };
    history.size = 10000;

    oh-my-zsh = {
      enable = true;
      plugins = [
        "git"
      ];
    };

    # Welcome message
    initContent = lib.mkOrder 1200 ''echo "Welcome!" | lolcat'';

    localVariables = {
      ENABLE_CORRECTION = "true";
      EDITOR = "vim";
      PROMPT = ''
         
        %F{002}┌─(%F{001}%B%n@%m%b%F{002})─[%f%B%~%b%F{002}]
        └─%F{001}%B$%b%f '';
    };
  };

  # Cursor theme
  home.pointerCursor = 
    let 
      getFrom = url: hash: name: {
          gtk.enable = true;
          x11.enable = true;
          name = name;
          size = 24;
          package = 
            pkgs.runCommand "moveUp" {} ''
              mkdir -p $out/share/icons
              ln -s ${pkgs.fetchzip {
                url = url;
                hash = hash;
              }} $out/share/icons/${name}
          '';
        };
    in
      getFrom 
        "https://github.com/ful1e5/Bibata_Cursor_Rainbow/releases/download/v1.1.2/Bibata-Rainbow-Modern.tar.gz"
        "sha256-Ps+IKPwQoRwO9Mqxwc/1nHhdBT2R25IoeHLKe48uHB8="
        "Bibata-Rainbow-Modern";

  programs.tmux = {
    enable = true;
    extraConfig = ''
      # List of plugins
      set -g @plugin 'tmux-plugins/tpm'
      set -g @plugin 'tmux-plugins/tmux-sensible'

      # Allow mouse
      set -g mouse on

      # force true color
      set-option -sa terminal-overrides ",xterm*:Tc"

      # statusbar
      set -g status-position bottom
      set -g status-justify left
      set -g status-style 'fg=colour2 bg=colour0'
      set -g status-left-style 'fg=colour0 #{?client_prefix,bg=colour3,bg=colour2}'
      set -g status-left ' #{session_name} #{?client_prefix,* ,}#[bg=colour0]'
      set -g status-right-style 'fg=colour0 #{?client_prefix,bg=colour3,bg=colour2}'
      set -g status-right '#[bg=colour8] #{pane_current_path}/ #[fg=colour8 #{?client_prefix,bg=colour3,bg=colour2}]#[default] %Y-%m-%d %H:%M '
      set -g status-right-length 50
      set -g status-left-length 10

      setw -g window-status-current-style 'fg=colour0 bg=colour1'
      setw -g window-status-current-format ' #I #W #F '

      setw -g window-status-style 'fg=colour0 bg=colour8'
      setw -g window-status-format ' #I #W #F '

      setw -g window-status-separator \'\' 

      setw -g window-status-bell-style 'fg=colour2 bg=colour1'

      # Initialize TMUX plugin manager (keep this line at the very bottom of tmux.conf)
      run '~/.tmux/plugins/tpm/tpm'
    '';
  };

  programs.nixvim = {
    enable = true;

    colorschemes.catppuccin = {
      enable = true;
      settings.flavour = "mocha";
    };
  };

  programs.vscode = {
    enable = true;
    package = pkgs.vscodium;
    profiles.default.extensions = with pkgs.vscode-extensions; [
      # extensions
    ];
  };
}
