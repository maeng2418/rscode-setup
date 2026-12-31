#!/usr/bin/env bash
# 현재 Mac의 RSCode 설정과 프로필별 확장 목록을 이 레포로 다시 내보낸다.
# 확장을 추가/삭제하거나 설정을 바꾼 뒤 실행하고 git commit 하면 된다.
set -euo pipefail
cd "$(dirname "$0")"

cp "$HOME/.rscode/User/settings.json" settings.json
rscode --list-extensions > profiles/default.txt
rscode --profile Spring --list-extensions > profiles/spring.txt
rscode --profile FullStack --list-extensions > profiles/fullstack.txt
git status --short
