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
| `install-dev.bat` / `install-dev.ps1` | 앱 개발용 프로그램 설치 (아래 「개발 도구 설치」) |

## install.ps1 동작

1. `claude` 실행 파일 찾기: PATH에 있으면 그것을 쓰고, 없으면 데스크톱 앱에 들어 있는 최신 버전(`%LOCALAPPDATA%\Claude-Data\*\claude-code\*\*\claude.exe`)을 씀
2. 플러그인마다 `claude plugin install <이름> --marketplace <저장소>` 실행 (마켓플레이스가 없으면 자동 등록됨), 이어서 `claude plugin update`를 실행
   - 이미 설치된 플러그인에 install을 다시 하면 "already installed"로 **성공(종료 코드 0)** 처리되기 때문에 update를 항상 따로 실행함
3. 한글고수 스킬(2026-12-11 추가): Git이 있으면 `~/.claude/skills/hangeul-gosu`에 선생님 저장소를 받음(있으면 `pull`, git 저장소가 아닌 폴더가 이미 있으면 건드리지 않고 건너뜀)
4. `CLAUDE.md`: 기존 파일과 내용이 다르면 `CLAUDE.md.bak-날짜시간`으로 백업한 뒤 덮어씀

## 플러그인 목록

| 플러그인 | 마켓플레이스 | 저장소 |
|---|---|---|
| ponytail | ponytail | DietrichGebert/ponytail (MIT) |
| humanizer | humanizer | blader/humanizer |
| claude-code-setup | claude-plugins-official | anthropics/claude-plugins-official |
| figma | claude-plugins-official | anthropics/claude-plugins-official |
| frontend-design | claude-plugins-official | anthropics/claude-plugins-official |
| unslop | heydamir | heydamir/unslop (2026-12-11 추가) |

- frontend-design (2026-12-09 추가): 교사노트 디자인 작업용. claude.ai 디렉터리에서 계정으로 켤 수도 있지만, 사용자가 스크립트로 바로 설치되길 원해서 넣음. 계정에서도 켜면 같은 기능이 두 번 들어올 수 있음.
- frontend-design은 "눈에 띄는 디자인" 쪽으로 이끌어서 교사노트의 "단순하게, 기준값 안에서" 원칙과 부딪힐 수 있음. 새 화면을 처음 잡을 때만 쓰고, `main.css` 기준값을 지키라고 같이 말할 것.
- **뺀 것: design** (anthropics/knowledge-work-plugins). 설치해 보니 Slack, Notion, Linear, Atlassian, Intercom 연결이 "로그인 필요"로 계속 뜨고 Asana는 연결 오류가 나서, 사용자 결정으로 제외하고 이 PC에서도 지움(마켓플레이스 포함).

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

## 개발 도구 설치: install-dev.ps1 (2026-12-09 추가)

교사노트(`my-desk`, Electron + React + electron-vite) 개발용 프로그램을 설치한다. 플러그인 설치(`install.ps1`)와 나눈 이유는 모든 PC가 개발용은 아니고, 관리자 권한이 없는 PC도 있기 때문이다.

- winget ID: `OpenJS.NodeJS.LTS`, `Git.Git`, `Microsoft.VisualStudioCode`, `Anthropic.Claude`, `Figma.Figma`
- 동작: `winget list --id <ID> -e`가 0으로 끝나면(이미 설치됨) 건너뛰고, 아니면 `winget install`을 실행한다. 이미 설치된 프로그램은 **업데이트하지 않는다** (실행 중인 앱을 끄지 않기 위해).
- 설치 후 PATH를 다시 읽고 VS Code ESLint 확장(`dbaeumer.vscode-eslint`, 프로젝트의 `.vscode/extensions.json` 추천)을 설치한다.
- **넣지 않은 것**: Visual Studio Build Tools. 앱 의존성에 컴파일이 필요한 모듈이 없어서 필요 없다(`package.json` 기준). 나중에 그런 모듈을 추가하면 다시 검토할 것. (Python은 앱용이 아니라 markitdown용으로 2026-12-10에 추가됨, 아래 참고)
- **넣지 않은 것**: 앱 코드 내려받기. `my-desk`는 비공개 GitHub 저장소(`dbsxo0257-cell/my-desk`)라 로그인이 필요해서 스크립트에 넣지 않았다. 새 PC에서는 Claude에게 「깃허브에서 다운받아」라고 한다. 구글 동기화 열쇠는 앱 ⚙ 설정에서 넣으며 코드 · GitHub에는 없다(예전 `src/main/sync-config.js`는 12-05부터 안 씀).
- 테스트 (2026-12-09, 이 PC): 문법 오류 0건, 종료 코드 0. 5개 모두 "이미 설치됨", ESLint 확장은 새로 설치됨(v3.0.34).
- **아직 테스트하지 않은 것**: 프로그램이 하나도 없는 PC, 관리자 권한이 없는 PC

## markitdown (2026-12-10 추가, install-dev.ps1)

Microsoft가 만든 MIT 라이선스 도구. PDF, Word, 엑셀, 파워포인트, HTML 등을 마크다운 글로 바꿔서 Claude가 문서를 정확하고 적은 사용량으로 읽게 한다.

