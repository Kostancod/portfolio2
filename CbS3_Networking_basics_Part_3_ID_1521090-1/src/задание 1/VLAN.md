1. Диалог с ИИ и анализ ответа
Пример запроса к ИИ

Сгенерируй конфигурацию для Cisco 3745 (режим EtherSwitch) для двух коммутаторов SW1 и SW2. На SW1 порты fa0/0 и fa0/1 подключены к PC1 (VLAN 10) и PC2 (VLAN 20). На SW2 порты fa0/0 и fa0/1 подключены к PC3 (VLAN 10) и PC4 (VLAN 20). Между SW1 и SW2 на портах fa1/0 и fa1/1 настройте транк 802.1Q. Покажи полный набор команд.

Возможный ответ ИИ
Plain Text
SW1
 
enable
configure terminal
 
vlan 10
name SALES
 
vlan 20
name MANAGEMENT
 
interface fa0/0
switchport mode access
switchport access vlan 10
 
interface fa0/1
switchport mode access
switchport access vlan 20
 
interface fa1/0
switchport mode trunk
 
interface fa1/1
switchport mode trunk
 
end
write memory

(аналогично для SW2)

Найденное отличие

Например, вручную вы настроили:

Plain Text
interface fa1/0
switchport trunk encapsulation dot1q
switchport mode trunk

а ИИ не добавил команду:

Plain Text
switchport trunk encapsulation dot1q
Объяснение

ИИ может ошибаться по одной из причин:

на некоторых моделях Cisco необходимо явно указать тип инкапсуляции;
на части коммутаторов поддерживается только 802.1Q и команда отсутствует;
Cisco 3745 с модулем EtherSwitch может иметь особенности в зависимости от версии IOS.

Вывод: нельзя бездумно копировать конфигурацию от ИИ, её нужно проверять по документации и лабораторной работе.

2. ИИ-диагностика ошибок

Если ПК1 не пингует ПК3, отправляются результаты команд:

Plain Text
show running-config
show vlan brief
show interfaces trunk
Возможный вывод ИИ

ИИ может обнаружить:

VLAN 10 существует только на одном коммутаторе;
транк не поднят;
VLAN 10 не разрешён на транке;
порт ПК ошибочно находится в VLAN 1 вместо VLAN 10.
Комментарий для отчёта

ИИ помог быстро предположить несколько причин неисправности. После проверки вручную оказалось, что порт Fa0/0 на SW2 был назначен в VLAN 1 вместо VLAN 10. Ошибка была исправлена вручную через interface fa0/0 и switchport access vlan 10.

3. Защита от VLAN Hopping
Вопрос ИИ

Какие атаки на VLAN возможны при включенном DTP и использовании VLAN 1? Какие команды Cisco защищают от VLAN Hopping?

Ответ по сути

Возможны:

Switch Spoofing;
Double Tagging;
несанкционированное формирование транка через DTP;
использование native VLAN 1 для обхода сегментации.
Итоговая безопасная конфигурация
SW1
Plain Text
enable
configure terminal
 
vlan 10
name USERS10
 
vlan 20
name USERS20
 
vlan 999
name NATIVE_UNUSED
 
interface fa0/0
switchport mode access
switchport access vlan 10
spanning-tree portfast
 
interface fa0/1
switchport mode access
switchport access vlan 20
spanning-tree portfast
 
interface fa1/0
switchport mode trunk
switchport trunk native vlan 999
switchport nonegotiate
 
interface fa1/1
switchport mode trunk
switchport trunk native vlan 999
switchport nonegotiate
 
end
write memory
SW2
Plain Text
enable
configure terminal
 
vlan 10
name USERS10
 
vlan 20
name USERS20
 
vlan 999
name NATIVE_UNUSED
 
interface fa0/0
switchport mode access
switchport access vlan 10
spanning-tree portfast
 
interface fa0/1
switchport mode access
switchport access vlan 20
spanning-tree portfast
 
interface fa1/0
switchport mode trunk
switchport trunk native vlan 999
switchport nonegotiate
 
interface fa1/1
switchport mode trunk
switchport trunk native vlan 999
switchport nonegotiate
 
end
write memory
Пояснение для отчёта

Использованы следующие меры защиты:

switchport nonegotiate отключает DTP и предотвращает несанкционированное образование транка;
switchport trunk native vlan 999 убирает использование VLAN 1 в качестве native VLAN;
создана отдельная неиспользуемая VLAN 999;
spanning-tree portfast уменьшает время активации пользовательских портов и применяется только к access-портам.
4. Продвинутый уровень: Python + GNS3 REST API

Пример скрипта аудита:

Python
import requests
 
GNS3_SERVER = "http://localhost:3080"
 
PROJECT_ID = "YOUR_PROJECT_ID"
 
nodes = requests.get(
f"{GNS3_SERVER}/v2/projects/{PROJECT_ID}/nodes"
).json()
 
for node in nodes:
if "SW" not in node["name"]:
continue
 
print(f"\nПроверка {node['name']}")
 
console = node.get("console")
 
print("Проверьте наличие:")
print(" - VLAN 10")
print(" - VLAN 20")
print(" - отсутствие native VLAN 1")