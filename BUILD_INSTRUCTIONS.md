# Инструкция по сборке RPchat для Windows

## 🚀 Быстрый старт (рекомендуется)

### Через GitHub Actions (автоматически)

1. Создайте репозиторий на GitHub
2. Загрузите все файлы из папки `RPchat_v1_win`
3. Перейдите в раздел **Actions**
4. Запустите workflow **Build RPchat**
5. Скачайте готовый MSI файл

## 🖥 Локальная сборка на Windows

### Шаг 1: Установка зависимостей

```powershell
# Установить Rust (перезагрузка после установки)
# https://rustup.rs/

# Установить Node.js
# https://nodejs.org/ (LTS версия)

# Установить Visual Studio Build Tools
# https://visualstudio.microsoft.com/visual-cpp-build-tools/
# Выбрать: "Desktop development with C++"
```

### Шаг 2: Клонирование проекта

```powershell
git clone <your-repo-url>
cd RPchat_v1_win
```

### Шаг 3: Сборка

```powershell
# Установка Tauri CLI
cargo install tauri-cli --version "^1.5"

# Переход в папку с Rust кодом
cd src-tauri

# Сборка релизной версии
cargo tauri build
```

### Шаг 4: Результат

```
src-tauri/target/release/bundle/
├── msi/
│   └── RPchat_3.0.0_x64_en-US.msi    ← Установщик
└── nsis/
    └── RPchat_3.0.0_x64-setup.exe    ← Альтернативный установщик
```

## 🔧 Для разработчиков

### Dev режим

```powershell
cd src-tauri
cargo tauri dev
```

### Только Rust backend

```powershell
cd src-tauri
cargo run
```

## 📦 Создание portable версии

```powershell
# Создать папку
cd src-tauri/target/release
mkdir RPchat-Portable
copy rpchat.exe RPchat-Portable\
copy -r ..\..\..\assets RPchat-Portable\

# Архивировать
Compress-Archive -Path RPchat-Portable -DestinationPath RPchat-Portable.zip
```

## ⚠️ Возможные проблемы

### Ошибка: "WebView2 not found"

**Решение:** Установите WebView2 Runtime
```powershell
# Скачайте и установите:
# https://developer.microsoft.com/en-us/microsoft-edge/webview2/
```

### Ошибка: "MSBuild not found"

**Решение:** Установите Visual Studio Build Tools
```powershell
# Или через winget:
winget install Microsoft.VisualStudio.2022.BuildTools
```

### Ошибка компиляции Rust

**Решение:** Обновите Rust
```powershell
rustup update
```

## 📋 Проверка окружения

```powershell
# Проверить Rust
rustc --version
cargo --version

# Проверить Node.js
node --version

# Проверить Tauri CLI
cargo tauri --version
```

## 🎯 Следующие шаги

После успешной сборки:
1. Протестируйте на Windows 10/11
2. Подпишите код (опционально)
3. Создайте релиз на GitHub
4. Распространяйте MSI файл
