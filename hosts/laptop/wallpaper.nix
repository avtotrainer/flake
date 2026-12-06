{ config, pkgs, lib, ... }:

{
  # საჭირო პაკეტები
  environment.systemPackages = with pkgs; [
    awww
    wget
    coreutils
  ];

  # awww-daemon — ფონის სერვერი; `awww img` მის გარეშე ვერ მუშაობს
  systemd.user.services.awww-daemon = {
    description = "awww wallpaper daemon";
    after = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    wantedBy = [ "graphical-session.target" ];

    serviceConfig = {
      ExecStart = "${pkgs.awww}/bin/awww-daemon";
      Restart = "on-failure";
    };
  };

  systemd.user.services.wallpaper-rotate = {
    description = "Hyprland wallpaper rotation (picsum)";
    after = [ "awww-daemon.service" ];
    requires = [ "awww-daemon.service" ];

    path = [ pkgs.wget pkgs.coreutils pkgs.awww ];

    # `script` და არა მრავალხაზოვანი ExecStart —
    # systemd ExecStart-ში ხაზებად გაყოფილ ბრჭყალებს ვერ კითხულობს
    script = ''
      set -u
      LOG="$HOME/.cache/hypr/wallpaper.log"
      mkdir -p "$HOME/.cache/hypr"

      echo "[$(date)] start" >> "$LOG"

      wget \
        --max-redirect=3 \
        -O /tmp/wall.jpg \
        "https://picsum.photos/1920/1080?random=$(date +%s)" >> "$LOG" 2>&1

      SIZE=$(stat -c%s /tmp/wall.jpg || echo 0)
      echo "[$(date)] size=$SIZE" >> "$LOG"

      if [ "$SIZE" -gt 50000 ]; then
        awww img /tmp/wall.jpg \
          --transition-type grow \
          --transition-step 60 >> "$LOG" 2>&1
        echo "[$(date)] applied" >> "$LOG"
      else
        echo "[$(date)] invalid image" >> "$LOG"
      fi
    '';

    serviceConfig.Type = "oneshot";
  };

  systemd.user.timers.wallpaper-rotate = {
    description = "Wallpaper rotation timer";
    wantedBy = [ "timers.target" ];

    timerConfig = {
      OnBootSec = "2min";
      OnUnitActiveSec = "3min"; # ⬅️ აქ ცვლი ინტერვალს
      Persistent = true;
    };
  };
}
