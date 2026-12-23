#!/bin/bash
# VS Code con el estilo de wallhack.com (modo oscuro) + Dracula + iconos de puntos
WH="$HOME/.config/wallhack"
S="$HOME/Library/Application Support/Code/User/settings.json"
[[ -f "$S.antes-wallhack" ]] || cp "$S" "$S.antes-wallhack"
CODE=$(command -v code || echo "/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code")

echo "> Instalando fuente Inter..."
mkdir -p "$HOME/Library/Fonts" && cp "$WH"/Inter-*.ttf "$HOME/Library/Fonts/" && echo "  ok"
echo "> Actualizando iconos de puntos (Material convertido a puntos)..."
"$CODE" --install-extension "$WH/wallhack-dot-icons.vsix" --force >/dev/null 2>&1 && echo "  ok" || echo "  (fallo)"
"$CODE" --install-extension dracula-theme.theme-dracula >/dev/null 2>&1
"$CODE" --install-extension subframe7536.custom-ui-style >/dev/null 2>&1

/usr/bin/python3 - "$S" "$WH" <<'PY'
import json, re, sys
path, wh = sys.argv[1], sys.argv[2]
src = open(path, encoding="utf-8").read()
def strip_jsonc(s):
    out, i, n, in_str = [], 0, len(s), False
    while i < n:
        c = s[i]
        if in_str:
            out.append(c)
            if c == "\\": out.append(s[i+1]); i += 2; continue
            if c == '"': in_str = False
            i += 1; continue
        if c == '"': in_str = True; out.append(c); i += 1; continue
        if s.startswith("//", i):
            j = s.find("\n", i); i = n if j < 0 else j; continue
        if s.startswith("/*", i):
            j = s.find("*/", i + 2); i = n if j < 0 else j + 2; continue
        out.append(c); i += 1
    return re.sub(r",(\s*[}\]])", r"\1", "".join(out))
d = json.loads(strip_jsonc(src) or "{}")

d["workbench.colorTheme"] = "Dracula Theme"
d["workbench.iconTheme"] = "wallhack-dots"
d["window.titleBarStyle"] = "custom"
d["custom-ui-style.font.sansSerif"] = "Inter"
d["custom-ui-style.font.monospace"] = "Departure Mono"
d["custom-ui-style.stylesheet"] = json.load(open(f"{wh}/wallhack_css.json"))
d["custom-ui-style.background.url"] = f"file://{wh}/wallhack-bg.png"
d["custom-ui-style.background.opacity"] = 0.85

T = "#00000000"
cc = d.get("workbench.colorCustomizations") or {}
for k in ["sideBar.background", "sideBarSectionHeader.background", "activityBar.background", "statusBar.background",
          "statusBar.noFolderBackground", "titleBar.activeBackground", "titleBar.inactiveBackground",
          "editorGroupHeader.tabsBackground", "tab.activeBackground", "tab.inactiveBackground", "panel.background",
          "terminal.background", "breadcrumb.background", "editorGutter.background", "minimap.background",
          "editorPane.background", "list.inactiveSelectionBackground"]:
    cc[k] = T
cc.update({
  "editor.background": "#0E0E0EB3",
  "foreground": "#C3C3C3", "sideBar.foreground": "#C3C3C3", "sideBarTitle.foreground": "#F9F9F9",
  "sideBarSectionHeader.foreground": "#F9F9F9", "statusBar.foreground": "#C3C3C3",
  "tab.inactiveForeground": "#C3C3C3", "tab.activeForeground": "#0E0E0E",
  "descriptionForeground": "#F9F9F9BF", "icon.foreground": "#C3C3C3",
  "list.hoverBackground": "#262626D9", "list.activeSelectionBackground": "#F9F9F914",
  "list.activeSelectionForeground": "#F9F9F9", "list.focusOutline": "#00000000",
  "button.background": "#F9F9F9", "button.foreground": "#0E0E0E", "button.hoverBackground": "#E6E6E6",
  "focusBorder": "#525252", "editorGroup.border": T, "sideBar.border": T, "panel.border": T,
  "tab.border": T, "tab.activeBorder": T, "tab.activeBorderTop": T, "titleBar.border": T, "statusBar.border": T,
  "activityBar.border": T, "editorGroupHeader.tabsBorder": T, "sideBarSectionHeader.border": T,
})
d["workbench.colorCustomizations"] = cc
open(path, "w", encoding="utf-8").write(json.dumps(d, indent=2, ensure_ascii=False) + "\n")
print("> settings.json actualizado")
PY
echo ""
echo "> ULTIMO PASO en VS Code: Cmd+Shift+P -> 'Custom UI Style: Reload' -> Enter"
echo "  Si algo no cambia: Cmd+Q y vuelve a abrir VS Code."
