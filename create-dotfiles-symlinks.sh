#!/bin/sh

echo "create symlink for readme"
ln -sf ~/Documents/my-dotfiles/README.md ~/README.md
sleep 1s

echo "create symlink for vimrc"
ln -sf ~/Documents/my-dotfiles/.vimrc ~/.vimrc
sleep 1s

echo "create symlink for zshrc"
ln -sf ~/Documents/my-dotfiles/.zshrc ~/.zshrc
sleep 1s

echo "create symlink for picom"
ln -sf ~/Documents/my-dotfiles/picom.conf ~/.config/picom.conf
sleep 1s

echo "create symlink for espanso"
ln -sf ~/Documents/my-dotfiles/espanso ~/.config/espanso
sleep 1s

echo "create symlink for alacritty"
ln -sf ~/Documents/my-dotfiles/alacritty ~/.config/alacritty
sleep 1s

echo "create symlink for i3"
ln -sf ~/Documents/my-dotfiles/i3 ~/.config/i3
sleep 1s

echo "create symlink for i3blocks"
ln -sf ~/Documents/my-dotfiles/i3blocks ~/.config/i3blocks
sleep 1s

echo "create symlink for dunst"
ln -sf ~/Documents/my-dotfiles/dunst ~/.config/dunst
sleep 1s
