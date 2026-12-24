#!/usr/bin/env bash
# 仮想ディスプレイで起動し、ゲートウェイを自分のものと判定できる所まで確認する
# （lsof / ps が欠けるとビルドは通るのにここで失敗する）
set -euo pipefail
cd "$(dirname "$0")"

if [[ ${1:-} != --inner ]]; then
  nix build .
  # PID namespace を分けて、終了時に子プロセスを残さない
  exec nix shell --inputs-from . nixpkgs#xvfb-run nixpkgs#curl -c \
    unshare --user --map-current-user --pid --fork --kill-child --mount-proc \
    xvfb-run -a "$BASH" ./test.sh --inner
fi

if curl -s -o /dev/null http://localhost:5476/; then
  echo "ポート 5476 が使用中。Kiro Crew を終了してから実行してね" >&2
  exit 1
fi

HOME=$(mktemp -d)
export HOME XDG_RUNTIME_DIR=$HOME/run XDG_SESSION_TYPE=x11 DO_NOT_TRACK=1
unset WAYLAND_DISPLAY XDG_CONFIG_HOME XDG_DATA_HOME XDG_CACHE_HOME XDG_STATE_HOME SSH_AUTH_SOCK NIXOS_OZONE_WL
# 本物のデスクトップの D-Bus には繋がせない
export DBUS_SESSION_BUS_ADDRESS=unix:path=/nonexistent
mkdir -m 700 "$XDG_RUNTIME_DIR"
trap 'rm -rf "$HOME" 2>/dev/null || true' EXIT

# 上流が CLI の置き場所を変えてもビルドは通るので、ここで動かして確かめる
./result/bin/kirocrew --version

log=$HOME/.config/kirocrew-desktop/logs/gateway-launch.log
./result/bin/kirocrew-desktop --ozone-platform=x11 > "$HOME/app.log" 2>&1 &

for _ in $(seq 90); do
  if grep -q 'port-owner: :5476 held by local KiroCrew' "$log" 2>/dev/null; then
    echo "OK: 起動とポート所有者の判定に成功"
    exit 0
  fi
  sleep 1
done

echo "NG: 90 秒以内にポート所有者を判定できなかった" >&2
tail -n 50 "$HOME/app.log" "$log" >&2 || true
exit 1
