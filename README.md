# courbet-kernel

Mainline Linux kernel builds for **Xiaomi Mi 11 Lite 4G** (`courbet`, M2101K9AG, Qualcomm SM7150 / Snapdragon 732G).

The boot images here are built from [kevinwidjaja21/linux](https://github.com/kevinwidjaja21/linux), branch `courbet_main`, with additional display, touch, audio and GPU fixes.

## Status

Current release: **6.17.0-courbet+ #6** (boot v14).

| Feature | Status |
|---|---|
| Display 1080x2400 (K9A, DSC) | working |
| Touch (Goodix GT9897) | working |
| Wi-Fi / Bluetooth | working |
| Audio (both speakers, mic, calls) | working |
| GPU (Adreno 618, Mesa freedreno) | working |
| Camera | not working |
| Charging status | partial |

## Install

```bash
fastboot flash boot boot.img
```

Always back up the current boot partition first:

```bash
adb shell su -c 'dd if=/dev/disk/by-partlabel/boot of=/sdcard/boot-backup.img'
adb pull /sdcard/boot-backup.img
```

## Source

Every release includes:

- `config-6.17.0-courbet+` — exact kernel config
- `courbet-6.17.0-courbet+-source.patch` — patch against `courbet_main` at `c792d8ced`
- `SHA256SUMS`

Build:

```bash
git clone -b courbet_main https://github.com/kevinwidjaja21/linux.git
cd linux && git checkout c792d8ced
git apply courbet-6.17.0-courbet+-source.patch
cp config-6.17.0-courbet+ .config
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- olddefconfig
make -j$(nproc) ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- Image dtbs
```

## License

Kernel source is GPL-2.0. Device trees and patches follow the upstream kernel licensing.

> Beta quality. No camera support yet. Use at your own risk.
