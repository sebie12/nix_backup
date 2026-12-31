# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  # Use the systemd-boot EFI boot loader.
 # boot.loader.systemd-boot.enable = true;
#  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

	nix.settings.experimental-features = [ "nix-command" "flakes" ];
  # Set your time zone.
  time.timeZone = "Atlantic/Madeira";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "pt_PT.UTF-8";
    LC_IDENTIFICATION = "pt_PT.UTF-8";
    LC_MEASUREMENT = "pt_PT.UTF-8";
    LC_MONETARY = "pt_PT.UTF-8";
    LC_NAME = "pt_PT.UTF-8";
    LC_NUMERIC = "pt_PT.UTF-8";
    LC_PAPER = "pt_PT.UTF-8";
    LC_TELEPHONE = "pt_PT.UTF-8";
    LC_TIME = "pt_PT.UTF-8";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "es";
    variant = "nodeadkeys";
  };

  # Configure console keymap
  console.keyMap = "es";

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."sebastianegv" = {
    isNormalUser = true;
    description = "Sebastian Ernesto Gonçalves Vigas";
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [];
  };

boot.loader.systemd-boot.enable = false;
boot.loader.efi.canTouchEfiVariables = true;
boot.loader.grub = {
	enable = true;
	device = "nodev";
	efiSupport = true;
	useOSProber = true;
};

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

services.xserver.videoDrivers = [ "nvidia" ];
hardware.graphics = {
	enable = true;
	enable32Bit = true;
};

hardware.nvidia = {
	modesetting.enable = true;
	powerManagement.enable = true;
	open = true;
	nvidiaSettings = true;
	package = config.boot.kernelPackages.nvidiaPackages.stable;

	prime = {
		offload = {
			enable = true;
			enableOffloadCmd = true;
		};
	amdgpuBusId = "PCI:7:0:0";
	nvidiaBusId = "PCI:1:0:0";
		

	};

};

# Enable Bluetooth
hardware.bluetooth = {
  enable = true;
  powerOnBoot = true;
};

# GUI Bluetooth manager (provides blueman-manager & blueman-applet)
services.blueman.enable = true;

# Audio server (skip if already in your config)
security.rtkit.enable = true;
services.pipewire = {
  enable = true;
  alsa.enable = true;
  alsa.support32Bit = true;
  pulse.enable = true;
};


programs.hyprland = {
   enable = true;
   withUWSM = true;
   xwayland.enable = true;
};
services.displayManager.sddm = {
	enable = true;
	wayland.enable = true;
};

services.gvfs.enable = true;
services.dbus.enable = true;

xdg.portal = {
	enable = true;
	extraPortals = [pkgs.xdg-desktop-portal-gtk];
};
programs.xfconf.enable = false;

programs.fish = {
	enable = true;
	interactiveShellInit = ''
	      set fish_greeting # Disable greeting

	      function nix-sync-copy # Copying the nix files into versioned folder
	          set -l src /etc/nixos
	          set -l dst ~/Develop/nix_config
	      
	          mkdir -p $dst
	          rsync -av --exclude='.git' --exclude='result' $src/ $dst/
	          echo "Copied config files to $dst — remember to commit and push them."
	        end
	    '';
};

users.users.sebastianegv = {
  shell = pkgs.fish;
};

environment.shellAliases = {
	nixdir = "cd /etc/nixos";
	nixconfig = "sudo micro /etc/nixos/configuration.nix";
	nixrebuild = "sudo nixos-rebuild switch --flake /etc/nixos && nix-sync-copy";
	nixpkgs = "sudo micro +$(grep -n 'environment\\.systemPackages' /etc/nixos/configuration.nix | head -n1 | cut -d: -f1) /etc/nixos/configuration.nix";
	nixalias = "sudo micro +$(grep -n 'environment\\.shellAliases' /etc/nixos/configuration.nix | head -n1 | cut -d: -f1) /etc/nixos/configuration.nix";
	
	hyprconfig = "micro ~/.config/hypr/hyprland.lua";
	 
	develop = "cd Develop";  

	ls = "ls -la";	
   };

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
   environment.systemPackages = with pkgs; [
# ------ Utility ------

   	neovim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
   	wget
	micro
	git
	alacritty
	hyprpaper
	firefox
	rofi
	thunar
	pavucontrol
	brightnessctl
	libnotify
	
	bibata-cursors

	quickshell
	
	grim
	slurp
	wl-clipboard

	unzip
	zip
	p7zip       # for .7z archives
	file-roller # GUI archive manager (works nicely with Nautilus/Thunar)

	loupe
# ------ Shell ------
	fastfetch
	fishPlugins.done
    fishPlugins.fzf-fish
    fishPlugins.forgit
    fishPlugins.hydro
    fzf
    fishPlugins.grc
    grc
    bat
# ------ Apps ------
	
	foliate
	obsidian
	spotify

# ------ Programming ------
	zed-editor
	t3code
	gh
	python3
    uv
    rustup
   ];

	fonts.packages = with pkgs; [
	  jetbrains-mono
	  nerd-fonts.jetbrains-mono
	];

  

   programs.direnv = { # this allows programs to automatically have packages prepared on directory scope
     enable = true;
     nix-direnv.enable = true;
   };

   programs.nix-ld.enable = true;

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };
  # 
  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.11"; # Did you read the comment?

}
