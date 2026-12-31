#!/usr/bin/env bash
# Spring / FullStack 프로필이 Default 프로필의 설정·단축키·스니펫·태스크를 공유하게 한다.
# RSCode가 실행 중이면 변경이 덮어써지므로 반드시 종료(⌘Q) 후 실행한다.
set -euo pipefail
if ps -axo command | grep "^/Applications/RSCode.app/Contents/MacOS/" >/dev/null; then
  echo "RSCode가 실행 중입니다. ⌘Q로 종료한 뒤 다시 실행하세요."; exit 1
fi
python3 - "$HOME/.rscode/User/globalStorage/storage.json" <<'PY'
import json, sys
path = sys.argv[1]
d = json.load(open(path))
for p in d.get("userDataProfiles", []):
    if p["name"] in ("Spring", "FullStack"):
        p["useDefaultFlags"] = {"settings": True, "keybindings": True, "snippets": True, "tasks": True}
        print("  연결:", p["name"])
json.dump(d, open(path, "w"), indent=4)
PY
