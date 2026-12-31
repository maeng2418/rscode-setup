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

## 여기 없는 것

- 프로젝트별 설정(`.vscode/`, `.prettierrc`)은 각 프로젝트 레포에서 관리한다.
- `~/.rscode/User/mcp.json`은 토큰이 들어갈 수 있어 제외했다.
- 폴더와 프로필 연결은 새 Mac에서 한 번 직접 선택한다 (⚙️ → Profiles).
