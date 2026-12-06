{ ... }:

# Lenovo IdeaPad — ხელით დამატებული ტექნიკის პარამეტრები.
# ცალკე ფაილშია, რადგან hardware.nix nixos-generate-config-ით გენერირდება
# და ხელახლა გაშვებისას გადაიწერება.
#
# ტიპური შეცდომა: ეს ხაზები საერთო modules/nixos/*-ში (მაგ. boot-silent.nix) —
# მაშინ IdeaPad-ის პარამეტრი delltc-ზეც ვრცელდება. ტექნიკა ჰოსტის ფაილშია.

{
  # Bluetooth: btusb ჩატვირთვა და ideapad_laptop-ის bluetooth გადამრთველი ჩართული
  boot.kernelModules = [ "btusb" ];
  boot.extraModprobeConfig = "options ideapad_laptop bluetooth=1";
}
