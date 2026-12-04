# vendor

vendor и kbcolors для Windows: определение производителя железа и запуск его скриптов.

| field | value |
|---|---|
| kind | cli |
| version | 0.1.2 |
| category | vendor |
| bin | `kbcolors` `vendor` |
| depends | [argp][] [bdb][] [cim][] |
| license | MIT |

`vendor` печатает производителя железа одним словом в нижнем регистре (`asus`, `dell`, `lenovo`, ...); `-f` печатает полное имя, `-b` спрашивает материнскую плату.

`kbcolors` задаёт цвет и яркость подсветки клавиатуры (`-rgb`, `-hsv`, `-hsl`, `-ansi` или яркость 0-255), запоминает цвет в `.ini\banix.db`, а без аргументов показывает запомненный цвет во всех моделях. Работу с железом делает скрипт производителя: `kbcolors` запускает из корня banix `<vendor>\kbcolors.ps1 -R r -G g -B b -Brightness n [-Temporary] [-DryRun]`, который ставит пакет производителя, например [asus][]. Скрипт печатает `OK`, `ERR <текст>` или, с `-DryRun`, вызов, который сделал бы.

Пакет [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin) — Unix-подобного окружения для Windows на batch.

## Установка

```bat
batget install vendor
```

## Состояние

Работает. Код следует второму соглашению о вызове banix; вывод и коды выхода совпадают с первой версией. Каждая команда есть и одним файлом `.bat` в релизе.

## Лицензия

MIT, см. [LICENSE.md](LICENSE.md). English: [README.md](README.md).

[argp]: https://github.com/slnknrr-dev/argp-lib-in-batchfile-for-pm_batget
[asus]: https://github.com/slnknrr-dev/asus-sys-in-powershell-for-pm_batget
[bdb]: https://github.com/slnknrr-dev/bdb-lib-in-batchfile-for-pm_batget
[cim]: https://github.com/slnknrr-dev/cim-lib-in-batchfile-for-pm_batget
