#!/bin/bash

HOMEDOTS=(".vimrc" ".zshrc" ".vsnip" ".tmux.conf")
CONFIGDOTS=("picom.conf" "alacritty" "i3" "i3blocks" "dunst" "nvim" "rofi")
CONFIGDIR="${HOME}/.config"
DOTFILEDIR="${DOTFILEDIR:-${HOME}/Documents/dotfiles}"

if [[ ! -d "$DOTFILEDIR" ]]; then
  echo "Dotfiles directory '$DOTFILEDIR' does not exist." >&2
  exit 1
fi

for DOT in "${HOMEDOTS[@]}"
do
  TARGET="${HOME}/${DOT}"
  SOURCE="${DOTFILEDIR}/${DOT}"
  echo "Creating symlink for ${DOT}..."

  if [[ -L "$TARGET" || -d "$TARGET" || -f "$TARGET" ]]; then
    rm -rf "$TARGET" && echo "Deleted existing $TARGET"
  fi

  ln -s "$SOURCE" "$TARGET" && echo "Symlinked $SOURCE -> $TARGET"
  echo
done

for DOT in "${CONFIGDOTS[@]}"
do
  TARGET="${CONFIGDIR}/${DOT}"
  SOURCE="${DOTFILEDIR}/${DOT}"
  echo "Creating symlink for ${DOT}..."

  if [[ -L "$TARGET" || -d "$TARGET" || -f "$TARGET" ]]; then
    rm -rf "$TARGET" && echo "Deleted existing $TARGET"
  fi

  ln -s "$SOURCE" "$TARGET" && echo "Symlinked $SOURCE -> $TARGET"
  echo
done
