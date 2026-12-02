{ lib }:
let
  withDeps = names: _: prev: {
    packageRequires = prev.packageRequires // lib.genAttrs names (_: "0");
  };
in
{
  # Dependency metadata adjustments retained from dotfilesfr. These matter
  # for the pinned forks; do not replace their sources with upstream releases.
  cider = withDeps [ "queue" ];
  projectile = withDeps [ "consult" ];
  ejc-sql = withDeps [ "dash" "s" "clomacs" "company" "auto-complete" ];
  mwr = withDeps [ "golden-ratio" "hydra" ];
  gptel-prompts = withDeps [ "filenotify" "gptel" ];
}
