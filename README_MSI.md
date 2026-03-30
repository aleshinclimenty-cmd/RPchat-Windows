# RPchat MSI - Установщик Windows

## 🎯 Один MSI файл со всем

Эта версия создаёт **один файл MSI**, который включает:
- ✅ Главный исполняемый файл (`rpchat.exe`)
- ✅ Веб-интерфейс (`src/*`)
- ✅ Ресурсы (`assets/*`)
- ✅ Ярлыки на рабочий стол и в меню Пуск

## 📦 Способы получить MSI

### Способ 1: GitHub Actions (рекомендуется) ⭐

```bash
# 1. Загрузить код на GitHub
# 2. Actions → Build RPchat MSI for Windows → Run workflow
# 3. Через 15 минут скачать MSI файл
```

### Способ 2: Сборка на Windows машине

```powershell
# Запустить скрипт
.\build-msi.ps1

# Результат: dist/RPchat-3.0.0-x64.msi
```

## 🚀 Установка MSI

### Тихая установка (для администраторов):
```powershell
msiexec /i RPchat-3.0.0-x64.msi /quiet /norestart
```

### Интерактивная установка:
```powershell
msiexec /i RPchat-3.0.0-x64.msi
```

### Удаление:
```powershell
msiexec /x RPchat-3.0.0-x64.msi /quiet
```

## 📂 Структура установки

```
C:\Program Files\RPchat\
├── rpchat.exe          ← Главный файл
├── src\
│   ├── index.html      ← Веб-интерфейс
│   ├── styles.css      ← Стили
│   └── app.js          ← JavaScript
└── assets\
    ├── logo.png        ← Логотип
    ├── logo.ico        ← Иконка
    ├── online.mp3      ← Звук "онлайн"
    └── message.mp3     ← Звук "сообщение"
```

## 🔧 Ручная сборка MSI

### Требования:
- Windows 10/11
- Rust + Cargo
- WiX Toolset v3.11
- cargo-wix

### Команды:
```powershell
# Установка WiX
choco install wixtoolset

# Установка cargo-wix
cargo install cargo-wix

# Сборка
cd src-tauri
cargo build --release
cargo wix
```

## 📋 Размер файлов

| Файл | Размер | Описание |
|------|--------|----------|
| `RPchat-3.0.0-x64.msi` | ~6 MB | MSI установщик |
| `RPchat-Portable.zip` | ~6 MB | Портативная версия |

## ✅ Преимущества MSI

- **Один файл** - не нужно копировать папки
- **Стандартный установщик Windows**
- **Автоматическое создание ярлыков**
- **Корректное удаление** через "Установку и удаление программ"
- **Корпоративное развертывание** через GPO

## 🆘 Поддержка

Проблемы с установкой? Проверьте:
1. WebView2 установлен?
2. Windows 10/11 64-bit?
3. Права администратора?
