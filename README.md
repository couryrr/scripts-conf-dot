# Dotfiles

## Terminal setup

On Linux or WSL, `make install` uses Stow to link the shell, terminal and Neovim files into `$HOME`. `make restow` refreshes them and `make uninstall` removes those links. These targets do not install desktop app settings.

## Desktop apps

The desktop targets are opt-in. They **copy and replace** the managed files, rather than symlinking across WSL and Windows. If a destination differs, it is backed up alongside the file as `filename.~1~`, `filename.~2~`, etc. An identical file is left alone. Other Herdr and VS Code files are not touched. These targets do not merge with existing user settings, and Stow's uninstall/clean targets do not undo them; restore a backup manually if needed.

On a Linux desktop or macOS, run:

```sh
make install-desktop  # both apps
# Or: make install-herdr / make install-vscode
```

This installs Herdr files into `~/.config/herdr-app` (or `$HERDR_APP_HOME`) and VS Code files into `${XDG_CONFIG_HOME:-~/.config}/Code/User` on Linux, or `~/Library/Application Support/Code/User` on macOS. Override those paths with `HERDR_APP_HOME=...` and `VSCODE_USER_HOME=...` if needed. It creates missing directories.

From WSL, for **Windows desktop apps**, run instead:

```sh
make install-desktop-windows \
  HERDR_WINDOWS_HOME='/mnt/c/Users/Coury/.config/herdr-app' \
  VSCODE_WINDOWS_USER_HOME='/mnt/c/Users/Coury/AppData/Roaming/Code/User'
# Or: make install-herdr-windows / make install-vscode-windows,
# supplying the corresponding path above.
```

Use your own Windows username and locations if different. Both Windows paths must be supplied when installing both apps. WSL terminal-only setup does not need these targets. VS Code Remote-WSL machine settings live separately from the Windows app's User settings and are not managed here. The Windows VS Code target requires `python3` to combine the shared settings with the Windows/WSL-specific overrides.

### What is managed

- `desktop/herdr-app/keys.json` and `desktop/herdr-app/mods/tmux-familiar/` contain the tmux-style Herdr bindings for Linux and Windows. `macos/herdr-app/keys.json` preserves the macOS Command-key defaults while adding the same prefix, pane navigation and resize shortcuts. The mod is shared. This does not manage Herdr's theme or other settings.
- `desktop/vscode/settings.json` and `keybindings.json` contain the shared VS Code preferences. `windows/vscode/settings.override.json` adds the existing Windows terminal profile and WSL Neovim settings. Edit `UbuntuDev` and `/home/coury/.local/bin/nvim` there if the Windows machine uses different names or paths. Native macOS and Linux use Neovim on their PATH; install the VS Code extensions and Neovim separately.

Edit the repository files and rerun the appropriate target to deploy changes. Changes made in an app are not copied back automatically. Herdr reloads its files live; once its key file is customized, future default shortcut changes may need to be added manually. On macOS, Ctrl+Space may be reserved for switching input sources; disable or change the macOS shortcut if necessary. Option/Alt shortcuts can also conflict with keyboard-layout text input; Herdr's `option_as_alt` setting controls terminal Alt behavior.
