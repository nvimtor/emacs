{ lib, pkgs, ... }:

let
  inherit (import ./default.nix { inherit (pkgs.stdenv.hostPlatform) system; }) emacs;
in
{
  home.packages = [ emacs ];
  fonts.fontconfig.enable = lib.mkDefault true;
}
