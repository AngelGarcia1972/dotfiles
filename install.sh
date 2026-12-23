#!/bin/bash
# dotfiles de David — terminal estilo WALLHACK (+ VS Code opcional)
#
# Mac nueva (sin git):
#   curl -fsSL https://raw.githubusercontent.com/AngelGarcia1972/dotfiles/main/install.sh | bash
# Con VS Code:
#   curl -fsSL https://raw.githubusercontent.com/AngelGarcia1972/dotfiles/main/install.sh | bash -s -- --vscode
set -e
REPO="AngelGarcia1972/dotfiles"
VSCODE=0; NORESTART=0
for a in "$@"; do
  case "$a" in --vscode) VSCODE=1 ;; --no-restart) NORESTART=1 ;; esac
done

# 1) Conseguir los archivos (clon local o descarga del repo)
SRC="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd)"
if [[ ! -d "$SRC/wallhack" ]]; then
  TMP=$(mktemp -d)
  echo "> Descargando $REPO..."
  curl -fsSL "https://codeload.github.com/$REPO/tar.gz/refs/heads/main" | tar xz -C "$TMP"
  SRC="$TMP/dotfiles-main"
fi

WH="$HOME/.config/wallhack"
mkdir -p "$WH" "$HOME/Library/Fonts"

echo "> Terminal: banner, prompt, autocompletado, T-rex"
cp -R "$SRC/wallhack/." "$WH/"
touch "$WH/plugins/.v2"
cp "$WH/DepartureMono-Regular.ttf" "$HOME/Library/Fonts/"
touch "$HOME/.hushlogin"

echo "> ~/.zshrc"
touch "$HOME/.zshrc"
if ! grep -q "wallhack banner" "$HOME/.zshrc"; then
  cp "$HOME/.zshrc" "$HOME/.zshrc.backup-wallhack"
  { printf '# >>> wallhack banner >>>\n[[ -o interactive && -f ~/.config/wallhack/banner.zsh ]] && source ~/.config/wallhack/banner.zsh\n# <<< wallhack banner <<<\n\n'; cat "$HOME/.zshrc.backup-wallhack"; } > "$HOME/.zshrc"
fi
grep -q "wallhack prompt" "$HOME/.zshrc" || printf '\n# >>> wallhack prompt >>>\n[[ -f ~/.config/wallhack/prompt.zsh ]] && source ~/.config/wallhack/prompt.zsh\n# <<< wallhack prompt <<<\n' >> "$HOME/.zshrc"

# 2) VS Code (opcional)
if (( VSCODE )); then
  echo "> VS Code"
  cp -R "$SRC/vscode/." "$WH/"
  for s in vscode-wallhack vscode-arreglo vscode-pestanas vscode-iconos vscode-titulos; do
    bash "$WH/$s.sh" >/dev/null 2>&1 && echo "  ok $s" || echo "  fallo $s"
  done
  echo "  En VS Code: Cmd+Shift+P -> 'Custom UI Style: Reload'"
fi

# 3) Perfil 'Wallhack' de Terminal (se aplica con Terminal cerrada para que se quede guardado)
cat > /tmp/wh-finish.sh <<'FIN'
#!/bin/bash
WH="$HOME/.config/wallhack"; PB=/usr/libexec/PlistBuddy; P=/tmp/wh-terminal.plist
for i in $(seq 1 120); do pgrep -xq Terminal || break; sleep 0.5; done
sleep 1
defaults export com.apple.Terminal "$P" 2>/dev/null || echo '{}' | plutil -convert xml1 -o "$P" -
$PB -c "Add ':Window Settings' dict" "$P" 2>/dev/null
$PB -c "Delete ':Window Settings:Wallhack'" "$P" 2>/dev/null
$PB -c "Add ':Window Settings:Wallhack' dict" "$P"
$PB -c "Merge '$WH/Wallhack.plist' ':Window Settings:Wallhack'" "$P"
for k in "Default Window Settings" "Startup Window Settings"; do
  $PB -c "Delete ':$k'" "$P" 2>/dev/null; $PB -c "Add ':$k' string Wallhack" "$P"
done
$PB -c "Delete ':NSQuitAlwaysKeepsWindows'" "$P" 2>/dev/null; $PB -c "Add ':NSQuitAlwaysKeepsWindows' bool false" "$P"
defaults import com.apple.Terminal "$P"; rm -f "$P"
rm -rf "$HOME/Library/Saved Application State/com.apple.Terminal.savedState"
sleep 1; open -a Terminal
FIN

echo ""
if (( NORESTART )); then
  echo "> LISTO. Para aplicar el perfil de Terminal corre: bash /tmp/wh-finish.sh (con Terminal cerrada)"
else
  osascript -e 'do shell script "nohup /bin/bash /tmp/wh-finish.sh > /tmp/wh-finish.log 2>&1 &"'
  echo "> LISTO. Terminal se va a cerrar y abrir sola con el estilo WALLHACK."
  sleep 2
  osascript -e 'tell application "Terminal" to quit' 2>/dev/null || true
fi
