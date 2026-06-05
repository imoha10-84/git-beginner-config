# git-beginner-config

A small, beginner-friendly git configuration: rebase on pull, readable colors,
prune on fetch, and a short list of aliases that are hard to misuse.

```sh
./setup.sh --dry-run
```

```
would link /home/you/.gitconfig -> /home/you/dotfiles/.gitconfig
would link /home/you/.gitignore -> /home/you/dotfiles/.gitignore
would link /home/you/.gitmessage -> /home/you/dotfiles/.gitmessage
dry run complete; nothing was written
```

## What it changes

- `pull.rebase = true` with `pull.ff = only`, so a pull never creates a merge commit you did not ask for.
- `color.ui = auto` plus per-section colors for status, diff and branch.
- `fetch.prune = true` drops remote-tracking branches that were deleted upstream.
- `push.autoSetupRemote = true` lets the first push of a new branch work without `-u`.
- Global ignore file at `~/.gitignore` for editor and OS noise.
- Commit template at `~/.gitmessage` with the subject and body layout spelled out.

Nothing here rewrites history, and no alias deletes anything.

## Install

```sh
git clone https://github.com/imoha10-84/git-beginner-config
cd git-beginner-config
./setup.sh
```

Existing files are moved to `~/.gitconfig-backup-<timestamp>` before the
symlinks are created. Run the script twice and the second run is a no-op.

## Script options

| Flag | Effect |
| --- | --- |
| `--dry-run` | print the links that would be created, change nothing |
| `--backup-dir DIR` | keep the moved originals in DIR instead of the timestamped default |
| `-h`, `--help` | usage text |

`check.sh` exits 0 when every expected key and alias resolves, 1 when a value
differs, and 2 on bad arguments.

## Verifying

```sh
./check.sh
git config --global --get pull.rebase
```

The checker reads `aliases.json`, asks `git config --file .gitconfig` for each
alias, and compares the result. Adding an alias means editing both files.

## Uninstall

```sh
rm ~/.gitconfig ~/.gitignore ~/.gitmessage
```

## License

MIT. See `LICENSE`.
