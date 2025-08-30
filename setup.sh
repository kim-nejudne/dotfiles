#!/bin/bash

if ! command -v git &> /dev/null
then
    echo "git is not installed."
    echo "Installing git..."
    sudo pacman -S git
fi

if ! command -v yay &> /dev/null
then
    echo "yay is not installed."
    echo "Installing yay..."
    pacman -S --needed git base-devel
    git clone https://aur.archlinux.org/yay.git
    cd yay || exit
    makepkg -si
fi

if [[ ! -f "${HOME}/.ssh/id_ed25519" ]]
then
    ssh-keygen -t ed25519 -C "***REMOVED***"
    eval "$(ssh-agent -s)"
    ssh-add "${HOME}"/.ssh/id_ed25519
    cat "${HOME}"/.ssh/id_ed25519.pub
    input -p "Add the above SSH key to your GitHub account before proceeding. (Press Enter to continue)"
fi

yay -S volta google-chrome flameshot picom onefetch feh nordic-theme ttf-jetbrains-mono-nerd ttf-fira-code woff-fira-code neofetch arc-gtk-theme arc-icon-theme figlet lolcat figlet-fonts-extra vimix-gtk-themes vimix-icon-theme vimix-cursors gtk-engine-murrine xclip luarocks zsh man alacritty neovim fzf ripgrep exa bat lxappearance pavucontrol nvidia-settings nitrogen dunst pamixer rofi i3 i3blocks lua-language-server tmux

sh -c "$(curl -fsSL https://raw.github.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"

if [[ ! -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions" ]]; then
    git clone https://github.com/zsh-users/zsh-autosuggestions "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions"
fi

if [[ ! -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting" ]]; then
    git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting"
fi

volta install node@lts npm@latest yarn@latest

npm i -g markdownlint-cli typescript

if [[ ! -d "${HOME}/Documents/dotfiles" ]]; then
    git clone git@github.com:kim-nejudne/dotfiles.git "${HOME}/Documents/dotfiles"
fi

if [[ ! -d "${HOME}/Documents/personal-notes" ]]; then
    git clone git@github.com:kim-nejudne/personal-notes.git "${HOME}/Documents/personal-notes"
fi

if [[ ! -d "${HOME}/Documents/my-scripts" ]]; then
    git clone git@github.com:kim-nejudne/my-scripts.git "${HOME}/Documents/my-scripts"
fi

sudo cp "${HOME}"/Documents/dotfiles/99-libinput-custom-config.conf /etc/X11/xorg.conf.d/99-libinput-custom-config.conf
