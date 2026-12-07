{inputs, pkgs, ...}: {
  imports = [
    ../../modules/home-manager/zsh
    ../../modules/home-manager/starship
  ];

  programs.home-manager.enable = true;

  home.packages = with pkgs; [
    inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.myNvim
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
    (stdenv.mkDerivation {
      pname = "terraform";
      version = "1.8.5";
      src = fetchurl {
        url = "https://releases.hashicorp.com/terraform/1.8.5/terraform_1.8.5_darwin_arm64.zip";
        sha256 = "sha256-YnxQBatKK+42MW9JZ6QfFtVfeepzf3i2uzQyXHKMc+E=";
      };
      nativeBuildInputs = [unzip];
      sourceRoot = ".";
      installPhase = ''
        mkdir -p $out/bin
        install -m755 terraform $out/bin/terraform
      '';
    })

    (stdenv.mkDerivation {
      pname = "opencode";
      version = "1.19.0";
      src = fetchurl {
        url = "https://github.com/anomalyco/opencode/releases/download/v1.19.0/opencode-darwin-arm64.zip";
        sha256 = "sha256-DV9RGUjW+/7fm7FnU8CsQmE9zI3nXZ3rfo0M9YTI+6Y=";
      };
      nativeBuildInputs = [unzip];
      sourceRoot = ".";
      installPhase = ''
        mkdir -p $out/bin
        cp opencode $out/bin/opencode
        chmod +x $out/bin/opencode
      '';
    })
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
