# 새 PC에서 Claude Code 플러그인과 전역 규칙(CLAUDE.md)을 한 번에 설치/업데이트합니다.
$ErrorActionPreference = 'Stop'

# 설치할 플러그인: 이름, 마켓플레이스 이름, GitHub 저장소
$plugins = @(
    @{ name = 'ponytail';          market = 'ponytail';                repo = 'DietrichGebert/ponytail' },
    @{ name = 'humanizer';         market = 'humanizer';               repo = 'blader/humanizer' },
    @{ name = 'claude-code-setup'; market = 'claude-plugins-official'; repo = 'anthropics/claude-plugins-official' },
    @{ name = 'figma';             market = 'claude-plugins-official'; repo = 'anthropics/claude-plugins-official' },
    @{ name = 'frontend-design';   market = 'claude-plugins-official'; repo = 'anthropics/claude-plugins-official' },
    @{ name = 'unslop';            market = 'heydamir';                repo = 'heydamir/unslop' }
)

# 1. claude 실행 파일 찾기: PATH에 있으면 그것, 없으면 데스크톱 앱에 들어 있는 최신 버전
$claude = (Get-Command claude -ErrorAction SilentlyContinue).Source
if (-not $claude) {
    $claude = Get-ChildItem "$env:LOCALAPPDATA\Claude-Data\*\claude-code\*\*\claude.exe", "$env:APPDATA\Claude\claude-code\*\claude.exe" -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending | Select-Object -First 1 -ExpandProperty FullName
}
if (-not $claude) {
    Write-Host "Claude Code를 찾지 못했습니다. Claude 데스크톱 앱을 설치하고 Code 탭을 한 번 연 뒤 다시 실행하세요." -ForegroundColor Red
    exit 1
}
Write-Host "Claude Code: $claude"

# 2. 플러그인: 없으면 설치(마켓플레이스도 자동 등록), 이미 있으면 최신으로 업데이트
$failed = @()
foreach ($p in $plugins) {
    $id = "$($p.name)@$($p.market)"
    Write-Host "`n== $id" -ForegroundColor Cyan
    # 이미 설치돼 있으면 install은 그냥 성공으로 끝나므로, update를 항상 이어서 실행
    & $claude plugin install $p.name --marketplace $p.repo
    if ($LASTEXITCODE -ne 0) { $failed += $id; continue }
    & $claude plugin update $id
    if ($LASTEXITCODE -ne 0) { $failed += $id }
}

# 3. 한글고수 스킬(교사노트 「한글 문서」와 한글 파일 작업용): 선생님 저장소를 스킬 폴더에 받음. 이미 있으면 최신으로
$skill = Join-Path $env:USERPROFILE '.claude\skills\hangeul-gosu'
Write-Host "`n== hangeul-gosu (스킬)" -ForegroundColor Cyan
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    $failed += 'hangeul-gosu (Git이 없음: install-dev.bat을 먼저 실행하고 새 창에서 다시 실행)'
} elseif (Test-Path (Join-Path $skill '.git')) {
    git -C $skill pull --ff-only -q
    if ($LASTEXITCODE -ne 0) { $failed += 'hangeul-gosu 업데이트' }
} elseif (Test-Path $skill) {
    Write-Host "이미 폴더가 있어(git 저장소가 아님) 건너뜁니다: $skill"
} else {
    New-Item -ItemType Directory -Force (Split-Path $skill) | Out-Null
    git clone -q --depth 1 https://github.com/dbsxo0257-cell/hangeul-gosu $skill
    if ($LASTEXITCODE -ne 0) { $failed += 'hangeul-gosu 받기' }
}

# 4. 전역 규칙: 기존 파일이 다르면 백업해 두고 덮어씀
$dir = Join-Path $env:USERPROFILE '.claude'
$dst = Join-Path $dir 'CLAUDE.md'
$src = Join-Path $PSScriptRoot 'CLAUDE.md'
New-Item -ItemType Directory -Force $dir | Out-Null
if ((Test-Path $dst) -and ((Get-FileHash $dst).Hash -ne (Get-FileHash $src).Hash)) {
    $bak = "$dst.bak-$(Get-Date -Format yyyyMMdd-HHmmss)"
    Copy-Item $dst $bak
    Write-Host "`n기존 CLAUDE.md를 백업했습니다: $bak"
}
Copy-Item $src $dst -Force
Write-Host "규칙 적용: $dst"

if ($failed) {
    Write-Host "`n실패한 플러그인: $($failed -join ', ')  (인터넷 연결을 확인하고 다시 실행하세요)" -ForegroundColor Red
    exit 1
}
Write-Host "`n완료. Claude 앱을 껐다 켜면 적용됩니다." -ForegroundColor Green
