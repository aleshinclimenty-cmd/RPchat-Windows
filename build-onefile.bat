@echo off
chcp 65001 >nul
cls

echo ╔════════════════════════════════════════════════╗
echo ║  RPchat - Сборка одним файлом MSI              ║
echo ║  Включает: exe + src + assets                  ║
echo ╚════════════════════════════════════════════════╝
echo.

set "SCRIPT_DIR=%~dp0"
cd /d "%SCRIPT_DIR%"

:: Проверка Rust
where rustc >nul 2>nul
if %errorlevel% neq 0 (
    echo [❌] Rust не установлен!
    echo.
    echo Установите Rust: https://rustup.rs/
    pause
    exit /b 1
)

echo [✓] Rust найден

:: Установка cargo-wix
where cargo-wix >nul 2>nul
if %errorlevel% neq 0 (
    echo [📥] Установка cargo-wix...
    cargo install cargo-wix
)

echo [✓] cargo-wix найден

:: Переход в src-tauri
cd src-tauri

:: Сборка
echo.
echo [🔨] Сборка приложения...
cargo build --release

if %errorlevel% neq 0 (
    echo.
    echo [❌] Ошибка сборки!
    pause
    exit /b 1
)

echo [✓] Сборка завершена

:: Создание MSI
echo.
echo [📦] Создание MSI установщика...
cargo wix --no-build --nocapture

if %errorlevel% neq 0 (
    echo.
    echo [❌] Ошибка создания MSI!
    echo Пробуем альтернативный способ...
    
    :: Альтернатива - обычная сборка Tauri
    cargo tauri build
)

echo.
echo [✓] Готово!
echo.
echo ╔════════════════════════════════════════════════╗
echo ║  Файл создан!                                  ║
echo ╚════════════════════════════════════════════════╝
echo.
echo Путь к MSI:
for %%f in ("target\wix\*.msi") do (
    echo   %%f
    echo   Размер: %%~zf байт
)
echo.
echo Или в папке target\release\bundle\msi\
for %%f in ("target\release\bundle\msi\*.msi") do (
    echo   %%f
)
echo.
pause
