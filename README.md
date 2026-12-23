# kirocrew-flake

[Kiro Crew](https://github.com/kirodotdev/kirocrew) の公式 AppImage を再パッケージした**非公式** flake（x86_64-linux のみ）。

```sh
nix run github:gekiowo/kirocrew-flake
```

flake input として使う場合:

```nix
kirocrew = {
  url = "github:gekiowo/kirocrew-flake";
  inputs.nixpkgs.follows = "nixpkgs";
};
# パッケージ: kirocrew.packages.x86_64-linux.default
```

## 更新

GitHub Actions が毎日上流の安定版を確認し、新しい版があればビルドと起動テスト（`test.sh`）を通してから main に push する。
サインイン後の動作はテストしていない。アプリ内の自己更新は無効。

匿名の利用状況送信は上流のデフォルトで有効。止めるには `DO_NOT_TRACK=1` を設定する。
