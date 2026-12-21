# echo-muse に echo-muse-addons のパッチを当てるスクリプト
#
# 使い方（echo-muse-addons のフォルダで）:
#   powershell -ExecutionPolicy Bypass -File .\scripts\apply.ps1 -EchoMuse ..\echo-muse
#   powershell -ExecutionPolicy Bypass -File .\scripts\apply.ps1 -EchoMuse ..\echo-muse -Build -Install
#
# echo-muse の今のコミットから新しいブランチ（既定: echo-muse-addons）を作り、パッチを当てます。
# echo-muse に未コミットの変更があるときは、何もせずに止まります。
param(
    [string]$EchoMuse = (Join-Path $PSScriptRoot '..\..\echo-muse'),
    [string]$Branch = 'echo-muse-addons',
    [switch]$Build,
    [switch]$Install
)

$ErrorActionPreference = 'Stop'

function Step($msg) { Write-Host "`n== $msg ==" -ForegroundColor Cyan }
function Check($what) { if ($LASTEXITCODE -ne 0) { throw "$what に失敗しました（ここで止めました）" } }

$patch = (Resolve-Path (Join-Path $PSScriptRoot '..\patches\0001-echo-muse-addons.patch')).Path
if (-not (Test-Path (Join-Path $EchoMuse '.git'))) { throw "echo-muse のフォルダが見つかりません: $EchoMuse（-EchoMuse で指定してください）" }
Set-Location $EchoMuse

Step '作業中の変更がないか確認'
$dirty = git status --porcelain
Check 'git status'
if ($dirty) {
    Write-Host ($dirty -join "`n")
    throw 'echo-muse に未コミットの変更があります。消えないように、ここで止めました。'
}

Step "ブランチ $Branch を作ってパッチを当てる"
git switch -c $Branch
Check "ブランチ $Branch の作成（同じ名前のブランチがあるときは -Branch で別の名前を指定してください）"
git am --3way $patch
if ($LASTEXITCODE -ne 0) {
    git am --abort 2>$null
    throw 'パッチが当たりませんでした（git am を取り消しました）。README の「対応バージョン」を確認してください。'
}

if ($Build -or $Install) {
    Step 'ビルド（テストも実行）'
    if (-not $env:JAVA_HOME) { $env:JAVA_HOME = 'C:\Program Files\Android\Android Studio\jbr' }
    if (-not $env:ANDROID_HOME) { $env:ANDROID_HOME = "$env:LOCALAPPDATA\Android\Sdk" }
    .\gradlew.bat testDebugUnitTest assembleDebug
    Check 'ビルド'
}

if ($Install) {
    Step 'Echo にインストール'
    adb install -r app\build\outputs\apk\debug\app-debug.apk
    Check 'インストール'
    Write-Host "`nMuse アプリで再ペアリングしてください。" -ForegroundColor Green
}

Write-Host "`n完了しました。" -ForegroundColor Green
