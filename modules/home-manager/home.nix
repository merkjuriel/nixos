{ config, pkgs, lib, osConfig, ... }:

{
  # -- GENERAL SETTINGS --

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

  # Set environment variables for user
  home.sessionVariables = {
    TMUX_TMPDIR = "/tmp/tmux-100/";
  };


  # -- EXTRA CONFIGURATION: CLI --

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    shellAliases = {
      ls = "eza --icons always";
      "_ls" = "command ls";
      todo = "grep -rnoT 'TODO*:.*'";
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
    package = pkgs.gitFull;

    settings = {

      user = {
        name = "writeblankspace";
        email = "75297066+writeblankspace@users.noreply.github.com";
      };

      alias = {
        graph = "-c core.pager='less -SRF' log --graph --all --decorate --abbrev-commit --relative-date";
      };

      init = { defaultBranch = "main"; };

      credential = {
        helper = "libsecret";
      };

      safe = { directory = "/etc/nixos"; };
    };

  };


  # -- EXTRA CONFIGURATION: GUI --

  # Catppuccin
  catppuccin = {
    enable = true;

    accent = "maroon";
    flavor = "macchiato";

    # Auto-enroll ports
    autoEnable = true;

    zed.enable = false;
  };

  # Cursor theme
  home.pointerCursor = 
    let 
      getFrom = url: hash: name: {
          enable = true;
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

  # GTK theming and such
  gtk = {
    enable = true;
  };

  # Hyprland
  xdg.configFile."hypr" = {
    source = config.lib.file.mkOutOfStoreSymlink "${osConfig.mine.nixPath}/extra-config/hypr";
    force = true;
    recursive = true;
  };

  # kitty
  programs.kitty = {
    enable = true;
    settings = {
      background_opacity = "0.5";
      background_blur = 5;
    };
  };

  # Quickshell
  xdg.configFile."quickshell" = {
    source = config.lib.file.mkOutOfStoreSymlink "${osConfig.mine.nixPath}/extra-config/quickshell";
    force = true;
    recursive = true;
  };

  # Klassy
  xdg.configFile."klassy" = {
    source = config.lib.file.mkOutOfStoreSymlink "${osConfig.mine.nixPath}/extra-config/klassy";
    force = true;
    recursive = true;
  };

  # -- EXTRA CONFIGURATION: OTHER --

  # MusicBrainz Picard
  xdg.configFile."MusicBrainz" = {
    source = config.lib.file.mkOutOfStoreSymlink "${osConfig.mine.nixPath}/extra-config/MusicBrainz";
    force = true;
    recursive = true;
  };

  # MusicBrainz Picard
  xdg.configFile."xournalpp" = {
    source = config.lib.file.mkOutOfStoreSymlink "${osConfig.mine.nixPath}/extra-config/xournalpp";
    force = true;
    recursive = true;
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

  # Zed
  programs.zed-editor = {
    enable = true;
  };
  xdg.configFile."zed" = {
    source = config.lib.file.mkOutOfStoreSymlink "${osConfig.mine.nixPath}/extra-config/zed";
    force = true;
    recursive = true;
  };

  # VSCodium
  programs.vscodium = {
    enable = true;
    package = pkgs.vscodium.fhs;

    mutableExtensionsDir = true;

    # extensions
    profiles.default = {
      extensions = with pkgs.vscode-extensions; [
        # QoL
        vscodevim.vim
        shd101wyy.markdown-preview-enhanced
        arrterian.nix-env-selector

        # Languages
        ms-python.python

        # Other
        leonardssh.vscord

        # We are already using global catppuccin
        #catppuccin.catppuccin-vsc
        #catppuccin.catppuccin-vsc-icons
      ];
    };
  };
  xdg.configFile."VSCodium/User/profiles" = {
    source = config.lib.file.mkOutOfStoreSymlink "${osConfig.mine.nixPath}/extra-config/VSCodium/User/profiles";
    force = true;
    recursive = true;
  };

  # EasyEffects
  home.file.".local/share/easyeffects" = {
    source = config.lib.file.mkOutOfStoreSymlink "${osConfig.mine.nixPath}/extra-config/easyeffects";
    force = true;
    recursive = true;
  };


  # -- SERVICES --

  systemd.user.services = {
    # Start a tmux session on login
    tmux-config-nix = {
      Unit.Description = "tmux session for nix configs";

      Service = 
        let
          tmux = lib.getExe pkgs.tmux;
        in
        {
          Type = "forking";

          ExecStart = "${pkgs.writeShellApplication {
            name = "tmux-config-nix";
            text = ''
              # new detached session
              ${tmux} new -d -s "nixos" -c "/etc/nixos";
              # window 1
              ${tmux} rename-window "configuration.nix";
              ${tmux} send "nvim" ENTER;
              ${tmux} send ":NERDTree" ENTER;
              # window 2
              ${tmux} new-window -n "nixos-rebuild" -c "/etc/nixos";
              ${tmux} split-window -h -c "/etc/nixos";
              # window 3
              ${tmux} new-window -n "git" -c "/etc/nixos";
              ${tmux} split-window -h -c "/etc/nixos";
              # move to first window
              ${tmux} select-window -t :=0;
            '';
          }}/bin/tmux-config-nix";

          ExecStop = "${pkgs.writeShellApplication {
            name = "tmux-config-nix-stop";
            text = ''
              ${tmux} kill-session -t "nixos"
            '';
          }}/bin/tmux-config-nix-stop";
        };

      Install.WantedBy = [ "default.target" ]; # Start after login
    };
  };

}
