#!/usr/bin/env bash
# 上流の最新安定版が手元より新しければ flake.nix の version / sha256 を書き換える
set -euo pipefail
cd "$(dirname "$0")"

current=$(sed -nE 's/^ *version = "(.*)";/\1/p' flake.nix)
read -r latest hash < <(gh api repos/kirodotdev/kirocrew/releases/latest --jq '
  (.tag_name | ltrimstr("v")) as $v
  | "\($v) \(.assets[] | select(.name == "KiroCrew-\($v)-x86_64.AppImage") | .digest | ltrimstr("sha256:"))"')

# API の値をそのまま Nix コードに埋め込むので形式を検証する
[[ $latest =~ ^[0-9]+(\.[0-9]+)+$ && $hash =~ ^[0-9a-f]{64}$ ]] || {
  echo "リリース情報が想定外: version='$latest' sha256='$hash'" >&2
  exit 1
}

# 古い系列のパッチ版が latest になってもダウングレードしない
if [[ $(printf '%s\n' "$current" "$latest" | sort -V | tail -1) == "$current" ]]; then
  echo "最新: $current"
  exit 0
fi

sed -i -E "s/^( *version = \").*(\";)/\1$latest\2/; s/^( *sha256 = \").*(\";)/\1$hash\2/" flake.nix
nix flake update
echo "更新: $current -> $latest"
