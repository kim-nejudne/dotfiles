# KIM's setup guide

## Do the following in order

### login to git

-`git config --global user.email "***REMOVED***"`

-`git config --global user.name "kim-nejudne"`

### setup ssh

-`ssh-keygen -t ed25519 -C "***REMOVED***"`

-`eval "$(ssh-agent -s)"`

-`ssh-add ~/.ssh/id_ed25519`

-`cat ~/.ssh/id_ed25519.pub`

### install stuff

`sudo pacman -S xclip luarocks zsh man alacritty neovim fzf ripgrep exa bat lxappearance pavucontrol nvidia-settings nitrogen dunst pamixer ksnip rofi i3 i3blocks lua-language-server pcmanfm fd cargo`

### install yay

`pacman -S --needed git base-devel && git clone https://aur.archlinux.org/yay.git && cd yay && makepkg -si`

### install packages from yay

-`yay -S picom onefetch feh nordic-theme ttf-jetbrains-mono-nerd fastfetch arc-gtk-theme arc-icon-theme figlet lolcat figlet-fonts-extra vimix-gtk-themes vimix-icon-theme vimix-cursors gtk-engine-murrine`

### oh-my-zsh

-`sh -c "$(curl -fsSL https://raw.github.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"`

-`git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions`

-`git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting`

### volta

-`curl https://get.volta.sh | bash`

### node globals

-`npm i -g markdownlint-cli typescript neovim eslint eslint_d`

### copy dotfiles repo

-`cd ~ && git clone git@github.com:kim-nejudne/dotfiles.git`

### copy personal-notes repo

`cd ~/Documents && git clone git@github.com:kim-nejudne/personal-notes.git`

### copy scripts repo

`cd ~/Documents && git clone git@github.com:kim-nejudne/my-scripts.git`

### Mouse settings

`sudo nvim /etc/X11/xorg.conf.d/99-libinput-custom-config.conf`

```sh
Section "InputClass"
    Identifier "Mouse Settings"
    MatchDriver "libinput"
    MatchProduct "Cestus 310 OpticalMouse"
        # e.g., "Logitech USB Receiver" or "Glorious Model O"
    Option "AccelSpeed" "-1" # Adjust this value between -1 and 1
    Option "AccelProfile" "flat"
        # Optional: to disable acceleration entirely (1:1 movement)
EndSection
```
