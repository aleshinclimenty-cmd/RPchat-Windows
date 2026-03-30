#!/bin/bash
# Создание DMG для RPchat v1 (Tauri)

set -e

cd "$(dirname "$0")"

APP_NAME="RPchat"
APP_VERSION="3.0.0"
DMG_NAME="${APP_NAME}-v1-${APP_VERSION}.dmg"
VOLUME_NAME="${APP_NAME} Installer"

echo "🎯 Создание DMG для ${APP_NAME} v${APP_VERSION}"

# Проверка
if [ ! -d "RPchat.app" ]; then
    echo "❌ Приложение не найдено. Сначала соберите проект."
    exit 1
fi

# Удаление старого DMG
rm -f "${DMG_NAME}"

# Создание временной структуры
TMP_DIR=$(mktemp -d)
cp -R "RPchat.app" "${TMP_DIR}/"
ln -s /Applications "${TMP_DIR}/Applications"

# Создание DMG
echo "💿 Создание DMG..."
hdiutil create \
    -srcfolder "${TMP_DIR}" \
    -volname "${VOLUME_NAME}" \
    -fs HFS+ \
    -format UDZO \
    -o "${DMG_NAME}"

# Очистка
rm -rf "${TMP_DIR}"

echo ""
echo "✅ DMG создан: ${DMG_NAME}"
echo "📦 Размер: $(du -h "${DMG_NAME}" | cut -f1)"
