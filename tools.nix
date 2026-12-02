{ pkgs }:
with pkgs;
[
  git
  ripgrep
  fd
  coreutils-prefixed # init.el explicitly looks for gls, including GNU ls flags.
  gnugrep
  gnused
  findutils
  direnv
  figlet
  emacs-lsp-booster
  sops
  gnupg
  pass
  gh
  kubectl
  docker-client
  notmuch
  msmtp
  sbcl
  leiningen
  python3
  lua
  nixd
  nil
  pyright
  terraform-ls
]
