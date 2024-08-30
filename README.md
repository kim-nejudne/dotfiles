# KIM's setup guide

## Do the following in order

### install stuff

-`sudo pacman -S git zsh man alacritty gvim fzf ripgrep exa bat lxappearance pavucontrol arc-gtk-theme arc-icon-theme nvidia-settings neofetch nitrogen dunst pamixer flameshot dmenu i3 i3blocks lua-language-server`

### install yay

-`pacman -S --needed git base-devel && git clone https://aur.archlinux.org/yay.git && cd yay && makepkg -si`

### install packages from yay

-`yay -S picom-jonaburg-git onefetch feh nordic-theme ttf-jetbrains-mono-nerd`

### login to git

-`git config --global user.email "***REMOVED***"`

-`git config --global user.name "kim-nejudne"`

### setup ssh

-`ssh-keygen -t ed25519 -C "***REMOVED***"`

-`eval "$(ssh-agent -s)"`

-`ssh-add ~/.ssh/id_ed25519`

-`cat ~/.ssh/id_ed25519.pub`

### oh-my-zsh

-`sh -c "$(curl -fsSL https://raw.github.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"`

-`git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions`

-`git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting`

### nvm -- don't use this. install volta instead

-`curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.1/install.sh | bash`

-`nvm install -lts`

### yarn

-`npm install --global yarn`

### volta

-`curl https://get.volta.sh | bash`

### copy dotfiles repo

-`cd ~ && git clone git@github.com:kim-nejudne/dotfiles.git`

### copy personal-notes repo

-`cd ~/Documents && git clone git@github.com:kim-nejudne/personal-notes.git`

### copy scripts repo

-`cd ~/Documents && git clone git@github.com:kim-nejudne/my-scripts.git`

