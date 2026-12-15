{
  description = "A flake for Rust development";

  outputs = {self, ...} @ args: let
    inputs = (import ./.tack) {overrides = args.tackOverrides or {};};
  in
    inputs.flake-utils.lib.eachDefaultSystem (system: let
      pkgs = import inputs.nixpkgs {
        inherit system;
      };
      craneLib = inputs.crane.mkLib pkgs;
      # Common derivation arguments used for all builds
      commonArgs = {
        src = craneLib.cleanCargoSource ./.;
        strictDeps = true;
        nativeBuildInputs = with pkgs; [
          pkg-config
          rustPlatform.bindgenHook
          libcosmicAppHook
        ];
        buildInputs = with pkgs; [
          glib
          libxkbcommon
          pipewire
          gst_all_1.gstreamer
          libgbm
        ];
        # https://crane.dev/faq/rebuilds-bindgen.html
        NIX_OUTPATH_USED_AS_RANDOM_SEED = "aaaaaaaaaa";
        # TODO: Use nixpkgs attrs to fix crane build
      };
      cargoArtifacts = craneLib.buildDepsOnly (commonArgs
        // {
          pname = "xdg-desktop-portal-cosmic-deps";
        });
      xdg-desktop-portal-cosmic-clippy = craneLib.cargoClippy (commonArgs
        // {
          inherit cargoArtifacts;
        });
      xdg-desktop-portal-cosmic = craneLib.buildPackage (commonArgs
        // {
          inherit cargoArtifacts;
        });
    in {
      packages.default = xdg-desktop-portal-cosmic;
      checks = {
        inherit xdg-desktop-portal-cosmic xdg-desktop-portal-cosmic-clippy;
      };
      devShells.default = craneLib.devShell {
        inputsFrom = [xdg-desktop-portal-cosmic];
      };
    });
}
