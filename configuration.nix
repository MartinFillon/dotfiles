# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{
  pkgs,
  lib,
  hostName,
  stateVersion,
  gpu,
  vncServer,
  ...
}:
let
  # SDDM only lists sessions from packages registered in
  # services.displayManager.sessionPackages, so the .desktop file needs
  # `providedSessions` to be picked up.
  vncClientSession =
    (pkgs.writeTextDir "share/wayland-sessions/vnc-client.desktop" ''
      [Desktop Entry]
      Name=Second Screen (VNC)
      Comment=Connect to Desktop PC
      Exec=cage -s -- vncviewer -FullScreen -Shared desktop.local
      Type=Application
    '').overrideAttrs
      (old: {
        passthru = (old.passthru or { }) // {
          providedSessions = [ "vnc-client" ];
        };
      });
in
{
  imports = [
    (import ./configuration/network.nix { hostName = hostName; })
    ./configuration/nix.nix
    ./configuration/boot.nix
    ./configuration/avahi.nix
  ];

  # Set your time zone.
  time.timeZone = "Europe/Paris";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "fr_FR.UTF-8";
    LC_IDENTIFICATION = "fr_FR.UTF-8";
    LC_MEASUREMENT = "fr_FR.UTF-8";
    LC_MONETARY = "fr_FR.UTF-8";
    LC_NAME = "fr_FR.UTF-8";
    LC_NUMERIC = "fr_FR.UTF-8";
    LC_PAPER = "fr_FR.UTF-8";
    LC_TELEPHONE = "fr_FR.UTF-8";
    LC_TIME = "fr_FR.UTF-8";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "fr";
    variant = "";
  };

  # Configure console keymap
  console.keyMap = "fr";

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.fexkoser = {
    isNormalUser = true;
    description = "fexkoser";
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
    ];
    shell = pkgs.zsh;
  };

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
  };

  services.xserver.enable = true;

  services.displayManager.sddm = {
    enable = true;

    wayland = {
      enable = true;
      # KWin gives the QML greeter layer-shell support and proper pointer
      # input; Weston is the experimental default and often leaves the
      # greeter without a working cursor/touchpad.
      compositor = "kwin";
    };
    theme = "sddm-astronaut-theme";
    extraPackages = [
      pkgs.kdePackages.qtmultimedia
      pkgs.bibata-cursors
    ];
    settings.General = {
      CursorTheme = "Bibata-Modern-Classic";
      CursorSize = 24;
    };
  };

  # The greeter has its own input stack; Hyprland's touchpad settings do not
  # apply there.
  services.libinput = {
    enable = true;
    mouse.tapping = true;
    touchpad = {
      tapping = true;
      tappingDragLock = true;
    };
  };

  # Let the greeter open evdev nodes directly if logind handoff is not enough.
  users.users.sddm.extraGroups = [ "input" ];

  hardware.graphics.enable = gpu;

  hardware.bluetooth.enable = true; # enables support for Bluetooth
  hardware.bluetooth.powerOnBoot = true; # powers up the default Bluetooth controller on boot
  hardware.enableAllFirmware = true;

  environment.systemPackages =
    with pkgs;
    [
      curl
      sddm-astronaut
    ]
    ++ lib.optionals (!vncServer) [
      tigervnc
      cage
      vncClientSession
    ];

  services.displayManager.sessionPackages = lib.optionals (!vncServer) [
    vncClientSession
  ];

  programs.steam = {
    enable = true;
  };

  programs.nix-ld.enable = true;

  environment.pathsToLink = [
    "/share/applications"
    "/share/wayland-sessions"
    "/share/xdg-desktop-portal-hyprland"
    "/share/zsh"
  ];

  programs.hyprland = {
    enable = true;
    portalPackage = pkgs.xdg-desktop-portal-hyprland;
    package = pkgs.hyprland;
    xwayland.enable = true;
  };

  programs.zsh.enable = true;

  fonts = {
    fontconfig.enable = true;
    packages = with pkgs; [
      nerd-fonts.jetbrains-mono
    ];
  };

  # Virtualisation

  virtualisation.docker = {
    enable = true;
  };

  services.dunst = {
    enable = true;
    settings = {
      global = {
        width = 300;
        height = 300;
        offset = "30x50";
        origin = "top-right";
        transparency = 10;
        frame_color = "#eceff1";
        font = "Droid Sans 9";
      };
    };
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = stateVersion; # Did you read the comment?

}
