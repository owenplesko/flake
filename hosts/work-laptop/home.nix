{pkgs, ...}: {
  imports = [
    ../../modules/home-manager/nvim
  ];

  programs.home-manager.enable = true;

  home = {
    username = "owenp";
    homeDirectory = "/Users/owenp";
    stateVersion = "23.05";
  };
}
