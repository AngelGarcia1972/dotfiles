#!/bin/bash
# Pestanas oscuras estilo botones de wallhack.com (sin bloque blanco)
S="$HOME/Library/Application Support/Code/User/settings.json"
cp "$S" "$S.antes-pestanas"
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
cc = d.get("workbench.colorCustomizations") or {}
cc.update({
  # activa: mismo negro que el editor (se une con el codigo), texto blanco y linea blanca arriba
  "tab.activeBackground": "#0E0E0E",
  "tab.activeForeground": "#F9F9F9",
  "tab.activeBorderTop": "#F9F9F9",
  "tab.activeBorder": "#0E0E0E",
  "tab.unfocusedActiveBackground": "#0E0E0E",
  "tab.unfocusedActiveForeground": "#C3C3C3",
  "tab.unfocusedActiveBorderTop": "#525252",
  # inactivas: gris oscuro, texto atenuado
  "tab.inactiveBackground": "#141414",
  "tab.inactiveForeground": "#8A8A8A",
  "tab.unfocusedInactiveForeground": "#6A6A6A",
  "tab.hoverBackground": "#1C1C1C",
  "tab.hoverForeground": "#F9F9F9",
  "tab.border": "#090909",
  "editorGroupHeader.tabsBackground": "#141414",
})
d["workbench.colorCustomizations"] = cc
open(path, "w", encoding="utf-8").write(json.dumps(d, indent=2, ensure_ascii=False) + "\n")
print("> Pestanas arregladas (se aplica al instante)")
PY
