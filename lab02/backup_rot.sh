#!/bin/bash

# --- Проверка аргументов ---
SRC_DIR="$1"
BACKUP_DIR="${2:-$HOME/backups}"  # если второй аргумент не указан → ~/backups

# --- Проверяем, что указан источник ---
if [ -z "$SRC_DIR" ]; then
    echo "Ошибка: не указан каталог-источник."
    echo "Использование: $0 <источник> [каталог_бэкапов]"
    exit 1
fi

# --- Проверяем, что источник существует и это каталог ---
if [ ! -d "$SRC_DIR" ]; then
    echo "Ошибка: '$SRC_DIR' не существует или не является каталогом."
    exit 2
fi

# --- Создаём каталог для бэкапов, если его нет ---
if [ ! -d "$BACKUP_DIR" ]; then
    mkdir -p "$BACKUP_DIR" 2>/dev/null
    if [ $? -ne 0 ]; then
        echo "Ошибка: не удалось создать каталог бэкапов '$BACKUP_DIR'."
        exit 3
    fi
fi

# --- Проверяем, можно ли писать в каталог бэкапов ---
if [ ! -w "$BACKUP_DIR" ]; then
    echo "Ошибка: нет прав на запись в '$BACKUP_DIR'."
    exit 4
fi

# --- Имя архива ---
SRC_BASENAME=$(basename "$SRC_DIR")
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
ARCHIVE_NAME="backup_${SRC_BASENAME}_${TIMESTAMP}.tar.gz"
ARCHIVE_PATH="$BACKUP_DIR/$ARCHIVE_NAME"
LOG_FILE="$BACKUP_DIR/backup.log"

# --- Создание архива ---
tar -czf "$ARCHIVE_PATH" -C "$(dirname "$SRC_DIR")" "$SRC_BASENAME"
STATUS=$?

# --- Проверяем успешность архивации ---
if [ $STATUS -ne 0 ]; then
    echo "Ошибка при создании архива."
    SIZE="0"
else
    # Получаем размер архива в человекочитаемом виде
    SIZE=$(du -h "$ARCHIVE_PATH" | awk '{print $1}')
fi

# --- Запись в лог ---
TIMESTAMP_ISO=$(date +"%Y-%m-%dT%H:%M:%S")
echo "${TIMESTAMP_ISO} SRC=${SRC_DIR} DST=${BACKUP_DIR} FILE=${ARCHIVE_NAME} SIZE=${SIZE} STATUS=${STATUS}" >> "$LOG_FILE"

# --- Итоговый вывод и код возврата ---
if [ $STATUS -eq 0 ]; then
    echo "Архив успешно создан: $ARCHIVE_PATH ($SIZE)"
    exit 0
else
    echo "Ошибка архивации. Код: $STATUS"
    exit $STATUS
fi

