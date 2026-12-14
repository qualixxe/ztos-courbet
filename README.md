# ztOS for Xiaomi Mi 11 Lite 4G (courbet)

**ztOS 0.2.3 BETA 1.3** running on **Xiaomi Mi 11 Lite 4G** (`courbet`, M2101K9AG, Qualcomm SM7150 / Snapdragon 732G).

[ztOS](https://ztos.online) is a Linux phone operating system with the look and motion of Windows Phone 8.1. It is built on **Arch Linux ARM** and **mainline Linux**, and consists of the **ztMETRO** shell, native apps, the ztstore app store, system services, and **ztOSIAL** — the hardware abstraction layer that connects the generic system image to a phone's device layer. Everything that moves is drawn by the GPU.

This repository is the community build of ztOS for the Mi 11 Lite 4G: prebuilt images, installation instructions, device status and the kernel source bits used for this port.

- Project: <https://ztos.online>
- Upstream source: <https://github.com/Zerone-Laboratories/ztOS>
- Version: **0.2.3 BETA 1.3** (`BETA-1.3`)
- Kernel: **6.17.0-courbet+ #6** (mainline, built for this device)
- Userspace: Arch Linux ARM, systemd
- Shell: ztMETRO (wlroots 0.20, OpenGL ES)
- GPU: Mesa 26.3.1, freedreno (Adreno 618)
- License: GPL-3.0 (ztOS), LGPL-2.1+ (ztOSIAL), GPL-2.0 (kernel)

## Status

Tested on the exact model **M2101K9AG** (4G). Other Mi 11 Lite variants have different hardware and will not boot.

| Feature | Status |
|---|---|
| Display 1080x2400 (K9A panel, DSC), 60 Hz | working |
| Touch (Goodix GT9897) | working |
| Wi-Fi (2.4 / 5 GHz) | working |
| Bluetooth | working |
| Audio: both speakers, microphone, calls | working |
| Cellular: calls, SMS, mobile data | working |
| GPU acceleration (Adreno 618, freedreno) | working |
| USB (gadget, ACM serial, mtp) | working |
| UFS storage, buttons, sensors | working |
| zram swap (2 GB, zstd) | working |
| Camera | **not working** (CAMSS port in progress) |
| Battery / charging status | **not detected** (`qcom_qg` reports Unknown) |
| Android apps (Waydroid) | experimental, enabled in the image |

## Download

All files are in the [latest release](https://github.com/qualixxe/ztos-courbet/releases/latest):

| Asset | Size | What it is |
|---|---|---|
| `boot.img` | ~26 MB | Kernel + initramfs. Mounts the root filesystem by label and starts ztOS. |
| `ztOS-courbet-0.2.3-beta1.3.tar.xz` | under 2 GB | Complete package: rootfs image, `boot.img`, README, checksums, kernel config and patch. |
| `flash-ztos.bat` | small | Optional Windows flasher. Checks the image, uses platform-tools 34.0.5 and flashes `boot` + `userdata`. |
| `SHA256SUMS` | small | Checksums for every release asset and for the root filesystem image. |
| `config-6.17.0-courbet+` | 234 KB | Exact kernel config of the running build. |
| `courbet-6.17.0-courbet+-source.patch` | 30 KB | Patch on top of the upstream kernel tree. |

The root filesystem ships as one `tar.xz` archive; there is nothing to join or decompress separately.

## Requirements

- Xiaomi Mi 11 Lite 4G **M2101K9AG** (`courbet`), unlocked bootloader.
- A computer with `fastboot` and `adb` ([Android platform-tools](https://developer.android.com/tools/releases/platform-tools)), plus a USB data cable.
- About 12 GB of free disk space on the computer (archive + 8 GiB image) and 8 GB of free space on the phone.
- `xz`/`tar` to extract the archive (present on Linux and macOS; on Windows use 7-Zip or the official [XZ Utils](https://tukaani.org/xz/)).

> **Warning.** Flashing replaces Android and erases everything in the phone's storage, including photos and app data. It does **not** touch the IMEI, modem calibration or the `persist` partition. You do this at your own risk; keep a backup of anything important.

## Installation

### 1. Download and verify

Download the single archive into one directory:

- `ztOS-courbet-0.2.3-beta1.3.tar.xz` — everything needed, including `boot.img` and the root filesystem;
- `SHA256SUMS` from the release (optional, for verification).

Linux / macOS:

```bash
sha256sum -c SHA256SUMS --ignore-missing
```

Windows PowerShell:

```powershell
Get-FileHash .\* -Algorithm SHA256
```

Compare the output with `SHA256SUMS` by hand.

### 2. Extract the archive

```bash
tar -xJf ztOS-courbet-0.2.3-beta1.3.tar.xz
```

That gives:

- `ztos-courbet-root-0.2.3-beta1.3.img` — the root filesystem;
- `boot.img`;
- `README.md`, `SHA256SUMS`, kernel config and patch.

The image must be exactly **8,589,934,592 bytes** (8 GiB). Check it:

```bash
sha256sum ztos-courbet-root-0.2.3-beta1.3.img
```

### 3. Back up the current boot image (optional but recommended)

If Android on the phone is rooted:

```bash
adb shell su -c 'dd if=/dev/disk/by-partlabel/boot of=/sdcard/boot-backup.img'
adb pull /sdcard/boot-backup.img
```

Otherwise skip this; the boot image can be restored later by flashing a stock fastboot ROM for this model.

### 4. Flash

```bash
adb reboot bootloader
fastboot flash boot boot.img
fastboot flash userdata ztos-courbet-root-0.2.3-beta1.3.img
fastboot reboot
```

`fastboot flash userdata` writes the 8 GB image into the 64 GB `userdata` partition. This takes a few minutes; do not unplug the cable.

> **If `fastboot` crashes** with `Fetching super ... unknown command` and `libc++abi: terminating ... std::bad_alloc`, you are using platform-tools 35.x. Its `flash` command tries to read the `super` partition, which the `courbet` bootloader does not support. Use platform-tools **34.0.5** instead: [Windows zip](https://dl.google.com/android/repository/platform-tools_r34.0.5-windows.zip). The `boot` partition flashes fine even on the broken version.

### Windows flasher (optional)

`flash-ztos.bat` from the release automates steps 1–4 on Windows. Put it into a folder together with the extracted `ztos-courbet-root-0.2.3-beta1.3.img` and `boot.img`, then run it and follow the prompts. It checks the image size, uses platform-tools 34.0.5 (downloading it automatically if the local `fastboot` is 35.x), flashes `boot` and `userdata`, and reboots.

### 5. First boot

The first boot takes about a minute. The screen shows the ztOS boot animation, then ztMETRO starts and automatically logs in as the phone user. There is no login prompt: the lock screen is ztMETRO's own.

Default accounts:

| User | Password |
|---|---|
| `alarm` | `alarm` |
| `root` | `root` |

**Change both immediately.** Open the Terminal app and run:

```bash
passwd
sudo passwd root
```

### 6. Grow the filesystem to fill the partition

The image is 8 GiB, while the phone's `userdata` partition is about 64 GiB. Expand it once, online:

```bash
sudo resize2fs /dev/disk/by-partlabel/userdata
df -h /
```

After that `/` uses the whole partition.

### 7. Connect to Wi-Fi

Open **Settings** and pick a network, or run `nmtui` in a terminal. DHCP and DNS work out of the box.

## Using ztOS

- **Lock screen**: drag it up to unlock.
- **Start**: tiles you can pin, move and resize; swipe sideways for the app list.
- **Action centre**: notifications, quick actions, brightness, media.
- **Back**: swipe from the left edge (or press the on-screen back button in apps).
- **ztstore**: `ztstore` in a terminal, or the Store icon in the app list — installs native ztOS apps.
- **Settings**: Wi-Fi, cellular and SIM, haptics, theme, developer options.
- **Files, Sound, Terminal**: built-in apps; any Linux app (Firefox, Chromium, foot) runs as a window inside ztMETRO.
- **SSH** is enabled: `ssh alarm@<phone-ip>` with the password you set.
- **System updates**: `sudo pacman -Syu` or the Updates app.

### Handy commands

```bash
ztos-ial status          # what hardware the device layer exposes
ztos-ial test           # quick hardware self-test
journalctl -b -p err    # errors since boot
cat ~/.local/state/ztmetro.log
```

## Recovery

If the root filesystem cannot be mounted, the initramfs falls back to a rescue shell, exposed over USB as a serial port (ACM). On Windows it appears as a COM port; on Linux as `/dev/ttyACM0`.

```bash
# inside the rescue shell
mount -t ext4 /dev/disk/by-partlabel/userdata /newroot
e2fsck -fy /dev/disk/by-partlabel/userdata    # only when unmounted
```

A full reinstall is just steps 4–6 again. To return to Android, flash a stock fastboot ROM for `courbet`; that also restores the original partition layout.

## Building the kernel

The kernel is built from [kevinwidjaja21/linux](https://github.com/kevinwidjaja21/linux), branch `courbet_main`, commit `c792d8ced`, with display, touch and audio fixes:

```bash
git clone -b courbet_main https://github.com/kevinwidjaja21/linux.git
cd linux && git checkout c792d8ced
git apply /path/to/courbet-6.17.0-courbet+-source.patch
cp /path/to/config-6.17.0-courbet+ .config
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- olddefconfig
make -j$(nproc) ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- Image dtbs
```

The patch does not include the work-in-progress camera driver `s5kgw3.c` or later `tfa9872.c` changes; they are not part of the boot image in this release.

## Known issues

- **Camera does not work.** The SM7150 CAMSS port for this device is not finished.
- **Charging status is not reported.** The fuel gauge returns `Unknown`; the battery indicator may not move while charging.
- **Occasional brief UI stalls** under heavy load: the compositor can fail an atomic page flip with `Device or resource busy` and retry on the next frame. Nothing is lost.
- **YouTube is unreachable on some ISPs.** The image's `/etc/hosts` makes Google sign-in fail fast instead of waiting 30 s on `accounts.youtube.com`. YouTube itself needs a VPN in such networks.
- **Waydroid** (Android apps) is experimental and downloads its image (~1 GB) on first use.
- The `wcd937x_codec ... clk already disabled` message in the journal is harmless.

## Technical details

- Boot image: Android boot header v2, gzip kernel, separate DTB, initramfs.
- The initramfs finds the root filesystem by `LABEL=ztos-courbet`, prepares audio, then `switch_root`s into systemd.
- Root filesystem: ext4, label `ztos-courbet`, 8 GiB as shipped, growable online.
- Partitions written by the installer: `boot` and `userdata` only.
- Fixes included in the image: zram 2 GB with zstd and `swappiness=180`, Wi-Fi power saving disabled, IPv6 disabled (the stack is broken on some routers), Google sign-in host workaround.

## Credits

- ztOS and ztMETRO: [Zerone Laboratories](https://github.com/Zerone-Laboratories/ztOS), Ometh Abeyrathne.
- SM7150 mainline work: [sm7150-mainline](https://github.com/sm7150-mainline/linux) and [kevinwidjaja21/linux](https://github.com/kevinwidjaja21/linux).
- postmarketOS, Mesa, wlroots and the Linux kernel communities.
- Device port, kernel fixes and images: [@qualixxe096](https://github.com/qualixxe096).

## License

ztOS is released under the GPL-3.0; ztOSIAL is LGPL-2.1-or-later. The kernel is GPL-2.0. Other components keep their own licenses.

> Beta software. No camera support, incomplete charging detection. Use at your own risk.
