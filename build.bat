@echo off
chcp 65001 >nul
cls

echo ╔═══════════════════════════════════════╗
echo ║      RPchat Windows Builder           ║
echo ╚═══════════════════════════════════════╝
echo.

:: Проверка наличия Rust
where rustc >nul 2>nul
if %errorlevel% neq 0 (
    echo [ОШИБКА] Rust не установлен!
    echo.
    echo Установите Rust: https://rustup.rs/
    pause
    exit /b 1
)

:: Проверка наличия cargo
where cargo >nul 2>nul
if %errorlevel% neq 0 (
    echo [ОШИБКА] Cargo не найден!
    pause
    exit /b 1
)

echo [✓] Rust найден
echo.

:: Установка Tauri CLI если нужно
echo [1/3] Проверка Tauri CLI...
cargo install tauri-cli --version "^1.5" 2>nul
echo.

:: Переход в папку src-tauri
cd /d "%~dp0src-tauri" 2>nul
if %errorlevel% neq 0 (
    echo [ОШИБКА] Не найдена папка src-tauri!
    pause
    exit /b 1
)

:: Сборка
echo [2/3] Сборка приложения...
echo Это может занять 10-15 минут при первой сборке...
echo.

cargo tauri build

if %errorlevel% neq 0 (
    echo.
    echo [ОШИБКА] Сборка не удалась!
    echo.
    echo Возможные причины:
    echo   - Не установлены Visual Studio Build Tools
    echo   - Не установлен WebView2 Runtime
    echo   - Недостаточно места на диске
    echo.
    pause
    exit /b 1
)

echo.
echo [3/3] Готово!
echo.
echo ╔═══════════════════════════════════════╗
echo ║        Сборка завершена!              ║
echo ╚═══════════════════════════════════════╝
echo.
echo Установщик: target\release\bundle\msi\
echo.
pause
