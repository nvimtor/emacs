{ stdenv, zig_0_17, emacs, source }:
let
  zig = zig_0_17;
  deps = zig.fetchDeps {
    pname = "ghostel";
    version = source.revision;
    src = source;
    fetchAll = true;
    hash = "sha256-3pDE8/KCzHR08VqAHJR6rdMOGARCyH0tc5UTOeCvs14=";
  };
in
stdenv.mkDerivation {
  pname = "ghostel";
  version = source.revision;
  src = source;
  nativeBuildInputs = [ zig ];
  env.EMACS_INCLUDE_DIR = "${emacs}/include";
  dontSetZigDefaultFlags = true;
  zigBuildFlags = [ "-Doptimize=ReleaseFast" "-Dcpu=baseline" ];
  postConfigure = ''
    cp -rLT ${deps} "$ZIG_GLOBAL_CACHE_DIR/p"
    chmod -R u+w "$ZIG_GLOBAL_CACHE_DIR/p"
  '';
  postInstall = ''
    cp -r lisp etc extensions "$out/"
    test -f "$out/ghostel-module${stdenv.hostPlatform.extensions.sharedLibrary}"
    test -f "$out/ghostel-module.version"
  '';
  passthru.zigDeps = deps;
}