- **Python 3.13을 따로 쓰는 이유**: 최신 markitdown(0.1.8부터)은 PyPI에 `requires_python <3.15`로 되어 있어 Python 3.15를 지원하지 않는다. 3.15에 그냥 설치하면 pip가 조용히 초기 버전 0.0.2로 물러난다(실제로 겪음). 그래서 Python 설치 관리자(`py`)로 3.13을 추가하고 거기에 설치한다. 기본 `python`은 3.15 그대로다.
- **설치 위치**: `%LOCALAPPDATA%\markitdown\venv` (3.13 전용 가상환경). 지울 때는 이 폴더와 사용자 PATH의 `%LOCALAPPDATA%\markitdown\bin`만 지우면 된다.
- **명령 등록**: `%LOCALAPPDATA%\markitdown\bin\markitdown.cmd`만 사용자 PATH에 추가한다. `venv\Scripts`를 PATH에 넣으면 `python`, `pip`까지 3.13으로 바뀌어서 일부러 피했다. PATH에 이미 있으면 다시 추가하지 않는다.
- **업데이트**: install-dev를 실행할 때마다 `pip install --upgrade "markitdown[all]"`로 최신으로 맞춘다.
- **테스트 (2026-12-10, 이 PC)**: markitdown 0.1.10. 한글이 들어간 샘플 파일로 확인.
  - Word: 제목이 `#`으로, 본문 문단 정상
  - 엑셀: 시트 이름과 표가 마크다운 표로 정상
  - 파워포인트: 슬라이드 번호, 제목, 본문 정상
  - PDF: 글자는 정상이지만 **표는 표 모양이 아니라 줄글로** 나옴. 글꼴 정보 경고(`Could not get FontBBox...`)가 여러 줄 나오지만 결과에는 영향 없음
  - install-dev 전체 실행: 종료 코드 0, PATH 중복 추가 없음
- **안 되는 것**: 한글(HWP, HWPX) 파일은 지원 목록에 없다.
- **아직 테스트하지 않은 것**: Python이 전혀 없는 PC에서 Python 설치 관리자 → 3.13 → markitdown까지 처음부터 설치되는지
- **CLAUDE.md 규칙 (2026-12-10 추가)**: "Word·엑셀·파워포인트 파일은 markitdown으로 바꿔서 읽을 것". Claude가 이 파일들을 직접 읽지 못해서 넣었다. install-dev를 실행하지 않은 PC에는 markitdown이 없으므로, 그런 PC에서는 Claude가 명령을 못 찾고 다른 방법으로 읽게 된다.

## 2026-12-11 추가 사항

- **CLAUDE.md**: 규칙 6줄 추가(한국어 · 쉬운 말, 짧게, 테스트로 확인, 필요 없어진 부분 알리기, 별로인 것은 확실히, 질문에 답 없으면 다시 묻기) → 총 15줄. 이 PC의 `~/.claude/CLAUDE.md`와 같게 맞춤.
- **unslop 플러그인**: `install.ps1` 목록에 추가(이 PC에서 쓰던 것).
- **한글고수 스킬** (`install.ps1`): 교사노트 「한글 문서」가 개발 모드에서 `~/.claude/skills/hangeul-gosu`를 읽고, `scripts/vendor-hwp.ps1`이 여기서 도구를 복사한다. 저장소 https://github.com/dbsxo0257-cell/hangeul-gosu (원본은 yoorrard/hangeul-gosu, MIT).
- **Python 3.15 + 꾸러미** (`install-dev.ps1`): Python 설치 관리자로 `py install 3.15`(이 PC의 `python`이 이 방식의 3.15.2) 후 `python -m pip install lxml python-hwpx olefile pypdf xlrd`. `vendor-hwp.ps1`이 Python **3.15.2 정확히 일치**를 요구하므로, winget이 나중에 더 높은 3.15.x를 주면 그 스크립트가 멈춘다(그때는 스크립트의 `$Ver`를 맞추거나 3.15.2를 직접 설치). 한글 문서를 안 만지는 PC에는 필요 없다.
- **일부러 안 넣은 것**: 자동 정리 창 크기(`autoCompactWindow`, `settings.json`). 설정 파일을 합치는 코드가 필요하고 사용량에 영향이 있어서, 필요한 PC에서 `/autocompact`로 정한다.
- **테스트 (2026-12-11, 이 PC)**: 스크립트 문법 검사, BOM 유지 확인, 한글고수 저장소를 임시 폴더에 받아 스킬 모양(`SKILL.md` · `tools`)과 `VERSION` 확인. **전체 설치(`install.ps1` · `install-dev.ps1`)를 실제로 돌려 보지는 않음**(이 PC는 이미 갖춰져 있어서 새 설치 흐름을 못 봄). 깨끗한 PC에서는 아직 시험하지 않았다.

## 바꾸는 방법

- **플러그인 추가**: `install.ps1` 맨 위 `$plugins`에 `@{ name = ...; market = ...; repo = ... }` 한 줄을 추가
- **규칙 변경**: 이 저장소의 `CLAUDE.md`를 고치고 커밋. 각 PC에는 스크립트를 다시 실행해야 반영됨
- `install.ps1`을 고친 뒤에는 BOM이 유지됐는지 확인할 것
