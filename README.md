# Claude 설정 휴대용 패키지

새 PC에서 아래를 한 번에 설치합니다. 이미 설치된 PC에서 다시 실행하면 최신 버전으로 업데이트합니다.

| 항목 | 내용 |
|---|---|
| ponytail | 코드를 가장 단순하게 쓰게 하는 플러그인 (GitHub: DietrichGebert/ponytail) |
| humanizer | AI 티 나는 글을 다듬는 플러그인 (GitHub: blader/humanizer) |
| claude-code-setup | Claude Code 자동화 추천 (Anthropic 공식) |
| figma | Figma 연동 (Anthropic 공식 목록) |
| frontend-design | 화면을 새로 만들 때 디자인 완성도 높이기 (Anthropic) |
| unslop | AI 티 나는 화면을 다듬는 디자인 플러그인 (GitHub: heydamir/unslop) |
| hangeul-gosu (스킬) | 한글(HWPX) 문서 만들기·고치기, 교사노트 「한글 문서」 개발용 (GitHub: dbsxo0257-cell/hangeul-gosu) → `%USERPROFILE%\.claude\skills\hangeul-gosu`. Git이 필요하니 `install-dev.bat`을 먼저 |
| CLAUDE.md | 전역 규칙 → `%USERPROFILE%\.claude\CLAUDE.md` |

## 사용법

1. 새 PC에 Claude 데스크톱 앱을 설치하고, 로그인한 뒤 **Code 탭을 한 번 엽니다** (그래야 Claude Code가 설치됩니다).
2. 이 폴더를 통째로 복사합니다 (USB, 메일, 클라우드 어디든).
3. `install.bat`을 더블클릭합니다.
4. 끝나면 Claude 앱을 껐다 켭니다.

인터넷이 필요합니다. 플러그인은 실행할 때마다 GitHub에서 최신 버전을 받아 옵니다.

## 앱 개발 PC라면: install-dev.bat

교사노트(Electron 앱) 개발에 필요한 프로그램을 설치합니다. 이미 있는 건 건너뜁니다.

| 프로그램 | 용도 |
|---|---|
| Node.js LTS | `npm install`, `npm run dev`, 빌드 |
| Git | 코드 받기, GitHub 올리기 |
| VS Code + ESLint 확장 | 편집기 |
| Claude 데스크톱 앱 | Claude Code |
| Figma | 디자인 |
| Python 3.15 + 꾸러미 | 교사노트 「한글 문서」 개발·설치 파일 만들기 (lxml, python-hwpx, olefile, pypdf, xlrd). 설치 직후 새 창에서 인식됨 |
| markitdown (Python 3.13 포함) | PDF·Word·엑셀·파워포인트를 마크다운 글로 바꾸기. 새 창에서 `markitdown 파일.pdf` |

- 순서: `install-dev.bat` → Claude 앱을 열고 Code 탭을 한 번 열기 → `install.bat`
- 실행하면 각 프로그램의 사용 약관에 동의한 것으로 처리됩니다(winget 옵션).
- 실패하면 `install-dev.bat`을 오른쪽 클릭해서 **관리자 권한으로 실행**하세요. 학교 PC처럼 관리자 권한이 없으면 Node.js와 Git이 설치되지 않을 수 있습니다.
- 앱 코드는 받아오지 않습니다(비공개 GitHub 저장소 `dbsxo0257-cell/my-desk`, 로그인 필요. Claude에게 「깃허브에서 다운받아」라고 하면 받음). 구글 동기화 열쇠(`src/main/sync-config.js`)는 GitHub에 올리면 안 되므로, 필요하면 USB로 따로 옮기세요.

## 알아둘 점

- **CLAUDE.md**: 그 PC에 이미 다른 내용의 CLAUDE.md가 있으면 `CLAUDE.md.bak-날짜`로 백업한 뒤 덮어씁니다.
- **규칙을 바꿨다면**: 이 폴더의 `CLAUDE.md`도 같이 고쳐야 다음 PC에 반영됩니다.
- **Figma**: 처음 쓸 때 Figma 로그인 창이 뜹니다. claude.ai 계정에 Figma 커넥터를 이미 연결해 두었다면 기능이 겹칠 수 있습니다.
- **플러그인 추가**: `install.ps1` 맨 위 `$plugins` 목록에 한 줄 추가하면 됩니다.
- **공용 PC**: 다 쓰고 나서 지우려면 `%USERPROFILE%\.claude` 폴더를 삭제하면 됩니다.
