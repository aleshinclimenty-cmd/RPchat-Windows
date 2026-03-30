# Сборка MSI установщика (один файл со всем)

## ⚡ Быстрый способ (рекомендуется)

### На Windows машине:

```powershell
# 1. Откройте PowerShell от Администратора

# 2. Перейдите в папку проекта
cd C:\Users\Имя\RPchat_v1_win

# 3. Запустите сборку
.\build-msi.ps1

# 4. Готово! MSI файл будет в папке dist\
```

### Что делает скрипт:
1. ✅ Проверяет наличие WiX Toolset
2. ✅ Собирает приложение Rust
3. ✅ Создаёт MSI с включенными файлами
4. ✅ Создаёт portable версию
5. ✅ Показывает результат

## 📦 Результат

```
dist/
├── RPchat-3.0.0-x64.msi          ← ⭐ MSI установщик
└── RPchat-Portable/
    ├── rpchat.exe
    ├── src/
    │   ├── index.html
    │   ├── styles.css
    │   └── app.js
    └── assets/
        ├── logo.png
        ├── logo.ico
        ├── online.mp3
        └── message.mp3
```

## 🔧 Ручная сборка (если скрипт не работает)

### Шаг 1: Установить WiX Toolset

```powershell
# Скачайте с https://github.com/wixtoolset/wix3/releases
# Или через chocolatey:
choco install wixtoolset
```

### Шаг 2: Установить cargo-wix

```powershell
cargo install cargo-wix
```

### Шаг 3: Собрать

```powershell
cd src-tauri

# Сборка приложения
cargo build --release

# Создание MSI
cargo wix
```

Результат: `src-tauri/target/wix/RPchat-3.0.0-x64.msi`

## 📋 Что включено в MSI

| Файл | Назначение |
|------|------------|
| `rpchat.exe` | Главный исполняемый файл |
| `src/index.html` | HTML страница |
| `src/styles.css` | Стили |
| `src/app.js` | JavaScript |
| `assets/logo.png` | Логотип |
| `assets/logo.ico` | Иконка |
| `assets/online.mp3` | Звук "пользователь онлайн" |
| `assets/message.mp3` | Звук "новое сообщение" |

## 🚀 Установка через MSI

### Тихая установка:
```powershell
msiexec /i RPchat-3.0.0-x64.msi /quiet /norestart
```

### Обычная установка:
```powershell
msiexec /i RPchat-3.0.0-x64.msi
```

### Удаление:
```powershell
msiexec /x RPchat-3.0.0-x64.msi /quiet
```

## ⚠️ Требования

- Windows 10/11 64-bit
- WebView2 Runtime (устанавливается отдельно или встроен в MSI)
- 100 MB свободного места

## 🆘 Проблемы

### "WiX не найден"
```powershell
# Установите WiX:
# https://github.com/wixtoolset/wix3/releases/download/wix3112rtm/wix311.exe

# Добавьте в PATH:
$env:Path += ";${env:ProgramFiles(x86)}\WiX Toolset v3.11\bin"
```

### "cargo-wix не найден"
```powershell
cargo install cargo-wix
```

### Ошибка компиляции WiX
Проверьте файл `src-tauri/wix/main.wxs` - возможно нужно обновить пути.
