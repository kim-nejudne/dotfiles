#!/bin/sh

echo "create symlink for readme"
ln -sf ~/Documents/my-dotfiles/README.md ~/README.md

echo "create symlink for vimrc"
ln -sf ~/Documents/my-dotfiles/.vimrc ~/.vimrc

echo "create symlink for zshrc"
ln -sf ~/Documents/my-dotfiles/.zshrc ~/.zshrc

echo "create symlink for picom"
ln -sf ~/Documents/my-dotfiles/picom.conf ~/.config/picom.conf

echo "create symlink for espanso"
ln -sf ~/Documents/my-dotfiles/espanso ~/.config/espanso

echo "create symlink for alacritty"
ln -sf ~/Documents/my-dotfiles/alacritty ~/.config/alacritty

echo "create symlink for i3"
ln -sf ~/Documents/my-dotfiles/i3 ~/.config/i3

echo "create symlink for i3blocks"
ln -sf ~/Documents/my-dotfiles/i3blocks ~/.config/i3blocks

echo "create symlink for dunst"
ln -sf ~/Documents/my-dotfiles/dunst ~/.config/dunst

echo "create symlink for neovim"
ln -sf ~/Documents/my-dotfiles/nvim ~/.config/nvim
