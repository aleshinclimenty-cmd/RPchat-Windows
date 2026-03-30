#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Сборка MSI установщика для RPchat
.DESCRIPTION
    Создает MSI файл с включенным репозиторием (src + assets)
#>

param(
    [switch]$SkipBuild = $false
)

$ErrorActionPreference = "Stop"

Write-Host "╔════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║     Сборка MSI установщика RPchat              ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# Проверка наличия компонентов
Write-Host "[1/5] Проверка компонентов..." -ForegroundColor Yellow

$checks = @{
    "Rust" = (Get-Command rustc -ErrorAction SilentlyContinue) -ne $null
    "Cargo" = (Get-Command cargo -ErrorAction SilentlyContinue) -ne $null
    "WiX" = (Get-Command candle -ErrorAction SilentlyContinue) -ne $null
}

$checks.GetEnumerator() | ForEach-Object {
    $status = if ($_.Value) { "✅" } else { "❌" }
    Write-Host "  $status $($_.Key)"
}

# Установка WiX если нет
if (-not $checks["WiX"]) {
    Write-Host "  📥 Установка WiX Toolset..." -ForegroundColor Yellow
    
    # Скачиваем WiX
    $wixUrl = "https://github.com/wixtoolset/wix3/releases/download/wix3112rtm/wix311.exe"
    $wixInstaller = "$env:TEMP\wix-installer.exe"
    
    try {
        Invoke-WebRequest -Uri $wixUrl -OutFile $wixInstaller -UseBasicParsing
        Start-Process -FilePath $wixInstaller -ArgumentList "/install", "/quiet", "/norestart" -Wait
        
        # Добавляем в PATH
        $wixPath = "${env:ProgramFiles(x86)}\WiX Toolset v3.11\bin"
        $env:Path = "$wixPath;$env:Path"
        [Environment]::SetEnvironmentVariable("Path", $env:Path, "Machine")
        
        Write-Host "  ✅ WiX установлен" -ForegroundColor Green
    } catch {
        Write-Host "  ❌ Ошибка установки WiX: $_" -ForegroundColor Red
        Write-Host "  Скачайте вручную: https://wixtoolset.org/releases/" -ForegroundColor Yellow
        exit 1
    }
}

# Сборка приложения
if (-not $SkipBuild) {
    Write-Host "`n[2/5] Сборка приложения..." -ForegroundColor Yellow
    
    Set-Location "$PSScriptRoot\src-tauri"
    
    # Очистка
    cargo clean
    
    # Сборка
    cargo build --release
    
    if ($LASTEXITCODE -ne 0) {
        Write-Host "  ❌ Ошибка сборки!" -ForegroundColor Red
        exit 1
    }
    
    Write-Host "  ✅ Приложение собрано" -ForegroundColor Green
} else {
    Write-Host "`n[2/5] Пропуск сборки (--SkipBuild)" -ForegroundColor Yellow
}

# Создание MSI
Write-Host "`n[3/5] Создание MSI установщика..." -ForegroundColor Yellow

$wixDir = "$PSScriptRoot\src-tauri\wix"
$outputDir = "$PSScriptRoot\dist"
$cargoTarget = "$PSScriptRoot\src-tauri\target\release"

New-Item -ItemType Directory -Force -Path $outputDir | Out-Null

Set-Location $wixDir

# Компиляция WiX
Write-Host "  🔨 Компиляция WiX..." -ForegroundColor Cyan
& candle -arch x64 -dCargoTargetDir="$cargoTarget" main.wxs -o "$outputDir\main.wixobj" 2>&1

if ($LASTEXITCODE -ne 0) {
    Write-Host "  ❌ Ошибка компиляции WiX!" -ForegroundColor Red
    exit 1
}

# Линковка
Write-Host "  🔗 Создание MSI..." -ForegroundColor Cyan
& light -out "$outputDir\RPchat-3.0.0-x64.msi" -ext WixUIExtension "$outputDir\main.wixobj" 2>&1

if ($LASTEXITCODE -ne 0) {
    Write-Host "  ❌ Ошибка создания MSI!" -ForegroundColor Red
    exit 1
}

Write-Host "  ✅ MSI создан" -ForegroundColor Green

# Копирование файлов
Write-Host "`n[4/5] Копирование файлов..." -ForegroundColor Yellow

# Создаем portable версию тоже
$portableDir = "$outputDir\RPchat-Portable"
New-Item -ItemType Directory -Force -Path $portableDir | Out-Null

Copy-Item "$cargoTarget\rpchat.exe" $portableDir
Copy-Item "$PSScriptRoot\src" $portableDir -Recurse -Force
Copy-Item "$PSScriptRoot\assets" $portableDir -Recurse -Force

Write-Host "  ✅ Portable версия создана" -ForegroundColor Green

# Очистка
Write-Host "`n[5/5] Очистка..." -ForegroundColor Yellow
Remove-Item "$outputDir\*.wixobj" -Force -ErrorAction SilentlyContinue
Remove-Item "$outputDir\*.wixpdb" -Force -ErrorAction SilentlyContinue

Write-Host "`n╔════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║           ГОТОВО!                              ║" -ForegroundColor Green
Write-Host "╚════════════════════════════════════════════════╝" -ForegroundColor Green
Write-Host ""
Write-Host "📦 Файлы в папке $outputDir\:" -ForegroundColor Cyan
Write-Host ""

Get-ChildItem $outputDir -File | ForEach-Object {
    $size = [math]::Round($_.Length / 1MB, 2)
    Write-Host "  📄 $($_.Name) ($size MB)" -ForegroundColor White
}

Write-Host ""
Write-Host "📁 Папка RPchat-Portable\:" -ForegroundColor Cyan
Get-ChildItem "$outputDir\RPchat-Portable" | ForEach-Object {
    Write-Host "  📁 $($_.Name)" -ForegroundColor Gray
}

Write-Host ""
Write-Host "🚀 Для установки:" -ForegroundColor Green
Write-Host "  MSI:  msiexec /i `"$outputDir\RPchat-3.0.0-x64.msi`"" -ForegroundColor Yellow
Write-Host "  Или двойной клик по MSI файлу" -ForegroundColor Yellow
Write-Host ""
Write-Host "💼 Для portable:" -ForegroundColor Green
Write-Host "  Просто запустите: $portableDir\rpchat.exe" -ForegroundColor Yellow

Write-Host ""
Read-Host "Нажмите Enter для выхода"
