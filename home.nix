{ config, pkgs, lib, ... }:

let
  plasma-manager = builtins.fetchTarball https://github.com/nix-community/plasma-manager/archive/trunk.tar.gz;
in
{
  imports = [
    #<plasma-manager/modules>
    (import "${plasma-manager}/modules")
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
    #initContent = lib.mkOrder 1200 ''echo "Welcome!" | lolcat'';

    localVariables = {
      ENABLE_CORRECTION = "true";
      EDITOR = "nvim";
      PROMPT = ''
         
        %F{002}┌─(%F{001}%B%n@%m%b%F{002})─[%f%B%~%b%F{002}]
        └─%F{001}%B$%b%f '';
    };
  };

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

  # EWW
  programs.eww = {
    enable = true;
    configDir = ./eww;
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

      # Force true color
      set-option -sa terminal-overrides ",xterm*:Tc"

      # Set default TERM
      set -g default-terminal xterm-256color

      # Statusbar
      set -g status-position bottom
      set -g status-justify left
      set -g status-style 'fg=colour2 bg=colour0'
      set -g status-left-style 'fg=colour0 #{?client_prefix,bg=colour3,bg=colour2}'
      set -g status-left ' #{session_name} #{?client_prefix,* #[fg=colour3],#[fg=colour2]}#[bg=colour0]#[bg=colour0]'
      set -g status-right-style 'fg=colour0 #{?client_prefix,bg=colour3,bg=colour2}'
      set -g status-right '#[bg=colour8] #{pane_current_path}/ #[fg=colour8 #{?client_prefix,bg=colour3,bg=colour2}]#[default] %Y-%m-%d %H:%M '
      set -g status-right-length 50
      set -g status-left-length 10

      setw -g window-status-current-style 'fg=colour0 bg=colour1'
      setw -g window-status-current-format ' #I #W #F #[fg=colour1,bg=colour0]'

      setw -g window-status-style 'fg=colour0 bg=colour8'
      setw -g window-status-format ' #I #W #F #[fg=colour8,bg=colour0]'

      setw -g window-status-separator "" 

      setw -g window-status-bell-style 'fg=colour2 bg=colour1'

      # Initialize TMUX plugin manager (keep this line at the very bottom of tmux.conf)
      run '~/.tmux/plugins/tpm/tpm'

      # New windows inherit directory
      bind '"' split-window -c "#{pane_current_path}"
      bind % split-window -h -c "#{pane_current_path}"
      bind c new-window -c "#{pane_current_path}"
    '';
  };

  programs.plasma = {
    enable = true;

    workspace.colorScheme = "BreezeDark";

    desktop.mouseActions.verticalScroll = "switchVirtualDesktop";

    input.keyboard.options = [ "compose:ralt" ];

    kwin.virtualDesktops.names = [
      "Home" "School" "Projects" "misc"
    ];

    kwin.effects = {
      desktopSwitching.animation = "slide";
      dimAdminMode.enable = true;
      dimInactive.enable = true;
      minimization.animation = "squash";
      slideBack.enable = true;
      windowOpenClose.animation = "glide";
      wobblyWindows.enable = true;
    };

    fonts = {
      fixedWidth = {
        family = "Iosevka";
        pointSize = 11;
      };
    };
  };

  programs.librewolf = {
    enable = true;

    settings = {
      "middlemouse.paste" = false;
      "general.autoScroll" = true;
      "identity.fxaccounts.enabled" = true;
      "privacy.resistFingerprinting" = false;
    };

    # TODO: custom search engine
    # https://duckduckgo.com/\?kbj\=1\&k1\=-1\&kaj\=m\&kak\=-1\&kax\=-1\&kaq\=-1\&kap\=-1\&kao\=-1\&kau\=-1\&kbg\=-1\&kbe\=0

  };

  programs.vscode = {
    enable = true;
    package = pkgs.vscodium;
    profiles.default.extensions = with pkgs.vscode-extensions; [
      # extensions
    ];
  };
}
