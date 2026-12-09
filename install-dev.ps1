# 교사노트(Electron 앱) 개발에 필요한 프로그램을 winget으로 설치합니다. 이미 있으면 건너뜁니다.
$ErrorActionPreference = 'Stop'

$apps = @(
    @{ id = 'OpenJS.NodeJS.LTS';          what = 'Node.js (npm 실행, 빌드)' },
    @{ id = 'Git.Git';                    what = 'Git (코드 받기, GitHub 올리기)' },
    @{ id = 'Microsoft.VisualStudioCode'; what = 'VS Code (편집기)' },
    @{ id = 'Anthropic.Claude';           what = 'Claude 데스크톱 앱' },
    @{ id = 'Figma.Figma';                what = 'Figma (디자인)' }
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

if ($failed) {
    Write-Host "`n실패: $($failed -join ', ')" -ForegroundColor Red
    Write-Host "관리자 권한이 필요할 수 있습니다. install-dev.bat을 오른쪽 클릭 → '관리자 권한으로 실행'으로 다시 해 보세요."
    exit 1
}
Write-Host "`n완료. 새 PowerShell 창을 열어야 node, git 명령이 잡힙니다." -ForegroundColor Green
