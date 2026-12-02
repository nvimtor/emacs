{ pkgs, sources }:
let
  emacs = (pkgs.extend (import "${sources.emacs-overlay}/overlays")).emacs-git.override {
    withSQLite3 = true;
    withWebP = true;
    withNativeCompilation = true;
    withMailutils = true;
    withImageMagick = true;
    withTreeSitter = true;
  };
  revision = builtins.fromJSON (builtins.readFile "${sources.emacs-overlay}/repos/emacs/emacs-master.json");
in
emacs.overrideAttrs (_: {
  # Use the GitHub mirror with the overlay's pinned revision and tree hash.
  src = pkgs.fetchgit {
    url = "https://github.com/emacs-mirror/emacs.git";
    inherit (revision) rev sha256;
    fetchSubmodules = true;
  };
})
