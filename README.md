# dotfiles

My personal tool and app configs, as a [mise setup repository](https://mise.jdx.dev/bootstrap/setup.html).
Nothing work-related lives here.

## How it works

- Configs are **tracked in place** (`mode = "track"` in `~/.config/mise/config.toml`).
  Nothing is symlinked or copied.
- The `history-watch` user service (`dev.mise.mise-history.service`) saves a checkpoint
  about 2 s after a tracked file changes. It pushes to this repo within about 5 min and
  fetches and applies other machines' changes every 15 min.
- `home/` and `config/` are written by mise. Don't edit them here; edit the live files.
- `wsl-windows-snapshot/` is a plain copy of the retired WSL + Windows laptop's
  Windows-only and WSL-only configs, for a future Windows machine. mise doesn't manage it.
  See its README.

All machines sharing this repo must run the **same mise release** (currently 2026.11.10).

## Everyday commands

```sh
mise dot status                  # what's tracked, watcher health, sync state
mise dot track ~/.config/foo     # start tracking something
mise dot history --path ~/.bashrc
mise dot rollback ~/.bashrc      # back to an earlier checkpoint
mise dot undo                    # reverse the last operation
mise dot sync && mise dot pull   # sync now instead of waiting
```

## New machine

```sh
# install the same mise version, make sure `ssh -T git@github.com` works, then:
mise bootstrap --adopt git@github.com:FabianRadomski/dotfiles.git
```

If local files differ, adoption pauses and lets you decide per file
(see [LINUX-ADOPT.md](LINUX-ADOPT.md)).

## Private / per-machine bits (never tracked)

- `~/.gitconfig.local`: `[user] email`, included from `~/.gitconfig`
- `~/.ssh/config.local`: hosts, included at the top of `~/.ssh/config`
- `~/.bash_aliases`: sourced by `.bashrc`; machine- or work-specific functions
- `~/.config/mise/config.local.toml`: written by mise (origin, machine settings)
- tokens: gh `hosts.yml`, glab, `.aws`, ssh keys. mise also refuses credential-named files
  and runs a secret scan before pushing.

Everything ever saved stays in git history, so keep work details out of tracked files.
