{ config, pkgs, lib, osConfig, ... }:

let
  plasma-manager = builtins.fetchTarball https://github.com/nix-community/plasma-manager/archive/trunk.tar.gz;
in
{
  imports = [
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

  programs.plasma = {
    enable = true;

    fonts = {
      fixedWidth = {
        family = "Iosevka";
        pointSize = 11;
      };
    };

    workspace.colorScheme = "BreezeDark";

    desktop.mouseActions.verticalScroll = "switchVirtualDesktop";

    input.keyboard.options = [ "compose:ralt" ];

    kwin.virtualDesktops.names = [
      "Home" "School" "Projects" "misc"
    ];

    # TODO: centre snap zone for windows (Window Behaviour > Movement)
    # TODO: disable slide desktop background (Virtual Desktops)

    kwin.effects = {
      desktopSwitching.animation = "slide";
      dimAdminMode.enable = true;
      dimInactive.enable = true;
      minimization.animation = "squash";
      slideBack.enable = true;
      windowOpenClose.animation = "glide";
      wobblyWindows.enable = true;
    };

    kscreenlocker = {
      timeout = 30; # minutes
    };

    session = {
      general.askForConfirmationOnLogout = true;
      sessionRestore.restoreOpenApplicationsOnLogin = "startWithEmptySession";
    };

    powerdevil = {
      batteryLevels = {
        criticalAction = "hibernate";
        criticalLevel = 10;
        lowLevel = 50;
      };

      # Behaviour on AC power (i.e. plugged in)
      AC = {
        autoSuspend = {
          action = "sleep";
          idleTimeout = 3600; # 60 minutes
        };
        dimDisplay = {
          enable = true;
          idleTimeout = 1680; # 28 minutes
        };
        turnOffDisplay = {
          idleTimeout = 1800; # 30 minutes
          idleTimeoutWhenLocked = 120; # 2 minutes
        };
        
        whenLaptopLidClosed = "sleep";
        # When enabled, lid action is inhibited when external monitor is connected
        inhibitLidActionWhenExternalMonitorConnected = false;

        powerButtonAction = "showLogoutScreen";
        powerProfile = "balanced";
        whenSleepingEnter = "hybridSleep";
      };

      # Behaviour on battery (i.e. discharging)
      battery = {
        autoSuspend = {
          action = "sleep";
          idleTimeout = 600; # 10 minutes
        };
        dimDisplay = {
          enable = true;
          idleTimeout = 300; # 5 minutes
        };
        turnOffDisplay = {
          idleTimeout = 480; # 8 minutes
          idleTimeoutWhenLocked = 120; # 2 minutes
        };

        whenLaptopLidClosed = "sleep";
        inhibitLidActionWhenExternalMonitorConnected = false;

        powerButtonAction = "showLogoutScreen";
        powerProfile = "powerSaving";
        whenSleepingEnter = "hybridSleep";
      };

      # Behaviour on low battery
      lowBattery = {
        autoSuspend = {
          action = "hibernate";
          idleTimeout = 600; # 10 minutes
        };
        dimDisplay = {
          enable = true;
          idleTimeout = 180; # 3 minutes
        };
        turnOffDisplay = {
          idleTimeout = 300; # 5 minutes
          idleTimeoutWhenLocked = 60; # 1 minute
        };

        whenLaptopLidClosed = "hibernate";
        inhibitLidActionWhenExternalMonitorConnected = false;

        displayBrightness = 30;
        powerButtonAction = "showLogoutScreen";
        powerProfile = "powerSaving";
        whenSleepingEnter = "standbyThenHibernate";
      };

      general.pausePlayersOnSuspend = true;

    };
  };

  programs.konsole = {
    enable = true;
    
    defaultProfile = "Custom";

    customColorSchemes = {
      catpuccin-macchiato-edit = ./konsole/catppuccin-macchiato-edit.colorscheme;
    };

    profiles.custom = {
      name = "Custom";
      colorScheme = "catpuccin-macchiato-edit"; 

      font = {
        name = "Iosevka";
        size = 11;
      };

      # TODO: Enable "Use line characters contained in font" declaratively.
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

  systemd.user.services = {
    # Start a tmux session on login
    tmux-config-nix = {
      Unit.Description = "tmux session for nix configs";

      Service = {
        Type = "forking";

        ExecStart = "${pkgs.writeShellScript "tmux-config-nix" ''
          # new detached session
          ${lib.makeBinPath[pkgs.tmux]}/tmux new -d -s "nixos" -c "/etc/nixos";
          # window 1
          ${lib.makeBinPath[pkgs.tmux]}/tmux rename-window "configuration.nix";
          ${lib.makeBinPath[pkgs.tmux]}/tmux send "nvim configuration.nix" ENTER;
          ${lib.makeBinPath[pkgs.tmux]}/tmux send ":NERDTree" ENTER;
          # window 2
          ${lib.makeBinPath[pkgs.tmux]}/tmux new-window -n "nixos-rebuild" -c "/etc/nixos";
          ${lib.makeBinPath[pkgs.tmux]}/tmux split-window -h -c "/etc/nixos";
          # window 3
          ${lib.makeBinPath[pkgs.tmux]}/tmux new-window -n "git" -c "/etc/nixos";
          ${lib.makeBinPath[pkgs.tmux]}/tmux split-window -h -c "/etc/nixos";
          # move to first window
          ${lib.makeBinPath[pkgs.tmux]}/tmux select-window -t :=0;
        ''}";

        ExecStop = "${pkgs.writeShellScript "tmux-config-nix-stop" ''
          ${lib.makeBinPath[pkgs.tmux]}/tmux kill-session -t "nixos"
        ''}";
      };

      Install.WantedBy = [ "default.target" ]; # Start after login
    };
  };

}
