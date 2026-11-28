#requires -Version 5.1
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$ProjectId = 'heartpower-ems-p8-test'
$HtmlPath = Join-Path $Root 'public\index.html'
$RulesPath = Join-Path $Root 'database.rules.json'
$FirebaseJsonPath = Join-Path $Root 'firebase.json'
$FirebasercPath = Join-Path $Root '.firebaserc'
foreach ($path in @($HtmlPath,$RulesPath,$FirebaseJsonPath,$FirebasercPath)) {
  if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw ('Missing required file: ' + $path) }
}
$html = Get-Content -LiteralPath $HtmlPath -Raw -Encoding UTF8
$rules = Get-Content -LiteralPath $RulesPath -Raw -Encoding UTF8 | ConvertFrom-Json
$firebase = Get-Content -LiteralPath $FirebaseJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
$rc = Get-Content -LiteralPath $FirebasercPath -Raw -Encoding UTF8 | ConvertFrom-Json
if ($rc.projects.default -ne $ProjectId) { throw 'Wrong Firebase project alias.' }
if ($html -notmatch [regex]::Escape('https://heartpower-ems-p8-test-default-rtdb.asia-southeast1.firebasedatabase.app')) { throw 'P8 cloud Database URL not found in HTML.' }
if ($html -notmatch [regex]::Escape('AIzaSyCFz4FTz4bZs4o18Szs3rY6NkI8TY7LzjY')) { throw 'Expected Firebase Web API key not found.' }
if ($html -match 'P7_EMULATOR_HOST|useEmulator\(|emulator=stage4|ems-dispatch-v2-stage4') { throw 'Local Emulator configuration or old project ID remains in HTML.' }
if ($rules -isnot [System.Management.Automation.PSCustomObject]) { throw 'Rules JSON did not parse.' }
if ($firebase.database.rules -ne 'database.rules.json') { throw 'firebase.json database rules path is incorrect.' }
if ($firebase.hosting.public -ne 'public') { throw 'firebase.json Hosting public directory must be public.' }
Write-Host 'P8 cloud package checks passed.' -ForegroundColor Green
Write-Host ('Project: ' + $ProjectId)
Write-Host ('HTML SHA256: ' + (Get-FileHash -LiteralPath $HtmlPath -Algorithm SHA256).Hash)
Write-Host ('Rules SHA256: ' + (Get-FileHash -LiteralPath $RulesPath -Algorithm SHA256).Hash)
Write-Host 'Note: This checks package configuration and JSON parsing; it does not execute Firebase Rules tests.' -ForegroundColor Yellow
