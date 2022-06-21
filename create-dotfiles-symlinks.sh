#!/bin/sh

echo "create symlink for readme"
ln -sfn ~/Documents/my-dotfiles/README.md ~/README.md

echo "create symlink for vimrc"
ln -sfn ~/Documents/my-dotfiles/.vimrc ~/.vimrc

echo "create symlink for zshrc"
ln -sfn ~/Documents/my-dotfiles/.zshrc ~/.zshrc

echo "create symlink for picom"
ln -sfn ~/Documents/my-dotfiles/picom.conf ~/.config/picom.conf

echo "create symlink for espanso"
ln -sfn ~/Documents/my-dotfiles/espanso ~/.config/espanso

echo "create symlink for alacritty"
ln -sfn ~/Documents/my-dotfiles/alacritty ~/.config/alacritty

echo "create symlink for i3"
ln -sfn ~/Documents/my-dotfiles/i3 ~/.config/i3

echo "create symlink for i3blocks"
ln -sfn ~/Documents/my-dotfiles/i3blocks ~/.config/i3blocks

echo "create symlink for dunst"
ln -sfn ~/Documents/my-dotfiles/dunst ~/.config/dunst

echo "create symlink for nvim"
ln -sfn ~/Documents/my-dotfiles/nvim ~/.config/nvim
