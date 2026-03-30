#!/bin/bash
# Сборка RPchat для Windows (кросс-компиляция с macOS)

set -e

cd "$(dirname "$0")"

echo "🚀 Сборка RPchat для Windows..."

# Проверка наличия Rust
if ! command -v rustc &> /dev/null; then
    echo "❌ Rust не установлен"
    exit 1
fi

# Для кросс-компиляции на macOS нужен cargo-xwin или mingw
# Проверяем наличие
if ! rustup target list | grep -q "x86_64-pc-windows-msvc (installed)"; then
    echo "📥 Установка target для Windows..."
    rustup target add x86_64-pc-windows-msvc || {
        echo "⚠️ Невозможно установить Windows target напрямую"
        echo "💡 Для сборки Windows версии используйте:"
        echo "   1. Windows машину с установленным Rust"
        echo "   2. GitHub Actions для автоматической сборки"
        echo "   3. Docker контейнер с кросс-компиляцией"
        exit 1
    }
fi

# Проверяем наличие cargo-xwin (для кросс-компиляции на macOS)
if ! command -v cargo-xwin &> /dev/null; then
    echo "📥 Установка cargo-xwin для кросс-компиляции..."
    cargo install cargo-xwin 2>/dev/null || true
fi

# Сборка
echo "🔨 Сборка для Windows x64..."
cd src-tauri

if command -v cargo-xwin &> /dev/null; then
    cargo xwin build --release --target x86_64-pc-windows-msvc
else
    echo "⚠️ cargo-xwin не установлен"
    echo "📝 Инструкция по сборке на Windows:"
    echo ""
    echo "   На Windows машине:"
    echo "   1. Установить Rust: https://rustup.rs/"
    echo "   2. Установить Node.js: https://nodejs.org/"
    echo "   3. cargo install tauri-cli"
    echo "   4. cargo tauri build"
    echo ""
    echo "   Или используйте GitHub Actions для автоматической сборки."
    exit 0
fi

echo ""
echo "✅ Сборка завершена!"
echo "📁 Исполняемый файл: src-tauri/target/x86_64-pc-windows-msvc/release/rpchat.exe"
