#!/usr/bin/env bash

# Проверка прав root
if [ "$EUID" -ne 0 ]; then
    echo "Ошибка: запустите скрипт от имени root"
    exit 1
fi

# Определение пакетного менеджера
if command -v apt-get >/dev/null 2>&1; then
    PM="apt"
elif command -v dnf >/dev/null 2>&1; then
    PM="dnf"
elif command -v yum >/dev/null 2>&1; then
    PM="yum"
elif command -v pacman >/dev/null 2>&1; then
    PM="pacman"
elif command -v zypper >/dev/null 2>&1; then
    PM="zypper"
elif command -v apk >/dev/null 2>&1; then
    PM="apk"
else
    echo "Не удалось определить пакетный менеджер"
    exit 1
fi

echo "Обнаружен пакетный менеджер: $PM"

# Установка cowsay и sl
case "$PM" in
    apt)
        apt-get install -y cowsay sl
        ;;
    dnf)
        dnf install -y cowsay sl
        ;;
    yum)
        yum install -y cowsay sl
        ;;
    pacman)
        pacman -S --needed --noconfirm cowsay sl
        ;;
    zypper)
        zypper --non-interactive install cowsay sl
        ;;
    apk)
        apk add cowsay sl
        ;;
esac

# Сбор информации о системе
{
    echo "========== INFORMATION ABOUT OS =========="
    cat /etc/os-release

    echo
    echo "========== KERNEL VERSION =========="
    uname -a

    echo
    echo "========== INSTALLED PACKAGES =========="

    if command -v dpkg-query >/dev/null 2>&1; then
        dpkg-query -W
    elif command -v rpm >/dev/null 2>&1; then
        rpm -qa
    elif command -v pacman >/dev/null 2>&1; then
        pacman -Q
    elif command -v apk >/dev/null 2>&1; then
        apk info
    else
        echo "Не удалось получить список пакетов"
    fi

    echo
    echo "========== RUNNING PROCESSES =========="
    ps aux

    echo
    echo "========== OPEN PORTS =========="
    ss -tuln

} > info

# Создание архива
tar -cf OS_RESULT.tar info

echo "Готово! Отчёт: info"
echo "Архив: OS_RESULT.tar"
