#!/bin/bash
# Arreglo: pestanas, explorador encimado, colores de git (puntitos amarillo/verde/rojo), sin transparencia
S="$HOME/Library/Application Support/Code/User/settings.json"
cp "$S" "$S.antes-arreglo"
/usr/bin/python3 - "$S" <<'PY'
import json, re, sys
path = sys.argv[1]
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

# 1) sin transparencia (no funciono) ni imagen de fondo: superficies solidas como el modo oscuro de la web
d.pop("custom-ui-style.electron", None)
d.pop("custom-ui-style.background.url", None)
d.pop("custom-ui-style.background.opacity", None)

ss = d.get("custom-ui-style.stylesheet") or {}
for k in list(ss):
    if "tabs-container" in k or k == "html, body": ss.pop(k)
ss[".monaco-workbench"] = {"background-color": "#090909 !important"}
ss[".monaco-workbench .part.sidebar, .monaco-workbench .part.auxiliarybar, .monaco-workbench .part.editor, .monaco-workbench .part.panel"] = \
    {"clip-path": "inset(5px round 10px)"}
# pestanas: solo forma y letra (sin cambiar tamanos)
ss[".tabs-container .tab"] = {"border-radius": "8px 8px 0 0"}
ss[".tabs-container .tab .label-name"] = {"font-family": "var(--cus-mono)", "text-transform": "uppercase", "letter-spacing": ".4px"}
# titulo "Explorer" en mayusculas mono
ss[".pane-header .title, .composite.title h2, .title-label h2, .title-label .title"] = \
    {"font-family": "var(--cus-mono)", "text-transform": "uppercase", "letter-spacing": ".4px"}
# letras M / U / A de git en la fuente de puntos
ss[".monaco-list-row .monaco-decoration-itemDetails, .monaco-icon-label .label-description"] = {"font-family": "var(--cus-mono)"}
d["custom-ui-style.stylesheet"] = ss

cc = d.get("workbench.colorCustomizations") or {}
# 2) fondos solidos (arregla el explorador encimado)
SURF, EDIT = "#141414", "#0E0E0E"
for k in ["sideBar.background", "sideBarSectionHeader.background", "panel.background", "terminal.background",
          "editorGroupHeader.tabsBackground", "tab.inactiveBackground", "breadcrumb.background", "list.inactiveSelectionBackground"]:
    cc[k] = SURF
for k in ["editor.background", "editorGutter.background", "minimap.background", "editorPane.background"]:
    cc[k] = EDIT
cc.update({
  "sideBarStickyScroll.background": SURF, "sideBarStickyScroll.shadow": "#000000",
  "editorStickyScroll.background": EDIT, "editorStickyScrollHover.background": "#1A1A1A",
  "panelStickyScroll.background": SURF,
  "activityBar.background": SURF, "statusBar.background": "#090909", "statusBar.noFolderBackground": "#090909",
  "titleBar.activeBackground": "#090909", "titleBar.inactiveBackground": "#090909",
  # pestana activa = boton blanco (CART)
  "tab.activeBackground": "#F9F9F9", "tab.activeForeground": "#0E0E0E", "tab.unfocusedActiveBackground": "#E6E6E6",
  "tab.unfocusedActiveForeground": "#0E0E0E", "tab.inactiveForeground": "#C3C3C3", "tab.hoverBackground": "#262626",
  "tab.activeModifiedBorder": "#F1FA8C",
})
# 3) colores de git y errores (Dracula): puntitos y nombres en amarillo / verde / rojo
cc.update({
  "gitDecoration.modifiedResourceForeground": "#F1FA8C",
  "gitDecoration.stageModifiedResourceForeground": "#F1FA8C",
  "gitDecoration.untrackedResourceForeground": "#50FA7B",
  "gitDecoration.addedResourceForeground": "#50FA7B",
  "gitDecoration.stageDeletedResourceForeground": "#FF5555",
  "gitDecoration.deletedResourceForeground": "#FF5555",
  "gitDecoration.conflictingResourceForeground": "#FF79C6",
  "gitDecoration.ignoredResourceForeground": "#6272A4",
  "gitDecoration.renamedResourceForeground": "#8BE9FD",
  "list.errorForeground": "#FF5555",
  "list.warningForeground": "#F1FA8C",
  "editorError.foreground": "#FF5555",
  "editorWarning.foreground": "#F1FA8C",
  "problemsErrorIcon.foreground": "#FF5555",
  "problemsWarningIcon.foreground": "#F1FA8C",
  "statusBarItem.errorForeground": "#FF5555",
  "statusBarItem.warningForeground": "#F1FA8C",
})
d["workbench.colorCustomizations"] = cc
open(path, "w", encoding="utf-8").write(json.dumps(d, indent=2, ensure_ascii=False) + "\n")
print("> Arreglado")
PY
echo "> En VS Code: Cmd+Shift+P -> 'Custom UI Style: Reload'"
