#!/bin/bash
# Сборка RPchat на Tauri для macOS

set -e

cd "$(dirname "$0")"

echo "🚀 Сборка RPchat v1 (Tauri)..."

# Проверка наличия Rust
if ! command -v rustc &> /dev/null; then
    echo "❌ Rust не установлен. Установка..."
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
    source "$HOME/.cargo/env"
fi

# Проверка наличия Node.js
if ! command -v node &> /dev/null; then
    echo "❌ Node.js не установлен. Установите с https://nodejs.org/"
    exit 1
fi

# Установка Tauri CLI
echo "📥 Установка Tauri CLI..."
cargo install tauri-cli --version "^1.5" 2>/dev/null || true

# Сборка
echo "🔨 Сборка приложения..."
cd src-tauri
cargo tauri build --target x86_64-apple-darwin

echo ""
echo "✅ Сборка завершена!"
echo "📁 Приложение: src-tauri/target/x86_64-apple-darwin/release/bundle/macos/RPchat.app"
echo ""
echo "📝 Для установки:"
echo "   cp -R src-tauri/target/x86_64-apple-darwin/release/bundle/macos/RPchat.app /Applications/"
