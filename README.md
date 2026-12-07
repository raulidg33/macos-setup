# macOS setup

Configuración de mi Mac: apps (`Brewfile`), dotfiles (`home/`, enlazados con stow), layout de teclado ENS, Karabiner, preferencias de apps (`prefs/`) y respaldo horario con rclone (`crontab`).

> Repo pública: aquí no van credenciales, `.gitconfig`, `rclone.conf`, `.rayconfig` ni el plist de BetterDisplay.

## Antes de formatear

**Datos que no están en ningún otro lado**
- [ ] `pg_dumpall > ~/Google\ Drive/backup/postgres.sql`
- [ ] Ejecutar a mano el último respaldo de rclone (las dos líneas de `crontab`) y revisar que termine sin errores
- [ ] Copiar a Drive lo que rclone no respalda: `~/game-dev`, `~/Calibre Library`, `~/Music`, `~/Downloads`, `~/Documents` y las fuentes de `~/Library/Fonts`
- [ ] Crest: confirmar que sincroniza; si no, copiar `~/Library/Application Support/Crest` a Drive
- [ ] Chats y memoria de Claude Code (terminal y extensión de VSCode): copiar `~/.claude/projects` a Drive (1,4 GB)
- [ ] WireGuard → Export Tunnels to Zip → guardar en Strongbox (tiene llaves privadas)

**Credenciales (en Strongbox, nunca en la repo)**
- [ ] `~/.config/rclone/rclone.conf` (sin él no se pueden restaurar los proyectos)
- [ ] `~/.gitconfig`
- [ ] Strongbox: confirmar que sabes la contraseña maestra y si usas un key file
- [ ] Licencia de Mac Mouse Fix (correo de Gumroad)

**Exportaciones de apps (a Drive)**
- [ ] Raycast → Settings → Advanced → Export
- [ ] BetterDisplay → Settings → exportar configuración

## Después de formatear

1. Inicia sesión en la App Store (la necesita `mas`).
2. Clona la repo y ejecuta el bootstrap:
   ```sh
   xcode-select --install
   git clone https://github.com/raulidg33/macos-setup.git ~/macos-setup
   ~/macos-setup/bootstrap.sh
   ```
3. Cierra sesión y vuelve a entrar para activar el teclado ENS (Ajustes → Teclado → Fuentes de entrada).

### Restaurar proyectos (en este orden)

1. Copiar `rclone.conf` desde Strongbox a `~/.config/rclone/`.
2. Restaurar:
   ```sh
   rclone copy gdrive:work/workdev ~/workdev
   rclone copy gdrive:personal/projects ~/projects
   ```
3. **Solo después**, activar el respaldo horario: `crontab ~/macos-setup/crontab`.
   Si se activa antes, `rclone sync` deja Drive igual que las carpetas locales vacías y **borra el respaldo**.

`node_modules` y `venv` no se respaldan: reinstalar dependencias en cada proyecto.

Chats de Claude Code: copiar desde Drive a `~/.claude/projects`. Solo aparecen si los proyectos quedaron en las mismas rutas.

### Pasos manuales

- **Setapp:** instalar Bartender, AlDente Pro, CleanMyMac e Image2icon. Sus preferencias ya quedaron importadas.
- **Mac Mouse Fix:** volver a ingresar la licencia.
- **Karabiner-Elements:** abrirlo y aprobar su driver en Ajustes del Sistema. En Ajustes → Teclado, «Al presionar 🌐» → «No hacer nada». Si fn sola no responde, revisar con su EventViewer.
- **Raycast / BetterDisplay:** importar desde Drive.
- **Dock:** la carpeta de Google Drive solo se agrega si ya iniciaste sesión en Drive. Si no, vuelve a ejecutar `./bootstrap.sh` después de iniciar sesión (es seguro repetirlo).
- **WireGuard:** importar los túneles.
- **Git y GitHub:** `gh auth login && gh auth setup-git`, luego `git config --global user.name/user.email`.
- **gcloud:** `gcloud auth login` y `gcloud auth application-default login` con la cuenta personal (configuración global). Los proyectos de empresa llevan su propio `.envrc` (`CLOUDSDK_CONFIG`, `GOOGLE_APPLICATION_CREDENTIALS`), que direnv carga al entrar a la carpeta y descarga al salir.
- **Node:** `nvm install --lts && corepack enable` (pnpm viene con corepack).
- **Python:** `uv python install`, y las herramientas:
  `uv tool install graphifyy markitdown xlsx2csv makelive python-miio xiao-cli playwright`
- **Flutter:** `fvm global stable`. Dentro de un proyecto que necesite otra versión: `fvm use <versión>`. Luego `flutter doctor`.
- **Postgres:** `psql -d postgres -f postgres.sql`.
- **Claude Code:** instalar codebase-memory-mcp (los hooks de `home/.claude/hooks` dependen de él) y registrar los MCP:
  ```sh
  claude mcp add --scope user codebase-memory-mcp -- ~/.local/bin/codebase-memory-mcp
  claude mcp add --scope user playwright -- pnpm dlx @playwright/mcp@latest --headless
  ```
  Los plugins se reinstalan solos desde `settings.json`.
- **VSCode / Chrome / Crest:** iniciar sesión para sincronizar.

## Mantener al día

Los archivos de `home/` y `karabiner/` son symlinks, así que los cambios hechos desde las apps quedan en la repo. Para lo demás:

```sh
brew bundle dump --file=- --describe   # comparar con el Brewfile
crontab -l > crontab
for f in prefs/*.plist; do defaults export "${f:t:r}" "$f" && plutil -convert xml1 "$f"; done
cp ~/Library/Application\ Support/com.nuebling.mac-mouse-fix/config.plist prefs/mac-mouse-fix/
plutil -remove License prefs/mac-mouse-fix/config.plist
```
