#!/bin/bash
# Regresa los iconos de VS Code que se habian quitado + pulido final
S="$HOME/Library/Application Support/Code/User/settings.json"
cp "$S" "$S.antes-iconos"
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

# iconos que habia quitado: botones de layout arriba a la derecha (paneles y barras)
d["workbench.layoutControl.enabled"] = True
d["workbench.layoutControl.type"] = "both"
# guias de las carpetas en el explorador (para ver que esta dentro de que)
d["workbench.tree.renderIndentGuides"] = "onHover"

ss = d.get("custom-ui-style.stylesheet") or {}
# seleccion del explorador: sin recuadro gris, fondo suave redondeado
ss[".monaco-list .monaco-list-row.selected, .monaco-list .monaco-list-row.focused"] = {"border-radius": "6px", "box-shadow": "none"}
d["custom-ui-style.stylesheet"] = ss

cc = d.get("workbench.colorCustomizations") or {}
cc.update({
  "list.activeSelectionBackground": "#262626",
  "list.inactiveSelectionBackground": "#1C1C1C",
  "list.focusBackground": "#1C1C1C",
  "list.focusOutline": "#00000000",
  "list.inactiveFocusOutline": "#00000000",
  "tree.indentGuidesStroke": "#3A3A3A",
  "tree.inactiveIndentGuidesStroke": "#262626",
  "badge.background": "#F9F9F9", "badge.foreground": "#0E0E0E",
  "activityBarBadge.background": "#F9F9F9", "activityBarBadge.foreground": "#0E0E0E",
  "activityBar.activeBorder": "#F9F9F9",
})
d["workbench.colorCustomizations"] = cc
open(path, "w", encoding="utf-8").write(json.dumps(d, indent=2, ensure_ascii=False) + "\n")
print("> Listo")
PY
echo "> En VS Code: Cmd+Shift+P -> 'Custom UI Style: Reload'"
