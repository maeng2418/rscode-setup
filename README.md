# rscode-setup

RSCode 개발 환경을 다른 Mac(Apple Silicon)에 재현하는 설정 레포.

## 새 Mac에 적용

```bash
git clone <이 레포 URL> ~/rscode-setup
cd ~/rscode-setup && ./install.sh
```

약 10분. 마지막 단계에서 RSCode를 종료하라는 안내가 나온다.

## 이 Mac의 변경 사항 반영

```bash
./export.sh && git commit -am "update settings"
```

## 구성

| 파일 | 내용 |
|---|---|
| `Brewfile` | RSCode, openjdk@17 |
| `settings.json` | 사용자 설정 (세 프로필이 공유) |
| `profiles/*.txt` | 프로필별 확장 목록 |
| `zshrc.snippet` | `JAVA_HOME` |
| `gradle.properties` | Gradle toolchain JDK 경로 |

| 프로필 | 용도 |
|---|---|
| Default | 프론트엔드 (Java 확장 없음) |
| Spring | Java/Spring Boot |
| FullStack | 전부 |

## Java Quick Fix가 반영되지 않을 때

```bash
./patch-java-quickfix.sh
```

실행 후 RSCode에서 `Developer: Reload Window`를 실행한다.

- 원인: RSCode(1.151.0에서 확인)가 `redhat.java`의 `resolveCodeAction`에 취소 토큰을 넘기지 않아 오류가 난다.
- `install.sh`가 자동으로 적용한다. Java 확장이 업데이트되면 패치가 사라지므로 다시 실행한다.
- 원본은 확장 폴더의 `dist/extension.js.bak-quickfix`에 백업된다.
- RSCode에서 버그가 고쳐지면 스크립트와 `install.sh`의 호출을 삭제한다.

## 여기 없는 것

- 프로젝트별 설정(`.vscode/`, `.prettierrc`)은 각 프로젝트 레포에서 관리한다.
- `~/.rscode/User/mcp.json`은 토큰이 들어갈 수 있어 제외했다.
- 폴더와 프로필 연결은 새 Mac에서 한 번 직접 선택한다 (⚙️ → Profiles).
