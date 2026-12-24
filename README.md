# kirocrew-flake

An **unofficial** Nix flake that repackages the official [Kiro Crew](https://github.com/kirodotdev/kirocrew) AppImage. Supports `x86_64-linux` only.

```sh
nix run github:gekiowo/kirocrew-flake
```

To use it as a flake input:

```nix
kirocrew = {
  url = "github:gekiowo/kirocrew-flake";
  inputs.nixpkgs.follows = "nixpkgs";
};
# Package: kirocrew.packages.x86_64-linux.default
```

## CLI

The package also provides the bundled `kirocrew` CLI:

```sh
nix shell github:gekiowo/kirocrew-flake -c kirocrew --version
```

`kirocrew restart` stops a running gateway but cannot start it again, because each command runs in its own FHS sandbox and cannot see the other's processes. Run `kirocrew stop` first, then `kirocrew restart`.

## Updates

A GitHub Actions workflow checks for a new stable upstream release every day. When there is one, it updates the flake, builds it, runs a launch test (`test.sh`), and pushes to `main` only if everything passes.

The test does not cover anything that requires signing in. The app's built-in updater is disabled, so update through Nix instead.

## Telemetry

Upstream enables anonymous usage reporting by default. Set `DO_NOT_TRACK=1` to turn it off.
