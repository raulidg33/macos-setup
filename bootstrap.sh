#!/bin/zsh
# Configura un Mac recién formateado. Se puede volver a ejecutar sin problema.
cd "${0:A:h}"
export XDG_CONFIG_HOME="$HOME/.config"   # igual que .zshrc; brew guarda ahí los taps de confianza

echo "==> Homebrew"
if [[ ! -x /opt/homebrew/bin/brew ]]; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"

echo "==> Paquetes"
brew trust --tap nikitabobko/tap pakerwreah/calendr   # los taps ajenos requieren confianza explícita
brew bundle --file=Brewfile || echo "!! Algunos paquetes fallaron: revisa arriba y vuelve a ejecutar"

echo "==> Dotfiles (stow)"
mkdir -p ~/.config ~/.claude ~/.nvm
stow --no-folding --dir=. --target="$HOME" home
# Karabiner no detecta cambios si karabiner.json es un symlink: se enlaza la carpeta completa
[[ -L ~/.config/karabiner ]] || { rm -rf ~/.config/karabiner; ln -s "$PWD/karabiner" ~/.config/karabiner; }

echo "==> Layout de teclado ENS"
mkdir -p ~/Library/Keyboard\ Layouts
cp -R keyboard/ENS.bundle ~/Library/Keyboard\ Layouts/
if ! defaults read com.apple.HIToolbox AppleEnabledInputSources 2>/dev/null | grep -q '"KeyboardLayout Name" = ENS'; then
  defaults write com.apple.HIToolbox AppleEnabledInputSources -array-add \
    '<dict><key>InputSourceKind</key><string>Keyboard Layout</string><key>KeyboardLayout ID</key><integer>-11520</integer><key>KeyboardLayout Name</key><string>ENS</string></dict>'
fi

echo "==> Preferencias de apps"
for f in prefs/*.plist; do defaults import "${f:t:r}" "$f"; done
mkdir -p ~/Library/Application\ Support/com.nuebling.mac-mouse-fix
cp prefs/mac-mouse-fix/config.plist ~/Library/Application\ Support/com.nuebling.mac-mouse-fix/
killall cfprefsd 2>/dev/null

echo "==> Servicios"
brew services start postgresql@18

echo "\nListo. Cierra sesión para activar el teclado ENS y sigue los pasos manuales del README."
