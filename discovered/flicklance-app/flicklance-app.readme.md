# Flicklance

Flicklance is a fast keyboard launcher for Windows, written in Blood. It searches installed applications, files and folders, completes typed paths such as `%appdata%\Code` with inline ghost autocomplete, and searches the web. It also evaluates calculator expressions (`40% of 10`) and converts units, currencies and time zones (`1am pst to utc`). Searches work in the Windows display language and in English. Before anything is typed, it suggests what was opened most in the last 7 days. Dark and Light modes, four layouts (Standard, Compact, Split Deck, Pill), six dual-mode accents, three row selectors, adaptive Frosted/Liquid Glass and the global shortcut can all be customised in Settings.

See [CHANGELOG.md](CHANGELOG.md) for version history.

## Performance

`blood bench` (`-O3`) on fixed synthetic 20k/200k file fixtures measures median search latency from 0.020 ms to 0.398 ms, all inside a 1.23 MiB standalone `.exe`.

![Flicklance benchmarks](assets/benchmarks.svg)

## Install

Run in PowerShell:

```powershell
irm https://raw.githubusercontent.com/0xmefju/flicklance-app/main/installer/install.ps1 | iex
```

Or in Command Prompt:

```bat
powershell -NoProfile -Command "irm https://raw.githubusercontent.com/0xmefju/flicklance-app/main/installer/install.ps1 | iex"
```

The install command installs Flicklance per user without admin rights, shows progress, adds Start menu and desktop shortcuts, migrates existing Aorta settings and history on upgrade, and opens Flicklance when it is done. Running it again updates Flicklance. Start at sign-in can be turned on in Settings, and Flicklance can be uninstalled from Windows Settings > Apps. `flicklance.exe` is not code-signed, so antivirus or SmartScreen may warn.

## Building

The version lives in `package.blood`. From anywhere inside the repository, run:

```sh
blood run installer/build.blood
```

This builds `dist/flicklance.exe`.

Blood needs clang on `PATH` or `BLOOD_CC` set, for example in PowerShell:

```powershell
$env:BLOOD_CC = "$env:LOCALAPPDATA\Programs\LLVM\bin\clang.exe"
```

## License

The code is licensed under the MIT License; see [LICENSE](LICENSE).

The bundled Cascadia Mono font is licensed under the SIL Open Font License 1.1; see [assets/fonts/OFL.txt](assets/fonts/OFL.txt).
