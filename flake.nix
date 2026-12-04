{
  description = "Flake for Huge Gull";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    let
      info = builtins.fromTOML (builtins.readFile ./hugegull/info.toml);
    in
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        python = pkgs.python3;
        pythonPackages = python.pkgs;

        rubyEnv = pkgs.ruby.withPackages (ps: [
          ps.git
        ]);

        runtimeBins = [
          pkgs.ffmpeg
          pkgs.yt-dlp
          pkgs.mpv
        ] ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [
          pkgs.libnotify
          pkgs.xdg-utils
        ];

        app = pythonPackages.buildPythonApplication {
          pname = info.name;
          version = info.version;
          src = ./.;
          pyproject = true;

          build-system = [
            pythonPackages.setuptools
          ];

          dependencies = with pythonPackages; [
            setuptools
            webrtcvad
            tkinter
          ];

          nativeBuildInputs = pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [
            pkgs.copyDesktopItems
          ];

          postPatch = ''
            # Replace PyPI wheel package name with nixpkgs' webrtcvad
            sed -i 's/webrtcvad-wheels/webrtcvad/g' requirements.txt
            sed -i 's/webrtcvad_wheels/webrtcvad/g' requirements.txt
          '';

          makeWrapperArgs = [
            "--suffix"
            "PATH"
            ":"
            (pkgs.lib.makeBinPath runtimeBins)
          ];

          postInstall = pkgs.lib.optionalString pkgs.stdenv.hostPlatform.isLinux ''
            install -Dm644 hugegull/icon.png $out/share/icons/hicolor/256x256/apps/${info.name}.png
          '';

          desktopItems = pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [
            (pkgs.makeDesktopItem {
              name = info.name;
              exec = "${info.name} --gui";
              icon = info.name;
              desktopName = info.full_name;
              comment = "Grab random sections from videos and stitch them together";
              categories = [ "AudioVideo" "Video" "Utility" ];
              startupWMClass = info.name;
              terminal = false;
            })
          ];

          meta = with pkgs.lib; {
            description = "Grab random sections from video streams and local files and stitch them together";
            license = licenses.gpl3Plus;
            mainProgram = info.name;
          };
        };
      in
      {
        packages.default = app;
        apps.default = flake-utils.lib.mkApp { drv = app; };

        devShells.default = pkgs.mkShell {
          packages = [
            (python.withPackages (ps: [
              ps.setuptools
              ps.webrtcvad
              ps.tkinter
            ]))
            rubyEnv
            pkgs.ruff
            pkgs.mypy
          ] ++ runtimeBins;
        };
      }
    );
}
