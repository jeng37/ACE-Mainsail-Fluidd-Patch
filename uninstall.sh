#!/usr/bin/env bash
set -euo pipefail
for root in ~/fluidd ~/mainsail; do
 [ -f "$root/index.html" ] || continue
 python3 - "$root/index.html" <<'PY'
from pathlib import Path
import sys,re
p=Path(sys.argv[1]);s=p.read_text();s=re.sub(r'<!-- ACE_UI_SAFE_FIX_BEGIN -->.*?<!-- ACE_UI_SAFE_FIX_END -->\s*','',s,flags=re.S);p.write_text(s)
PY
 rm -rf "$root/ace-ui"
 echo "[OK] entfernt: $root"
done
