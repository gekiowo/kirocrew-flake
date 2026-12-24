{
  description = "Kiro Crew (公式 AppImage を再パッケージした非公式 flake)";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      pname = "kirocrew-desktop";
      version = "0.16.1";
      contents = pkgs.appimageTools.extract {
        inherit pname version;
        src = pkgs.fetchurl {
          url = "https://github.com/kirodotdev/kirocrew/releases/download/v${version}/KiroCrew-${version}-x86_64.AppImage";
          sha256 = "be6bea5b31ade7547a6953a30745cfbc018aca865e8b5f16ed71f67a5e0f5be5";
        };
        # store は書き換えられないので、上流が用意しているマーカーで自己更新を止める
        postExtract = ''
          echo '{"managedBy":"Nix"}' > $out/resources/EXTERNALLY-MANAGED
        '';
      };
      desktop = pkgs.appimageTools.wrapAppImage {
        inherit pname version;
        src = contents;
        # lsof と /bin/ps が無いとゲートウェイを自分のものと判定できず、サインインに失敗する
        extraPkgs = pkgs: [ pkgs.lsof pkgs.procps ];
        extraInstallCommands = ''
          install -Dm444 ${contents}/kirocrew-desktop.desktop -t $out/share/applications
          substituteInPlace $out/share/applications/kirocrew-desktop.desktop \
            --replace-fail 'Exec=AppRun' 'Exec=kirocrew-desktop'
          cp -r ${contents}/usr/share/icons $out/share/
          ln -s ${cli}/bin/kirocrew $out/bin/kirocrew
        '';
        meta = {
          description = "Persistent AI agent workspace for development work";
          homepage = "https://github.com/kirodotdev/kirocrew";
          license = pkgs.lib.licenses.asl20;
          mainProgram = "kirocrew-desktop";
          platforms = [ system ];
          sourceProvenance = [ pkgs.lib.sourceTypes.binaryNativeCode ];
        };
      };
      # desktop と同じ FHS 環境のまま、起動するものだけ同梱の CLI に差し替える
      cli = pkgs.buildFHSEnv (desktop.args // {
        executableName = "kirocrew";
        runScript = "${contents}/resources/backend-dist/kirocrew-backend/bin/kirocrew";
        extraInstallCommands = "";
      });
    in
    {
      packages.${system}.default = desktop;
    };
}
