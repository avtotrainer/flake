# modules/nixos/overlays.nix
# სისტემური overlay-ები. Home Manager იყენებს useGlobalPkgs = true-ს,
# ამიტომ overlay აქ (System Layer-ში) უნდა იყოს — HM-ის nixpkgs.overlays იგნორირდება.
{ inputs, ... }:

{
  nixpkgs.overlays = [
    # pkgs.claude-code → sadjow/claude-code-nix (ყოველთვის ახალი ვერსია)
    inputs.claude-code.overlays.default

    # blueman: tray ხატულაზე მარცხენა კლიკი → მენიუ (Escape-ით იხურება), არა blueman-manager.
    # upstream-ში ItemIsMenu = False ხისტადაა ჩაწერილი, ამიტომ waybar მარცხენა კლიკზე
    # Activate-ს იძახებს. True-ზე waybar მენიუს აჩვენებს, როგორც nm-applet-ზე.
    (final: prev: {
      blueman = prev.blueman.overrideAttrs (old: {
        postPatch = (old.postPatch or "") + ''
          substituteInPlace blueman/main/indicators/StatusNotifierItem.py \
            --replace-fail "ItemIsMenu = False" "ItemIsMenu = True"

          # Devices (blueman-manager): Escape-ით დახურვა, როგორც blueman-services-ს უკვე აქვს
          substituteInPlace blueman/main/Manager.py \
            --replace-fail '["<Ctrl>q", "<Ctrl>w"]' '["<Ctrl>q", "<Ctrl>w", "Escape"]'
        '';
      });
    })
  ];
}
