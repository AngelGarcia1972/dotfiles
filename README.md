# dotfiles · estilo WALLHACK

Mi terminal (y VS Code) con el estilo de [wallhack.com](https://wallhack.com): negro, blanco, fuente de puntos y un T-rex en matriz de puntos.

## Instalar en una Mac nueva

```bash
curl -fsSL https://raw.githubusercontent.com/AngelGarcia1972/dotfiles/main/install.sh | bash
```

Con VS Code también:

```bash
curl -fsSL https://raw.githubusercontent.com/AngelGarcia1972/dotfiles/main/install.sh | bash -s -- --vscode
```

No necesita `git` ni Homebrew. Terminal se cierra y se abre sola con el estilo aplicado.

## Qué incluye

| | |
|---|---|
| `wallhack/banner.zsh` | T-rex relleno con sombreado, reloj de matriz de puntos y datos del sistema |
| `wallhack/prompt.zsh` | Prompt blanco y negro, comando `code` |
| `wallhack/autocompletar.zsh` | Menú mientras escribes, sugerencias en gris, colores |
| `wallhack/plugins/` | zsh-autocomplete, zsh-autosuggestions, zsh-syntax-highlighting |
| `wallhack/Wallhack.plist` | Perfil de Terminal: fondo negro, Departure Mono 12pt, cursor `_`, 80×24 |
| `vscode/` | Dracula + interfaz WALLHACK + íconos de puntos (opcional) |

## Actualizar el repo cuando cambio algo

```bash
cp -R ~/.config/wallhack/{banner.zsh,prompt.zsh,autocompletar.zsh,*.ans} ~/dotfiles/wallhack/
cd ~/dotfiles && git add -A && git commit -m "Actualiza terminal" && git push
```

Comandos útiles: `wh_banner` vuelve a mostrar el banner.

Créditos: Departure Mono (OFL), Inter (OFL), plugins de zsh-users y marlonrichert (MIT), íconos basados en Material Icon Theme (MIT).
