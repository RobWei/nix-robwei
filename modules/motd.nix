{ lib, pkgs, ... }:
let
  # Wird einmalig beim Bauen erzeugt
  banner = pkgs.runCommand "motd-banner" { } ''
    ${pkgs.figlet}/bin/figlet -f slant "RobWei" > $out
  '';

  motd = pkgs.writeShellScript "motd" ''
    export PATH=${lib.makeBinPath (with pkgs; [ procps iproute2 gawk coreutils ])}

    src() {
      ip "$1" route get "$2" 2>/dev/null |
        awk '{ for (i = 1; i < NF; i++) if ($i == "src") { print $(i+1); exit } }'
    }
    row() { printf ' %-12s: %s\n' "$1" "$2"; }

    . /etc/os-release
    resolv=/run/systemd/resolve/resolv.conf
    [ -r "$resolv" ] || resolv=/etc/resolv.conf

    echo
    cat ${banner}
    row "OS"          "$PRETTY_NAME"
    row "Hostname"    "$(uname -n)"
    row "IP address"  "$(src -4 1.1.1.1) / $(src -6 2606:4700:4700::1111)"
    row "DNS"         "$(awk '/^nameserver/ { printf "%s ", $2 }' "$resolv")"
    row "Gateway"     "$(ip -4 route show default | awk '{ print $3; exit }')"
    row "System type" "$(uname -sm)"
    row "Kernel"      "$(uname -r)"
    row "Uptime"      "$(uptime -p)"
    echo
  '';
in
{
  # Nur bei interaktiven SSH-Logins, nicht bei scp oder Deployments
  programs.bash.loginShellInit = ''
    if [[ $- == *i* && -n "$SSH_CONNECTION" ]]; then
      ${motd}
    fi
  '';
}
