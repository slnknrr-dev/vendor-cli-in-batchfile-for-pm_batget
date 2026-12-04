# vendor

vendor and kbcolors for Windows: find the hardware vendor and run its scripts.

| field | value |
|---|---|
| kind | cli |
| version | 0.1.2 |
| category | vendor |
| bin | `kbcolors` `vendor` |
| depends | [argp][] [bdb][] [cim][] |
| license | MIT |

`vendor` prints the hardware vendor as one lowercase word (`asus`, `dell`, `lenovo`, ...); `-f` prints the full name, `-b` asks the motherboard.

`kbcolors` sets the keyboard backlight color and brightness (`-rgb`, `-hsv`, `-hsl`, `-ansi`, or a brightness 0-255), remembers the color in `.ini\banix.db`, and with no arguments shows the remembered color in every model. The hardware part is a script of the vendor: `kbcolors` runs `<vendor>\kbcolors.ps1 -R r -G g -B b -Brightness n [-Temporary] [-DryRun]` from the banix root, which a vendor package such as [asus][] installs. The script prints `OK`, `ERR <text>`, or with `-DryRun` the call it would make.

A package of [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin), a Unix-like userland for Windows written in batch.

## Install

```bat
batget install vendor
```

## Status

Works. The code follows the second banix calling convention; output and exit codes match the first version. Every command also comes as one `.bat` file in the release.

## License

MIT, see [LICENSE.md](LICENSE.md). По-русски: [README_RU.md](README_RU.md).

[argp]: https://github.com/slnknrr-dev/argp-lib-in-batchfile-for-pm_batget
[asus]: https://github.com/slnknrr-dev/asus-sys-in-powershell-for-pm_batget
[bdb]: https://github.com/slnknrr-dev/bdb-lib-in-batchfile-for-pm_batget
[cim]: https://github.com/slnknrr-dev/cim-lib-in-batchfile-for-pm_batget
