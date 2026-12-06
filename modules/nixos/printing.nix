{ config, pkgs, ... }:

{
  # CUPS — system printing service
  services.printing = {
    enable = true;

    browsed.enable = false;

    drivers = [
      pkgs.hplip
      pkgs.cups-filters
    ];
  };

  # Avahi — network printer discovery via mDNS/DNS-SD
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  # Firewall: 631 არ იხსნება — ქსელურ პრინტერზე ბეჭდვისას ლეპტოპი თავად უკავშირდება
  # პრინტერს. 631 მხოლოდ CUPS-ით პრინტერის სხვებისთვის გაზიარებას სჭირდება.

  # Declarative printer definition
  hardware.printers = {
    ensureDefaultPrinter = "HP_M102w";

    ensurePrinters = [
      {
        name = "HP_M102w";
        location = "Wi-Fi";
        deviceUri = "ipp://192.168.100.5/ipp/print";
        model = "everywhere";

        ppdOptions = {
          PageSize = "A4";
        };
      }
    ];
  };
}
