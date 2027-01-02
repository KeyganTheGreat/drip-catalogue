# blood-phone-android

The same [blood-phone](https://github.com/lusor-ai/blood-phone) source (MIT, by Lusor), built for **android-arm64** so it runs inside Termux on the phone itself instead of on a desktop.

This is not a rewrite and not a fork with new features. The `src/` files are upstream, one namespace (`phone_cli_blood`), same file map, same commands, same 12-tool MCP server. The only difference is the build target: `android-arm64` (aarch64-unknown-linux-android28), which links against Android's bionic libc instead of glibc. That is what makes it run in Termux: a Linux-arm64 build would not, because Termux has no glibc.

Upstream publishes only `blood-phone-linux-x64.tar.gz` and `blood-phone-darwin-arm64.tar.gz`, so `install.sh` 404s on a phone. This repo exists to fill that gap.

## Toolchain

- Blood **0.0.30** (`blood 0.0.30 (#b47e811c)`) from `blood-0.0.30-linux-x86_64.tar.gz`
- Android NDK **r27c** (`android-ndk-r27c-linux.zip`), target `android-arm64` = `aarch64-unknown-linux-android28`

## Build

```sh
export ANDROID_NDK_HOME=/path/to/android-ndk-r27c
export PATH=/path/to/blood:$PATH
blood check
blood lint
blood build --release --target android-arm64 -o blood-phone-arm64
```

Result: a 1.65 MB ELF64 aarch64 PIE, interpreter `/system/bin/linker64`, `NEEDED libdl.so libc.so`, every undefined symbol resolving in bionic.

On a phone, `adb` comes from Termux: `pkg install android-tools`. The tool reaches the phone it runs on over adb loopback (127.0.0.1:5037) once Wireless debugging is paired.

## Install on the phone (Termux)

```sh
curl -fL -o blood-phone-arm64 https://github.com/ym2632600/blood-phone-android/releases/download/v0.4.0-termux.1/blood-phone-android-arm64
sha256sum blood-phone-arm64   # 699d4a130d893bafcf062a0f805358a22dacd9bc2e92d0c810bb6ada951017fa
mkdir -p ~/bin && mv blood-phone-arm64 ~/bin/blood-phone-arm64 && chmod +x ~/bin/blood-phone-arm64
pkg install android-tools
```

Then point adb at the phone it runs on: Settings > Developer options > Wireless debugging on, `adb pair 127.0.0.1:<pairing port> <code>`, `adb connect 127.0.0.1:<port>`, and `~/bin/blood-phone-arm64 doctor`. `doctor` prints those steps itself when no device is attached.

## Status

- Build for android-arm64: done, reproducible.
- Termux layer (doctor/devices telling you how to pair adb on the phone itself): in progress, being committed here.
- Real run on a phone: **not done yet**. Nothing here claims it works on a device until it has been run on one.

Upstream license and notice are kept in `LICENSE` and `NOTICE`.
