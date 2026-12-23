{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-26.05";
    slop-detector.url = "github:jruz/slop-detector/435342887e851974d5269fef298d849f867a076d";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      nixpkgs,
      flake-utils,
      slop-detector,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        devShells.default = pkgs.mkShell {
          meta.license = pkgs.lib.licenses.eupl12;
          packages = with pkgs; [
            fd
            just
            nushell
            ripgrep
            slop-detector.packages.${system}.default
            swiftformat
            swiftlint
          ];

          shellHook = ''
            export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
            unset LD CC CXX SDKROOT NIX_LDFLAGS NIX_CC
            echo ""
            echo "  Development Shell"
            echo "  ─────────────────"
            echo "  nixpkgs      ${pkgs.lib.trivial.release}"
            echo "  swift        $(swift --version 2>&1 | head -n 1) (Xcode)"
            echo ""
          '';
        };
      }
    );
}
