# Joining the Linux machine (one-time)

This repo was started on a WSL + Windows laptop that is being retired (Nov 2026).
The Linux machine is already in use and has its own versions of many tracked files.
**Its live configs are the source of truth.** Take from the laptop only what's useful on Linux.

Written so you can tell a Claude Code session on the Linux machine:
"follow LINUX-ADOPT.md in github.com/FabianRadomski/dotfiles".

## Hard rule

This repo is **public**, and everything ever saved stays in history.
Before anything gets saved, move work details out of tracked files and into
`~/.gitconfig.local`, `~/.ssh/config.local` or `~/.bash_aliases`.
Work details means employer names and hosts, work emails, Jira/Confluence IDs,
internal URLs and tokens.

## Steps

1. **Same mise version as the laptop:** `mise --version` must be 2026.11.10.
   Mixed versions refuse incoming setups.
   `ssh -T git@github.com` must work.

2. **Back up** the live files the laptop tracks:
   ```sh
   mkdir -p ~/dotfiles-backup && cd ~ && for p in .bashrc .bash_profile .profile .gitconfig .ssh/config .yarnrc \
     .config/mise .config/gh/config.yml .config/herdr/config.toml .config/opencode .config/zed/keymap.json \
     .config/oh-my-posh .claude/settings.json .claude/keybindings.json .claude/statusline.sh; do
     [ -e "$p" ] && cp -a --parents "$p" ~/dotfiles-backup/; done
   ```

3. **Prepare the Linux files so they're safe to publish:**
   - Move `[user] email` from `~/.gitconfig` into `~/.gitconfig.local`.
     Keep `[include] path = ~/.gitconfig.local` in `~/.gitconfig`.
   - Move `Host` blocks from `~/.ssh/config` into `~/.ssh/config.local`.
     Put `Include ~/.ssh/config.local` at the top of `~/.ssh/config`.
   - Move work-only shell functions into `~/.bash_aliases`.

4. **Adopt:**
   ```sh
   mise bootstrap --adopt git@github.com:FabianRadomski/dotfiles.git
   mise dot status
   ```
   Files missing on Linux are written directly. Files that differ pause the adoption.
   For each one, look at the diff (`mise dot conflicts <path>`) and decide:
   - **keep Linux's:** `mise dot save <path>`, then `mise dot pull --keep-local <path>`
   - **take the laptop's:** `mise dot pull --take-remote <path>`
   - **combine:** edit the live file into the merged version, then
     `mise dot save <path>` and `mise dot pull --keep-local <path>`

   Notes on the laptop versions:
   - `~/.config/mise/config.toml`: combine. Union the `[tools]` (prefer Linux versions).
     Union the `[dotfiles]` track entries. Keep `[bootstrap.services.mise-history]`.
   - `~/.claude/settings.json`: the laptop's has a WSL-only `PreToolUse` hook
     (`~/bin/ensure-edge-cdp`, starts Windows Edge for chrome-devtools-mcp). Drop it on Linux.
     The herdr `SessionStart` hook is written by herdr's integration.
   - `~/.bash_profile`: runs `oh-my-posh` with `~/.config/oh-my-posh/clean-detailed.omp.json`.
     On the laptop the binary sits in `~/bin`. On Linux, install it
     (`mise use -g aqua:JanDeDobbeleer/oh-my-posh`) or keep Linux's prompt.
   - `~/.bashrc`: Ubuntu default plus fzf (`fzf --bash`), a single ssh-agent shared across
     shells, `mise activate bash` and opencode on PATH. Drop the ssh-agent block if Linux
     has a desktop agent or keyring.
   - Not tracked on purpose: `~/.claude/CLAUDE.md` (work-specific on the laptop),
     `~/.bash_aliases`, ssh hosts, glab config.

   If the Linux machine already had its own mise history ("unrelated histories"), see
   `--replace-history` in https://mise.jdx.dev/bootstrap/setup.html.

5. **Finish:** `mise bootstrap` installs the tools and the `history-watch` service.
   Then check that `mise dot status` shows the watcher running and no conflicts,
   and that `bash -lc 'echo ok'` works.

6. **Track Linux-only configs worth keeping.** Candidates: terminal emulator, nvim, tmux,
   WM/desktop, Zed `settings.json`, `~/.ideavimrc`. A cleaned Windows Zed settings file and
   `.ideavimrc` are in `wsl-windows-snapshot/windows/` if useful. Skip caches, state, logs,
   generated files and anything holding tokens.
   ```sh
   mise dot track --dry-run <path>   # check size and contents first
   mise dot track <path>
   ```

7. Delete this file from the repo once done.

The laptop's watcher will receive whatever Linux decides. That's harmless: the laptop is being retired.
To stop it there: `mise bootstrap services remove mise-history`.
