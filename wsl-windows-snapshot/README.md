# WSL + Windows laptop snapshot (Nov 2026)

Plain copies, not managed by mise. Paths mirror the Windows user profile (`windows/`)
or the WSL home (`wsl/`). Work details were removed.

## windows/ → `%USERPROFILE%`

| File | What |
|---|---|
| `.glzr/glazewm/config.yaml`, `.glzr/zebar/settings.json` | GlazeWM tiling WM (starts YASB) |
| `.config/yasb/*` | YASB bar: config, styles, battery + VPN widgets (Windows built-in VPN; optional `YASB_VPN_PROFILE` in `.config/yasb/.env`) |
| `AppData/Roaming/Microsoft/Windows/Start Menu/Programs/Startup/keymap.ahk` | AutoHotkey v2: CapsLock→Ctrl, F13→CapsLock (Vial keyboard), … |
| `AppData/Local/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json` | Windows Terminal |
| `AppData/Roaming/Code/User/settings.json` | VS Code |
| `AppData/Roaming/Zed/settings.json` | Zed (vim mode, Ayu, JetBrainsMono Nerd Font) |
| `AppData/Roaming/JetBrains/IntelliJIdea2026.2/{keymaps,codestyles}` | IntelliJ keymap + code style |
| `.ideavimrc` | IdeaVim (works on Linux too) |
| `.config/herdr-app/{settings,keys}.json` | herdr desktop app: settings, keybindings |
| `.config/herdr-app/layouts/my-*.json`, `mods/my-*` | my herdr layouts (`my-main` is active) and the mods they use. Herdr regenerates `gpui-kit.d.ts` in each mod, so it is left out. |
| `.config/herdr-app/shared.json` | only the preference keys (active layout, panels, new-menu agents, sidebar, picker key). The real file also holds app state. |
| `.claude/settings.json`, `.claude/statusline.ps1` | Claude Code on Windows (status line runs the shared `statusline.sh` via Git Bash) |
| `.wslconfig` | WSL VM: 20 GB RAM, 12 GB swap, mirrored networking, gradual memory reclaim |

## wsl/ → inside WSL

| File | What |
|---|---|
| `bin/edge-cdp`, `bin/ensure-edge-cdp` | start Windows Edge with a CDP port for chrome-devtools-mcp; `ensure-edge-cdp` is a Claude Code `PreToolUse` hook (matcher `mcp__chrome-devtools__.*`). Needs `networkingMode=mirrored`. |
| `etc/wsl.conf` | systemd on, default user (`sudo cp` to `/etc/wsl.conf`) |

Also WSL-only, not stored: `~/.aws` and `~/.azure` were symlinks to `/mnt/c/Users/<you>/.aws` and `.azure`.

## On a future Windows machine

Copy the files into place, then start tracking them so they sync like everything else:

```powershell
mise dot track ~/.glzr/glazewm/config.yaml ~/.config/yasb ...
```

Where Linux already tracks the same path with different content (e.g. `~/.claude/settings.json`),
give the entry a Windows variant **and** keep a default. A machine that matches no variant
skips the file, so without the default Linux would stop syncing it:

```toml
"~/.claude/settings.json" = { mode = "track", variants = [{ os = "windows" }, { default = true }] }
```

Unix-only entries (bash files, `.ssh/config` with ControlMaster) need `variants = [{ os = "unix" }]`
first, so Windows skips them.
