# Быстрая загрузка на GitHub для сборки

## Шаг 1: Создать репозиторий

1. Перейдите на https://github.com/new
2. Название: `RPchat-Windows`
3. Описание: `P2P LAN Chat for Windows`
4. Сделайте Public
5. Нажмите **Create repository**

## Шаг 2: Загрузить файлы

### Вариант A: Через веб-интерфейс

1. Откройте созданный репозиторий
2. Нажмите **"uploading an existing file"**
3. Перетащите папку `RPchat_v1_win` (или все файлы из неё)
4. Нажмите **Commit changes**

### Вариант B: Через командную строку

```bash
# Перейдите в папку проекта
cd /Users/kicatyjaleksej/kimi_project/RPchat_v1_win

# Инициализируйте git
git init
git add .
git commit -m "Initial commit"

# Привяжите к GitHub (замените USERNAME на ваш ник)
git remote add origin https://github.com/USERNAME/RPchat-Windows.git
git branch -M main
git push -u origin main
```

## Шаг 3: Запустить сборку

1. В репозитории перейдите во вкладку **Actions**
2. Нажмите на workflow **"Build RPchat for Windows"**
3. Нажмите **Run workflow** → **Run workflow**
4. Ждите 10-15 минут

## Шаг 4: Скачать установщик

1. После завершения workflow нажмите на него
2. Внизу увидите раздел **Artifacts**
3. Скачайте:
   - `RPchat-Windows-EXE` → содержит `RPchat-*-setup.exe` ⭐
   - `RPchat-Windows-MSI` → содержит `*.msi`
   - `RPchat-Windows-Portable` → портативная версия

## Готово! 🎉

Файл `RPchat-*-setup.exe` готов к распространению!
