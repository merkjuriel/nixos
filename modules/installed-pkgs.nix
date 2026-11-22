{ config, pkgs, lib, ... }:

{
  # -- PACKAGES --

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    # general
    anki-bin
    cava
    easyeffects exfatprogs
    ffmpeg-full
    gparted
    hplip
    kdePackages.kate kitty
    libreoffice-qt librewolf lunatask
    mpv
    nicotine-plus
    openvpn
    pcsx2 picard
    qbittorrent
    rpcs3
    spek syncthing
    vlc
    xournalpp

    # other
    reaper
    proton-vpn

    # programming
    godot_4
    jdk
    jetbrains.idea
    jetbrains.jdk
    python3
    sqlitebrowser
    vscodium.fhs
    zed-editor

    # RICE
    klassy
    plasma-panel-colorizer
    quickshell

    # terminal
    btop
    git gh
    wget lolcat eza glow
    fastfetch terminal-colors
    nh
    # clipboards
    xclip wayclip

    # unfree
    cisco-packet-tracer_9
    discord
    obsidian
  ];

  # Enable AppImage executables
  programs.appimage.enable = true;
  programs.appimage.binfmt = true;
  programs.appimage.package = pkgs.appimage-run.override { extraPkgs = pkgs: []; };

  # Fonts
  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      nerd-fonts.victor-mono
      nerd-fonts.iosevka
    ];

    fontconfig = {
      defaultFonts = {
        monospace = [ "Iosevka" ];
      };
    };
  };

}
