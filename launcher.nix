{ symlinkJoin, makeWrapper, emacsEnv, fonts }:

symlinkJoin {
  name = "emacs";
  paths = [ emacsEnv fonts ];
  nativeBuildInputs = [ makeWrapper ];
  meta.mainProgram = "emacs";

  postBuild = ''
    initDir="$out/share/emacs/config"
    mkdir -p "$initDir"
    cp ${./early-init.el} "$initDir/early-init.el"
    cp ${./init.el} "$initDir/init.el"
    cp ${./agent-shell-prose-mode.el} "$initDir/agent-shell-prose-mode.el"
    ln -s ${emacsEnv.emacsWrapper.elispManifestPath} "$initDir/twist-manifest.json"

    rm "$out/bin/emacs"
    makeWrapper "${emacsEnv}/bin/emacs" "$out/bin/emacs" \
      --add-flags "--init-directory=$initDir"
  '';
}
