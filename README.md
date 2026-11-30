# Домашнее задание «Управляющие конструкции в коде Terraform»

Выполнены обязательные задания 1–4. Использован Terraform 1.12.2.

## Задание 1

Создана сеть `develop`, две подсети и группа безопасности `example_dynamic`. Входящие правила описаны через `dynamic "ingress"` и разрешают SSH (22), HTTP (80) и HTTPS (443). Исходящее правило разрешает TCP-трафик.

Скриншот входящих правил в Yandex Cloud:

![Входящие правила группы безопасности](img/task1-security-group.png)

## Задание 2

В `count-vm.tf` через `count` созданы одинаковые ВМ `web-1` и `web-2`. Номер имени получается выражением `count.index + 1`. Группа безопасности подключается через `security_group_ids`.

В `for_each-vm.tf` через `for_each` созданы ВМ баз данных:

| Имя | vCPU | RAM | Загрузочный диск |
|---|---:|---:|---:|
| main | 2 | 2 ГБ | 5 ГБ |
| replica | 2 | 4 ГБ | 7 ГБ |

Блок `depends_on = [yandex_compute_instance.db]` в web-ВМ задаёт создание баз данных первыми. По логу `terraform apply` сначала завершились `main` и `replica`, затем начали создаваться `web-1` и `web-2`.

В `locals.tf` публичный ключ считывается функцией `file(pathexpand(var.ssh_public_key_path))` и передаётся в общий `metadata` всем ВМ.

Все ВМ прерываемые: `preemptible = true`.

Во время создания ВМ Yandex Cloud возвращал ошибку `ResourceExhausted`: суммарный размер дисков `network-hdd`, а затем и `network-ssd` превышал доступную квоту в `ru-central1-a`. Ресурсов прошлых заданий в облаке нет. Точную причину маленького доступного лимита по этим сообщениям установить нельзя.
```text
В следующей лекции вопрос квот был рассмотрен лектором. Квоты могу увеличить в личном кабинете Yandex Cloud. Изначально не стал с этим разбираться, так как подумал, что это временное ограничения Якндекса
```
Загрузочные диски уменьшены до 5–7 ГБ. Перенос всех ресурсов в `ru-central1-d` также не позволил создать все ВМ из-за квоты, а `ru-central1-c` вернула `Zone is down`. В итоге базы и `storage` размещены в `ru-central1-d`, web-ВМ - в `ru-central1-a`. Для них созданы отдельные подсети `10.0.1.0/24` и `10.0.2.0/24`. Такая конфигурация успешно создала все пять ВМ.

![Ошибки дисковых квот в ru-central1-a](img/limit-disks-zone-a.png)

## Задание 3

В `disk_vm.tf` через `count` созданы три диска `storage-disk-1`, `storage-disk-2` и `storage-disk-3` размером 1 ГБ. Одиночная ВМ `storage` подключает их через `dynamic "secondary_disk"`.

`terraform state show yandex_compute_instance.storage` подтвердил статус `running` и наличие трёх блоков `secondary_disk` с идентификаторами созданных дисков.

## Задание 4

`ansible.tf` формирует `hosts.ini` функцией `templatefile`. Шаблон `hosts.tftpl` перебирает группы и ВМ вложенными циклами, поэтому количество машин не зашито в шаблоне. В каждую строку добавляются внешний IP и атрибут `fqdn`.

Полученный inventory:

```ini
[databases]
main ansible_host=153.51.164.247 fqdn=main.ru-central1.internal
replica ansible_host=153.51.174.199 fqdn=replica.ru-central1.internal

[storage]
storage ansible_host=153.51.173.203 fqdn=storage.ru-central1.internal

[webservers]
web-1 ansible_host=89.169.129.151 fqdn=web-1.ru-central1.internal
web-2 ansible_host=51.250.64.8 fqdn=web-2.ru-central1.internal
```

![Содержимое hosts.ini](img/task4-inventory.png)

По SSH проверены `main`, `replica`, `web-1` и `web-2`: команда `hostname` на каждой ВМ вернула ожидаемое имя. Подключение к внешнему адресу `storage` завершилось таймаутом, поэтому её проверка выполнена через актуальный Terraform state.

Итоговая проверка `terraform plan`:

```text
No changes. Your infrastructure matches the configuration.
```

## Удаление ресурсов

После проверки выполнен `terraform destroy`. Удалены все 13 ресурсов из state: пять ВМ, три дополнительных диска, две подсети, группа безопасности, сеть и сгенерированный `hosts.ini`. Загрузочные диски удалены вместе с ВМ. Команда `terraform state list` после очистки не вернула ресурсов.
