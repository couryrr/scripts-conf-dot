STOW_PACKAGES := shell config local
STOW_TARGET := $(HOME)
STOW_DIR := linux

.PHONY: install uninstall restow clean install-desktop install-desktop-windows \
	install-herdr install-vscode install-herdr-windows install-vscode-windows

install:
	stow --no-folding -t $(STOW_TARGET) -d $(STOW_DIR) $(STOW_PACKAGES)
uninstall:
	stow --no-folding -t $(STOW_TARGET) -d $(STOW_DIR) -D $(STOW_PACKAGES)
restow:
	stow --no-folding -t $(STOW_TARGET) -d $(STOW_DIR) -R $(STOW_PACKAGES)
clean:
	stow --no-folding -t $(STOW_TARGET) -d $(STOW_DIR) -D $(STOW_PACKAGES) || true

# Desktop targets are opt-in; normal WSL setup still only needs Stow.
HERDR_APP_HOME ?= $(HOME)/.config/herdr-app
XDG_CONFIG_HOME ?= $(HOME)/.config
ifeq ($(shell uname -s),Darwin)
VSCODE_USER_HOME ?= $(HOME)/Library/Application Support/Code/User
HERDR_KEYS_SOURCE ?= macos/herdr-app
else
VSCODE_USER_HOME ?= $(XDG_CONFIG_HOME)/Code/User
HERDR_KEYS_SOURCE ?= desktop/herdr-app
endif

# For Windows apps, pass their paths as seen from WSL.
HERDR_WINDOWS_HOME ?=
VSCODE_WINDOWS_USER_HOME ?=
HERDR_FILES := keys.json mods/tmux-familiar/main.js mods/tmux-familiar/mod.json
VSCODE_FILES := settings.json keybindings.json
COPY_CONFIG := sh scripts/install-config.sh

install-desktop: install-herdr install-vscode
install-desktop-windows: install-herdr-windows install-vscode-windows

install-herdr:
	$(COPY_CONFIG) "$(HERDR_KEYS_SOURCE)" "$(HERDR_APP_HOME)" keys.json
	$(COPY_CONFIG) desktop/herdr-app "$(HERDR_APP_HOME)" mods/tmux-familiar/main.js mods/tmux-familiar/mod.json

install-vscode:
	$(COPY_CONFIG) desktop/vscode "$(VSCODE_USER_HOME)" $(VSCODE_FILES)

install-herdr-windows:
	$(COPY_CONFIG) desktop/herdr-app "$(HERDR_WINDOWS_HOME)" $(HERDR_FILES)

install-vscode-windows:
	@set -eu; \
	tmp=$$(mktemp -d); \
	trap 'rm -rf "$$tmp"' EXIT; \
	python3 scripts/merge-vscode-settings.py desktop/vscode/settings.json windows/vscode/settings.override.json > "$$tmp/settings.json"; \
	cp desktop/vscode/keybindings.json "$$tmp/keybindings.json"; \
	$(COPY_CONFIG) "$$tmp" "$(VSCODE_WINDOWS_USER_HOME)" $(VSCODE_FILES)
