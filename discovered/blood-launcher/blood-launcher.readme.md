# Blood Launcher

A Spotlight-style program launcher for Windows, written in [Blood](https://github.com/anomalyco/blood), an early pre-alpha systems language that compiles to native code.

Press **Win+E** and a search window opens in the middle of the screen. Type a few letters, pick a result with the arrow keys and press Enter. The search understands typos, abbreviations, a wrong keyboard layout and transliteration, so `сркщьу`, `хром` and `chrome` all find Google Chrome.

![Search typed in the wrong keyboard layout: "зкщьзе" finds the Prompt_Lab project, its start script and Command Prompt](docs/search-wrong-layout.png)

![The /setting screen: theme, accent and canvas colours, background picture, rounded corners, always on top](docs/settings.png)

*The screenshots are rendered off-screen with made-up demo data (`--snapshot`).*

## Features

- **Win+E hotkey.** A low-level keyboard hook catches Win+E only while the launcher runs. When the launcher is closed, Win+E opens File Explorer as usual. The launcher changes nothing in the registry, autostart or system settings.
- **Fuzzy search.** Prefix, word-start and substring matches, acronyms (`vsc` finds Visual Studio Code) and typos (`telgram` finds Telegram).
- **Wrong keyboard layout.** Text typed in the Ukrainian ЙЦУКЕН layout instead of QWERTY works, and so does the reverse: `еудупкфь` finds Telegram and `afqkb` means «файли».
- **Transliteration.** A phonetic key matches Cyrillic and Latin spellings: `телеграм`, `хром`, `ворд` and `фотошоп` find Telegram, Chrome, Word and Photoshop.
- **Aliases.** `браузер` finds Chrome and Edge, `калькулятор` finds Calculator, `тг` finds Telegram, and so on.
- **Usage ranking.** Programs you start more often rise in the list. An empty query shows the most used ones.
- **Several kinds of results**, each labelled in the list:
  - programs from the Start menu (`.lnk`), Microsoft Store apps (`Get-StartApps`) and Desktop shortcuts;
  - Orca (multi-agent IDE) projects from `orca repo list`, cached locally; Enter opens the project folder;
  - launch scripts (`.bat`, `.cmd`, `.ps1`) at each project root and on the Desktop; they run in their own folder, and `.ps1` files run through `powershell -NoProfile -ExecutionPolicy Bypass -File`. Indexing only lists files and never runs them.
- **Customisation (`/setting`).** Type `/setting`, `/settings` or `/налаштування` to open settings in the same window:
  - light or dark theme;
  - accent and canvas colours, from presets or the system colour dialog;
  - a PNG or JPEG background picture with blur from 0 to 100;
  - rounded corners, always on top, and reset to defaults.

  Changes apply at once and are saved to `appearance.json` next to the executable.
- **Smooth layered window.** Every frame is drawn off-screen and handed to `UpdateLayeredWindow`, which changes size, content and opacity in one step, so resizing never flickers. Animations are paced to vsync with `DwmFlush`: fade and slide on show, fade on hide, a gliding selection highlight and eased height changes. The window has a glass frame with an accent gradient border, a soft glow and anti-aliased rounded corners.
- **Pure Blood over Win32.** No C files: the window, GDI drawing, the keyboard hook, shell icons, common dialogs and GDI+ are called directly through Blood's `extern service` FFI. Icons load on a background thread.

## Performance

Measured on Windows 11 with 260 to 294 indexed entries at 125% scaling (`blood-launcher.exe --bench`):

| What | Time |
|---|---|
| Search per keystroke | ~0.3 ms (was 2.1 ms before aliases were precomputed) |
| Full frame (8 rows, glass frame, blurred background) | ~2.4 ms, which fits a 144 Hz frame |
| Opacity-only animation frame | ~4–10 µs |
| Window visible after the show command | ~12 ms |
| Hide (fade-out finished) | ~100 ms |
| Scaling, blurring and tinting the background picture (only when it changes) | ~26 ms |
| Shell icon | 13–26 ms each, on a background thread, most used first |
| Indexing at startup (Start menu, Store apps, Desktop, Orca projects) | ~1.1–1.7 s, before the first show |

## Build and run

You need:

- Windows 10 or 11 on x86-64;
- [Blood 0.0.25](https://github.com/anomalyco/blood/releases): install it with `install.ps1` as described in Blood's [Windows guide](https://github.com/anomalyco/blood/blob/dev/docs/windows-bootstrap.md);
- LLVM with Clang 16+ and `lld-link` (`winget install LLVM.LLVM`);
- MSVC Build Tools with the C++ workload and a Windows 10/11 SDK.

```powershell
blood test                                      # all tests
blood build launcher.main -o blood-launcher.exe
.\start.cmd                                     # builds on first run, then starts the launcher
```

To stop the launcher, type `exit` (or `вийти`) and press Enter, or run `stop.cmd`.

| Option | What it does |
|---|---|
| `--hidden` | Start without showing the window; it waits for Win+E. |
| `--query TEXT` | Open with the text already typed. |
| `--dump QUERY...` | Print search results for real installed programs, with no window. |
| `--bench [PICTURE]` | Time search, icons, frames and the background picture. |
| `--snapshot OUT.bmp QUERY [DPI]` | Render the window with demo data off-screen (for screenshots). |

Data files:

- `appearance.json` and `backgrounds\` next to the executable;
- usage statistics and the Orca project cache in `%LOCALAPPDATA%\BloodLauncher\`.

Neither is tracked by git.

## Code

| File | What it does |
|---|---|
| `search.blood` | Search: layout swap, transliteration, phonetic key, fuzzy and typo matching, aliases, ranking |
| `apps.blood` | Start menu shortcuts, Store apps, Desktop items, Orca projects and their scripts |
| `settings.blood` | Settings model, `appearance.json`, palette, presets, settings screen actions |
| `look.blood` | Glass frame composition, background blur and tint, colour and file dialogs |
| `ui.blood` | Window state, tweens and animation, drawing, keyboard and mouse, the icon thread |
| `hook.blood` | Keyboard hook (Win+E) and window procedure, as C-callable Blood functions |
| `win.blood` | Win32, GDI, DWM, shell32, comdlg32 and GDI+ bindings |
| `main.blood` | Startup, event loop, `--dump`, `--bench` |
| `demo.blood` | Demo data and image output for `--snapshot` |
| `*_tests.blood` | Tests (`blood test`) |

Checks: `blood test`, `blood check` and `blood lint`.

## Limitations

- Windows only, x86-64.
- Blood is pre-alpha and its Windows support is experimental, so the code may need changes for future Blood versions.
- The program list is read at startup. Programs installed later appear after a restart.
- Win+E can only be caught while the launcher runs. This is deliberate, so that the launcher never needs registry changes.

## Українською

Лаунчер програм для Windows у стилі Spotlight, написаний мовою Blood. Win+E відкриває пошук. Він розуміє неправильну розкладку (ЙЦУКЕН↔QWERTY), транслітерацію, опечатки та синоніми і показує програми, проєкти Orca та скрипти. `/setting` відкриває налаштування оформлення: тема, кольори, фон із розмиттям, кути.

## License

[MIT](LICENSE)
