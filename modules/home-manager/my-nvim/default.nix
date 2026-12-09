{config, lib, pkgs, ...}: let
  cfg = config.programs.myNvim;

  defaultLanguagePacks = {
    bash = true;
    c = true;
    css = true;
    dockerfile = true;
    git = true;
    html = true;
    java = true;
    json = true;
    lua = true;
    make = true;
    markdown = true;
    nix = true;
    python = true;
    regex = true;
    sql = true;
    terraform = true;
    typescript = true;
    yaml = true;

    go = false;
    groovy = false;
    rust = false;
    tailwind = false;
    kotlin = false;
    zig = false;
  };

  allLanguagePacks = builtins.attrNames defaultLanguagePacks;

  selectedLanguagePacks =
    if cfg.languagePacks == "all"
    then allLanguagePacks
    else if cfg.languagePacks == null
    then []
    else lib.attrNames (lib.filterAttrs (_: enabled: enabled) cfg.languagePacks);
in {
  options.programs.myNvim = {
    enable = lib.mkEnableOption "myNvim";

    withLSPs = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Include language server packages for selected language packs.";
    };

    withFormatters = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Include formatter packages for selected language packs.";
    };

    languagePacks = lib.mkOption {
      type = with lib.types; either (enum ["all"]) (nullOr (attrsOf bool));
      default = defaultLanguagePacks;
      description = ''Language packs to include. Use "all" to include every available pack, or an attrset of pack => bool to override per pack ({} / null for none).'';
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      (pkgs.callPackage ../../../packages/nvim {
        inherit (cfg) withLSPs withFormatters;
        languagePacks = selectedLanguagePacks;
      })
    ];
  };
}
