#requires -Version 5.1
$ErrorActionPreference = 'Stop'
$ProjectId = 'heartpower-ems-p8-test'
$Root = Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $Root

if (-not (Get-Command firebase -ErrorAction SilentlyContinue)) {
  throw 'Firebase CLI is not installed. Run: npm install -g firebase-tools'
}
if (-not (Test-Path -LiteralPath (Join-Path $Root 'firebase.json'))) {
  throw 'firebase.json is missing. Run this script from the extracted P8 cloud package.'
}
if (-not (Test-Path -LiteralPath (Join-Path $Root 'database.rules.json'))) {
  throw 'database.rules.json is missing.'
}
$config = Get-Content -LiteralPath (Join-Path $Root '.firebaserc') -Raw | ConvertFrom-Json
if ($config.projects.default -ne $ProjectId) {
  throw 'The default Firebase project is not heartpower-ems-p8-test. Deployment cancelled.'
}
$rules = Get-Content -LiteralPath (Join-Path $Root 'database.rules.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$unitPublicRead = [string]$rules.rules.marathon_ems_tracker_test.unitPublicState.'.read'
if ($unitPublicRead -match 'board-login@heartpower-ems-p8-test\.firebaseapp\.com') {
  throw 'PRIVACY GATE: board-login can still read unitPublicState, including personnel location fields. Do not deploy these Rules. Use fictitious data only until board personnel locations are moved to a separately gated boardPublicState projection and this direct read is removed.'
}
Write-Host ''
Write-Host 'P8 Realtime Database Rules deployment' -ForegroundColor Cyan
Write-Host ('Target Firebase project: ' + $ProjectId) -ForegroundColor Yellow
Write-Host 'This command changes only the Realtime Database Rules of the P8 test project.' -ForegroundColor Yellow
Write-Host 'It does not deploy Hosting and does not change the operational project.'
$confirmation = Read-Host 'Type DEPLOY-P8-RULES to continue'
if ($confirmation -cne 'DEPLOY-P8-RULES') {
  Write-Host 'Cancelled. No deployment was started.' -ForegroundColor Yellow
  exit 1
}
& firebase deploy --only database --project $ProjectId
if ($LASTEXITCODE -ne 0) {
  throw 'Firebase Rules deployment failed. Check the Firebase CLI output above.'
}
Write-Host 'P8 Database Rules deployment command completed.' -ForegroundColor Green
