# ChalkPin: install the C/C++ compiler (gcc, g++) and clangd on Windows, using MSYS2.
# Run in PowerShell:  irm https://chalkpin.dev/install-gcc.ps1 | iex
# Safe to run again. Needs internet; it can take 5 to 15 minutes.

$msys = 'C:\msys64'
$bash = "$msys\usr\bin\bash.exe"
$bin  = "$msys\ucrt64\bin"

Write-Host ""
Write-Host "ChalkPin: setting up gcc, g++ and clangd. This can take 5 to 15 minutes." -ForegroundColor Cyan

if (-not (Test-Path $bash)) {
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        Write-Host "winget is not available on this PC." -ForegroundColor Yellow
        Write-Host "Install MSYS2 from https://www.msys2.org, then run this command again." -ForegroundColor Yellow
        return
    }
    Write-Host "1/4  Installing MSYS2 (Windows may ask for permission)..."
    winget install --id MSYS2.MSYS2 -e --accept-package-agreements --accept-source-agreements
    if (-not (Test-Path $bash)) {
        Write-Host "MSYS2 was not installed in C:\msys64." -ForegroundColor Yellow
        Write-Host "Install it from https://www.msys2.org, then run this command again." -ForegroundColor Yellow
        return
    }
} else {
    Write-Host "1/4  MSYS2 is already installed."
}

Write-Host "2/4  Updating MSYS2 (two passes)..."
& $bash -lc "pacman -Syuu --noconfirm"
& $bash -lc "pacman -Syuu --noconfirm"

Write-Host "3/4  Installing gcc, g++ and clangd..."
& $bash -lc "pacman -S --needed --noconfirm mingw-w64-ucrt-x86_64-gcc mingw-w64-ucrt-x86_64-clang-tools-extra"

Write-Host "4/4  Adding the compiler to your PATH..."
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if (-not $userPath) { $userPath = '' }
if (($userPath -split ';') -notcontains $bin) {
    $newPath = (($userPath.TrimEnd(';')) + ";$bin").TrimStart(';')
    [Environment]::SetEnvironmentVariable('Path', $newPath, 'User')
}
$env:Path += ";$bin"

if (Test-Path "$bin\gcc.exe") {
    & "$bin\gcc.exe" --version | Select-Object -First 1
    Write-Host "Done. Close ChalkPin if it is open, start it again, and press F5." -ForegroundColor Green
} else {
    Write-Host "gcc was not found after installing. Ask for help in #install-help on the ChalkPin Discord." -ForegroundColor Yellow
}
