#requires -Version 5.1
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "App Builder - toolchain setup (Windows)" -ForegroundColor Cyan

function Have($n) { return [bool](Get-Command $n -ErrorAction SilentlyContinue) }

if (Have node) {
  $v = (node -v)
  Write-Host "node $v present"
} else {
  Write-Host "node missing - installing via winget..." -ForegroundColor Yellow
  if (Have winget) {
    winget install -e --id OpenJS.NodeJS.LTS --accept-source-agreements --accept-package-agreements
  } elseif (Have scoop) {
    scoop install nodejs-lts
  } else {
    Write-Host "Neither winget nor scoop found. Install Node 18+ from https://nodejs.org and re-run." -ForegroundColor Red
  }
}

$env:Path = [System.Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [System.Environment]::GetEnvironmentVariable('Path','User')

if (Have node) { Write-Host ("node " + (node -v)) -ForegroundColor Green }
if (Have npm)  { Write-Host ("npm  " + (npm -v))  -ForegroundColor Green }

if ((Have node) -and (Have npm)) {
  Write-Host "OK toolchain ready (expo runs via npx, no global install needed)" -ForegroundColor Green
} else {
  Write-Host "Node/npm not on PATH yet - open a new terminal so PATH refreshes, then re-run the build." -ForegroundColor Yellow
}

Write-Host "Optional for native builds (expo run:android): install Android Studio + JDK 17 and set ANDROID_HOME. Expo Go on a phone needs none of that." -ForegroundColor DarkGray
