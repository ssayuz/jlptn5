# 사용법: .\publish.ps1 02   → 빌드(문제지·MP3·해설), README 표에 회차 추가, 커밋, 푸시
param([Parameter(Mandatory)][string]$No)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$env:JLPT_LEVEL = 'N5'; $env:JLPT_ROOT = $root; Remove-Item Env:JLPT_OUT -ErrorAction SilentlyContinue
Push-Location "$env:USERPROFILE\Downloads\jlptn3\tool"
dotnet run --no-build -- $No
if ($LASTEXITCODE -ne 0) { Pop-Location; throw "build failed" }
dotnet run --no-build -- --expl
if ($LASTEXITCODE -ne 0) { Pop-Location; throw "expl failed" }
Pop-Location
$n = [int]$No
$row = "| ${n}회 | [MP3]($No/N5模試_第${No}回_聴解.mp3) | [해설 PDF](해설/N5模試_第${No}回_解説.pdf) |"
$readme = [IO.File]::ReadAllLines("$root\README.md")
if (-not ($readme -match [regex]::Escape("| ${n}회 |"))) { [IO.File]::WriteAllLines("$root\README.md", $readme + $row, (New-Object Text.UTF8Encoding $false)) }
$ErrorActionPreference = 'Continue'
Push-Location $root
git add -A
git commit -q -m "Add N5 mock exam $n

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
git push -q origin main
Pop-Location