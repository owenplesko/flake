{pkgs, ...}: {
  home.packages = with pkgs; [
    # required programs
    ripgrep

    # language servers
    nixd
    lua-language-server
    gopls
    typescript-language-server
    vscode-langservers-extracted
    yaml-language-server
    tailwindcss-language-server
    pyright
    zls
    terraform-ls
    jdt-language-server
    groovy-language-server
    lombok
    (pkgs.writeShellScriptBin "jdtls-lombok" ''
      exec ${pkgs.jdt-language-server}/bin/jdtls --jvm-arg=-javaagent:${pkgs.lombok}/share/java/lombok.jar "$@"
    '')

    # formatters
    alejandra
    stylua
    gofumpt
    prettierd
  ];

  programs.neovim = {
    enable = true;

    viAlias = true;
    vimAlias = true;
    vimdiffAlias = true;
    defaultEditor = true;
    withRuby = false;
    withPython3 = false;

    plugins = with pkgs.vimPlugins; [
      nvim-lspconfig
      codecompanion-nvim
      mini-nvim
      diffview-nvim
      neo-tree-nvim
      telescope-nvim
      telescope-fzf-native-nvim
      render-markdown-nvim
      tailwind-tools-nvim
      blink-cmp
      conform-nvim
      catppuccin-nvim
      nvim-treesitter
      (nvim-treesitter.withPlugins (p: [
        p.tree-sitter-nix
        p.tree-sitter-bash
        p.tree-sitter-lua
        p.tree-sitter-sql
        p.tree-sitter-json
        p.tree-sitter-yaml
        p.tree-sitter-python
        p.tree-sitter-go
        p.tree-sitter-typescript
        p.tree-sitter-javascript
        p.tree-sitter-java
        p.tree-sitter-groovy
      ]))
      (pkgs.vimUtils.buildVimPlugin {
        pname = "nvim-jdtls";
        version = "unstable-2026-03-21";
        src = pkgs.fetchFromGitHub {
          owner = "mfussenegger";
          repo = "nvim-jdtls";
          rev = "6e9d953f0b82bccdb834cfde0e893f3119c22592";
          sha256 = "0jsbcmbxharqfwwvx6s4g1a7fpj70b5b71nm14bshhacix732i70";
        };
      })
    ];

    initLua = ''
      ${builtins.readFile ./keymaps.lua}
      ${builtins.readFile ./settings.lua}
      ${builtins.readFile ./lsp.lua}
    '';
  };
}
