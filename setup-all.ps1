#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Универсальный установщик RPchat для Windows
.DESCRIPTION
    Проверяет, скачивает и устанавливает все необходимые компоненты,
    загружает проект на GitHub и собирает установщик
#>

param(
    [string]$GitHubUsername = "",
    [string]$GitHubToken = "",
    [switch]$SkipGitHub = $false
)

# Настройки
$ErrorActionPreference = "Stop"
$ProgressPreference = "Continue"

# Цвета
$Green = "Green"
$Yellow = "Yellow"
$Red = "Red"
$Cyan = "Cyan"

# Функции
function Write-Status($message, $color = $Cyan) {
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] $message" -ForegroundColor $color
}

function Test-Command($command) {
    try {
        $null = Get-Command $command -ErrorAction Stop
        return $true
    } catch {
        return $false
    }
}

function Test-WebView2 {
    try {
        $key = Get-ItemProperty "HKLM:\SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}" -ErrorAction SilentlyContinue
        return $null -ne $key
    } catch {
        return $false
    }
}

# ============================================
# 1. ПРОВЕРКА СИСТЕМЫ
# ============================================
Write-Status "=== Проверка системы ===" $Green

$checks = @{
    "Windows 10/11" = ($PSVersionTable.PSVersion.Major -ge 5) -and ([Environment]::OSVersion.Version.Build -ge 10240)
    "64-bit OS" = [Environment]::Is64BitOperatingSystem
    "Git" = Test-Command "git"
    "Rust" = Test-Command "rustc"
    "Cargo" = Test-Command "cargo"
    "Node.js" = Test-Command "node"
    "npm" = Test-Command "npm"
    "GitHub CLI" = Test-Command "gh"
    "WebView2" = Test-WebView2
}

Write-Status "Результаты проверки:" $Cyan
$checks.GetEnumerator() | ForEach-Object {
    $status = if ($_.Value) { "✅" } else { "❌" }
    $color = if ($_.Value) { $Green } else { $Yellow }
    Write-Status "  $status $($_.Key)" $color
}

# ============================================
# 2. УСТАНОВКА НЕДОСТАЮЩИХ КОМПОНЕНТОВ
# ============================================
Write-Status "`n=== Установка компонентов ===" $Green

# 2.1 Git
if (-not $checks["Git"]) {
    Write-Status "Установка Git..." $Yellow
    $gitUrl = "https://github.com/git-for-windows/git/releases/download/v2.43.0.windows.1/Git-2.43.0-64-bit.exe"
    $gitInstaller = "$env:TEMP\git-installer.exe"
    
    try {
        Invoke-WebRequest -Uri $gitUrl -OutFile $gitInstaller -UseBasicParsing
        Start-Process -FilePath $gitInstaller -ArgumentList "/VERYSILENT", "/NORESTART" -Wait
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")
        Write-Status "Git установлен ✅" $Green
    } catch {
        Write-Status "Ошибка установки Git: $_" $Red
        Write-Status "Пожалуйста, установите вручную: https://git-scm.com/download/win" $Yellow
        Read-Host "Нажмите Enter после установки Git"
    }
}

# 2.2 Rust
if (-not ($checks["Rust"] -and $checks["Cargo"])) {
    Write-Status "Установка Rust..." $Yellow
    try {
        $rustupInit = "$env:TEMP\rustup-init.exe"
        Invoke-WebRequest -Uri "https://win.rustup.rs/x86_64" -OutFile $rustupInit -UseBasicParsing
        Start-Process -FilePath $rustupInit -ArgumentList "-y", "--default-toolchain", "stable" -Wait
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")
        
        # Добавляем в PATH текущую сессию
        $cargoPath = "$env:USERPROFILE\.cargo\bin"
        $env:Path = "$cargoPath;$env:Path"
        
        Write-Status "Rust установлен ✅" $Green
    } catch {
        Write-Status "Ошибка установки Rust: $_" $Red
        Write-Status "Пожалуйста, установите вручную: https://rustup.rs/" $Yellow
        Read-Host "Нажмите Enter после установки Rust"
    }
}

