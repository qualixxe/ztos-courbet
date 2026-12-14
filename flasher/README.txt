ztOS 0.2.3 BETA 1.3 - Windows flasher
=====================================

For Xiaomi Mi 11 Lite 4G (courbet / M2101K9AG) only.

What is in this folder
----------------------
  flash-ztos.bat     flasher script
  README-FLASHER.txt this file
  platform-tools\    Android platform-tools 34.0.5 (fastboot.exe inside)

Before you start
----------------
1. Unlocked bootloader.
2. USB data cable and the Xiaomi USB driver.
3. Put these two files next to flash-ztos.bat:

     ztos-courbet-root-0.2.3-beta1.3.img
     boot.img

   Both are inside ztOS-courbet-0.2.3-beta1.3.tar.xz from the release.

How to flash
------------
1. Power the phone off.
2. Hold Volume Down + Power until the fastboot screen appears.
3. Run flash-ztos.bat and follow the prompts.
4. First boot takes about a minute.

Why platform-tools 34.0.5
-------------------------
fastboot 35.x fails on this bootloader with:

  Fetching super ... FAILED (remote: 'unknown command')
  libc++abi: terminating ... std::bad_alloc

The script uses the fastboot 34.0.5 from the platform-tools subfolder,
so this does not happen.

After first boot
----------------
Default accounts:

  alarm / alarm
  root  / root

Change both:

  passwd
  sudo passwd root

Grow the filesystem to the full 64 GB:

  sudo resize2fs /dev/disk/by-partlabel/userdata

Warning
-------
Flashing erases all data in the phone's storage. The IMEI, modem
calibration and the persist partition are not touched. Beta software:
no camera, charging status detection is incomplete. Use at your own risk.

Manual commands
---------------
  platform-tools\fastboot.exe flash boot boot.img
  platform-tools\fastboot.exe flash userdata ztos-courbet-root-0.2.3-beta1.3.img
  platform-tools\fastboot.exe reboot

Links
-----
https://github.com/qualixxe/ztos-courbet
https://github.com/qualixxe/ztos-courbet/releases/latest
