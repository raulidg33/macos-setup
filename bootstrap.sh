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

echo "==> Dock"
dock_apps=(
  /System/Applications/Apps.app
  /Applications/Crest.app
  /System/Applications/Messages.app
  /Applications/WhatsApp.app
  /Applications/Discord.app
  /System/Applications/Mail.app
  /Applications/Ghostty.app
  /Applications/Zed.app
  "/Applications/Visual Studio Code.app"
  /System/Applications/Calendar.app
  /System/Applications/Reminders.app
  /System/Applications/Notes.app
  "/Applications/Microsoft Excel.app"
  "/Applications/Microsoft Word.app"
  "/Applications/Windows App.app"
  "/System/Applications/iPhone Mirroring.app"
  /System/Applications/Music.app
  "/System/Applications/App Store.app"
  "/System/Applications/System Settings.app"
)
# carpeta: ruta, orden (1 nombre, 2 fecha agregado), vista (0 pila, 1 carpeta)
dock_folder() {
  defaults write com.apple.dock persistent-others -array-add "<dict><key>tile-type</key><string>directory-tile</string><key>tile-data</key><dict><key>file-data</key><dict><key>_CFURLString</key><string>file://${1// /%20}/</string><key>_CFURLStringType</key><integer>15</integer></dict><key>arrangement</key><integer>$2</integer><key>displayas</key><integer>$3</integer><key>showas</key><integer>0</integer></dict></dict>"
}
defaults write com.apple.dock persistent-apps -array
for app in $dock_apps; do
  [[ -d $app ]] && defaults write com.apple.dock persistent-apps -array-add "<dict><key>tile-data</key><dict><key>file-data</key><dict><key>_CFURLString</key><string>$app</string><key>_CFURLStringType</key><integer>0</integer></dict></dict></dict>"
done
defaults write com.apple.dock persistent-others -array
dock_folder ~/Downloads 2 0
drive=(~/Library/CloudStorage/GoogleDrive-*/"My Drive"(N))   # aparece al iniciar sesión en Google Drive
[[ -n $drive ]] && dock_folder "$drive[1]" 1 1
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock show-recents -bool false
defaults write com.apple.dock tilesize -int 44
killall Dock

echo "==> Servicios"
brew services start postgresql@18

echo "\nListo. Cierra sesión para activar el teclado ENS y sigue los pasos manuales del README."
