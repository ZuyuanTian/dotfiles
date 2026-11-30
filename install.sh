#!/bin/bash
set -e

dotfiles="$HOME/dotfiles"

if [ ! -d "$dotfiles" ]; then
    echo "找不到 $dotfiles" >&2
    exit 1
fi

# 提前确认需要的配置文件都存在
for file in .vimrc .gitconfig ssh/config; do
    if [ ! -f "$dotfiles/$file" ]; then
        echo "找不到配置文件：$dotfiles/$file" >&2
        exit 1
    fi
done

backup=""

mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"

link_file() {
    local source="$1"
    local target="$2"

    # 已经正确链接时，跳过
    if [ -L "$target" ] && [ "$(readlink -- "$target")" = "$source" ]; then
        echo "已存在链接：$target"
        return
    fi

    # 有旧配置时才创建备份目录
    if [ -e "$target" ] || [ -L "$target" ]; then
        if [ -z "$backup" ]; then
            backup=$(mktemp -d "$HOME/dotfiles-backup.XXXXXX")
            echo "备份目录：$backup"
        fi
        mv -- "$target" "$backup/$(basename -- "$target")"
    fi

    ln -s -- "$source" "$target"
    echo "已建立链接：$target -> $source"
}

link_file "$dotfiles/.vimrc" "$HOME/.vimrc"
link_file "$dotfiles/.gitconfig" "$HOME/.gitconfig"
link_file "$dotfiles/ssh/config" "$HOME/.ssh/config"
