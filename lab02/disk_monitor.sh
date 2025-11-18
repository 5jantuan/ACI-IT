#!/bin/bash

# --- Аргументы ---
FS_PATH="$1"
THRESHOLD="${2:-80}"  # порог по умолчанию 80%

# --- Проверка наличия пути ---
if [ -z "$FS_PATH" ] || [ ! -e "$FS_PATH" ]; then
    echo "Ошибка: путь '$FS_PATH' не существует."
    exit 2
fi

# --- Получаем процент использования ---
# Используем df и awk, убираем знак % с помощью tr
USAGE=$(df -h "$FS_PATH" 2>/dev/null | awk 'NR==2 {print $5}' | tr -d '%')

# Проверка на пустое значение (если df не сработал)
if [ -z "$USAGE" ]; then
    echo "Ошибка: не удалось получить данные по использованию диска."
    exit 2
fi

# --- Текущее время ---
CURRENT_TIME=$(date +"%Y-%m-%d %H:%M:%S")

# --- Статус ---
if [ "$USAGE" -lt "$THRESHOLD" ]; then
    STATUS="OK"
    EXIT_CODE=0
else
    STATUS="WARNING: диск почти заполнен!"
    EXIT_CODE=1
fi

# --- Вывод ---
echo "$CURRENT_TIME"
echo "Путь: $FS_PATH"
echo "Использовано: ${USAGE}%"
echo "Статус: $STATUS"

exit $EXIT_CODE

