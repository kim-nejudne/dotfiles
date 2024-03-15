#!/bin/sh

HOMEDOTS=("README.md" ".vimrc" ".zshrc" ".vsnip" ".Xresources")
CONFIGDOTS=("picom.conf" "alacritty" "i3" "i3blocks" "dunst" "nvim")
CONFIGDIR="$HOME/.config"
DOTFILEDIR="$HOME/Documents/dotfiles"

for DOT in ${HOMEDOTS[@]}
do
  echo "create symlink for $DOT"
  if [[  -d "$HOME/$DOT" || -f "$HOME/$DOT" ]]; then
    rm -rfi "$HOME/$DOT" && echo "deleted $HOME/$DOT"
  fi

  ln -s $DOTFILEDIR/$DOT $HOME/$DOT && echo "successfully created symlink for $DOT"
  echo -e
done

for DOT in ${CONFIGDOTS[@]}
do
  echo "create symlink for $DOT"
  if [[  -d "$CONFIGDIR/$DOT" || -f "$CONFIGDIR/$DOT" ]]; then
    rm -rfi "$CONFIGDIR/$DOT" && echo "deleted $CONFIGDIR/$DOT"
  fi

  ln -s $DOTFILEDIR/$DOT $CONFIGDIR/$DOT && echo "successfully created symlink for $DOT"
  echo -e
done
