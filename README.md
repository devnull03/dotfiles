# CachyOS dotfiles

The cachyos branch of devnull03/dotfiles uses chezmoi. It restores the live Debian WSL shell/editor/terminal setup and shared Windows preferences on an installed CachyOS system.

## Install

In the CachyOS installer, select Niri and Limine. Use only the prepared 128 GiB free space: 4096 MiB FAT32 mounted at /boot, then the remaining space as Btrfs mounted at /. Leave the existing Windows partitions unchanged.

After installing and rebooting into CachyOS:

    sudo pacman -S --needed git
    git clone --branch cachyos https://github.com/devnull03/dotfiles.git ~/Projects/dotfiles
    cd ~/Projects/dotfiles
    bash bootstrap.sh --full
    bash bootstrap.sh --full --apply

The first bootstrap command prints the plan. The second runs it. A private GitHub repo needs authentication when cloning; the USB includes a Git bundle so the first clone can also work without GitHub authentication. Open cachyos-setup/INSTALL.txt on the USB for that route.

Run the bootstrap as your normal user. It uses sudo when needed and refuses to run from the live installer or another distribution.

## Included

- zsh and Oh My Zsh with the Debian Jovial theme, autosuggestions, fast syntax highlighting, history plugin, vi bindings, fzf and zoxide.
- Native Linux tmux with Debian's Alt+A prefix, Catppuccin Mocha theme, pane titles and workmux dashboard binding. No psmux files are used.
- LazyVim configuration and its lockfile are tracked directly from ~/.config/nvim.
- lazygit, fastfetch, Neovim, Zed, Ghostty, Bun, uv and the development tools listed in packages/repo.txt.
- Git identity and Zed Shift+Enter binding from the shared Windows dotfiles. Ghostty uses JetBrainsMono Nerd Font and starts zsh.

The full preset also installs the optional package lists, enables the installed ASUS/Bluetooth/power services, selects zsh as the login shell and configures the Limine menu. AUR builds still show their normal review prompts.

Workmux is configured to launch Codex. Agent CLI installation/login, browser login, account passwords and SSH keys remain separate; no tokens or passwords are copied into this branch.

Fastfetch is available as a command; it is not run in every new terminal.

## Optional parts

Run bash bootstrap.sh --help for all flags.

| Flag | Action |
| --- | --- |
| --apply | Install the base packages and managed dotfiles |
| --extras | Add packages/optional-repo.txt |
| --aur | Install any additional packages in packages/aur.txt |
| --system | Start installed ASUS, Bluetooth, NetworkManager and power services |
| --boot-menu | Run limine-scan and set a ten-second menu |
| --login-shell | Set the current user's login shell to zsh |
| --full | Select all the optional parts above |

Waybar is installed by --extras, but is not started alongside the installer's shell. The current Niri configuration is tracked with chezmoi. Noctalia, display-manager settings, graphics drivers and GPU modes are left to the CachyOS installer. The old Hyprland/Caelestia configuration is not applied.

If TLP or tuned is already active, the service helper stops rather than enabling a competing power manager.

## Updates and backups

The bootstrap configures chezmoi to use this checkout. Future dotfile updates use:

    chezmoi update

Package lists and pinned plugin versions are applied by rerunning the bootstrap. Existing managed configs are backed up under ~/.local/share/cachyos-dotfiles/backups before applying. Existing Neovim configs are preserved.

To update the tracked LazyVim snapshot after editing it:

    cp -a ~/.config/nvim/. assets/nvim/

Review the resulting diff before committing. Plugin versions are pinned in sources.lock; the workmux release checksum is pinned in assets/workmux-linux-amd64.sha256.

The scripts never partition disks or reboot. Check both Windows and CachyOS boot entries before calling the migration complete.

Source details and deliberate changes are recorded in docs/MIGRATION.md.

## Tracking local edits

This checkout tracks zsh, Git, tmux/workmux, Zed key bindings, Ghostty, Niri and Neovim through chezmoi. G-Helper handles ASUS hardware controls.

After editing an existing managed config in your home directory:

```sh
chezmoi re-add
chezmoi git -- diff
chezmoi git -- status --short
chezmoi git -- add --all
chezmoi git -- commit -m "Update CachyOS configuration"
chezmoi git -- push origin cachyos
```

To start tracking another config, use `chezmoi add ~/.config/APP`, then review the diff before committing. Git uses the authenticated GitHub CLI credential helper; sign in with `gh auth login` on a new machine.

To fetch changes from GitHub, first commit local edits, then run `chezmoi update`. Use `chezmoi diff` to preview differences between the checkout and your home directory. Backup files matching `*.before-*` and `*.bak` are ignored by chezmoi.

## Self-updating Zen and Zed

`scripts/install-upstream-apps.sh` installs official upstream builds under `~/.local/opt/zen` and `~/.local/zed.app`. The bootstrap uses these rather than pacman packages so built-in automatic updates remain available. Launch Zen with `zen-browser` and Zed with `zed`; user desktop entries take precedence over system entries. Quit old instances before opening the replacements.

The Zen launcher selects the existing `Default (release)` profile. Set `ZEN_PROFILE` to select a different named profile. Zed settings explicitly enable `auto_update`. After migrating, remove old packages with `sudo pacman -R zen-browser-bin zed` if still installed.

### Luciole file manager

Install the AUR packages with `--aur` to get Luciole. Set it as the folder handler with `xdg-mime default dev.noctalia.luciole.desktop inode/directory`. Super+E and the Noctalia dock open Luciole; Noctalia renders its palette using Luciole’s installed theme template. The repo package list includes preview and archive helpers.

### Dux and Noctalia

niri starts `shell-switch login`, which runs Dux and falls back to Noctalia if Dux doesn't come up. Switch by hand with `shell-switch dux` or `shell-switch noctalia`. Dux's niri overrides (key binds, animations, window gaps) are in `~/.local/share/shell-switch/dux.kdl` and only apply while Dux runs.

Dux saves its settings to `~/.config/dms/settings.json`; run `chezmoi re-add` after changing them in the app. Third-party plugins aren't stored here, only listed in `~/.config/dms/plugins.lock.json`. On a new machine, install those from Dux's settings and enable `logoWorkspaces`.

### Wispr Flow on niri

Wispr Flow is installed from its own AppImage (`~/.local/share/wispr-flow`). Three workarounds are tracked here:

- `wispr-xwayland.service` runs a separate XWayland on display :12 that doesn't use the GPU. On the NVIDIA card, Wispr's transparent status pill otherwise turns into a solid black box when it grows. The app entry goes through `~/.local/bin/wispr-flow-launch`, and the login start gets a systemd drop-in. A Wispr update may rewrite the app entry; `chezmoi apply` restores it.
- `evdev-shortcuts-portal` provides the GlobalShortcuts portal, which niri lacks. It reads `/dev/input`, so the user must be in the `input` group. Wispr stopped using it on niri after its December 2026 update.
- `wispr-ptt.service` makes holding Right Alt dictate, through Wispr's D-Bus `Start`/`Stop` calls. It also needs the `input` group. Enable it once with `systemctl --user enable --now wispr-ptt.service`; to use another key, change `PTT_KEY` in `~/.local/bin/wispr-ptt`.

Spotify runs as a Wayland app (`~/.config/spotify-launcher.conf`) because Wispr can't reliably paste into apps on the other XWayland.
