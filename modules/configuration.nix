# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, lib, ... }:

{
  # -- GENERAL SETTINGS --

  # Enables wireless support via wpa_supplicant.
  # networking.wireless.enable = true;  

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Asia/Qatar";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_GB.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_GB.UTF-8";
    LC_PAPER = "en_GB.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_CA.UTF-8";
  };


  # -- HOME MANAGER --

  # In case files might get 'clobbered', put the old files in trash
  home-manager.backupCommand = "${pkgs.trash-cli}/bin/trash";


  # -- SERVICES: GUI --

  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.
  services.xserver.enable = true;

  # Enable the KDE Plasma Desktop Environment.
  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;

  # Enable Hyprland
  programs.hyprland.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };


  # -- SERVICES: OTHER --

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Autodetect IPP Everywhere printers.
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;


  # -- NIX SETTINGS --
  
  # Enable some experimental features
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Optimise nix store
  nix.optimise.automatic = true;

  # Automatic garbage collection
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  # Start gc when only min-free storage is left
  # And stop gc when max-free storage is available
  nix.settings.min-free = 10000000000; # 10 GB


  # -- EXTRA CONFIGURATION --

  # Bluetooth
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        # Shows battery charge of connected devices on supported
        # Bluetooth adapters. Defaults to 'false'.
        Experimental = true;
        # When enabled other devices can connect faster to us, however
        # the tradeoff is increased power consumption. Defaults to
        # 'false'.
        FastConnectable = true;
      };
      Policy = {
        # Enable all controllers when they are found. This includes
        # adapters present on start as well as adapters that are plugged
        # in later on. Defaults to 'true'.
        AutoEnable = true;
      };
    };
  };


  # Video
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver
    ];
  };

  environment.sessionVariables = { LIBVA_DRIVER_NAME = "iHD"; };

  # Enable controllers
  hardware.steam-hardware.enable = true;

  # Tailscale
  services.tailscale.enable = true;

  # Install zsh
  programs.zsh.enable = true;
  users.defaultUserShell = pkgs.zsh;
  # Autocompletion for system packages
  environment.pathsToLink = [ "/share/zsh" ];

  # VirtualBox (VM)
  virtualisation.virtualbox.host.enable = true;
  users.extraGroups.vboxusers.members = [ "user-with-access-to-virtualbox" ];

  # Direnv, for automatic environments in dirs
  programs.direnv.enable = true;

  programs.nixvim = {
    enable = true;

    colorschemes.catppuccin = {
      enable = true;
      settings.flavour = "macchiato";
    };
    
    highlightOverride = {
      # Set background color to terminal default
      normal.ctermbg = "none";
      normalNC.ctermbg = "none";
      nonText.ctermbg = "none";
      nonTextNC.ctermbg = "none";
    };

    extraPackages = with pkgs; [
      xclip
      wayclip
    ];

    extraPlugins = with pkgs.vimPlugins; [
      nerdtree
      vim-peekaboo
      indent-o-matic
    ];

    plugins = {
      gitsigns.enable = true;
    };

    opts = {
      # Enable line numbers
      number = true;

      # Show whitespace
      list = true;
      listchars = { space = "."; };

      # Tabs and indentation
      # (can be overriden by indent-o-matic)
      expandtab = false;  # use tabs
      tabstop = 4;        # width of tabs
      #softtabstop = 4;    # width of <Tab>
      shiftwidth = 4;     # width of indent
      smartindent = true;

      # Wrap behaviour
      breakindent = true;
      linebreak = true;
      # Indent by 2 additional characters for wrapped lines
      breakindentopt = {
        min = 40;
        shift = 3;
        sbr = true;
      };
      showbreak = ">>";
    };

    globals = {
      # Make clipboard work
      clipboard = "wayclip";

      # Fix NERDTree being weird
      NERDTreeMinimalMenu = 1;
    };

    autoGroups = {
      no_cursor_move_on_focus = { clear = true; };
    };

    autoCmd = [
      # Don't move cursor on focus
      {
        command = "let g:oldmouse=&mouse | set mouse=";
        event = [ "FocusLost" ];
        pattern = [ "*" ];
        group = "no_cursor_move_on_focus";
      }
      {
        command = "if exists('g:oldmouse') | let &mouse=g:oldmouse | unlet g:oldmouse | endif";
        event = [ "FocusGained" ];
        pattern = [ "*" ];
        group = "no_cursor_move_on_focus";
      }

      # Open NERDTree everywhere
      /*{
        command = "NERDTree";
        event = [ "VimEnter" ];
        pattern = [ "*" ];
      }
      {
        command = "NERDTreeMirror";
        event = [ "BufWinEnter" ];
        pattern = [ "*" ];
      }*/
    ];

    extraConfigVim = ''
      " Fix weird colors on tmux
      if !has('gui_running') && &term =~ '\%(screen\|tmux\)'
        let &t_8f = "\<Esc>[38;2;%lu;%lu;%lum"
        let &t_8b = "\<Esc>[48;2;%lu;%lu;%lum"
      endif
    '';

    extraConfigLua = builtins.readFile ../extra-config/nvim/statusline.lua;

    # TODO: fix BufLeave,WinLeave not executed when opening buffer from NERDTree
  };

  programs.tmux = {
    enable = true;

    terminal = "xterm-256color";
    keyMode = "vi";
    historyLimit = 10000;

    plugins = [
      pkgs.tmuxPlugins.sensible
    ];

    extraConfig = builtins.concatStringsSep "\n" [
      ''
        # Allow mouse
        set -g mouse on

        # New windows inherit directory
        bind '"' split-window -c "#{pane_current_path}"
        bind % split-window -h -c "#{pane_current_path}"
        bind c new-window -c "#{pane_current_path}"
      ''
      (builtins.readFile ../extra-config/tmux/theme.sh)
    ];
  };

  # For zed-editor
  # so language servers downloaded by Zed can resolve dynamic libraries 
  # without wrapping and work out of the box
  programs.nix-ld.enable = true;

}
