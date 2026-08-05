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
      ls = "eza --icons";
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

  # KDE Plasma
  programs.plasma = {
    enable = true;

    fonts = {
      fixedWidth = {
        family = "Iosevka";
        pointSize = 11;
      };
    };

    workspace = {
      # Run `plasma-apply-colorscheme --list-schemes` for valid options
      colorScheme = "CatppuccinMacchiatoMaroon"; 
      wallpaper = "${pkgs.kdePackages.plasma-workspace-wallpapers}/share/wallpapers/Mountain/contents/images_dark/5120x2880.png";
    };

    desktop.mouseActions.verticalScroll = "switchVirtualDesktop";

    input.keyboard.options = [ "compose:ralt" ];

    kwin.virtualDesktops.names = [
      "Home" "School" "Projects" "misc"
    ];

    panels = [
      # Top panel
      {
        location = "top";
        alignment = "center";
        height = 40;
        screen = "all";
        opacity = "opaque";
        floating = true;

        widgets = [
          # Virtual desktops
          {
            pager.general = {
              showWindowOutlines = true;
              showApplicationIconsOnWindowOutlines = false;
              showOnlyCurrentScreen = false;
              navigationWrapsAround = false;
              displayedText = "none";
            };
          }
          "org.kde.plasma.appmenu"
          "org.kde.plasma.panelspacer"
          {
            systemMonitor = {
              title = "Resources";
              showTitle = false;
              showLegend = true;
              displayStyle = "org.kde.ksysguard.linechart";
              sensors = [
                {
                  name = "cpu/all/usage";
                  color = "61,174,233";
                  label = "CPU %";
                }
                {
                  name = "gpu/all/usage";
                  color = "233,61,156";
                  label = "GPU %";
                }
              ];
              totalSensors = [
                "cpu/all/usage"
                "gpu/all/usage"
              ];
            };
          }
          {
            systemTray = {
              icons = {
                spacing = "medium";
                scaleToFit = false;
              };
              items = {
                hidden = [
                  "org.kde.plasma.volume"
                  "org.kde.plasma.brightness"
                  "org.kde.plasma.display"
                ];
                shown = [
                  "org.kde.plasma.networks"
                  "org.kde.plasma.battery"
                ];
              };
            };
          }
          {
            digitalClock = {
              date = {
                enable = true;
                format = "isoDate";
                position = "belowTime";
              };
              time = {
                showSeconds = "onlyInTooltip";
                format = "24h";
              };
              font = {
                family = "Noto Sans";
                weight = 400; # regular
                size = 10;
              };
            };
          }
        ];
      }

      # Bottom panel
      {
        location = "bottom";
        alignment = "center";
        screen = "all";
        opacity = "translucent";
        hiding = "dodgewindows";
        minLength = 40;

        widgets = [
          # Application launcher
          {
            kickoff = {
              sortAlphabetically = true;
              icon = "nix-snowflake-white";
            };
          }
          # Tasks
          {
            iconTasks = {
              launchers = [
                "applications:org.kde.dolphin.desktop"
                "applications:org.kde.konsole.desktop"
                "applications:librewolf.desktop"
              ];
            };
          }
        ];
      }
    ];

    kwin = {
      effects = {
        desktopSwitching.animation = "slide";
        dimAdminMode.enable = true;
        dimInactive.enable = true;
        minimization.animation = "squash";
        slideBack.enable = true;
        windowOpenClose.animation = "glide";
        wobblyWindows.enable = true;
      };

      titlebarButtons = {
        left = [
          "on-all-desktops"
          "keep-above-windows"
        ];
        right = [
          "minimize"
          "maximize"
          "close"
        ];
      };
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
        
        whenLaptopLidClosed = "hibernate";
        # When enabled, lid action is inhibited when external monitor is connected
        inhibitLidActionWhenExternalMonitorConnected = false;

        powerButtonAction = "showLogoutScreen";
        powerProfile = "balanced";
        whenSleepingEnter = "standbyThenHibernate";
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

        whenLaptopLidClosed = "hibernate";
        inhibitLidActionWhenExternalMonitorConnected = false;

        powerButtonAction = "showLogoutScreen";
        powerProfile = "powerSaving";
        whenSleepingEnter = "standbyThenHibernate";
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

    # Low-level settings
    configFile = {
      kwinrc = {
        # Don't slide background on desktop switch
        "Effect-slide".SlideBackground = false;
        # Snap windows to the center when moving them
        Windows.CenterSnapZone = 20;
        
        # Scripts
        "Script-maxpadd" = {
          dockMargin = 20;
          gapSize = 12;
        };
      };
    };
  };

  programs.konsole = {
    enable = true;
    
    defaultProfile = "Custom";

    customColorSchemes = {
      catpuccin-macchiato-edit = ../../extra-config/konsole/catppuccin-macchiato-edit.colorscheme;
    };

    profiles.custom = {
      name = "Custom";
      colorScheme = "catpuccin-macchiato-edit"; 

      font = {
        name = "Iosevka";
        size = 11;
      };

      extraConfig = {
        Appearance.UseFontLineChararacters = true;
      };
    };
  };


  # -- EXTRA CONFIGURATION: OTHER --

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

  programs.vscodium = {
    enable = true;

    # extensions
    profiles.default.extensions = with pkgs.vscode-extensions; [
      vscjava.vscode-java-debug
      redhat.java
      vscodevim.vim
      # We are already using global catppuccin
      #catppuccin.catppuccin-vsc
      #catppuccin.catppuccin-vsc-icons
    ];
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
