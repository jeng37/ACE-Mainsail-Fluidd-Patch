#!/usr/bin/env bash
set -euo pipefail
MARK1='<!-- ACE_UI_SAFE_FIX_BEGIN -->'; MARK2='<!-- ACE_UI_SAFE_FIX_END -->'
patch_one(){ root="$1"; name="$2"; idx="$root/index.html"; [ -f "$idx" ] || { echo "[SKIP] $name nicht gefunden: $root"; return; }
 mkdir -p "$root/ace-ui"; install -m 0644 "$(dirname "$0")/ace-ui.js" "$root/ace-ui/ace-ui.js"; install -m 0644 "$(dirname "$0")/ace-ui.css" "$root/ace-ui/ace-ui.css"
 python3 - "$idx" <<'PY'
from pathlib import Path
import sys,re
p=Path(sys.argv[1]); s=p.read_text()
a='<!-- ACE_UI_SAFE_FIX_BEGIN -->'; b='<!-- ACE_UI_SAFE_FIX_END -->'
s=re.sub(re.escape(a)+r'.*?'+re.escape(b),'',s,flags=re.S)
block='''<!-- ACE_UI_SAFE_FIX_BEGIN -->\n<link rel="stylesheet" href="./ace-ui/ace-ui.css?v=20260722-2">\n<script defer src="./ace-ui/ace-ui.js?v=20260722-2"></script>\n<!-- ACE_UI_SAFE_FIX_END -->'''
if '</head>' not in s: raise SystemExit('FEHLER: </head> fehlt')
s=s.replace('</head>',block+'\n</head>',1)
p.write_text(s)
PY
 echo "[OK] $name gepatcht: $idx"; }
patch_one ~/fluidd Fluidd
patch_one ~/mainsail Mainsail
echo '[FERTIG] Browser komplett schließen und mit Strg+Umschalt+R neu laden.'
