{pkgs}: let
  runtimeDeps = with pkgs; [
    ripgrep
    fd
  ];

  # these can be overridden by system packages
  fallbackDeps = with pkgs; [
    # default LSPs
    nil
    lua-language-server
    gopls
    typescript-language-server
    tailwindcss-language-server
    pyright
    zls
    rust-analyzer
    clang-tools
    vscode-langservers-extracted
    jdt-language-server
    kotlin-language-server
    bash-language-server
    dockerfile-language-server
    terraform-ls
    yaml-language-server
    marksman
    sqls

    # default formatters
    stylua
    gotools
    go
    rustfmt
    ruff
    prettierd
    shfmt
    nixfmt
  ];

  plugins = with pkgs.vimPlugins; [
    neo-tree-nvim
    markview-nvim
    nvim-lspconfig
    conform-nvim
    blink-cmp

    themery-nvim
    catppuccin-nvim
    tokyonight-nvim
    kanagawa-nvim
    rose-pine

    telescope-nvim
    telescope-fzf-native-nvim

    nvim-treesitter
    (
      nvim-treesitter.withPlugins (p:
        with p; [
          c
          lua
          html
          css
          javascript
          typescript
          tsx
          json
          cpp
          rust
          go
          gomod
          gosum
          zig
          java
          kotlin
          python
          bash
          nix
          dockerfile
          terraform
          hcl
          yaml
          make
          sql
          markdown
          markdown_inline
          regex
          diff
          git_config
          git_rebase
          gitcommit
          gitignore
        ])
    )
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
