#!/usr/bin/env bash
# RSCode에서 Java Quick Fix(import 추가 등)를 선택해도 반영되지 않는 문제를 우회한다.
# 원인: RSCode가 redhat.java의 resolveCodeAction에 취소 토큰을 undefined로 넘긴다.
# Java 확장이 업데이트되면 패치가 사라지므로 다시 실행한다. 여러 번 실행해도 안전하다.
# 사용법: ./patch-java-quickfix.sh  (실행 후 RSCode에서 Developer: Reload Window)
set -euo pipefail

python3 - "${RSCODE_EXTENSIONS_DIR:-$HOME/.rscode/extensions}" <<'PY'
import glob, os, re, shutil, sys

TOKEN = "{isCancellationRequested:!1,onCancellationRequested:()=>({dispose(){}})}"
ORIGINAL = re.compile(r"(resolveCodeAction:async\(\w+,\w+)(,\w+\)=>\{const \w+=\w+\.getClient\(\))")
PATCHED = re.compile(r"resolveCodeAction:async\(\w+,\w+=" + re.escape(TOKEN))

files = sorted(glob.glob(os.path.join(sys.argv[1], "redhat.java-*", "dist", "extension.js")))
if not files:
    print("  redhat.java 확장이 없어 건너뜁니다.")
for path in files:
    name = os.path.basename(os.path.dirname(os.path.dirname(path)))
    with open(path, encoding="utf-8", newline="") as f:
        src = f.read()
    if PATCHED.search(src):
        print(f"  {name}: 이미 적용됨")
        continue
    if len(ORIGINAL.findall(src)) != 1:
        print(f"  {name}: 확장 코드가 달라져 건너뜁니다. Quick Fix가 되는지 직접 확인하세요.")
        continue
    shutil.copy2(path, path + ".bak-quickfix")
    tmp = path + ".tmp"
    with open(tmp, "w", encoding="utf-8", newline="") as f:
        f.write(ORIGINAL.sub(lambda m: f"{m[1]}={TOKEN}{m[2]}", src))
    shutil.copymode(path, tmp)
    os.replace(tmp, path)
    print(f"  {name}: 적용 완료 (RSCode에서 Developer: Reload Window 실행)")
PY
