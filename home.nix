{pkgs, ...}: {
  home.username = "<put username here>";
  home.homeDirectory = "/home/<put username here>";
  home.stateVersion = "26.11"; # same as your system.stateVersion; don't change later

  home.packages = with pkgs; [
    # --- language servers (replace Mason) ---
    lua-language-server
    clang-tools
    nil
    alejandra
    typescript-language-server
    vscode-langservers-extracted # eslint, html, css, json servers
    intelephense # PHP (unfree, see configuration.nix below)
    gopls # Go
    rust-analyzer # Rust
    rustfmt #   formatter rust_analyzer is configured to use
    discord
    zls # Zig
    serve-d # D
    haskell-language-server # Haskell (provides haskell-language-server-wrapper)
    zoom-us
    fourmolu #   formatter hls is configured to use
    templ # templ (Go HTML templates)
    steam

    # --- what your plugins need to run ---
    nodejs # many servers and plugins expect node
    gcc
    gnumake # nvim-treesitter compiles its parsers
    tree-sitter
    ripgrep
    fd # telescope live_grep / find_files
    xclip # clipboard under X11

    # --- what dwm / rofi keybinds call ---
    pulseaudio # provides pactl (dwm volume keys); pipewire-pulse handles the audio
    wiremix # Mod+r mixer
    papirus-icon-theme # rofi icon-theme "Papirus-Dark"
    ansible
  ];

  # ~/.ssh/config
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    matchBlocks."<put git server domain here>" = {
      hostname = "<put git server IP here>";
      user = "git";
      identityFile = "~/.ssh/<put ssh key name here>";
      identitiesOnly = true;
    };
    matchBlocks."*" = {
      identityFile = [
        "~/.ssh/<put github ssh key name here>"
        "~/.ssh/<put ssh key name here>"
      ];
    };
  };
}
