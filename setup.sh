#!/usr/bin/env bash
# Install the beginner git configuration into $HOME.
set -euo pipefail

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
backup_dir="${HOME}/.gitconfig-backup-$(date +%Y%m%d-%H%M%S)"
backup_dir_set=0
dry_run=0

usage() {
    cat <<'EOF'
usage: ./setup.sh [--dry-run] [--backup-dir DIR]

Links .gitconfig, .gitignore and .gitmessage into $HOME.
Existing files are moved into the backup directory first.
EOF
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --dry-run)
            dry_run=1
            ;;
        --backup-dir)
            shift
            if [ "$#" -eq 0 ]; then
                echo "missing value for --backup-dir" >&2
                exit 2
            fi
            backup_dir=$1
            backup_dir_set=1
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "unknown option: $1" >&2
            usage >&2
            exit 2
            ;;
    esac
    shift
done

link_file() {
    local name=$1
    local src="${repo_dir}/${name}"
    local dest="${HOME}/${name}"

    if [ ! -f "$src" ]; then
        echo "missing source: $src" >&2
        exit 1
    fi

    if [ -e "$dest" ] && [ ! -L "$dest" ]; then
        if [ "$dry_run" -eq 1 ]; then
            echo "would back up ${dest} to ${backup_dir}/${name}"
        else
            mkdir -p "$backup_dir"
            mv -- "$dest" "${backup_dir}/${name}"
            echo "backed up ${dest}"
        fi
    fi

    if [ "$dry_run" -eq 1 ]; then
        echo "would link ${dest} -> ${src}"
        return 0
    fi

    ln -sfn -- "$src" "$dest"
    echo "linked ${dest} -> ${src}"
}

for file in .gitconfig .gitignore .gitmessage; do
    link_file "$file"
done

if [ "$dry_run" -eq 1 ]; then
    echo "dry run complete; nothing was written"
elif [ "$backup_dir_set" -eq 1 ]; then
    echo "backups stored in ${backup_dir}"
fi
