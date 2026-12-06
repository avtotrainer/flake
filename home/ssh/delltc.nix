{ lib, osConfig, ... }:

let
  isLaptop = osConfig.networking.hostName == "laptop";
in
{
  programs.ssh = lib.mkIf isLaptop {
    enable = true;

    # HM-ის ძველი ნაგულისხმევი მნიშვნელობები გამორთულია;
    # საჭირო პარამეტრები ცხადად წერია settings."*"-ში
    enableDefaultConfig = false;

    # settings — OpenSSH-ის დირექტივების ორიგინალი სახელებით
    settings = {
      "delltc-ts" = {
        HostName = "100.115.119.72";
        User = "avto";
        IdentityFile = "~/.ssh/id_ed25519_din_recovery";
        IdentitiesOnly = true;
        PreferredAuthentications = "publickey";
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
      };

      "delltc-lan" = {
        HostName = "192.168.0.203";
        User = "avto";
        IdentityFile = "~/.ssh/id_ed25519_din_recovery";
        IdentitiesOnly = true;
      };

      "inu" = {
        HostName = "130.61.116.60"; # რეალური IP მისამართი
        User = "ubuntu";
        IdentityFile = "~/.ssh/id_rsa"; # თქვენი SSH Key-ს მისამართი
      };

      "*" = {
        ServerAliveInterval = 30;
        ServerAliveCountMax = 3;
      };
    };
  };
}
