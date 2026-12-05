# nixpkgs' OBS plugins that are available on aarch64-darwin: as they are
# (plain), and with the warnings that are errors as warnings again (lenient).
{ nixpkgs }:
let
  pkgs = import nixpkgs {
    system = "aarch64-darwin";
    config.allowUnfree = true;
  };
  inherit (pkgs) lib;
  isDrv = v: (builtins.tryEval (lib.isDerivation v)).value or false;
  evaluates = p: (builtins.tryEval (builtins.seq p.drvPath true)).success;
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
  plain = lib.filterAttrs (n: evaluates) (lib.filterAttrs (n: isDrv) pkgs.obs-studio-plugins);
in
{
  inherit plain;
  # OBS with those of them that built.
  wrapped = { names }: pkgs.wrapOBS { plugins = map (name: plain.${name}) names; };
  lenient = lib.filterAttrs (n: evaluates) (lib.mapAttrs (n: lenient) plain);
}
