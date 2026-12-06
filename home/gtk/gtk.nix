{ config, pkgs, ... }:

# GTK თემა — nm-applet-ის დიალოგები, nm-connection-editor, blueman, thunar...
# Gruvbox Dark — იგივე პალიტრა, რაც alacritty-ში (NvChad base46 gruvbox, #282828 / #d5c4a1).

{
  gtk = {
    enable = true;

    theme = {
      name = "Gruvbox-Dark";
      package = pkgs.gruvbox-gtk-theme.override { colorVariants = [ "dark" ]; };
    };

    # შრიფტის ოჯახი alacritty-იდან (ერთი წყარო). ზომა GUI-სთვის ცალკეა:
    # ტერმინალის 14.25pt მენიუებსა და დიალოგებში ზედმეტად დიდია.
    font = {
      name = config.programs.alacritty.settings.font.normal.family;
      size = 11;
    };

    cursorTheme = {
      name = "Bibata-Modern-Ice";
      size = 24;
      package = pkgs.bibata-cursors;
    };

    # GTK4-ზე ძველი theme-hack (gtk.css ჩანაცვლება) აღარ გვინდა — მუქი რეჟიმი dconf-ით მოდის
    gtk4.theme = null;
  };

  # GTK4 / libadwaita აპები gtk-theme-ს არ კითხულობენ — მათთვის მუქი რეჟიმი dconf-ით
  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
}
