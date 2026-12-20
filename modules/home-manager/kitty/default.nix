{pkgs, ...}: {
  programs.kitty = {
    enable = true;
    settings = {
      shell = "${pkgs.zsh}/bin/zsh";
      hide_window_decorations = "yes";
    };
  };
}
