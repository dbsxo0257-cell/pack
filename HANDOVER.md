# 인수인계

작성일: 2026-12-09

## 목적

여러 PC를 옮겨 다니며 Claude Code를 쓰기 때문에, 새 PC에서 같은 플러그인과 같은 규칙을 한 번에 갖추려고 만들었다.

## 왜 이 방식인가

| 검토한 방법 | 결론 | 이유 |
|---|---|---|
| 플러그인 파일을 복사해서 들고 다니기 | 안 씀 | 복사한 날의 버전에서 멈춰서 업데이트를 따라가지 못함 |
| claude.ai 조직 라이브러리에 게시 | 안 씀 | 업로드한 시점의 사본이라 GitHub 업데이트가 자동 반영되지 않음. 조직을 옮기면 따라오지 않을 가능성이 높음 |
| **설치 스크립트** | **채택** | 실행할 때마다 GitHub에서 최신 버전을 받음. 계정·조직과 무관함 |

## 파일

| 파일 | 역할 |
|---|---|
| `install.bat` | 더블클릭용. PowerShell 실행 정책을 우회해서 `install.ps1`을 실행함 |
| `install.ps1` | 실제 설치 스크립트. UTF-8 **BOM 포함**으로 저장해야 함 (Windows PowerShell 5.1에서 한글이 깨지는 걸 막기 위해) |
| `CLAUDE.md` | 전역 규칙. `%USERPROFILE%\.claude\CLAUDE.md`로 복사됨 |
| `README.md` | 사용법 |

## install.ps1 동작

1. `claude` 실행 파일 찾기: PATH에 있으면 그것을 쓰고, 없으면 데스크톱 앱에 들어 있는 최신 버전(`%LOCALAPPDATA%\Claude-Data\*\claude-code\*\*\claude.exe`)을 씀
2. 플러그인마다 `claude plugin install <이름> --marketplace <저장소>` 실행 (마켓플레이스가 없으면 자동 등록됨), 이어서 `claude plugin update`를 실행
   - 이미 설치된 플러그인에 install을 다시 하면 "already installed"로 **성공(종료 코드 0)** 처리되기 때문에 update를 항상 따로 실행함
3. `CLAUDE.md`: 기존 파일과 내용이 다르면 `CLAUDE.md.bak-날짜시간`으로 백업한 뒤 덮어씀

## 플러그인 목록

| 플러그인 | 마켓플레이스 | 저장소 |
|---|---|---|
| ponytail | ponytail | DietrichGebert/ponytail (MIT) |
| humanizer | humanizer | blader/humanizer |
| claude-code-setup | claude-plugins-official | anthropics/claude-plugins-official |
| figma | claude-plugins-official | anthropics/claude-plugins-official |

## 테스트 기록 (2026-12-09, Windows 11, Claude Code 2.1.335)

- 스크립트 문법 검사: 오류 0건
- 스크립트 전체 실행: 종료 코드 0
  - ponytail 5.3.3, humanizer 4.0.0: 이미 설치돼 있었고 최신 버전
  - claude-code-setup 1.0.1, figma 2.2.211: 새로 설치됨
  - `claude plugin list`에서 4개 모두 켜짐(enabled)으로 확인
  - CLAUDE.md는 내용이 같아서 백업이 생기지 않음
- **아직 테스트하지 않은 것**: Claude Code가 설치되지 않은 깨끗한 PC에서 실행해 보는 것

## 알려진 제약

- 새 PC에서는 Claude 데스크톱 앱을 설치하고 **Code 탭을 한 번 열어야** Claude Code가 설치되어 스크립트가 찾을 수 있음
- 인터넷 연결이 필요함
- figma: 처음 쓸 때 Figma 로그인(OAuth)이 필요함. claude.ai 계정의 Figma 커넥터와 기능이 겹칠 수 있음
- claude-code-setup: claude.ai 계정에도 켜져 있어서 중복으로 들어올 수 있음. 명령이 두 번 보이면 `claude plugin uninstall claude-code-setup@claude-plugins-official`로 로컬 쪽을 지우면 됨
- ponytail: 설정 4개가 비어 있다는 안내가 뜨지만 기본값으로 동작함. 작업 기록을 `~/.config/ponytail/band/`에 CSV로 남기는 기능이 기본으로 켜져 있음 (외부로 전송하지는 않음)

## 바꾸는 방법

- **플러그인 추가**: `install.ps1` 맨 위 `$plugins`에 `@{ name = ...; market = ...; repo = ... }` 한 줄을 추가
- **규칙 변경**: 이 저장소의 `CLAUDE.md`를 고치고 커밋. 각 PC에는 스크립트를 다시 실행해야 반영됨
- `install.ps1`을 고친 뒤에는 BOM이 유지됐는지 확인할 것
