{ lib, pkgs }:

let
  inherit (pkgs) writeShellScriptBin symlinkJoin coreutils gawk procps iputils;

  # Commands referenced by lukesmithxyz/dwmblocks config.h.
  clockscript = writeShellScriptBin "sb-clock" ''
    exec ${coreutils}/bin/date "+%a %b %d  %H:%M"
  '';

  battery = writeShellScriptBin "sb-battery" ''
    for b in /sys/class/power_supply/BAT*; do
      [ -r "$b/capacity" ] || continue
      cap=$(${coreutils}/bin/cat "$b/capacity" 2>/dev/null) || continue
      state=$(${coreutils}/bin/cat "$b/status" 2>/dev/null)
      if [ "$state" = "Charging" ]; then
        printf 'BAT %s%% (chg)' "$cap"
      else
        printf 'BAT %s%%' "$cap"
      fi
      exit 0
    done
  '';

  volume = writeShellScriptBin "sb-volume" ''
    if command -v wpctl >/dev/null 2>&1; then
      wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null | ${gawk}/bin/awk '{printf "VOL %d%%", $2 * 100}'
    elif command -v pactl >/dev/null 2>&1; then
      pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null | ${gawk}/bin/awk 'NR==1 {printf "VOL %s", $5}'
    fi
  '';

  internet = writeShellScriptBin "sb-internet" ''
    if ${iputils}/bin/ping -c1 -W1 1.1.1.1 >/dev/null 2>&1; then
      printf 'NET'
    else
      printf 'OFF'
    fi
  '';

  nettraf = writeShellScriptBin "sb-nettraf" ''
    ${gawk}/bin/awk -F'[: ]+' 'NR>2 && $2 != "lo" {rx += $3; tx += $11} END {printf "%.1f/%.1f MB", rx/1048576, tx/1048576}' /proc/net/dev
  '';

  memory = writeShellScriptBin "sb-memory" ''
    ${procps}/bin/free -h | ${gawk}/bin/awk '/^Mem:/ {print "MEM " $3 "/" $2}'
  '';

  cpu = writeShellScriptBin "sb-cpu" ''
    ${gawk}/bin/awk '{printf "LOAD %s", $1}' /proc/loadavg
  '';

  # Luke's config.h also calls these blocks; keep them quiet unless configured.
  stub = name: writeShellScriptBin name "exit 0";

in
symlinkJoin {
  name = "dwmblocks-scripts";
  paths = [
    clockscript
    battery
    volume
    internet
    nettraf
    memory
    cpu
    (stub "sb-tasks")
    (stub "sb-pacpackages")
    (stub "sb-news")
    (stub "sb-torrent")
    (stub "sb-doppler")
    (stub "sb-forecast")
    (stub "sb-mailbox")
    (stub "sb-help-icon")
  ];
  meta = {
    description = "Status block scripts used by lukesmithxyz/dwmblocks";
    platforms = lib.platforms.linux;
  };
}
