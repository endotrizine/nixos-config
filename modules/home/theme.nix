# Единственное место, где выбираются общая цветовая схема и шрифты.
# Для переключения между темами поменяй только это значение: "gruvbox" или "catppuccin".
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
            # Намеренно один и тот же моноширинный шрифт для UI и редакторов.
            monospace = monaspice;
            sansSerif = monaspice;
            serif = monaspice;
            # Сохраняем исходный размер Ghostty и Kitty (оба 11 pt).
            sizes.terminal = 11;
            # Emoji оставляем отдельным fallback-шрифтом, чтобы символы emoji
            # не терялись из-за отсутствия их в Monaspice.
            emoji = {
              package = pkgs.noto-fonts-color-emoji;
              name = "Noto Color Emoji";
            };
          };

        targets.grub.enable = true;
        # Stylix currently writes removed services.kmscon options in nixpkgs.
        # This system does not use kmscon, so leave that target disabled.
        targets.kmscon.enable = false;
        # Preserve the hosts' existing nixos-bgrt Plymouth splash instead of
        # letting Stylix replace boot.plymouth.theme with "stylix".
        targets.plymouth.enable = false;
      };

      # Официальный catppuccin/nix остаётся импортированным, но выключен.
      # Переключатель выше использует Catppuccin Base16 через Stylix,
      # поэтому второй theme engine не запускается и не конфликтует с ним.
      catppuccin.enable = false;

      # Справка: настройки официального catppuccin/nix (не включать вместе со Stylix).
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

      # Не подключаем отдельный Gruvbox GTK-пакет: он удалён из закреплённого
      # nixpkgs вместе с gtk-engine-murrine. Stylix использует adw-gtk3 и
      # генерирует GTK CSS из той же Base16-палитры Gruvbox/Catppuccin.
      stylix.targets = {
        gtk.enable = true;
        # Keep Qt's native file dialogs on xdg-desktop-portal while qtct
        # provides the Gruvbox palette and Monaspice font to Qt applications.
        qt.standardDialogs = "xdgdesktopportal";
        # В системе используется Fuzzel, не Rofi. Не генерировать для Rofi
        # настройки programs.rofi.settings, для которых нет HM-модуля.
        rofi.enable = false;
        btop.enable = true;
        fuzzel.enable = true;
        ghostty.enable = true;
        kitty.enable = true;
        # AstroNvim выбирает тему через системную переменную из блока NixOS выше.
        neovim.enable = false;
        starship.enable = true;
      };

      # Семантические имена, используемые форматами prompt, берутся из той же
      # Base16-палитры, что и терминалы/Neovim.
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

      # Noctalia имеет собственные встроенные палитры Gruvbox и Catppuccin.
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

      # Официальная конфигурация Catppuccin для Home Manager.
      # Оставлена закомментированной: сейчас тему раздаёт Stylix, поэтому
      # одновременно включать эти опции нельзя.
      # catppuccin.enable = true;
      # catppuccin.flavor = "mocha";
      # catppuccin.accent = "lavender";
      # catppuccin.gtk.enable = true;
      # catppuccin.qutebrowser.enable = true;
      # catppuccin.qutebrowser.flavor = "mocha";
    };
}
