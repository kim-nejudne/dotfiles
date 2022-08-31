#!/bin/sh

HOMEDOTS=("README.md" ".vimrc" ".zshrc" ".vsnip" ".Xresources")
CONFIGDOTS=("picom.conf" "alacritty" "i3" "i3blocks" "dunst" "nvim" "autokey")
CONFIGDIR="$HOME/.config"
DOTFILEDIR="$HOME/Documents/my-dotfiles"

for DOT in ${HOMEDOTS[@]}
do
  echo "create symlink for $DOT"
  if [[  -d "$HOME/$DOT" || -f "$HOME/$DOT" ]]; then
    rm -rf "$HOME/$DOT" && echo "deleted $HOME/$DOT"
  fi

  ln -s $DOTFILEDIR/$DOT $HOME/$DOT

  if [[  -L "$HOME/$DOT" ]]; then
    echo "successfully created symlink for $DOT"
  fi
done

for DOT in ${CONFIGDOTS[@]}
do
  echo "create symlink for $DOT"
  if [[  -d "$CONFIGDIR/$DOT" || -f "$CONFIGDIR/$DOT" ]]; then
    rm -rf "$CONFIGDIR/$DOT" && echo "deleted $CONFIGDIR/$DOT"
  fi

  ln -s $DOTFILEDIR/$DOT $CONFIGDIR/$DOT

  if [[  -L "$CONFIGDIR/$DOT" ]]; then
    echo "successfully created symlink for $DOT"
  fi
done
