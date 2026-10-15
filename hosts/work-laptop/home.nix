{
  pkgs,
  lib,
  ...
}: {
  imports = [
    ../../modules/home-manager/nvim
    # ../../modules/home-manager/zsh
    # ../../modules/home-manager/starship
  ];

  programs.home-manager.enable = true;

  home.packages = with pkgs; [
    maple-mono.NF-unhinted
    fastfetch
    jdk21
    gradle
    maven
  ];

  fonts.fontconfig.enable = true;

  programs.ghostty = {
    enable = true;
    package = pkgs.ghostty-bin;
    settings = {
      font-family = "Maple Mono NF";
      font-size = 14;
      theme = "Catppuccin Mocha";
    };
  };

  services.skhd = {
    enable = true;
    config = ''
      # Global Ghostty launcher
      # Use Cmd+Option+T to avoid overriding "new tab" (Cmd+T) in apps.
      cmd + alt - t : open -a "Ghostty"

      # Global browser launcher
      cmd + alt - b : open -a "Google Chrome"
    '';
  };

  home = {
    username = "oplesko";
    homeDirectory = "/Users/oplesko";
    stateVersion = "23.05";
  };
}
