{ pkgs, ... }:

# sudo -A პაროლს GUI ფანჯრით ითხოვს (მაგ. Claude Code-იდან rebuild-ისთვის).
# პაროლი პირდაპირ sudo-ს გადაეცემა, ტერმინალში/გამოძახებელ პროგრამაში არ ჩანს.
# სათაურში ჩანს ბრძანება, რომელიც პაროლს ითხოვს.
# მხოლოდ GUI ჰოსტებზე (laptop, delltc) — WSL-ზე არ შედის.
let
  askpass = pkgs.writeShellScript "sudo-askpass" ''
    cmd=$(${pkgs.procps}/bin/ps -o args= -p "$PPID" | ${pkgs.coreutils}/bin/cut -c1-80)
    exec ${pkgs.zenity}/bin/zenity --password --title="sudo: $cmd"
  '';
in
{
  environment.sessionVariables.SUDO_ASKPASS = "${askpass}";
}
