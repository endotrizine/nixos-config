# было: home/packages.nix
#
# Юзерские CLI-тулзы и приложения (home-manager, home.packages).
# Одинаковый
# Системные/демон-пакеты — в modules/nixos/packages.nix
# Пакеты только для одного хоста — в modules/hosts/<host>/*.nix

{ ... }:
{
  flake.modules.homeManager.common =
    { pkgs, inputs, ... }:
    let
      # Кастомный bottles: пересобираем FHS-окружение без openldap
      # (штатный openldap падает на doCheck в этой связке).
      myBottles = pkgs.bottles.override {
        extraPkgs = pkgs: [ ];
        buildFHSEnv =
          args:
          pkgs.buildFHSEnv (
            args
            // {
              multiPkgs =
                envPkgs:
                let
                  originalPkgs = args.multiPkgs envPkgs;
                  customLdap = envPkgs.openldap.overrideAttrs (_: {
                    doCheck = false;
                  });
                in
                builtins.filter (p: (p.pname or "") != "openldap") originalPkgs ++ [ customLdap ];
            }
          );
      };
    in
    {
      home.packages = with pkgs; [

        gpu-screen-recorder
        # Shell
        bat
        bc
        btop
        curl
        eza
        fd
        file
        fzf
        gum
        jq
        ripgrep
        rsync
        socat
        starship
        tree-sitter
        wget
        zoxide

        # Dev
        git
        gh
        lazygit
        git-graph
        nixd
        nixfmt
        nix-output-monitor
        python3
        tealdeer
        zed-editor
        dbeaver-bin
        beekeeper-studio
        sqlit-tui
        (pkgs.writeShellScriptBin "devtpl" (builtins.readFile ./assets/devtpl.sh))
        docker
        # devenv из nixpkgs часто отстаёт от апстрима на дни/недели
        # (бамп версии в nixpkgs делается вручную, не ботом).
        # Берём напрямую из собственного flake проекта — всегда актуальная версия.
        inputs.devenv.packages.${pkgs.stdenv.system}.devenv
        gcc
        ghidra
        (cutter.withPlugins (
          ps: with ps; [
            rz-ghidra
          ]
        ))
        man-pages
        glibc.dev

        # lsp
        gopls
        pyright
        rust-analyzer
        roslyn-ls
        marksman
        texlab
        nixd
        nixpkgs-fmt

        # Utils
        httpie
        nix-direnv
        qbittorrent
        sshs
        glow
        frogmouth
        tailscale
        #pkgs.wineWowPackages.stable
        # Terminals
        kitty
        ghostty
        wine

        # File managers
        nautilus
        yazi

        # Media
        easyeffects
        ffmpeg
        ffmpegthumbnailer
        imagemagick
        imv
        libdbusmenu-gtk3
        mediainfo
        mpv
        pavucontrol
        playerctl
        alsa-utils

        # Archives / files / documents
        p7zip
        poppler
        unzip
        zathura

        # Screenshots / recording
        grim
        slurp
        swappy
        tesseract
        wf-recorder

        # Clipboard
        cliphist
        wl-clipboard

        # Wayland input
        wtype
        ydotool

        # Theming / fonts
        nerd-fonts.monaspace
        adw-gtk3
        capitaine-cursors
        bibata-cursors
        geist-font

        # Apps
        bitwarden-desktop
        obsidian
        onlyoffice-desktopeditors
        pandoc
        haskellPackages.pandoc-crossref
        koala-clash
        ayugram-desktop
        myBottles

        # Misc
        libnotify
        libqalculate
        translate-shell
        wlsunset

        # fonts
        corefonts
      ];
    };
}
