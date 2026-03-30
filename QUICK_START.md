# Быстрый старт: Универсальный установщик

## ⚡ Один скрипт - всё автоматически

Файл: `setup-all.ps1`

**Что делает:**
1. ✅ Проверяет систему
2. ✅ Скачивает и устанавливает недостающие компоненты (Rust, Node.js, Git, WebView2)
3. ✅ Создаёт репозиторий на GitHub
4. ✅ Запускает сборку через GitHub Actions
5. ✅ Скачивает готовый установщик .exe

## 🚀 Запуск

### Способ 1: Через PowerShell (рекомендуется)

```powershell
# 1. Откройте PowerShell от Администратора
# Правый клик на кнопку Пуск → Windows PowerShell (администратор)

# 2. Разрешите выполнение скриптов
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# 3. Перейдите в папку с проектом
cd C:\Users\ВашеИмя\Downloads\RPchat_v1_win

# 4. Запустите установщик
.\setup-all.ps1

# 5. Следуйте инструкциям на экране
```

### Способ 2: Через командную строку

```cmd
# Откройте CMD от Администратора
powershell -ExecutionPolicy Bypass -File "C:\Users\ВашеИмя\Downloads\RPchat_v1_win\setup-all.ps1"
```

## 📋 Что установится автоматически

| Компонент | Нужен для | Если нет |
|-----------|-----------|----------|
| **Git** | Загрузка на GitHub | Скачает и установит |
| **Rust** | Сборка приложения | Скачает и установит |
| **Node.js** | Сборка frontend | Скачает и установит |
| **GitHub CLI** | Авторизация и загрузка | Скачает и установит |
| **WebView2** | Отображение интерфейса | Скачает и установит |

## ⏱ Время выполнения

- Установка компонентов: **5-10 минут**
- Сборка на GitHub Actions: **10-15 минут**
- Итого: **15-25 минут**

## 🎯 Результат

```
Desktop/
└── RPchat-Setup.exe  ← Готовый установщик! 🎉

Downloads/
└── RPchat-Build/
    ├── RPchat-Windows-EXE/
    │   └── RPchat-*-setup.exe
    ├── RPchat-Windows-MSI/
    │   └── RPchat-*.msi
    └── RPchat-Windows-Portable/
        └── rpchat.exe
```

## ⚠️ Если что-то пошло не так

### Ошибка: "ExecutionPolicy"
```powershell
# Решение:
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
```

### Ошибка: "Требуется GitHub авторизация"
```powershell
# Решение: авторизуйтесь вручную
gh auth login

# Или с токеном:
$env:GH_TOKEN = "your-token-here"
```

### Ошибка: "VS Build Tools не найдены"
Скачайте вручную: https://visualstudio.microsoft.com/visual-cpp-build-tools/
- Выберите: "Desktop development with C++"
- Установите
- Перезапустите скрипт

## 🔧 Параметры скрипта

```powershell
# С пропуском GitHub (только установка компонентов)
.\setup-all.ps1 -SkipGitHub

# С указанием username
.\setup-all.ps1 -GitHubUsername "your-github-username"

# С токеном (для автоматической авторизации)
.\setup-all.ps1 -GitHubToken "ghp_your_token_here"
```

## 📖 После установки

Готовый установщик находится на рабочем столе:
- **`RPchat-Setup.exe`** - запустите двойным кликом!

Или в папке `Downloads\RPchat-Build\`

## 🆘 Поддержка

Если что-то не работает:
1. Проверьте логи в консоли PowerShell
2. Убедитесь, что Windows 10/11 64-bit
3. Проверьте подключение к интернету
4. Запустите скрипт ещё раз (он пропустит уже установленное)
