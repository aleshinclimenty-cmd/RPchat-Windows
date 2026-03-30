@echo off
chcp 65001 >nul
cls

echo ╔════════════════════════════════════════════════╗
echo ║       RPchat Windows EXE Builder               ║
echo ║  Creates NSIS installer (setup.exe)            ║
echo ╚════════════════════════════════════════════════╝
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

echo [✓] Rust найден: 
rustc --version
echo.

:: Установка Tauri CLI если нужно
echo [1/4] Проверка Tauri CLI...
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
echo [2/4] Сборка приложения...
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
echo [3/4] Копирование файлов...

:: Создаем папку dist
if not exist "..\dist" mkdir "..\dist"

:: Копируем EXE установщик
if exist "target\release\bundle\nsis\" (
    copy "target\release\bundle\nsis\*.exe" "..\dist\" >nul
    echo [✓] NSIS установщик скопирован
)

:: Копируем MSI установщик
if exist "target\release\bundle\msi\" (
    copy "target\release\bundle\msi\*.msi" "..\dist\" >nul
    echo [✓] MSI установщик скопирован
)

:: Копируем portable версию
if exist "target\release\rpchat.exe" (
    mkdir "..\dist\RPchat-Portable" 2>nul
    copy "target\release\rpchat.exe" "..\dist\RPchat-Portable\" >nul
    xcopy "..\src" "..\dist\RPchat-Portable\src\" /E /I /Y >nul
    xcopy "..\assets" "..\dist\RPchat-Portable\assets\" /E /I /Y >nul
    echo [✓] Portable версия создана
)

echo.
echo [4/4] Готово!
echo.
echo ╔════════════════════════════════════════════════╗
echo ║           Сборка завершена!                    ║
echo ╚════════════════════════════════════════════════╝
echo.
echo Файлы в папке dist\:
echo.
dir "..\dist\" /B
echo.
echo Типы установщиков:
echo   *-setup.exe  - NSIS установщик (рекомендуется)
echo   *.msi        - Windows Installer
echo   RPchat-Portable\ - Портативная версия
echo.
pause
