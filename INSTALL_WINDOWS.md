# Установка RPchat на Windows

## 📥 Скачивание

Скачайте последнюю версию из [Releases](../../releases) или [Actions](../../actions).

## 🚀 Установка (варианты)

### Вариант 1: EXE установщик (рекомендуется) ⭐

Файл: `RPchat_3.0.0_x64-setup.exe`

```powershell
# Просто запустите файл двойным кликом
# Или через командную строку:
.\RPchat_3.0.0_x64-setup.exe
```

**Что делает установщик:**
- ✅ Устанавливает RPchat в `C:\Program Files\RPchat\`
- ✅ Создает ярлык на рабочем столе
- ✅ Создает ярлык в меню Пуск
- ✅ Устанавливает WebView2 Runtime (если нужно)

### Вариант 2: MSI установщик

Файл: `RPchat_3.0.0_x64_en-US.msi`

```powershell
# Тихая установка (без окна)
msiexec /i RPchat_3.0.0_x64_en-US.msi /quiet /norestart

# Обычная установка (с окном)
msiexec /i RPchat_3.0.0_x64_en-US.msi
```

**Для системных администраторов:**
```powershell
# Установка для всех пользователей
msiexec /i RPchat_3.0.0_x64_en-US.msi ALLUSERS=1

# Установка в конкретную папку
msiexec /i RPchat_3.0.0_x64_en-US.msi INSTALLDIR="D:\RPchat"
```

### Вариант 3: Portable (без установки) 💼

Файл: `RPchat-Windows-Portable.zip`

```powershell
# 1. Распакуйте архив
Expand-Archive -Path RPchat-Windows-Portable.zip -DestinationPath C:\RPchat

# 2. Запустите
cd C:\RPchat
.\rpchat.exe
```

**Плюсы portable:**
- Не требует установки
- Можно запускать с флешки
- Не оставляет следов в системе

## 🖥 Системные требования

| Компонент | Минимальные | Рекомендуемые |
|-----------|-------------|---------------|
| OS | Windows 10 | Windows 10/11 |
| Архитектура | x64 | x64 |
| RAM | 512 MB | 2 GB |
| Место | 100 MB | 200 MB |
| WebView2 | Обязательно | Уже установлен |

## 🔧 Устранение проблем

### "WebView2 не найден"

**Решение:**
```powershell
# Скачайте и установите WebView2 Runtime
# https://developer.microsoft.com/en-us/microsoft-edge/webview2/
# Выберите "Evergreen Standalone Installer"
```

### "MSVC Runtime не найден"

**Решение:**
```powershell
# Установите Visual C++ Redistributable
# https://aka.ms/vs/17/release/vc_redist.x64.exe
```

### "Приложение не запускается"

**Решение:**
```powershell
# Проверьте, что папка assets находится рядом с rpchat.exe
# Структура должна быть:
# RPchat/
#   ├── rpchat.exe
#   └── assets/
#       ├── logo.png
#       ├── online.mp3
#       └── message.mp3
```

### Антивирус блокирует

Некоторые антивирусы могут реагировать на P2P сетевую активность.

**Решение:**
- Добавьте `rpchat.exe` в исключения антивируса
- Или используйте портативную версию

## 🗑 Удаление

### Если установлено через EXE/MSI:
```powershell
# Через Панель управления → Установка и удаление программ
# Или:
.\RPchat_3.0.0_x64-setup.exe /uninstall
```

### Если portable версия:
```powershell
# Просто удалите папку
Remove-Item -Path "C:\RPchat" -Recurse -Force
```

## 🆘 Поддержка

Если возникли проблемы:
1. Проверьте [Issues](../../issues)
2. Создайте новый Issue с описанием проблемы
3. Укажите версию Windows и способ установки
