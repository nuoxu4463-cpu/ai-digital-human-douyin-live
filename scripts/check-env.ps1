$ErrorActionPreference = "Continue"

Write-Host "== AI Digital Human Local Environment Check =="
Write-Host ""

Write-Host "Windows:"
Get-ComputerInfo | Select-Object WindowsProductName, WindowsVersion, OsArchitecture, CsTotalPhysicalMemory | Format-List

Write-Host "Git:"
git --version
Write-Host ""

Write-Host "Python:"
python --version
Write-Host ""

Write-Host "FFmpeg:"
ffmpeg -version | Select-Object -First 1
Write-Host ""

Write-Host "NVIDIA:"
nvidia-smi
Write-Host ""

Write-Host "OBS:"
$obsPaths = @(
  "$env:ProgramFiles\obs-studio\bin\64bit\obs64.exe",
  "${env:ProgramFiles(x86)}\obs-studio\bin\64bit\obs64.exe"
)
$obsPaths | ForEach-Object {
  if (Test-Path $_) {
    Write-Host "Found OBS: $_"
  }
}

Write-Host ""
Write-Host "Done."
