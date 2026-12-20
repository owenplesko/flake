{
  pkgs,
  ...
}: {
  imports = [
    ../../modules/home-manager/my-nvim
    ../../modules/home-manager/firefox
    ../../modules/home-manager/git
    ../../modules/home-manager/starship
    ../../modules/home-manager/zsh
    ../../modules/home-manager/kitty
  ];

  programs.home-manager.enable = true;
  programs.home-manager.backupFileExtension = "bkp";

  home = {
    username = "owen";
    homeDirectory = "/home/owen";
    stateVersion = "23.05";
  };

  home.sessionVariables = {
    SOPS_AGE_KEY_FILE = "/etc/sops/age/keys.txt";
  };

  xdg.configFile."cosmic/com.system76.CosmicComp/v1/show_titlebars".text = "false";

  stylix.enableReleaseChecks = false;

  programs.myNvim = {
    enable = true;
    withFormatters = true;
    languagePacks = "all";
  };

  home.packages = with pkgs; [
    # media
    vlc
    spotify
    chromium
    discord

    # cli
    fastfetch
    sops

    # rdp client
    remmina

    # dev
    llm-agents.opencode
    docker
    go
    zig
    python313
    nodejs_24
    gcc
    uv
    bun
    rustup

    # games
    prismlauncher
    gale

    # Scripts
    (writeShellScriptBin "rebuild" ''
      #!${bash}/bin/bash
      timestamp=$(date "+%Y-%m-%d %H:%M:%S")
      cd ~/nixos
      git add .
      git commit -m "$timestamp $1"
      git push
      sudo nixos-rebuild switch --flake /etc/nixos#personal
    '')
  ];

  home.sessionPath = [
    "$HOME/.cargo/bin"
  ];
}
