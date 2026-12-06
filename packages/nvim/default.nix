{
  pkgs,
  withLSPs ? true,
  withFormatters ? false,
  languagePacks ? [
    "bash"
    "c"
    "css"
    "dockerfile"
    "git"
    "html"
    "java"
    "json"
    "lua"
    "make"
    "markdown"
    "nix"
    "python"
    "regex"
    "sql"
    "terraform"
    "typescript"
    "yaml"
  ],
}:
let
  inherit (pkgs) lib;

  pink-panic-nvim = pkgs.vimUtils.buildVimPlugin {
    pname = "pink-panic.nvim";
    version = "unstable-2022-07-31";
    src = pkgs.fetchFromGitHub {
      owner = "Scysta";
      repo = "pink-panic.nvim";
      rev = "334b439e29a85521da9d0b3183fa2e8440a4b760";
      hash = "sha256-LnZ2HIGBkcjypqpJVBUeN2yK8s4mvCzQ2/U/dN61H9I=";
    };
  };

  runtimeDeps = with pkgs; [
    ripgrep
    fd
  ];

  catalog = {
    regex = {
      lsps = [ ];
      formatters = [ ];
      grammars = ps: [ ps.regex ];
    };

    git = {
      lsps = [ ];
      formatters = [ ];
      grammars =
        ps: with ps; [
          git_config
          git_rebase
          gitcommit
          gitignore
          diff
        ];
    };

    nix = {
      lsps = [ pkgs.nil ];
      formatters = [ pkgs.nixfmt ];
      grammars = ps: [ ps.nix ];
    };

    lua = {
      lsps = [ pkgs.lua-language-server ];
      formatters = [ pkgs.stylua ];
      grammars = ps: [ ps.lua ];
    };

    bash = {
      lsps = [ pkgs.bash-language-server ];
      formatters = [ pkgs.shfmt ];
      grammars = ps: [ ps.bash ];
    };

    python = {
      lsps = [ pkgs.pyright ];
      formatters = [ pkgs.ruff ];
      grammars = ps: [ ps.python ];
    };

    go = {
      lsps = [ pkgs.gopls ];
      formatters = [
        pkgs.gotools
        pkgs.go
      ];
      grammars = ps: [
        ps.go
        ps.gomod
        ps.gosum
      ];
    };

    rust = {
      lsps = [ pkgs.rust-analyzer ];
      formatters = [ pkgs.rustfmt ];
      grammars = ps: [ ps.rust ];
    };

    typescript = {
      lsps = [ pkgs.typescript-language-server ];
      formatters = [ pkgs.prettierd ];
      grammars = ps: [
        ps.javascript
        ps.typescript
        ps.tsx
      ];
    };

    tailwind = {
      lsps = [ pkgs.tailwindcss-language-server ];
      formatters = [ ];
      grammars = ps: [ ];
    };

    json = {
      lsps = [ pkgs.vscode-langservers-extracted ];
      formatters = [ pkgs.prettierd ];
      grammars = ps: [ ps.json ];
    };

    yaml = {
      lsps = [ pkgs.yaml-language-server ];
      formatters = [ pkgs.prettierd ];
      grammars = ps: [ ps.yaml ];
    };

    markdown = {
      lsps = [ pkgs.marksman ];
      formatters = [ pkgs.prettierd ];
      grammars = ps: [
        ps.markdown
        ps.markdown_inline
      ];
    };

    html = {
      lsps = [ pkgs.vscode-langservers-extracted ];
      formatters = [ pkgs.prettierd ];
      grammars = ps: [ ps.html ];
    };

    css = {
      lsps = [ pkgs.vscode-langservers-extracted ];
      formatters = [ pkgs.prettierd ];
      grammars = ps: [ ps.css ];
    };

    c = {
      lsps = [ pkgs.clang-tools ];
      formatters = [ ];
      grammars = ps: [
        ps.c
        ps.cpp
      ];
    };

    dockerfile = {
      lsps = [ pkgs.dockerfile-language-server ];
      formatters = [ ];
      grammars = ps: [ ps.dockerfile ];
    };

    terraform = {
      lsps = [ pkgs.terraform-ls ];
      formatters = [ ];
      grammars = ps: [
        ps.terraform
        ps.hcl
      ];
    };

    java = {
      lsps = [ pkgs.jdt-language-server ];
      formatters = [ ];
      grammars = ps: [ ps.java ];
    };

    kotlin = {
      lsps = [ pkgs.kotlin-language-server ];
      formatters = [ ];
      grammars = ps: [ ps.kotlin ];
    };

    zig = {
      lsps = [ pkgs.zls ];
      formatters = [ ];
      grammars = ps: [ ps.zig ];
    };

    sql = {
      lsps = [ pkgs.sqls ];
      formatters = [ ];
      grammars = ps: [ ps.sql ];
    };

    make = {
      lsps = [ ];
      formatters = [ ];
      grammars = ps: [ ps.make ];
    };
  };

  unknown = lib.filter (n: !(builtins.hasAttr n catalog)) languagePacks;
  selected =
    if unknown != [ ] then
      throw "myNvim: unknown languagePacks: ${lib.concatStringsSep ", " unknown}"
    else
      map (n: catalog.${n}) languagePacks;

  pick = f: lib.concatMap f selected;

  fallbackDeps = lib.unique (
    lib.concatLists [
      (lib.optionals withLSPs (pick (p: p.lsps or [ ])))
      (lib.optionals withFormatters (pick (p: p.formatters or [ ])))
    ]
  );

  treesitterGrammars = ps: lib.unique (pick (p: (p.grammars or (_: [ ])) ps));

  plugins = with pkgs.vimPlugins; [
    neo-tree-nvim
    markview-nvim
    nvim-lspconfig
    conform-nvim
    blink-cmp

    themery-nvim
    lush-nvim
    pink-panic-nvim
    catppuccin-nvim
    tokyonight-nvim
    kanagawa-nvim
    rose-pine
    gruvbox-nvim
    everforest
    nord-nvim
    nightfox-nvim
    dracula-nvim
    onedark-nvim
    onedarkpro-nvim
    github-nvim-theme
    oxocarbon-nvim
    melange-nvim
    material-nvim
    kanagawa-paper-nvim
    cyberdream-nvim
    vague-nvim
    poimandres-nvim

    telescope-nvim
    telescope-fzf-native-nvim

    nvim-treesitter
    (nvim-treesitter.withPlugins treesitterGrammars)
  ];
in
pkgs.wrapNeovimUnstable pkgs.neovim-unwrapped {
  inherit plugins;
  luaRcContent = builtins.readFile ./init.lua;
  wrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (pkgs.lib.makeBinPath runtimeDeps)
    "--suffix"
    "PATH"
    ":"
    (pkgs.lib.makeBinPath fallbackDeps)
    "--set"
    "NVIM_APPNAME"
    "myvim"
  ];
}
