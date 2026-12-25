#!/usr/bin/env bash
set -e

# Скрипт сборки инкрементального PCK-патча и его автоматической криптоподписи.
# Использование: ./build_patch.sh <версия_патча, например 1.4.0> [список файлов/папок для включения]

VERSION=${1:-"1.4.0"}
OUTPUT_DIR="build/patches"
PCK_NAME="patch_v${VERSION}.pck"
PCK_PATH="${OUTPUT_DIR}/${PCK_NAME}"

mkdir -p "$OUTPUT_DIR"

GODOT_BIN="/Applications/Godot.app/Contents/MacOS/Godot"
if [ ! -f "$GODOT_BIN" ]; then
    GODOT_BIN=$(which godot || true)
fi

if [ -z "$GODOT_BIN" ]; then
    echo "Ошибка: Godot не найден!"
    exit 1
fi

echo "=================================================="
echo "Сборка PCK-патча версии ${VERSION}..."
echo "Godot: $GODOT_BIN"
echo "Выходной файл: $PCK_PATH"
echo "=================================================="

# Экспорт пакета ресурсов
FULL_PCK_PATH="${OUTPUT_DIR}/.full_patch_v${VERSION}.pck"
BASE_PCK="patches/patch_v1.8.0.pck"
"$GODOT_BIN" --headless --export-pack "Windows Desktop" "$FULL_PCK_PATH"

if [ -f "$BASE_PCK" ]; then
    echo "Создание компактного дельта-патча относительно ${BASE_PCK}..."
    python3 tools/patch_builder/extract_delta_pck.py "$BASE_PCK" "$FULL_PCK_PATH" "$PCK_PATH"
    rm -f "$FULL_PCK_PATH"
else
    mv "$FULL_PCK_PATH" "$PCK_PATH"
fi

CHANGELOG=${2:-"Void of Oblivion 1.7.2:\n- Меню «Настройки» на главном экране и в хабе\n- Регулировка общей громкости звука и музыки (ползунок 0..10, по умолчанию 7/10)\n- Сохранение параметров громкости в профиль игрока\n- Оптимизация анимации Сверхспособности"}

echo "Подпись патча приватным ключом RSA-2048..."
python3 tools/patch_builder/sign_patch.py "$PCK_PATH" "$VERSION" "$CHANGELOG"

mkdir -p patches
cp "${OUTPUT_DIR}/version_manifest.json" patches/version_manifest.json
cp "$PCK_PATH" "patches/${PCK_NAME}"

echo "Готово! Файлы для выгрузки на GitHub Releases находятся в ${OUTPUT_DIR} и patches/:"
ls -lh "$OUTPUT_DIR"
