# Renders feature-graphic.html to ../graphics/feature-graphic-1024x500.png
# with headless Chrome (or Edge). Needs internet for the Google Fonts.
#   powershell -ExecutionPolicy Bypass -File store-listing/source/render.ps1
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
$out = Join-Path (Split-Path $here) 'graphics\feature-graphic-1024x500.png'
$browser = @(
  "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
  "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
) | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $browser) { throw 'Chrome or Edge not found' }

$page = 'file:///' + ((Join-Path $here 'feature-graphic.html') -replace '\\', '/')
& $browser --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 `
  --window-size=1024,500 --virtual-time-budget=10000 "--screenshot=$out" $page | Out-Null
Write-Host "Wrote $out"