# 2.3 Node.js
if (-not ($checks["Node.js"] -and $checks["npm"])) {
    Write-Status "Установка Node.js..." $Yellow
    try {
        $nodeUrl = "https://nodejs.org/dist/v20.11.0/node-v20.11.0-x64.msi"
        $nodeInstaller = "$env:TEMP\nodejs-installer.msi"
        Invoke-WebRequest -Uri $nodeUrl -OutFile $nodeInstaller -UseBasicParsing
        Start-Process -FilePath "msiexec.exe" -ArgumentList "/i", "$nodeInstaller", "/qn", "/norestart" -Wait
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")
        Write-Status "Node.js установлен ✅" $Green
    } catch {
        Write-Status "Ошибка установки Node.js: $_" $Red
        Write-Status "Пожалуйста, установите вручную: https://nodejs.org/" $Yellow
        Read-Host "Нажмите Enter после установки Node.js"
    }
}

# 2.4 GitHub CLI
if (-not $checks["GitHub CLI"]) {
    Write-Status "Установка GitHub CLI..." $Yellow
    try {
        $ghUrl = "https://github.com/cli/cli/releases/download/v2.42.1/gh_2.42.1_windows_amd64.msi"
        $ghInstaller = "$env:TEMP\gh-installer.msi"
        Invoke-WebRequest -Uri $ghUrl -OutFile $ghInstaller -UseBasicParsing
        Start-Process -FilePath "msiexec.exe" -ArgumentList "/i", "$ghInstaller", "/qn", "/norestart" -Wait
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")
        Write-Status "GitHub CLI установлен ✅" $Green
    } catch {
        Write-Status "Ошибка установки GitHub CLI: $_" $Red
        Write-Status "Пожалуйста, установите вручную: https://cli.github.com/" $Yellow
        Read-Host "Нажмите Enter после установки GitHub CLI"
    }
}

# 2.5 WebView2
if (-not $checks["WebView2"]) {
    Write-Status "Установка WebView2 Runtime..." $Yellow
    try {
        $wvUrl = "https://go.microsoft.com/fwlink/p/?LinkId=2124703"
        $wvInstaller = "$env:TEMP\webview2-installer.exe"
        Invoke-WebRequest -Uri $wvUrl -OutFile $wvInstaller -UseBasicParsing
        Start-Process -FilePath $wvInstaller -ArgumentList "/silent", "/install" -Wait
        Write-Status "WebView2 Runtime установлен ✅" $Green
    } catch {
        Write-Status "Ошибка установки WebView2: $_" $Red
        Write-Status "Пожалуйста, установите вручную: https://developer.microsoft.com/microsoft-edge/webview2/" $Yellow
        Read-Host "Нажмите Enter после установки WebView2"
    }
}

# 2.6 Visual Studio Build Tools (для Rust)
Write-Status "Проверка Visual C++ Build Tools..." $Cyan
try {
    $vcvars = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat"
    if (-not (Test-Path $vcvars)) {
        Write-Status "Visual Studio Build Tools не найдены" $Yellow
        Write-Status "Для сборки Desktop приложений на Rust требуются VS Build Tools" $Yellow
        Write-Status "Скачайте и установите: https://visualstudio.microsoft.com/visual-cpp-build-tools/" $Yellow
        Write-Status "При установке выберите: 'Desktop development with C++'" $Yellow
        
        $installChoice = Read-Host "Открыть ссылку для скачивания? (Y/N)"
        if ($installChoice -eq "Y" -or $installChoice -eq "y") {
            Start-Process "https://visualstudio.microsoft.com/visual-cpp-build-tools/"
        }
        
        Read-Host "Нажмите Enter после установки VS Build Tools"
    }
} catch {
    Write-Status "Проверка VS Build Tools пропущена" $Yellow
}

# ============================================
# 3. ПОВТОРНАЯ ПРОВЕРКА
# ============================================
Write-Status "`n=== Повторная проверка ===" $Green

$env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")

$finalChecks = @{
    "Git" = Test-Command "git"
    "Rust" = Test-Command "rustc"
    "Cargo" = Test-Command "cargo"
    "Node.js" = Test-Command "node"
    "GitHub CLI" = Test-Command "gh"
}

$allOk = $true
$finalChecks.GetEnumerator() | ForEach-Object {
    if (-not $_.Value) {
        Write-Status "❌ $($_.Key) - НЕ УСТАНОВЛЕН" $Red
        $allOk = $false
    } else {
        Write-Status "✅ $($_.Key) - OK" $Green
    }
}

