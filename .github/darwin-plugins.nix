# nixpkgs' OBS plugins whose dependencies exist on aarch64-darwin, with the
# platforms widened so that they build there.
{ nixpkgs }:
let
  pkgs = import nixpkgs {
    system = "aarch64-darwin";
    config.allowUnfree = true;
  };
  inherit (pkgs) lib;
  isDrv = v: (builtins.tryEval (lib.isDerivation v)).value or false;
  widen =
    p: p.overrideAttrs (o: { meta = (o.meta or { }) // { platforms = lib.platforms.all; }; });
  evaluates = p: (builtins.tryEval (builtins.seq p.drvPath true)).success;
in
lib.filterAttrs (n: evaluates) (
  lib.mapAttrs (n: widen) (lib.filterAttrs (n: isDrv) pkgs.obs-studio-plugins)
)
