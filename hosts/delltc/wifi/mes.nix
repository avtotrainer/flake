{ config, lib, ... }:

# MES — WPA2-Enterprise (PEAP/MSCHAPv2) ქსელი.
#
# პაროლი repo-ში არ ინახება. ის არის root-only ფაილში, რომელიც ხელით იქმნება:
#   sudo install -d -m 700 /etc/nixos/secrets
#   sudo install -m 600 /dev/null /etc/nixos/secrets/mes.env
#   sudoedit /etc/nixos/secrets/mes.env      # შიგთავსი: MES_PASS='პაროლი'
#
# ტიპური შეცდომა: keyfile-ში password=@/path — NetworkManager ამას ფაილად
# არ კითხულობს, პაროლი იქნება სიტყვასიტყვით "@/path". სწორი გზა ქვემოთაა:
# ensureProfiles + environmentFiles, სადაც $MES_PASS ჩაისმება activation-ისას.

{
  networking.networkmanager = {
    enable = true;

    ensureProfiles = {
      environmentFiles = [ "/etc/nixos/secrets/mes.env" ];

      profiles.MES = {
        connection = {
          id = "MES";
          type = "wifi";
          autoconnect = true;
        };
        wifi = {
          ssid = "MES";
          mode = "infrastructure";
        };
        wifi-security.key-mgmt = "wpa-eap";
        "802-1x" = {
          eap = "peap";
          identity = "apangani@emis.ge";
          password = "$MES_PASS";
          phase2-auth = "mschapv2";
        };
        ipv4.method = "auto";
        ipv6.method = "auto";
      };
    };
  };
}
