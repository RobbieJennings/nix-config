# Robbie's NixOS Configuration



![](docs/images/logo.png)

 A dendritic nix configuration to define immutable desktop and homelab systems with one click installation using flake-parts.



## 🚀 Features

### Core:

- 🔒 [Secrets](https://github.com/Mic92/sops-nix)
- 💾 [Impermanence](https://github.com/nix-community/impermanence)
- 💽 [Disko](https://github.com/nix-community/disko)
- 🪝 [Git-hooks](https://github.com/cachix/git-hooks.nix)
- 🔃 [Automatic updates](https://github.com/DeterminateSystems/update-flake-lock)
- 🧹 Garbage collection
- 📚 Documentation generation

### Desktop

- 🔒 [LUKS disk encryption](https://en.wikipedia.org/wiki/Linux_Unified_Key_Setup)
- 🪧 [Plymouth boot screen](https://www.freedesktop.org/wiki/Software/Plymouth)
- 📦 [Flatpak installation](https://github.com/gmodena/nix-flatpak)
- 🖥️ [KDE Plasma management](https://github.com/nix-community/plasma-manager)
- 🖥️ [Cosmic Desktop management](https://github.com/HeitorAugustoLN/cosmic-manager)
- 🖌️ [Stylix Theming](https://github.com/nix-community/stylix)
- 🗄️ [Restic backup](https://restic.net)
- 🧰 Development tools
- 🔍 Web browsers
- 📷 Photo scanning/editing tools
- 🎮 Game launchers
- ⚙️ Utilities

### Server

- 🌐 [K3S](https://k3s.io)
- ☸️ [Helm](https://helm.sh)
- 🪪 [Cert-Manager](https://cert-manager.io)
- ⚖️ [MetalLB](https://metallb.io)
- 🗃️ [Longhorn](https://longhorn.io)
- 📦 [Garage](https://garagehq.deuxfleurs.fr)
- 🛢️ [CloudnativePG](https://cloudnative-pg.io)
- ⛽ [Valkey](https://valkey.io)
- 🐦 [Netbird](https://netbird.io/)
- 🏠 [Homepage](https://gethomepage.dev)
- 🔐 [Vaultwarden](https://vaultwarden.com)
- 🛡️ [AdGuard Home](https://adguard.com/en/adguard-home/overview.html)
- 📊 [Grafana](https://grafana.com)
- 🪣 [Forgejo](https://forgejo.org)
- ☁️ [Nextcloud](https://nextcloud.com)
- 📷 [Immich](https://immich.app)
- 🔖 [Linkwarken](https://linkwarden.app)
- 📰 [FreshRSS](https://freshrss.org)
- 📼 [Jellyfin](https://jellyfin.org)
- 📖 [Calibre-Web-Automated](https://github.com/crocodilestick/calibre-web-automated)
- 🎧 [Audiobookshelf](https://audiobookshelf.org)
- 🏴‍☠️ [Servarr](https://wiki.servarr.com)
- 📚 [Shelfmark](https://github.com/calibrain/shelfmark)

## 📑 Documentation

[NixOS docs](https://www.robbiejennings.com/docs/nixos/01-introduction)  
[Kubernetes docs](https://www.robbiejennings.com/docs/kubernetes/01-introduction)

## 🛠️ Usage

### Installation

```bash
# Provision disks
sudo nix run --experimental-features "nix-command flakes" github:nix-community/disko/latest -- --mode destroy,format,mount --flake github:robbiejennings/nix-config#<system>
```

```bash
# Install NixOS
sudo nixos-install --flake github:robbiejennings/nix-config#<system>
```

### Enabling Secrets

Encrypted secrets can be included using sops-nix. This requires the installed system have the necessary SSH keys as defined in `.sops.yaml` located in `/root/.ssh/` for system level secrets and `/home/<username>/.ssh/` for user level secrets.

These secrets can then be edited by generating age keys using `sudo just generate-root-age` or `just generate-user-age`. Each host or user has a single secret file located in the `secrets/` directory of this project. Once these keys are generated secret files can be decrypted using `just edit-secret <filename>`.

With SSH keys and secrets in place, setting `secrets.enable=true` in a configuration will load decrypted secrets on installation whose filepaths are then consumed by various modules in this project.

### Enabling Impermanence

Setting `impermanence.enable = true` in a system configuration will cause the deletion of all files outside the nix store at boot time to ensure a clean environment on every startup. To persist files between boots add their paths to the persistence config option.

### Adding Git Hooks

To add git hooks to your development environment run `just hooks` to enter the default development shell for this project which will automatically add formatting and static code analysis checks. Once hooks are installed, the nix shell will be closed automatically.

### Generating Options Documentation

To generate markdown documentation of all nixos and home-manager module options in this project run `just docs`. This will output `home-manager-options.md` and `nixos-options.md` into the `docs/` directory.

## 📜 References

[flake-parts](https://flake.parts)

[dendritic pattern](https://github.com/mightyiam/dendritic)

[dendritic pattern additional documentation](https://github.com/Doc-Steve/dendritic-design-with-flake-parts/wiki/Dendritic_Aspects)

[defining k3s in pure nix](https://github.com/rorosen/k3s-nix/tree/main)
