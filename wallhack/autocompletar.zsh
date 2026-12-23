# Autocompletado estilo WALLHACK (se carga desde prompt.zsh)
WH=~/.config/wallhack

# Historial
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt share_history hist_ignore_all_dups hist_reduce_blanks inc_append_history

# Sin importar mayusculas ("cd ca" -> CAEPSI)
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
# Colores de las listas: carpetas en blanco, archivos en gris claro (sin rojo/azul)
zstyle ':completion:*' list-colors 'di=1;38;5;255' 'ln=38;5;250' 'ex=38;5;255' 'fi=38;5;250' 'ma=48;5;236;38;5;255'
zstyle ':completion:*:*:*:*:descriptions' format '%F{238}── %F{244}%d%f'
zstyle ':completion:*:messages' format '%F{244}%d%f'
zstyle ':completion:*:warnings' format '%F{244}SIN COINCIDENCIAS%f'
# ls en blanco y negro (carpetas en blanco, todo lo demas gris)
export CLICOLOR=1
export LSCOLORS=Hxhxhxhxhxhxhxhxhxhxhx

# 1) Menu que aparece solo mientras escribes (zsh-autocomplete; ya incluye compinit)
if [[ -f $WH/plugins/zsh-autocomplete/zsh-autocomplete.plugin.zsh ]]; then
  zstyle ':autocomplete:*' min-input 1            # empieza a sugerir desde la 1a letra
  zstyle -e ':autocomplete:*:*' list-lines 'reply=( $(( LINES / 3 )) )'   # menu de 1/3 de la ventana
  source $WH/plugins/zsh-autocomplete/zsh-autocomplete.plugin.zsh
else
  autoload -Uz compinit && compinit -d "$WH/.zcompdump"
  zstyle ':completion:*' menu select
fi

# 2) Sugerencia en gris de tu historial (aceptar con flecha derecha)
if [[ -f $WH/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
  ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=242'
  ZSH_AUTOSUGGEST_STRATEGY=(history)
  source $WH/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
fi

# 3) Colores mientras escribes (siempre al final)
if [[ -f $WH/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
  source $WH/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
  typeset -gA ZSH_HIGHLIGHT_STYLES
  for k in command builtin alias function precommand reserved-word hashed-command arg0 \
           single-quoted-argument double-quoted-argument default; do
    ZSH_HIGHLIGHT_STYLES[$k]='fg=white'
  done
  ZSH_HIGHLIGHT_STYLES[path]='fg=white,underline'
  ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=red'
  ZSH_HIGHLIGHT_STYLES[comment]='fg=244'
fi

# (se repite al final por si zsh-autocomplete puso sus propios colores)
zstyle ':completion:*' list-colors 'di=1;38;5;255' 'ln=38;5;250' 'ex=38;5;255' 'fi=38;5;250' 'ma=48;5;236;38;5;255'
zstyle ':completion:*:*:*:*:descriptions' format '%F{238}── %F{244}%d%f'
