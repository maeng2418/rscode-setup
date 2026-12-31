#!/usr/bin/env bash
# 새 Mac에 RSCode 개발 환경(프로필 3개 + JDK 17)을 재현한다.
# 사용법: ./install.sh
set -euo pipefail

cd "$(dirname "$0")"
REPO="$(pwd)"
USER_DIR="$HOME/.rscode/User"
STORAGE="$USER_DIR/globalStorage/storage.json"

say() { printf '\n\033[1m[%s] %s\033[0m\n' "$1" "$2"; }

[ "$(uname -m)" = "arm64" ] || echo "경고: Intel Mac입니다. JDK 경로(/opt/homebrew)가 달라 Java 설정을 수정해야 합니다."
command -v brew >/dev/null || { echo "Homebrew가 필요합니다: https://brew.sh"; exit 1; }

say 1/6 "Homebrew 패키지 설치 (RSCode, JDK 17)"
brew bundle --file="$REPO/Brewfile"

say 2/6 "JAVA_HOME / Gradle 설정"
grep -q "openjdk@17" "$HOME/.zshrc" 2>/dev/null || cat "$REPO/zshrc.snippet" >> "$HOME/.zshrc"
mkdir -p "$HOME/.gradle"; touch "$HOME/.gradle/gradle.properties"
while IFS= read -r line; do
  grep -qxF "$line" "$HOME/.gradle/gradle.properties" || echo "$line" >> "$HOME/.gradle/gradle.properties"
done < "$REPO/gradle.properties"

say 3/6 "사용자 설정 복사"
mkdir -p "$USER_DIR"
[ -f "$USER_DIR/settings.json" ] && cp "$USER_DIR/settings.json" "$USER_DIR/settings.json.bak.$(date +%s)"
cp "$REPO/settings.json" "$USER_DIR/settings.json"

say 4/6 "Default 프로필 확장 설치"
while read -r ext; do [ -n "$ext" ] && rscode --install-extension "$ext" >/dev/null; done < "$REPO/profiles/default.txt"

# 프로필은 CLI로 만들 수 없어서, 임시 폴더를 해당 프로필로 열어 생성한다.
create_profile() {
  local name="$1" tmp
  if rscode --profile "$name" --list-extensions >/dev/null 2>&1; then return; fi
  tmp="$(mktemp -d)"
  rscode --new-window --profile "$name" "$tmp"
  for _ in $(seq 1 60); do
    rscode --profile "$name" --list-extensions >/dev/null 2>&1 && return
    sleep 1
  done
  echo "프로필 '$name' 생성 실패"; exit 1
}

say 5/6 "Spring / FullStack 프로필 생성 및 확장 설치"
for pair in "Spring:spring" "FullStack:fullstack"; do
  name="${pair%%:*}"; file="${pair##*:}"
  create_profile "$name"
  while read -r ext; do [ -n "$ext" ] && rscode --profile "$name" --install-extension "$ext" >/dev/null; done < "$REPO/profiles/$file.txt"
  echo "  $name: $(rscode --profile "$name" --list-extensions | wc -l | tr -d ' ')개"
done

# RSCode 버그 우회. RSCode가 고쳐지면 이 두 줄과 스크립트를 삭제한다.
echo "  Java Quick Fix 패치:"
"$REPO/patch-java-quickfix.sh"

say 6/6 "프로필이 Default 설정을 공유하도록 연결"
echo "RSCode를 완전히 종료(⌘Q)한 뒤 Enter를 누르세요."
read -r
"$REPO/link-profiles.sh"

say 완료 "새 터미널을 열고 RSCode를 실행하세요. 임시 폴더 창은 닫아도 됩니다."
