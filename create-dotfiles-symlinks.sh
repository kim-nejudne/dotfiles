#!/bin/sh

echo "create symlink for readme"
ln -sfTi ~/Documents/my-dotfiles/README.md ~/README.md

echo "create symlink for vimrc"
ln -sfTi ~/Documents/my-dotfiles/.vimrc ~/.vimrc

echo "create symlink for zshrc"
ln -sfTi ~/Documents/my-dotfiles/.zshrc ~/.zshrc

echo "create symlink for picom"
ln -sfTi ~/Documents/my-dotfiles/picom.conf ~/.config/picom.conf

echo "create symlink for espanso"
ln -sfTi ~/Documents/my-dotfiles/espanso ~/.config/espanso

echo "create symlink for alacritty"
ln -sfTi ~/Documents/my-dotfiles/alacritty ~/.config/alacritty

echo "create symlink for i3"
ln -sfTi ~/Documents/my-dotfiles/i3 ~/.config/i3

echo "create symlink for i3blocks"
ln -sfTi ~/Documents/my-dotfiles/i3blocks ~/.config/i3blocks

echo "create symlink for dunst"
ln -sfTi ~/Documents/my-dotfiles/dunst ~/.config/dunst

echo "create symlink for nvim"
ln -sfTi ~/Documents/my-dotfiles/nvim ~/.config/nvim
