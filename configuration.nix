# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, lib, ... }:

let
  home-manager = builtins.fetchTarball https://github.com/nix-community/home-manager/archive/release-25.05.tar.gz;
  nixvim = builtins.fetchTarball https://github.com/nix-community/nixvim/archive/nixos-25.05.tar.gz;
in 
{
  imports = [ 
    ./hardware-configuration.nix
    (import "${home-manager}/nixos")
    (import nixvim).nixosModules.nixvim
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;


  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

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

  # Optimise nix store
  nix.optimise.automatic = true;
  # Automatic garbage collection
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.me = {
    isNormalUser = true;
    description = "me";
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [
      kdePackages.kate
    ];
  };

  # Home manager for user
  home-manager.users.me = { pkgs, ... }: {
    # The state version is required and should stay at the version you
    # originally installed.
    home.stateVersion = "25.05";

    imports = [ ./home.nix ];
  };

  # Install firefox.
  #programs.firefox.enable = true;

  # Install zsh
  programs.zsh.enable = true;
  users.defaultUserShell = pkgs.zsh;
  # Autocompletion for system packages
  environment.pathsToLink = [ "/share/zsh" ];

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    librewolf
    anki
    git gh
    nh
    eww
    syncthing

    # terminal
    vim
    wget
    neofetch
    lolcat
    eza
    glow
    terminal-colors

    # clipboards
    xclip wayclip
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

  programs.nixvim = {
    enable = true;

    colorschemes.catppuccin = {
      enable = true;
      settings.flavour = "mocha";
    };
    
    highlightOverride = {
      # Set background color to terminal default
      normal.ctermbg = "none";
      normalNC.ctermbg = "none";
      nonText.ctermbg = "none";
      nonTextNC.ctermbg = "none";

      # Change colour of the split bar
      #vertSplit = { ctermfg = "none"; ctermbg = "none"; };

      #statusLine = { ctermfg = "007"; ctermbg = "none"; };
      #statusLineNC = { ctermfg = "007"; ctermbg = "none"; };
    };

    extraPlugins = with pkgs.vimPlugins; [
      nerdtree
      vim-peekaboo
      indent-o-matic
    ];

    extraConfigVim = ''
      " Enable line numbers
      set number

      " Show whitespace
      set list listchars+=space:.

      " Tabs and indentation
      " NOTE: indent-o-matic overrides these
      set noexpandtab " expandtab for spaces
      set tabstop=4 " width of tab
      "set softtabstop=4 " width of <Tab>
      set shiftwidth=4 " width of indent
      set smartindent

      " Wrap behaviour
      set breakindent
      set linebreak

      " Indent by 2 additional characters for wrapped lines
      set breakindentopt=shift:3,min:40,sbr
      set showbreak=>>  

      " Stop mouse use from being weird
      augroup NO_CURSOR_MOVE_ON_FOCUS
        au!
        au FocusLost * let g:oldmouse=&mouse | set mouse=
        au FocusGained * if exists('g:oldmouse') | let &mouse=g:oldmouse | unlet g:oldmouse | endif
      augroup END

      " Fix weird colors on tmux
      if !has('gui_running') && &term =~ '\%(screen\|tmux\)'
        let &t_8f = "\<Esc>[38;2;%lu;%lu;%lum"
        let &t_8b = "\<Esc>[48;2;%lu;%lu;%lum"
      endif

      " Plugin config

      " Fix NERDTree being weird
      let g:NERDTreeMinimalMenu=1
      
      " Open NERDTree everywhere
      "autocmd VimEnter * NERDTree
      "autocmd BufWinEnter * NERDTreeMirror
    '';
  };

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

      # New windows inherit directory
      bind '"' split-window -c "#{pane_current_path}"
      bind % split-window -h -c "#{pane_current_path}"
      bind c new-window -c "#{pane_current_path}"

      # Initialize TMUX plugin manager (keep this line at the very bottom of tmux.conf)
      run '~/.tmux/plugins/tpm/tpm'
    '';
  };

  systemd.services = {
    # Start a tmux session on login
    tmux-config-nix = {
      enable = true;
      description = "tmux session for nix configs";
      path = [ pkgs.tmux ];

      serviceConfig = {
        User = "me";
      };

      script = ''
        # new detached session
        tmux new -d -s "nixos" -c "/etc/nixos";
        # window 1
        tmux rename-window "configuration.nix";
        tmux send "$EDITOR configuration.nix" ENTER;
        tmux send-keys ":NERDTree" ENTER;
        # window 2
        tmux new-window -n "nixos-rebuild" -c "/etc/nixos";
        tmux split-window -h -c "/etc/nixos";
        # window 3
        tmux new-window -n "git" -c "/etc/nixos";
        tmux split-window -h -c "/etc/nixos";
        # move to first window
        tmux select-window -t :=0;
      '';

      # Start after login
      wantedBy = [ "default.target" ];
    };
  };

  nix.settings.experimental-features = [ "nix-command" ];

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

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.05"; # Did you read the comment?

}
