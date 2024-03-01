sudo echo "Adding Keyboard Layout"
sudo rm -r /Library/Keyboard\ Layouts/*
sudo rm -r ~/Library/Keyboard\ Layouts/*
sudo cp -r ENS.bundle /Library/Keyboard\ Layouts/
sudo cp -r ENS.bundle ~/Library/Keyboard\ Layouts/
sudo mv /Library/Preferences/com.apple.HIToolbox.plist /Library/Preferences/com.apple.HIToolbox.bak.plist
sudo mv ~/Library/Preferences/com.apple.HIToolbox.plist ~/Library/Preferences/com.apple.HIToolbox.bak.plist
sudo cp com.apple.HIToolbox.plist /Library/Preferences/
sudo cp com.apple.HIToolbox.plist ~/Library/Preferences/
sudo chown root:wheel /Library/Preferences/com.apple.HIToolbox.plist; sudo chmod 644 /Library/Preferences/com.apple.HIToolbox.plist
sudo chown root:wheel ~/Library/Preferences/com.apple.HIToolbox.plist; sudo chmod 644 ~/Library/Preferences/com.apple.HIToolbox.plist
echo "Done!"

cp fonts_for_power10k/*.ttf /Library/Fonts/ 

echo "\nINSTALLING HOMEBREW AND PACKAGES\n"
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

brew update

PKGS=(
    'adobe-creative-cloud'
    'alt-tab'
    'arc'
    'amethyst'
    'arduino'
    'appcleaner'
    'autojump'
    'betterdisplay'
    'cocoapod'
    'coconutbattery'
    'discord'
    'dropbox'
    'fliqlo'
    'fig'
    'heroic'
    'iina'
    'iterm2'
    'itsycal'
    'keka'
    'macs-fan-control'
    'moonlight'
    'neofetch'
    'node'
    'pyenv'
    'raycast'
    'rectangle'
    'romkatv/powerlevel10k/powerlevel10k'
    'rustdesk'
    'scroll-reverser'
    'setapp'
    'steam'
    'visual-studio-code'
    'wget'
    'zoom'
    'zsh-autosuggestions'
)

for PKG in "${PKGS[@]}"; do
    brew search $PKG
done

git clone https://github.com/zdharma-continuum/fast-syntax-highlighting ~/.fsh

echo "DONE!"

echo "source $(brew --prefix)/share/powerlevel10k/powerlevel10k.zsh-theme" >>~/.zshrc
echo "\n# Plugins" >>~/.zshrc
echo "[ -f $(brew --prefix)/etc/profile.d/autojump.sh ] && . /usr/local/etc/profile.d/autojump.sh" >>~/.zshrc
echo "source $(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh" >>~/.zshrc
echo "source ~/.fsh/fast-syntax-highlighting.plugin.zsh" >>~/.zshrc
echo "\n# Pyenv" >>~/.zshrc
echo 'eval "$(pyenv init --path)"' >> ~/.zprofile
echo 'eval "$(pyenv init -)"' >> ~/.zshrc

echo "copying profile file for iterm"
mkdir -p ~/.config/iterm2/AppSupport/DynamicProfiles/
cp iterm2-profiles.json  ~/.config/iterm2/AppSupport/DynamicProfiles/
echo "DONE!"

