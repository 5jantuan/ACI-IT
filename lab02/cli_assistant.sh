#!/bin/bash

attempts=0
max_attempts=3
username=""

while [ $attempts -lt $max_attempts ]; do
    read -p "Введите ваше имя: " username
	if [ -n "$username" ]; then
            break
	fi
	    echo "ввод не может быть пустым"
	    ((attempts++))
	done

	if [ -z "$username" ]; then
	    echo "Превышено число попыток. Выход."
	    exit 1
	fi

# --- 2. Отдел (необязательный ввод) ---
read -p "Введите ваш отдел или группу (можно оставить пустым): " department
if [ -z "$department" ]; then
    department="не указан"
fi

# --- 3. Мини-отчёт о системе ---
current_date=$(date)
hostname=$(hostname)
uptime_info=$(uptime -p)
free_space=$(df -h / | awk 'NR==2 {print $4}')
user_count=$(who | wc -l)

# --- 4. Вывод ---
echo
echo "===== Мини-отчёт о системе ====="
echo "Дата: $current_date"
echo "Имя хоста: $hostname"
echo "Аптайм: $uptime_info"
echo "Свободное место на /: $free_space"
echo "Пользователей в системе: $user_count"
echo "================================"
echo
echo "Здравствуйте, $username ($department)!"
