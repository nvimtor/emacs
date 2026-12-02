# Emacs

This repository contains a standalone Emacs configuration for Linux. Its pinned Nix build includes the Emacs Git snapshot, Twist packages, the native Ghostel module, tree-sitter grammars, fonts, and the command-line tools used by the configuration.

## Install with Home Manager on RHEL

Standalone Home Manager requires a working Nix installation that your account can use. If your account cannot create or write to `/nix` and there is no Nix daemon available to you, `nix-user-chroot` is an option when the host allows unprivileged user namespaces. With that setup, run Home Manager and Emacs inside the `nix-user-chroot` shell. [Home Manager installation](https://nix-community.github.io/home-manager/installation/standalone.html) · [Nix without root permissions](https://wiki.nixos.org/wiki/Nix_Installation_Guide#Installing_without_root_permissions)

Add the module to your existing `home.nix`, adjusting the path to match your checkout.

```nix
{
  imports = [ /home/your-user/emacs/home-manager.nix ];
}
```

For a flake-based Home Manager configuration, include this repository in the flake's source or as a local path input and import the module from there.

```sh
home-manager switch
emacs -nw
```

Home Manager installs Emacs and configures font discovery in your user profile.

To start a named daemon, run the following commands.

```sh
emacs --daemon=standalone-emacs
emacsclient -s standalone-emacs -t
```

## Build directly

```sh
nix-build . -A emacs
./result/bin/emacs -nw
```

## Configuration and state

Edit `init.el` or `early-init.el`, then rebuild and restart Emacs. Dependency pins live in `npins/sources.json`.

Emacs writes its caches and session files to `$XDG_STATE_HOME/emacs` or `~/.local/state/emacs` by default. It reuses the configured Org and backup paths under `~/.emacs.d.local` and loads `~/.emacs.d.local/init.local.el` if present. To show a custom image in Magit, place it at `~/.emacs.d.local/caterpillar.webp`.
