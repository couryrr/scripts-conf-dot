#!/bin/sh
set -eu

source_dir=$1
target_dir=$2
shift 2

if [ -z "$target_dir" ]; then
    echo 'Missing config destination; see README.md for the Make variables.' >&2
    exit 1
fi

for file do
    src=$source_dir/$file
    dst=$target_dir/$file
    if [ ! -f "$src" ]; then
        printf 'Missing source: %s\n' "$src" >&2
        exit 1
    fi
    if cmp -s "$src" "$dst"; then
        continue
    fi
    if [ -d "$dst" ]; then
        printf 'Destination is a directory: %s\n' "$dst" >&2
        exit 1
    fi
    dir=$(dirname "$dst")
    mkdir -p "$dir"
    if [ -e "$dst" ] || [ -L "$dst" ]; then
        n=1
        while [ -e "$dst.~$n~" ] || [ -L "$dst.~$n~" ]; do
            n=$((n + 1))
        done
        cp -P "$dst" "$dst.~$n~"
    fi
    tmp=$(mktemp "$dir/.dotfiles-install.XXXXXX")
    trap 'rm -f "$tmp"' EXIT
    cp "$src" "$tmp"
    mv -f "$tmp" "$dst"
    trap - EXIT
    printf 'Installed %s\n' "$dst"
done
