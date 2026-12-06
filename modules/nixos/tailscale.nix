{ ... }:

{
  services.tailscale = {
    enable = true;
    openFirewall = true;
  };

  # tailscaled ელოდება network-online.target-ს, რის გამოც ჩატვირთვა ~14 წმ
  # ჩერდებოდა Wi-Fi-ის დაკავშირებამდე. Tailscale ქსელის ცვლილებებს თავად ადევნებს
  # თვალს, ამიტომ ეს ლოდინი საჭირო არ არის.
  systemd.services.NetworkManager-wait-online.enable = false;
}
