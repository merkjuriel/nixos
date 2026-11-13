{ config, pkgs, lib, osConfig, ... }:

{
  # -- LOOK AND FEEL --

  # Hyprland
  xdg.configFile."hypr" = {
    source = config.lib.file.mkOutOfStoreSymlink "${osConfig.mine.nixPath}/extra-config/hypr";
    force = true;
    recursive = true;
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


  # -- APPLICATIONS --

  # MusicBrainz Picard
  xdg.configFile."MusicBrainz" = {
    source = config.lib.file.mkOutOfStoreSymlink "${osConfig.mine.nixPath}/extra-config/MusicBrainz";
    force = true;
    recursive = true;
  };

  # Xournal++
  xdg.configFile."xournalpp" = {
    source = config.lib.file.mkOutOfStoreSymlink "${osConfig.mine.nixPath}/extra-config/xournalpp";
    force = true;
    recursive = true;
  };

  # EasyEffects
  home.file.".local/share/easyeffects" = {
    source = config.lib.file.mkOutOfStoreSymlink "${osConfig.mine.nixPath}/extra-config/easyeffects";
    force = true;
    recursive = true;
  };
}
