{pkgs, ...}: {
  imports = [
    ../../modules/home-manager/zsh
    ../../modules/home-manager/starship
    ../../modules/home-manager/my-nvim
  ];

  programs.home-manager.enable = true;
  nix.package = pkgs.nix;

  programs.myNvim = {
    enable = true;
    withFormatters = true; 
    languagePacks = "all";
  };

  home.packages = with pkgs; [
    maple-mono.NF-unhinted
    uv
    fastfetch
    jdk21
    gradle
    groovy
    maven
    nodejs_24
    yarn-berry_3
    awscli2
    github-cli
    llm-agents.opencode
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

  home = {
    username = "oplesko";
    homeDirectory = "/Users/oplesko";
    stateVersion = "23.05";
  };
}
