#!/bin/bash
set -e

dotfiles="$HOME/dotfiles"

if [ ! -d "$dotfiles" ]; then
    echo "cannot find $dotfiles" >&2
    exit 1
fi

# confirm dotfiles are complete
for file in .vimrc .gitconfig .tmux.conf ssh/config; do
    if [ ! -f "$dotfiles/$file" ]; then
        echo "cannot find file：$dotfiles/$file" >&2
        exit 1
    fi
done

backup=""

mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"

link_file() {
    local source="$1"
    local target="$2"

    # skip if correct file links have been set 
    if [ -L "$target" ] && [ "$(readlink -- "$target")" = "$source" ]; then
        echo "link exist：$target"
        return
    fi

    # create backup folder if there are old dotfiles detected 
    if [ -e "$target" ] || [ -L "$target" ]; then
        if [ -z "$backup" ]; then
            backup=$(mktemp -d "$HOME/dotfiles-backup.XXXXXX")
            echo "back folder：$backup"
        fi
        mv -- "$target" "$backup/$(basename -- "$target")"
    fi

    ln -s -- "$source" "$target"
    echo "soft link established：$target -> $source"
}

link_file "$dotfiles/.vimrc" "$HOME/.vimrc"
link_file "$dotfiles/.gitconfig" "$HOME/.gitconfig"
link_file "$dotfiles/ssh/config" "$HOME/.ssh/config"
link_file "$dotfiles/.tmux.conf" "$HOME/.tmux.conf"


# Reload tmux configuration if tmux is installed and a session exists
if command -v tmux >/dev/null 2>&1 && tmux has-session 2>/dev/null; then
        tmux source-file "$HOME/.tmux.conf"
            echo "tmux configuration reloaded"
fi
