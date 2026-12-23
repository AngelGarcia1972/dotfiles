# Prompt blanco y negro estilo WALLHACK
if (( ${+functions[p10k]} )); then
  # Con Powerlevel10k: solo ajustamos sus colores
  typeset -g POWERLEVEL9K_DIR_FOREGROUND=255 POWERLEVEL9K_DIR_SHORTENED_FOREGROUND=250
  typeset -g POWERLEVEL9K_DIR_ANCHOR_FOREGROUND=255 POWERLEVEL9K_DIR_CONTENT_EXPANSION='${(U)P9K_CONTENT}'
  typeset -g POWERLEVEL9K_VCS_CLEAN_FOREGROUND=250 POWERLEVEL9K_VCS_MODIFIED_FOREGROUND=255
  typeset -g POWERLEVEL9K_VCS_UNTRACKED_FOREGROUND=255 POWERLEVEL9K_VCS_CONTENT_EXPANSION='${(U)P9K_CONTENT}'
  typeset -g POWERLEVEL9K_PROMPT_CHAR_OK_VIINS_FOREGROUND=255 POWERLEVEL9K_PROMPT_CHAR_ERROR_VIINS_FOREGROUND=255
  typeset -g POWERLEVEL9K_PROMPT_CHAR_OK_VIINS_CONTENT_EXPANSION='>' POWERLEVEL9K_PROMPT_CHAR_ERROR_VIINS_CONTENT_EXPANSION='X'
  typeset -g POWERLEVEL9K_TIME_FOREGROUND=244 POWERLEVEL9K_COMMAND_EXECUTION_TIME_FOREGROUND=244
  p10k reload
else
  # Sin Powerlevel10k (Mac nueva): prompt propio
  autoload -Uz vcs_info
  zstyle ':vcs_info:git:*' formats ' %b'
  zstyle ':vcs_info:*' enable git
  _wh_precmd() { vcs_info }
  autoload -Uz add-zsh-hook && add-zsh-hook precmd _wh_precmd
  setopt prompt_subst
  # carpeta en MAYUSCULAS blanca, rama de git en gris, ">" blanco o "X" si el comando fallo
  PROMPT='%F{255}${(U)${(%):-%~}}%f%F{244}${(U)vcs_info_msg_0_}%f %(?.%F{255}>.%F{255}X)%f '
  RPROMPT='%F{244}%*%f'
fi

# Autocompletado (menu mientras escribes + sugerencias en gris + colores)
if [[ ! -f ~/.config/wallhack/plugins/.v2 && -f ~/.config/wallhack/plugins.tgz ]]; then
  mkdir -p ~/.config/wallhack/plugins
  tar xzf ~/.config/wallhack/plugins.tgz -C ~/.config/wallhack/plugins zsh-autocomplete zsh-autosuggestions zsh-syntax-highlighting 2>/dev/null
  tar xzf ~/.config/wallhack/plugins.tgz -C ~/.config/wallhack autocompletar.zsh 2>/dev/null
  touch ~/.config/wallhack/plugins/.v2
fi
[[ -f ~/.config/wallhack/autocompletar.zsh ]] && source ~/.config/wallhack/autocompletar.zsh

# Comando "code" para abrir VS Code desde la terminal (code . / code archivo)
for _wh_vsc in "/Applications/Visual Studio Code.app" "$HOME/Applications/Visual Studio Code.app" \
               "$HOME/Downloads/Visual Studio Code.app" "$HOME/Desktop/Visual Studio Code.app"; do
  if [[ -x "$_wh_vsc/Contents/Resources/app/bin/code" ]]; then
    path=("$_wh_vsc/Contents/Resources/app/bin" $path); break
  fi
done
unset _wh_vsc
(( $+commands[code] )) || code() { open -a "Visual Studio Code" "$@" }
