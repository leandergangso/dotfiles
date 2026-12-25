{
  # init:       nix profile add ~/.dotfiles
  # profile:    nix profile upgrade --all --refresh
  # update:     nix flake update --refresh
  # template:   nix flake init -t ~/.dotfiles#default

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs =
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      packages.${system}.default = pkgs.buildEnv {
        name = "tools";

        paths = with pkgs; [
          # nix
          nil
          nixfmt

          # utils
          age
          bat
          delta
          brave
          bubblewrap
          fd
          figlet
          fzf
          git
          go-task
          glow
          jq
          mdbook
          neovim
          opencode
          oh-my-posh
          process-compose
          ripgrep
          tailwindcss_4
          tree
          tree-sitter
          typst
          yazi
          yq
          zoxide

          # lang
          go
          zig
          odin
          pnpm
          rustc
          cargo
          clippy
          rustfmt
          rust-analyzer
          nodejs
          python3
          typescript

          # lsp
          astro-language-server
          bash-language-server
          dockerfile-language-server
          emmet-language-server
          htmx-lsp
          gopls
          zls # zig
          lua-language-server
          vscode-langservers-extracted
          ols # odin
          pyright
          svelte-language-server
          systemd-lsp
          tailwindcss-language-server
          taplo # TOML toolkit
          templ
          tinymist
          tofu-ls
          typescript-language-server
          yaml-language-server

          # formatter
          black
          isort
          prettier
          prettier-plugin-go-template
          stylua
          python313Packages.sqlfmt
        ];
      };

      templates = {
        default = {
          path = ./templates/default;
          description = "Standard development environment template";
        };
      };
    };
}
