#!/bin/bash

pkglist="pkglist.txt"
log="install.log"

install_yay() {
    if ! command -v yay &> /dev/null; then
        echo "install: yay not found, installing..."
        sudo pacman -S --needed --noconfirm git base-devel > /dev/null 2>&1
        git clone https://aur.archlinux.org/yay-bin.git > /dev/null 2>&1
        cd yay-bin || exit 1
        makepkg -si --noconfirm > /dev/null 2>&1
        cd ..
        rm -rf yay-bin
    fi
}

install_packages() {
    if [ ! -f "$pkglist" ]; then
        echo "install: '$pkglist' not found"
        exit 1
    fi

    echo "install: installing packages..."
    while IFS= read -r package; do
        [ -z "$package" ] && continue

        echo "install: checking $package"
        if ! yay -S --needed --noconfirm "$package" >> "$log" 2>&1; then
            echo "install: failed to install '$package' (check $log)"
        fi
    done < "$pkglist"
}

setup_zsh() {
    echo "install: setting up zsh"

    if [ ! -d "$HOME/.oh-my-zsh" ]; then
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended > /dev/null 2>&1
    fi

    custom="$HOME/.oh-my-zsh/custom"

    get_plugin() {
        if [ ! -d "$custom/$2" ]; then
            echo "install: cloning $2..."
            git clone --depth=1 "$1" "$custom/$2" > /dev/null 2>&1
        fi
    }

    get_plugin "https://github.com/Aloxaf/fzf-tab" "plugins/fzf-tab"
    get_plugin "https://github.com/zsh-users/zsh-autosuggestions" "plugins/zsh-autosuggestions"
    get_plugin "https://github.com/zsh-users/zsh-syntax-highlighting.git" "plugins/zsh-syntax-highlighting"
    get_plugin "https://github.com/romkatv/powerlevel10k.git" "themes/powerlevel10k"
}

run_stow() {
    if ! command -v stow &> /dev/null; then
        echo "install: stow not found, skipping links"
        return
    fi

    echo "install: linking dotfiles..."
    stow -R . 2>> "$log"
}

install_yay
install_packages
setup_zsh
run_stow

echo "install: done"
