<p align="center"><img src="assets/bleed-512.png" width="112" alt=""></p>

# Bleed

A portable uninstaller for Windows 10 and 11 x64. Browse desktop and Store apps, run an uninstaller, then review the files, shortcuts and registry entries it left behind.

**[Download bleed.exe](https://github.com/nathwn12/bleed/releases/download/v0.1.0/bleed.exe)** · [Release notes](RELEASE.md) · [Verification](docs/ARTIFACT-AUDIT.md)

English · Unsigned · Windows 10/11 x64

The desktop list skips entries Windows marks as system components and MSI products without a program listing. **View → Show hidden entries** includes both for this session. The CLI still scans the full inventory.

## Remove an app

1. Run `bleed.exe`. Type part of an app name to find it.
2. Right-click the app and choose **Uninstall**, or use **Action → Uninstall**. **Enter** or **F10** opens the same menu for the selected app.
3. If leftovers appear, expand folders and review the paths. **All matches start selected**, including possible matches. Clear anything you want to keep.
4. Choose **Delete selected (N)** beside **Close**. The button changes to **Deleting N…**. Closing the summary requires no further cleanup action.

> [!WARNING]
> **Force Removal** (`Shift+Del`) can clean selected findings and recycle the installation folder automatically, before you see a review screen. Back up app data first. Use this option only when you understand what the app owns.

## What can be recovered?

| Item | What Bleed does |
| --- | --- |
| Files, folders and shortcuts | Requests removal through the Recycle Bin. Check the bin before relying on recovery. |
| Registry entries | Backs up eligible entries before deletion. Restoring files does not restore the registry. |
| Services and scheduled tasks | Stops and removes services and deletes tasks. These changes have no Recycle Bin undo. |

**Undo removal** is available only while folder removal is pending. Native cleanup runs synchronously and may briefly block interaction. The removal flow was tested end-to-end with a disposable per-user test app over the CLI (standard and force removal); see [Measurements](docs/10WH.md). Live GUI interaction remains to be exercised interactively.

## Command line

Removal also runs without the window (exact app names):

```powershell
.\bleed.exe --batch "App Name" --yes
.\bleed.exe --batch "App Name" --force-batch --yes
```

## Build and test

Use PowerShell 7 on Windows x64 with [Blood](https://github.com/anomalyco/blood), Clang, LLVM and `rcedit.exe` on PATH.

```powershell
blood check
blood lint
blood test
pwsh -File .\build.ps1
```

The build produces the portable `bleed.exe` and a local console build for diagnostics:

```powershell
.\bleed-cli.exe --help
.\bleed-cli.exe --mode ultra-fast --json
```

## Documentation

| Start here | Guides |
| --- | --- |
| Using Bleed | [Capabilities](docs/CAPABILITIES.md) · [Uninstallers](docs/UNINSTALLERS.md) · [Store apps](docs/APPX-NOTES.md) |
| Release evidence | [Changelog](CHANGELOG.md) · [Measurements](docs/10WH.md) · [Checklist](docs/RELEASE-CHECKLIST.md) |
| Development | [Contributing](CONTRIBUTING.md) · [Rule schema](docs/RULE-SCHEMA.md) · [Performance](docs/PERFORMANCE.md) · [Roadmap](docs/ROADMAP.md) |

[MIT license](LICENSE) · [Blood license](BLOOD-LICENSE.txt) · [Embedded Cinzel font license](assets/fonts/Cinzel-OFL.txt)
