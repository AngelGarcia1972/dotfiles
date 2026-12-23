#!/bin/bash
# Titulos en MAYUSCULAS mas chiquitos. Uso: bash vscode-titulos.sh [tamano]   (por defecto 11)
SIZE="${1:-11}"
S="$HOME/Library/Application Support/Code/User/settings.json"
cp "$S" "$S.antes-titulos"
/usr/bin/python3 - "$S" "$SIZE" <<'PY'
import json, re, sys
path, size = sys.argv[1], sys.argv[2]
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
ss = d.get("custom-ui-style.stylesheet") or {}
n = 0
for sel, props in ss.items():
    if props.get("text-transform") == "uppercase":
        props["font-size"] = f"{size}px !important"
        props["letter-spacing"] = ".2px"
        n += 1
d["custom-ui-style.stylesheet"] = ss
open(path, "w", encoding="utf-8").write(json.dumps(d, indent=2, ensure_ascii=False) + "\n")
print(f"> {n} grupos de titulos ahora en {size}px")
PY
echo "> En VS Code: Cmd+Shift+P -> 'Custom UI Style: Reload'"
