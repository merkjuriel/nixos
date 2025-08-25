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


  # -- SERVICES --

  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.
  services.xserver.enable = true;

  # Enable the KDE Plasma Desktop Environment.
  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;
  
  # Enable Niri Wayland compositor 
  programs.niri.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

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


  # -- PACKAGES --

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    # general
    anki
    kdePackages.kate
    librewolf lunatask
    syncthing
    vlc

    # RICE
    eww

    # terminal
    git gh
    wget lolcat eza glow
    neofetch terminal-colors
    nh
    # clipboards
    xclip wayclip

    # unfree
    obsidian
  ];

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


  # -- EXTRA CONFIGURATION --

  # Install zsh
  programs.zsh.enable = true;
  users.defaultUserShell = pkgs.zsh;
  # Autocompletion for system packages
  environment.pathsToLink = [ "/share/zsh" ];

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

    extraConfigLua = builtins.readFile ./nvim/statusline.lua;
  };

  programs.tmux = {
    enable = true;

    terminal = "xterm-256color";
    keyMode = "vi";
    historyLimit = 10000;

    plugins = [
      pkgs.tmuxPlugins.sensible
    ];

    extraConfig = ''
      # Allow mouse
      set -g mouse on

      # Force true colour
      set-option -sa terminal-overrides ',xterm*:Tc'

      # Powerline symbols
      #       

      # Set colours
      accent="fg=colour0 bg=colour2"
      accent_inv="fg=colour2 bg=colour0"
      accent_alt="fg=colour0 bg=colour3"
      accent_alt_inv="fg=colour3 bg=colour0"

      faded="fg=colour0 bg=colour8"
      faded_alt="fg=colour8 bg=colour0"
      faded_alt_accent="fg=colour8 bg=colour2"
      faded_alt_accent_alt="fg=colour8 bg=colour3"

      active="fg=colour0 bg=colour1"
      active_inv="fg=colour1 bg=colour0"

      # Statusbar
      set -g status-position bottom
      set -g status-justify left
      set -g status-style "$accent_inv"
      set -g status-left-style "#{?client_prefix,$accent_alt,$accent}"
      set -g status-left " #{session_name} #{?client_prefix,* #[$accent_alt_inv],#[$accent_inv]}"
      set -g status-right-style "#{?client_prefix,$accent_alt,$accent}"
      set -g status-right "#[$faded] #{pane_current_path}/ #{?client_prefix,#[$faded_alt_accent_alt],#[$faded_alt_accent]}#[default] %Y-%m-%d %H:%M "
      set -g status-right-length 50
      set -g status-left-length 10

      setw -g window-status-current-style "$active"
      setw -g window-status-current-format " #I #W #F #[$active_inv]"

      setw -g window-status-style "$faded"
      setw -g window-status-format " #I #W #F #[$faded_alt]"

      setw -g window-status-separator "" 

      setw -g window-status-bell-style "fg=colour2 bg=colour1"

      # New windows inherit directory
      bind '"' split-window -c "#{pane_current_path}"
      bind % split-window -h -c "#{pane_current_path}"
      bind c new-window -c "#{pane_current_path}"
    '';
  };

}
