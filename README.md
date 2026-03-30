# RPchat v1 - Windows Edition

P2P LAN чат для Windows на базе Tauri (Rust + Web).

## 📦 Варианты загрузки

| Тип | Файл | Размер | Описание |
|-----|------|--------|----------|
| **EXE установщик** ⭐ | `RPchat-*-setup.exe` | ~5 MB | Рекомендуется. Создает ярлыки, устанавливает WebView2 |
| **MSI установщик** | `RPchat-*.msi` | ~4 MB | Для корпоративного развертывания |
| **Portable** | `RPchat-Portable.zip` | ~6 MB | Не требует установки |

## 🚀 Быстрая установка (Автоматическая)

### ⚡ Способ 1: Универсальный установщик (рекомендуется) ⭐

**Всё автоматически - один скрипт!**

```powershell
# 1. Скачайте папку RPchat_v1_win
# 2. Правый клик на setup-all.ps1 → "Выполнить с помощью PowerShell"
# 3. Следуйте инструкциям (15-25 минут)
# 4. Готово! На рабочем столе появится RPchat-Setup.exe
```

**Что делает скрипт:**
- ✅ Проверяет систему
- ✅ Скачивает и устанавливает Rust, Node.js, Git, WebView2
- ✅ Создаёт репозиторий на GitHub
- ✅ Собирает приложение через GitHub Actions
- ✅ Скачивает готовый .exe установщик

📖 [Подробная инструкция](QUICK_START.md)

---

### Способ 2: Ручная установка

### Для пользователей:
1. Скачайте `RPchat-*-setup.exe` из [Releases](../../releases)
2. Запустите двойным кликом
3. Следуйте инструкциям установщика
4. Готово! 🎉

### Для IT-администраторов:
```powershell
# Тихая установка через MSI
msiexec /i RPchat_3.0.0_x64_en-US.msi /quiet /norestart

# Или через EXE
RPchat_3.0.0_x64-setup.exe /S
```

## 🛠 Сборка из исходников

### Требования:
- Windows 10/11 (64-bit)
- [Rust](https://rustup.rs/)
- [Node.js](https://nodejs.org/)
- Visual Studio Build Tools

### Сборка:
```powershell
# Клонировать
git clone <repo-url>
cd RPchat_v1_win

# Запустить сборку
build_exe.bat
```

Результат: `dist/RPchat-*-setup.exe`

## 🎯 Отличия от macOS версии

| Функция | macOS | Windows |
|---------|-------|---------|
| Звуки | `afplay` | PowerShell |
| Иконки | `.icns` | `.ico` |
| Установщик | `.dmg` | `.exe` / `.msi` |
| Пути | `../assets/` | `.\\assets\\` |

## 📁 Структура проекта

```
RPchat_v1_win/
├── src-tauri/              # Rust backend
│   ├── src/                # Исходный код
│   ├── Cargo.toml          # Зависимости
│   ├── tauri.conf.json     # Основная конфигурация
│   └── tauri.windows.conf.json  # Windows-специфичная
├── src/                    # Web frontend (HTML/CSS/JS)
├── assets/                 # Ресурсы (логотип, звуки)
├── .github/workflows/      # CI/CD
├── build_exe.bat           # Скрипт сборки EXE
├── build.bat               # Скрипт сборки (legacy)
├── INSTALL_WINDOWS.md      # Подробная инструкция по установке
└── BUILD_INSTRUCTIONS.md  # Инструкция для разработчиков
```

## 🔧 Разработка

```bash
# Dev режим
cd src-tauri
cargo tauri dev

# Сборка релиза
cargo tauri build
```

## 🆘 Поддержка

- 📖 [Инструкция по установке](INSTALL_WINDOWS.md)
- 📖 [Инструкция для разработчиков](BUILD_INSTRUCTIONS.md)
- 🐛 [Сообщить о проблеме](../../issues)

## 📄 Лицензия

MIT License
