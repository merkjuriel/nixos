{ config, pkgs, lib, ... }:

{
  # -- ENABLE PROGRAMS AND SERVICES --

  # Ensures that you get some sort of functionality for your DE

  programs.alacritty.enable = true;     # terminal
  programs.fuzzel.enable = true;        # app launcher
  programs.swaylock = {                 # screen locker
    enable = true;
    package = pkgs.swaylock-effects;
  }; 
  programs.waybar.enable = true;        # bar

  services.mako.enable = true;          # notification daemon
  services.swayidle.enable = true;      # idle management daemon
  services.polkit-gnome.enable = true;  # polkit
  services.gnome-keyring.enable = true; # secret service

  home.packages = with pkgs; [
    swaybg                              # wallpaper
    gcr                                 # gnome crypto services
  ];


  # -- CONFIGURE NIRI --

  xdg.configFile."niri" = {
    source = ../extra-config/niri;
    recursive = true;
  };


  # -- CONFIGURE PROGRAMS --

  # Idle management daemon - tells the computer what to do when idle
  # For example, lock the screen, turn the screen off or suspend the system
  services.swayidle =
    let
      # Lock command
      lock = "${pkgs.swaylock}/bin/swaylock --daemonize";

      # The display function differs based on your window manager
      display = status: "${pkgs.niri}/bin/niri msg action power-${status}-monitors";
    in
    {
      enable = true;

      timeouts = [
        {
          # Notify before locking
          timeout = 15; # in seconds
          command = "${pkgs.libnotify}/bin/notify-send 'Locking in 5 seconds' -t 5000";
        }
        {
          # Lock the screen
          timeout = 20;
          command = lock;
        }
        {
          # Turn the display off
          timeout = 25;
          command = display "off";
          resumeCommand = display "on";
        }
        {
          # Suspend the system
          timeout = 30;
          command = "${pkgs.systemd}/bin/systemctl suspend";
        }
      ];

      # For user-initiated actions
      # Note: adding duplicated entries for the same event may not work
      events = [
        {
          event = "before-sleep";
          command = (display "off") + "; " + lock;
        }
        {
          event = "after-resume";
          command = display "on";
        }
        {
          event = "lock";
          command = (display "off") + "; " + lock;
        }
        {
          event = "unlock";
          command = display "on";
        }
      ];
    };
}
