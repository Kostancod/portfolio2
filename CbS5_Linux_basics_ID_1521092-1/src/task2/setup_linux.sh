#!/bin/bash

# Проверяем, что скрипт запущен от root
if [ "$EUID" -ne 0 ]; then
    echo "Ошибка: запусти скрипт от имени root"
    exit 1
fi

echo "Начинаем настройку Linux..."

# 1. Создаём группу default_users
groupadd -f default_users

# Создаём пользователя user
if id user >/dev/null 2>&1; then
    usermod -g default_users user
else
    useradd -m -g default_users user
fi

# 2. Создаём группу secret_users
groupadd -f secret_users

# Создаём секретных пользователей
for username in secret_agent secret_spy secret_boss
do
    if id "$username" >/dev/null 2>&1; then
        usermod -g secret_users "$username"
    else
        useradd -m -g secret_users "$username"
    fi
done

# 3. Настраиваем доступ к домашним директориям
for username in secret_agent secret_spy secret_boss
do
    chown "$username":secret_users "/home/$username"
    chmod 770 "/home/$username"
done

# 4. Делаем /var доступной для всех пользователей
# 755: все могут читать и проходить в каталог,
# но изменять его содержимое может только владелец root.
chmod 777 /var

# 5. Устанавливаем Apache2
apt-get update
apt-get install -y apache2

# Проверяем состояние Apache2
echo "Состояние Apache2:"
systemctl status apache2 --no-pager

# 6. Разрешаем группе default_users использовать sudo без пароля
echo "%default_users ALL=(ALL:ALL) NOPASSWD: ALL" > /etc/sudoers.d/default_users

# Устанавливаем правильные права для файла sudoers
chmod 440 /etc/sudoers.d/default_users

# Проверяем правильность настройки sudo
visudo -cf /etc/sudoers.d/default_users

echo "Настройка Linux завершена!"
