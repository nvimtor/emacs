{ system ? builtins.currentSystem }:

let
  sources = import ./npins;
  pkgs = import sources.nixpkgs {
    inherit system;
    config = { };
    overlays = [ ];
  };
  inherit (pkgs) lib;
  helpers = (import "${sources.elisp-helpers}/flake.nix").outputs {
    fromElisp = sources.fromElisp;
  };
  twist = import "${sources."twist.nix"}/lib" { elisp-helpers = helpers; };
  emacsPackage = import ./package.nix { inherit pkgs sources; };
  ghostel = pkgs.callPackage ./ghostel {
    source = sources.ghostel;
    emacs = emacsPackage;
  };
  tools = import ./tools.nix { inherit pkgs; };
  recipes = sources.melpa + "/recipes";

  # Override every known recipe, not just direct dependencies. An unpinned
  # transitive dependency must fail rather than silently fetch a moving HEAD.
  recipeNames = lib.unique (
    builtins.attrNames (builtins.readDir recipes)
    ++ builtins.attrNames (builtins.readDir ./recipes)
  );
  pinnedSources = lib.genAttrs recipeNames (name: _: _: {
    src = sources.${name} or (throw "Emacs package '${name}' needs a pin in npins.");
  });
  dependencyOverrides = import ./input-overrides.nix { inherit lib; };
  sourceOverrides = {
    subed = _: _: { src = sources.subed + "/subed"; };
    aio = _: _: { files = { "aio.el" = "aio.el"; }; };
    all-the-icons = _: _: {
      files = {
        "all-the-icons.el" = "all-the-icons.el";
        "all-the-icons-faces.el" = "all-the-icons-faces.el";
        "data" = "data";
      };
    };
  };
  inputOverrides = lib.mapAttrs (name: pinned: self: prev:
    let
      a = pinned self prev;
      b = (dependencyOverrides.${name} or (_: _: { })) self (prev // a);
      c = (sourceOverrides.${name} or (_: _: { })) self (prev // a // b);
    in a // b // c
  ) pinnedSources;

  grammars = emacsPackage.pkgs.treesit-grammars.with-grammars (_: pkgs.tree-sitter.allGrammars);
  environment = twist.makeEnv {
    inherit pkgs emacsPackage inputOverrides;
    # npins supplies all sources; no twist flake.lock is needed here.
    lockDir = ./npins;
    initFiles = [ ./init.el ./agent-shell-prose-mode.el ];
    initParser = twist.parseUsePackages { inherit lib; } { };
    initialLibraries = (import "${sources.emacs-builtins}/generated/emacs-snapshot.nix").libraries;
    registries = [
      { type = "melpa"; path = ./recipes; }
      { type = "melpa"; path = recipes; }
    ];
    extraPackages = [ ];
    exportManifest = true;
    nativeCompileAheadDefault = true;
    extraSiteStartElisp = ''
      (add-to-list 'treesit-extra-load-path "${grammars}/lib/")
      (add-to-list 'load-path "${ghostel}/lisp")
      (add-to-list 'load-path "${ghostel}/extensions/evil-ghostel")
      (defvar my/bundled-tool-path "${lib.makeBinPath tools}")
      (setq all-the-icons-fonts-subdirectory
            "${pkgs.emacs-all-the-icons-fonts}/share/fonts/all-the-icons/")
      (setq sops-executable "${lib.getExe pkgs.sops}")
    '';
  };
  emacsEnv = environment.overrideScope (_: prev: {
    elispPackages = prev.elispPackages.overrideScope (import ./package-overrides.nix { inherit pkgs; });
    executablePackages = tools;
  });
  fonts = pkgs.buildEnv {
    name = "emacs-fonts";
    paths = with pkgs; [
      rictydiminished-with-firacode
      nerd-fonts.arimo
      jetbrains-mono
      dejavu_fonts
      noto-fonts-color-emoji
      emacs-all-the-icons-fonts
    ];
    pathsToLink = [ "/share/fonts" ];
  };
in
assert lib.assertMsg pkgs.stdenv.hostPlatform.isLinux "This Emacs configuration targets Linux.";
{
  inherit emacsEnv emacsPackage ghostel fonts;
  emacs = pkgs.callPackage ./launcher.nix { inherit emacsEnv fonts; };
}
