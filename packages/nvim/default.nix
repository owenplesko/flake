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

    groovy = {
      lsps = [ pkgs.groovy-language-server ];
      formatters = [ pkgs.npm-groovy-lint ];
      grammars = ps: [ ps.groovy ];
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
    gitsigns-nvim
    neo-tree-nvim
    markview-nvim
    nvim-lspconfig
    conform-nvim
    blink-cmp

    themery-nvim
    lush-nvim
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
