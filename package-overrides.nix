{ pkgs }:
_: prev:
{
  magit = prev.magit.overrideAttrs (old: { buildInputs = old.buildInputs ++ [ pkgs.git ]; });
  magit-prime = prev.magit-prime.overrideAttrs (old: { buildInputs = old.buildInputs ++ [ pkgs.git ]; });
  magit-todos = prev.magit-todos.overrideAttrs (old: { buildInputs = old.buildInputs ++ [ pkgs.git ]; });
  # Keep the original Lisp package build behavior.
  all-the-icons = prev.all-the-icons.overrideAttrs (_: {
    preBuild = ''
      for i in data/data-*.el; do
        sed -i -e "1i ;;; -*- lexical-binding: t; -*-" "$i"
      done
    '';
  });
  lsp-mode = prev.lsp-mode.overrideAttrs (_: {
    preBuild = ''export LSP_USE_PLISTS=true'';
  });
  persist = prev.persist.overrideAttrs (_: { outputs = [ "out" ]; });
}
