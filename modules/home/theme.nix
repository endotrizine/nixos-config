{ ... }:
let
  theme = "gruvbox";
  # theme = "catppuccin"; # Catppuccin через Base16 + Stylix, без второго theme engine.
in
{
  flake.modules.nixos.common =
    { pkgs, ... }:
    {
      environment.sessionVariables.ENDOTRIZINE_THEME = theme;

      stylix = {
        enable = true;
        autoEnable = true;
        polarity = "dark";
        base16Scheme =
          if theme == "gruvbox" then
            "${pkgs.base16-schemes}/share/themes/gruvbox-dark-medium.yaml"
          else
            "${pkgs.base16-schemes}/share/themes/catppuccin-mocha.yaml";

        fonts =
          let
            monaspice = {
              package = pkgs.nerd-fonts.monaspace;
              name = "MonaspiceNe Nerd Font Mono";
            };
          in
          {
            monospace = monaspice;
            sansSerif = monaspice;
            serif = monaspice;
            sizes.terminal = 11;
            emoji = {
              package = pkgs.noto-fonts-color-emoji;
              name = "Noto Color Emoji";
            };
          };

        targets.grub.enable = true;
        targets.kmscon.enable = false;
        targets.plymouth.enable = false;
      };

      catppuccin.enable = false;

      # catppuccin.enable = true;
      # catppuccin.flavor = "mocha";
      # catppuccin.accent = "lavender";
      # catppuccin.grub.enable = true;
      # catppuccin.grub.flavor = "mocha";
    };

  flake.modules.homeManager.common =
    { pkgs, config, ... }:
    {
      catppuccin.enable = false;

      gtk.enable = true;

      stylix.targets = {
        gtk.enable = true;
        qt.standardDialogs = "xdgdesktopportal";
        rofi.enable = false;
        btop.enable = true;
        fuzzel.enable = true;
        ghostty.enable = true;
        kitty.enable = true;
        neovim.enable = false;
        starship.enable = true;
      };

      programs.starship.settings = {
        palette = "base16";
        palettes.base16 = with config.lib.stylix.colors.withHashtag; {
          accent = base0D;
          success = base0B;
          warning = base0A;
          error = base08;
          info = base0C;
          muted = base04;
          fg = base05;
          bg = base00;
        };
      };

      xdg.configFile."noctalia/theme.toml".text = ''
        [theme]
        mode = "dark"
        source = "builtin"
        builtin = "${if theme == "gruvbox" then "Gruvbox" else "Catppuccin"}"

        [shell]
        font_family = "MonaspiceNe Nerd Font Mono"
      '';

      home.pointerCursor = {
        gtk.enable = true;
        x11.enable = true;
        name = "Bibata-Modern-Classic";
        package = pkgs.bibata-cursors;
        size = 24;
      };

      # catppuccin.enable = true;
      # catppuccin.flavor = "mocha";
      # catppuccin.accent = "lavender";
      # catppuccin.gtk.enable = true;
      # catppuccin.qutebrowser.enable = true;
      # catppuccin.qutebrowser.flavor = "mocha";
    };
}
