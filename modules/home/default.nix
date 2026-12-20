{ config, lib, pkgs, ... }:

{
  # Shared Home Manager configuration for Linux (NixOS) and macOS (nix-darwin).
  home.packages = with pkgs; [
    # Shell / CLI essentials
    git
    neovim
    tmux
    ripgrep
    fd
    fzf
    jq
    tree
    unzip
    zip
    curl
    wget
    openssh
    rsync
    pv
    gh
    lazygit
    btop
    htop
    gawk

    # C / C++ (clangd, clang-format, gcc on Linux, gdb, make, cmake, pkg-config).
    # Both Clang and GCC wrappers default to priority 10 and ship the same
    # `cc`/`c++`/binutils paths. Mark Clang hiPrio so Home Manager's buildEnv
    # resolves collisions in its favour, and omit GCC on Darwin where Clang is
    # the system compiler (and the only cc provider needed).
    (lib.hiPrio clang)
    clang-tools
    gdb
    gnumake
    cmake
    ninja
    pkg-config

    # Go (gopls + debugger)
    go
    gopls
    delve
    gotools

    # Rust (rust-analyzer, rustfmt, clippy)
    rustc
    cargo
    rust-analyzer
    rustfmt
    clippy

    # Zig (zls)
    zig
    zls

    # Lua (lua_ls, stylua)
    lua5_4
    lua-language-server
    stylua

    # JavaScript / TypeScript / HTML / CSS / Tailwind (vtsls, prettier, ...)
    nodejs
    prettier
    typescript
    vtsls
    vscode-langservers-extracted
    tailwindcss-language-server

    # Helper runtime for node/tooling scripts
    python3

    # Nix language tooling — installed ONLY by the Nix-managed setups.
    # Neovim enables nil_ls / nixfmt / nix treesitter only when `nil` is on PATH.
    nil
    nixfmt

    # Browser (X11/dwm or Wayland)
    firefox
  ] ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    gcc
  ];

  programs.git = {
    enable = true;
    settings = {
      user.name = "Sviatoslav Diachuk";
      user.email = "diachuksviatoslav@gmail.com";
      init.defaultBranch = "master";
      pull.rebase = true;
      push.autoSetupRemote = true;
      diff.algorithm = "histogram";
      diff.colorMoved = "plain";
      diff.mnemonicPrefix = true;
      commit.verbose = true;
      column.ui = "auto";
      branch.sort = "-committerdate";
      tag.sort = "-version:refname";
      rerere.enabled = true;
      rerere.autoupdate = true;
      alias = {
        co = "checkout";
        br = "branch";
        ci = "commit";
        st = "status";
      };
      credential."https://github.com".helper = [
        ""
        "!${pkgs.gh}/bin/gh auth git-credential"
      ];
      credential."https://gist.github.com".helper = [
        ""
        "!${pkgs.gh}/bin/gh auth git-credential"
      ];
    };
  };

  programs.bash = {
    enable = true;
    initExtra = ''
      # Ctrl-F opens tmux-sessionizer (same binding as the Arch setup)
      bind '"\C-f": "tmux-sessionizer\n"'
    '';
    shellAliases = {
      v = "nvim";
      vi = "nvim";
    };
  };

  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
  };

  # Neovim config (self-contained copy under nix/nvim)
  xdg.enable = true;
  xdg.configFile."nvim".source = ../../nvim;
  xdg.configFile."nvim".recursive = true;

  # tmux config + tmux-sessionizer
  xdg.configFile."tmux/tmux.conf".source = ../../tmux.conf;
  home.file.".local/bin/tmux-sessionizer" = {
    source = ../../tmux-sessionizer;
    executable = true;
  };
}
