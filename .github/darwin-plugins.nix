# nixpkgs' OBS plugins whose dependencies exist on aarch64-darwin, with the
# platforms widened so that they build there: as they are (plain), and with
# the warnings that are errors as warnings again (lenient).
{ nixpkgs }:
let
  pkgs = import nixpkgs {
    system = "aarch64-darwin";
    config.allowUnfree = true;
  };
  inherit (pkgs) lib;
  isDrv = v: (builtins.tryEval (lib.isDerivation v)).value or false;
  evaluates = p: (builtins.tryEval (builtins.seq p.drvPath true)).success;
  widen =
    p: p.overrideAttrs (o: { meta = (o.meta or { }) // { platforms = lib.platforms.all; }; });
  lenient =
    p:
    p.overrideAttrs (
      o:
      {
        cmakeFlags = lib.toList (o.cmakeFlags or [ ]) ++ [ "-DCMAKE_COMPILE_WARNING_AS_ERROR=OFF" ];
      }
      // (
        if o ? NIX_CFLAGS_COMPILE then
          { NIX_CFLAGS_COMPILE = "${toString o.NIX_CFLAGS_COMPILE} -Wno-error"; }
        else
          {
            env = (o.env or { }) // {
              NIX_CFLAGS_COMPILE = "${o.env.NIX_CFLAGS_COMPILE or ""} -Wno-error";
            };
          }
      )
    );
  plain = lib.filterAttrs (n: evaluates) (
    lib.mapAttrs (n: widen) (lib.filterAttrs (n: isDrv) pkgs.obs-studio-plugins)
  );
in
{
  inherit plain;
  lenient = lib.filterAttrs (n: evaluates) (lib.mapAttrs (n: lenient) plain);
}
