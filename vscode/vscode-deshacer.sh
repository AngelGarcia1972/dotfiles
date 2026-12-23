#!/bin/bash
S="$HOME/Library/Application Support/Code/User/settings.json"
if [[ -f "$S.antes-wallhack" ]]; then cp "$S.antes-wallhack" "$S"; echo "> VS Code regreso a como estaba."; else echo "> No encontre respaldo."; fi
