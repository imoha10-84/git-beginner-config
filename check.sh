#!/usr/bin/env bash
# Verify the dotfiles before linking them into $HOME.
set -euo pipefail

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
config_file="${repo_dir}/.gitconfig"
failures=0

fail() {
    echo "fail: $*" >&2
    failures=$((failures + 1))
}

ok() {
    echo "ok: $*"
}

read_value() {
    git config --file "$config_file" --get "$1" || true
}

expect() {
    local key=$1
    local want=$2
    local got
    got=$(read_value "$key")
    if [ "$got" = "$want" ]; then
        ok "${key} = ${want}"
    else
        fail "${key}: expected '${want}', got '${got}'"
    fi
}

expect pull.rebase true
expect pull.ff only
expect rebase.autoStash true
expect color.ui auto
expect init.defaultBranch main
expect fetch.prune true
expect push.autoSetupRemote true

alias_rows=$(python3 - "${repo_dir}/aliases.json" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as handle:
    data = json.load(handle)

for name, command in data["aliases"].items():
    print(f"{name}\t{command}")
PY
)

while IFS=$'\t' read -r name command; do
    if [ -z "$name" ]; then
        continue
    fi
    got=$(read_value "alias.${name}")
    if [ "$got" = "$command" ]; then
        ok "alias.${name}"
    else
        fail "alias.${name}: expected '${command}', got '${got}'"
    fi
done <<< "$alias_rows"

if [ -f "${repo_dir}/.gitmessage" ]; then
    ok ".gitmessage present"
else
    fail ".gitmessage missing"
fi

if [ "$failures" -gt 0 ]; then
    echo "${failures} check(s) failed" >&2
    exit 1
fi

echo "all checks passed"
