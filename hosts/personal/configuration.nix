{
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/secrets.nix
    inputs.home-manager.nixosModules.home-manager
    inputs.stylix.nixosModules.stylix
  ];

  # system identity
  networking.hostName = "nixos";
  time.timeZone = "America/New_York";
  i18n.defaultLocale = "en_US.UTF-8";

  # nix settings
  nixpkgs = {
    config.allowUnfree = true;
  };
  nix = {
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
    channel.enable = false;
  };

  # home-manager integration
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";
    extraSpecialArgs = { inherit inputs; };
    users = {
      owen = import ./home.nix;
    };
  };

  # users
  users.users = {
    owen = {
      initialPassword = "password";
      isNormalUser = true;
      extraGroups = [
        "video"
        "wheel"
        "networkmanager"
        "docker"
        "gamemode"
      ];
    };
  };

  # secrets
  services.secrets = {
    enable = true;
    keyFile = "/etc/sops/age/keys.txt";
    secretFiles = {
      shared = true;
      desktop01 = true;
    };
  };

  # bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  services.displayManager.cosmic-greeter.enable = true;
  services.desktopManager.cosmic.enable = true;
  services.system76-scheduler.enable = true;

  # style
  fonts.packages = with pkgs; [
    maple-mono.NF-unhinted
    font-awesome
  ];

  stylix = {
    enable = true;
    enableReleaseChecks = false;
    image = ../../assets/backgrounds/pixel_galaxy.png;
    polarity = "dark";
    base16Scheme = "${pkgs.base16-schemes}/share/themes/rose-pine.yaml";
    fonts = {
      monospace = {
        package = pkgs.maple-mono.NF-unhinted;
        name = "Maple Mono NF";
      };
    };
  };

  # system packages
  environment.systemPackages = with pkgs; [
    zoom-us
    deepfilternet
    neovim
    git
  ];

  virtualisation.docker.enable = true;

  # gamez
  programs.gamemode.enable = true;
  programs.steam = {
    enable = true;
    extraPackages = with pkgs; [
      gamemode
      er-patcher
    ];
  };

  hardware.bluetooth = {
    enable = true;

    # For some reason pro controllers work better when the host name is prefixed
    # with "Nintendo". I know it sounds crazy, but apparently there is a generic
    # and first class firmware the controllers run, and the generic firmware is
    # kinda trash and frequently disconnects.
    #
    # https://github.com/bluez/bluez/issues/1797
    settings.General.Name = "Nintendo NixOS";
    disabledPlugins = [
      "hostname"
    ];
  };

  # PORTAL
  xdg = {
    portal = {
      enable = true;
      xdgOpenUsePortal = true;
    };
  };

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    wireplumber.enable = true;
    pulse.enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;

    extraLadspaPackages = [ pkgs.rnnoise-plugin ];

    extraConfig.pipewire = {
      "60-microphone-denoiser" = {
        "context.modules" = [
          {
            name = "libpipewire-module-rtkit";
            args = { };
            flags = [
              "ifexists"
              "nofail"
            ];
          }
          {
            name = "libpipewire-module-filter-chain";
            args = {
              "node.description" = "Microphone (noise suppressed)";
              "media.name" = "Microphone (noise suppressed)";
              "filter.graph" = {
                nodes = [
                  {
                    type = "ladspa";
                    name = "rnnoise";
                    plugin = "librnnoise_ladspa";
                    label = "noise_suppressor_mono";
                    control = {
                      "VAD Threshold (%)" = 85.0;
                      "VAD Grace Period (ms)" = 500;
                      "Retroactive VAD Grace (ms)" = 0;
                    };
                  }
                ];
              };
              "audio.rate" = 48000;
              "audio.position" = [ "FL" ];

              "capture.props" = {
                "node.passive" = true;
                "node.name" = "input.microphone_rnnoise";
              };

              "playback.props" = {
                "media.class" = "Audio/Source";
                "node.name" = "output.microphone_rnnoise";
              };
            };
          }
        ];
      };
    };
  };

  # NVidia drivers
  hardware.graphics.enable = true;
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    open = true;
    modesetting.enable = true;
    powerManagement.enable = true;
  };
  boot.kernelParams = [
    "nvidia-drm.modeset=1"
    "nvidia.NVreg_PreserveVideoMemoryAllocations=1"
  ];
  environment.sessionVariables = {
    WLR_DRM_NO_MODIFIERS = "1";
    GDM_BACKEND = "nvidia-drm";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    COSMIC_DATA_CONTROL_ENABLED = 1;
    NIXOS_OZONE_WL = "1";
  };

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  system.stateVersion = "25.05";
}