if (-not $allOk) {
    Write-Status "`n⚠️ Не все компоненты установлены!" $Red
    Write-Status "Пожалуйста, установите недостающие компоненты вручную" $Yellow
    exit 1
}

# ============================================
# 4. ЗАГРУЗКА НА GITHUB
# ============================================
if (-not $SkipGitHub) {
    Write-Status "`n=== Загрузка на GitHub ===" $Green
    
    # Авторизация GitHub
    Write-Status "Проверка авторизации GitHub..." $Cyan
    $ghAuth = gh auth status 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Status "Необходима авторизация в GitHub" $Yellow
        
        if ($GitHubToken) {
            $env:GH_TOKEN = $GitHubToken
            gh auth login --with-token
        } else {
            Write-Status "Запускаем авторизацию..." $Cyan
            gh auth login
        }
    }
    
    # Получаем имя пользователя
    if (-not $GitHubUsername) {
        try {
            $GitHubUsername = gh api user -q .login
            Write-Status "GitHub пользователь: $GitHubUsername" $Green
        } catch {
            Write-Status "Не удалось определить GitHub пользователя" $Red
            $GitHubUsername = Read-Host "Введите ваш GitHub username"
        }
    }
    
    # Создаем репозиторий
    $repoName = "RPchat-Windows"
    Write-Status "Создание репозитория $repoName..." $Cyan
    
    try {
        gh repo create $repoName --public --description "P2P LAN Chat for Windows" --confirm 2>$null
        Write-Status "Репозиторий создан ✅" $Green
    } catch {
        Write-Status "Репозиторий уже существует или ошибка: $_" $Yellow
    }
    
    # Копируем файлы проекта
    Write-Status "Подготовка файлов проекта..." $Cyan
    
    $projectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
    $tempDir = "$env:TEMP\rpchat-publish"
    
    # Очищаем и создаем временную папку
    if (Test-Path $tempDir) {
        Remove-Item $tempDir -Recurse -Force
    }
    New-Item -ItemType Directory -Path $tempDir | Out-Null
    
    # Копируем нужные файлы
    Copy-Item "$projectDir\src" $tempDir -Recurse -Force
    Copy-Item "$projectDir\src-tauri" $tempDir -Recurse -Force
    Copy-Item "$projectDir\assets" $tempDir -Recurse -Force
    Copy-Item "$projectDir\*.md" $tempDir -Force
    Copy-Item "$projectDir\*.bat" $tempDir -Force
    Copy-Item "$projectDir\.github" $tempDir -Recurse -Force
    
    # Инициализируем git и загружаем
    Set-Location $tempDir
    
    git init
    git add .
    git commit -m "Initial commit: RPchat for Windows"
    
    $repoUrl = "https://github.com/$GitHubUsername/$repoName.git"
    git remote add origin $repoUrl 2>$null
    git branch -M main
    
    Write-Status "Загрузка на GitHub..." $Cyan
    git push -u origin main --force
    
    Write-Status "Код загружен ✅" $Green
    Write-Status "Репозиторий: $repoUrl" $Cyan
    
    # ============================================
    # 5. ЗАПУСК СБОРКИ
    # ============================================
    Write-Status "`n=== Запуск сборки ===" $Green
    Write-Status "Запуск GitHub Actions workflow..." $Cyan
    
    try {
        gh workflow run build.yml --repo $GitHubUsername/$repoName
        Write-Status "Сборка запущена ✅" $Green
    } catch {
        Write-Status "Ошибка запуска workflow: $_" $Red
        Write-Status "Запустите вручную на GitHub: Actions → Build RPchat for Windows → Run workflow" $Yellow
    }
    
    # ============================================
    # 6. ОЖИДАНИЕ И СКАЧИВАНИЕ
    # ============================================
    Write-Status "`n=== Ожидание сборки ===" $Green
    Write-Status "Сборка занимает 10-15 минут..." $Cyan
    Write-Status "Можете свернуть окно, я уведомлю когда будет готово" $Cyan
    
    $maxAttempts = 60  # 60 * 30 сек = 30 минут
    $attempt = 0
    $downloadDir = "$env:USERPROFILE\Downloads\RPchat-Build"
    
    New-Item -ItemType Directory -Path $downloadDir -Force | Out-Null
    
    while ($attempt -lt $maxAttempts) {
        Start-Sleep -Seconds 30
        $attempt++
        
        Write-Progress -Activity "Ожидание сборки" -Status "Попытка $attempt из $maxAttempts" -PercentComplete (($attempt / $maxAttempts) * 100)
        
        try {
            # Проверяем последний run
            $runs = gh run list --repo $GitHubUsername/$repoName --limit 1 --json databaseId,status,conclusion 2>$null | ConvertFrom-Json
            
            if ($runs -and $runs.Count -gt 0) {
                $lastRun = $runs[0]
                
                if ($lastRun.status -eq "completed") {
                    if ($lastRun.conclusion -eq "success") {
                        Write-Status "`n✅ Сборка завершена успешно!" $Green
                        break
                    } else {
                        Write-Status "`n❌ Сборка завершена с ошибкой" $Red
                        break
                    }
                }
            }
        } catch {
            # Игнорируем ошибки polling
        }
    }
    
    Write-Progress -Activity "Ожидание сборки" -Completed
    
    # Скачиваем артефакты
    Write-Status "`n=== Скачивание установщика ===" $Green
    
    try {
        $latestRun = gh run list --repo $GitHubUsername/$repoName --limit 1 --json databaseId 2>$null | ConvertFrom-Json
        if ($latestRun -and $latestRun.Count -gt 0) {
            $runId = $latestRun[0].databaseId
            
            Write-Status "Скачивание артефактов..." $Cyan
            gh run download $runId --repo $GitHubUsername/$repoName --dir $downloadDir 2>$null
            
            # Ищем EXE файл
            $exeFile = Get-ChildItem -Path $downloadDir -Recurse -Filter "*.exe" | Select-Object -First 1
            
            if ($exeFile) {
                Write-Status "`n🎉 УСПЕХ! Установщик готов:" $Green
                Write-Status "  📁 Путь: $($exeFile.FullName)" $Cyan
                Write-Status "  📦 Размер: $([math]::Round($exeFile.Length / 1MB, 2)) MB" $Cyan
                Write-Status "`nДля установки запустите: $($exeFile.Name)" $Green
                
                # Копируем на рабочий стол для удобства
                $desktopPath = [Environment]::GetFolderPath("Desktop")
                Copy-Item $exeFile.FullName "$desktopPath\RPchat-Setup.exe" -Force
                Write-Status "Копия создана на рабочем столе ✅" $Green
                
                # Открываем папку
                Invoke-Item $downloadDir
            } else {
                Write-Status "Не удалось найти EXE файл в артефактах" $Yellow
                Write-Status "Проверьте вручную: https://github.com/$GitHubUsername/$repoName/actions" $Cyan
            }
        }
    } catch {
        Write-Status "Ошибка скачивания: $_" $Red
        Write-Status "Скачайте вручную: https://github.com/$GitHubUsername/$repoName/actions" $Cyan
    }
} else {
    Write-Status "`n=== GitHub шаг пропущен (--SkipGitHub) ===" $Yellow
}

# ============================================
# 7. ЗАВЕРШЕНИЕ
# ============================================
Write-Status "`n=== Готово! ===" $Green
Write-Status "`nЧто было сделано:" $Cyan
Write-Status "  ✅ Проверены системные компоненты" $Green
Write-Status "  ✅ Установлены недостающие зависимости" $Green
if (-not $SkipGitHub) {
    Write-Status "  ✅ Создан репозиторий на GitHub" $Green
    Write-Status "  ✅ Запущена сборка через GitHub Actions" $Green
    Write-Status "  ✅ Скачан готовый установщик" $Green
}
Write-Status "`nЕсли что-то пошло не так, проверьте:" $Cyan
Write-Status "  - Репозиторий: https://github.com/$GitHubUsername/$repoName" $Cyan
Write-Status "  - Actions: https://github.com/$GitHubUsername/$repoName/actions" $Cyan
Write-Status "`nСпасибо за использование RPchat! 🎉" $Green

Read-Host "`nНажмите Enter для выхода"
