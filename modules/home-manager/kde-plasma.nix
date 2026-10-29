{ config, pkgs, lib, osConfig, ... }:

{
  # Plasma panel colorizer
  #xdg.configFile."panel-colorizer/presets/Mine" = {
  #  source = config.lib.file.mkOutOfStoreSymlink 
  #      "${osConfig.mine.nixPath}/extra-config/panel-colorizer/presets/Mine";
  #  force = true;
  #  recursive = true;
  #};
  systemd.user.tmpfiles.rules = [
    # Type Path Mode User Group Age Argument
    "C+= ${config.xdg.configHome}/panel-colorizer/presets/Mine - - - - ${osConfig.mine.nixPath}/extra-config/panel-colorizer/presets/Mine"
  ];

  # Plasma manager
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

    input.touchpads = [
      {
        enable = true;
        name = "VEN_04F3:00 04F3:32A9 Touchpad";
        productId = "32a9";
        vendorId = "04f3";
        naturalScroll = true;
      }
    ];

    kwin.virtualDesktops.names = [
      "Home" "School" "Projects" "misc"
    ];

    # ~.config/plasma-org.kde.plasma.desktop-appletsrc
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
              showTitle = true;
              showLegend = true;
              displayStyle = "org.kde.ksysguard.linechart";
              sensors = [
                {
                  name = "cpu/all/usage";
                  color = "153,238,231";
                  label = "CPU %";
                }
                {
                  name = "gpu/all/usage";
                  color = "238,153,160";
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
                  "org.kde.plasma.mediacontroller"
                  "kde.plasma.keyboardindicator"
                  "org.kde.merkuro.contact.applet"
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
                position = "besideTime";
              };
              time = {
                showSeconds = "onlyInTooltip";
                format = "12h";
              };
              font = {
                family = "Noto Sans";
                weight = 400; # regular
                size = 12;
              };
            };
          }

          {
            name = "luisbocanegra.panel.colorizer";
            config = {
              General = {
                isEnabled = true;
                hideWidget = true;
                lastPreset = "${config.xdg.configHome}/panel-colorizer/presets/Mine";
                presetAutoloading = lib.concatStrings [
                  ''{''
                  ''"enabled":true,''
                  ''"normal":"${config.xdg.configHome}/panel-colorizer/presets/Mine",''
                  ''"maximized":"${pkgs.plasma-panel-colorizer}/share/plasma/plasmoids/luisbocanegra.panel.colorizer/contents/ui/presets/Default"''
                  ''}''
                ];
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
                "applications:com.github.xournalpp.xournalpp.desktop"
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
        dimInactive.enable = false;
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
          idleTimeout = 180; # 3 minutes
        };
        turnOffDisplay = {
          idleTimeout = 480; # 8 minutes
          idleTimeoutWhenLocked = 120; # 2 minutes
        };

        whenLaptopLidClosed = "sleep";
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
          idleTimeout = 60; # 1 minute
        };
        turnOffDisplay = {
          idleTimeout = 300; # 5 minutes
          idleTimeoutWhenLocked = 30; # 30 seconds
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


}
