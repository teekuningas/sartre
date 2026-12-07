{
  description = "Sartre";

  inputs = {
    flake-utils.url = "github:numtide/flake-utils";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        runtimeLibs = with pkgs; [
          SDL2
          SDL2_image
          SDL2_mixer
          SDL2_ttf
          glew
          libGL
          xorg.libX11
        ];
        audioDlopenLibs = with pkgs; [
          alsa-lib
          libpulseaudio
        ];
        sdlCpath = pkgs.lib.makeSearchPath "include/SDL2" [
          pkgs.SDL2.dev
          pkgs.SDL2_image
          pkgs.SDL2_mixer.dev
          pkgs.SDL2_ttf
        ];
        sartre = pkgs.stdenv.mkDerivation {
          pname = "sartre";
          version = "0.43";
          src = self;

          nativeBuildInputs = with pkgs; [
            makeWrapper
          ];

          buildInputs = runtimeLibs;

          buildPhase = ''
            runHook preBuild
            export CPATH="${sdlCpath}"
            make -j$NIX_BUILD_CORES main
            runHook postBuild
          '';

          installPhase = ''
            runHook preInstall
            mkdir -p "$out/bin" "$out/libexec" "$out/share/sartre"
            install -m 755 main "$out/libexec/sartre"
            cp -r data "$out/share/sartre/"
            makeWrapper "$out/libexec/sartre" "$out/bin/sartre" \
              --set SARTRE_DATA_PATH "$out/share/sartre/data" \
              --suffix LD_LIBRARY_PATH : "${pkgs.lib.makeLibraryPath audioDlopenLibs}"
            runHook postInstall
          '';

          meta = with pkgs.lib; {
            description = "Sartre";
            homepage = "https://sartre.suvannossa.fi/";
            platforms = platforms.linux;
            mainProgram = "sartre";
          };
        };
      in
      {
        formatter = pkgs.nixfmt;

        packages = {
          inherit sartre;
          default = sartre;
        };

        checks = {
          build = sartre;
        };

        devShells.default = pkgs.mkShell {
          packages = runtimeLibs ++ audioDlopenLibs ++ (with pkgs; [
            emscripten
            clang-tools
          ]);
          CPATH = sdlCpath;
          LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath (runtimeLibs ++ audioDlopenLibs);
        };
      }
    );
}
