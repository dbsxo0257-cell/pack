# 교사노트(Electron 앱) 개발에 필요한 프로그램을 winget으로 설치합니다. 이미 있으면 건너뜁니다.
$ErrorActionPreference = 'Stop'

$apps = @(
    @{ id = 'OpenJS.NodeJS.LTS';          what = 'Node.js (npm 실행, 빌드)' },
    @{ id = 'Git.Git';                    what = 'Git (코드 받기, GitHub 올리기)' },
    @{ id = 'Microsoft.VisualStudioCode'; what = 'VS Code (편집기)' },
    @{ id = 'Anthropic.Claude';           what = 'Claude 데스크톱 앱' },
    @{ id = 'Figma.Figma';                what = 'Figma (디자인)' },
    @{ id = 'Python.PythonInstallManager'; what = 'Python 설치 관리자 (markitdown · 한글 문서용)' }
)

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Host "winget이 없습니다. Microsoft Store에서 '앱 설치 관리자'를 설치한 뒤 다시 실행하세요." -ForegroundColor Red
    exit 1
}

$failed = @()
foreach ($a in $apps) {
    Write-Host "`n== $($a.what)" -ForegroundColor Cyan
    winget list --id $a.id -e --accept-source-agreements --disable-interactivity | Out-Null
    if ($LASTEXITCODE -eq 0) { Write-Host "이미 설치됨"; continue }
    winget install --id $a.id -e --accept-package-agreements --accept-source-agreements --disable-interactivity
    if ($LASTEXITCODE -ne 0) { $failed += $a.what }
}

# 방금 설치한 프로그램(code 명령 등)을 이 창에서 바로 쓰도록 PATH 다시 읽기
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')

# 프로젝트가 추천하는 VS Code 확장 (.vscode/extensions.json)
if (Get-Command code -ErrorAction SilentlyContinue) {
    Write-Host "`n== VS Code ESLint 확장" -ForegroundColor Cyan
    code --install-extension dbaeumer.vscode-eslint
    if ($LASTEXITCODE -ne 0) { $failed += 'ESLint 확장' }
} else {
    $failed += 'ESLint 확장 (VS Code를 찾지 못함)'
}

# 한글 문서(교사노트) 개발용 꾸러미: vendor-hwp.ps1이 Python 3.15.2와 같은 버전의 꾸러미를 요구한다.
Write-Host "`n== 한글 문서용 Python 꾸러미" -ForegroundColor Cyan
if ((Get-Command py -ErrorAction SilentlyContinue) -and -not ((py list) -match '^\s*\*?\s*3\.15')) { py install 3.15 -y }
$pyv = ''
try { $pyv = "$(python --version)" } catch { }
if ($pyv -notmatch '^Python 3\.15\.') {
    $failed += "한글 문서용 Python 3.15 (지금 python: $pyv) - 새 PowerShell 창에서 다시 실행해 보세요"
} else {
    python -m pip install -q --upgrade lxml python-hwpx olefile pypdf xlrd
    if ($LASTEXITCODE -ne 0) { $failed += '한글 문서용 Python 꾸러미' }
}

# markitdown: 문서(PDF, Word, 엑셀, 파워포인트)를 마크다운 글로 바꾸는 Microsoft 도구.
# 최신 버전이 Python 3.15를 지원하지 않아서(<3.15) 3.13 전용 폴더(venv)에 설치하고, 실행할 때마다 최신으로 업데이트한다.
Write-Host "`n== markitdown" -ForegroundColor Cyan
$md = Join-Path $env:LOCALAPPDATA 'markitdown'
if (-not (Get-Command py -ErrorAction SilentlyContinue)) {
    $failed += 'markitdown (Python 설치 관리자를 찾지 못함)'
} else {
    if (-not ((py list) -match '^3\.13')) { py install 3.13 -y }
    if (-not (Test-Path "$md\venv\Scripts\python.exe")) { py -V:3.13 -m venv "$md\venv" }
    & "$md\venv\Scripts\python.exe" -m pip install -q --upgrade "markitdown[all]"
    if ($LASTEXITCODE -ne 0) {
        $failed += 'markitdown'
    } else {
        # bin에는 markitdown만 둔다: venv\Scripts를 PATH에 넣으면 python, pip까지 3.13으로 바뀌기 때문
        New-Item -ItemType Directory -Force "$md\bin" | Out-Null
        Set-Content "$md\bin\markitdown.cmd" -Encoding ascii -Value '@"%LOCALAPPDATA%\markitdown\venv\Scripts\markitdown.exe" %*'
        $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
        if (($userPath -split ';') -notcontains "$md\bin") {
            [Environment]::SetEnvironmentVariable('Path', ($userPath.TrimEnd(';') + ";$md\bin"), 'User')
        }
        & "$md\venv\Scripts\markitdown.exe" --version
    }
}

if ($failed) {
    Write-Host "`n실패: $($failed -join ', ')" -ForegroundColor Red
    Write-Host "관리자 권한이 필요할 수 있습니다. install-dev.bat을 오른쪽 클릭 → '관리자 권한으로 실행'으로 다시 해 보세요."
    exit 1
}
Write-Host "`n완료. 새 PowerShell 창을 열어야 node, git, markitdown 명령이 잡힙니다." -ForegroundColor Green
