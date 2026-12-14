@echo off
setlocal EnableExtensions EnableDelayedExpansion
cd /d "%~dp0"
title ztOS flasher - Xiaomi Mi 11 Lite 4G (courbet)

set "VER=0.2.3-beta1.3"
set "IMG=ztos-courbet-root-%VER%.img"
set "BOOT=boot.img"
set "IMG_SIZE=8589934592"
set "PT34_URL=https://dl.google.com/android/repository/platform-tools_r34.0.5-windows.zip"
set "TMPD=%TEMP%\ztos-flasher"
if not exist "%TMPD%" mkdir "%TMPD%" >nul 2>&1

echo ==========================================================
echo   ztOS %VER% flasher
echo   Xiaomi Mi 11 Lite 4G  (courbet / M2101K9AG)
echo ==========================================================
echo.
echo   Put these files next to this script:
echo     %IMG%
echo     %BOOT%
echo.
echo   WARNING: this erases all data in the phone's storage.
echo   IMEI, modem calibration and persist are NOT touched.
echo.
choice /C YN /M "Continue"
if errorlevel 2 goto :cancel

if exist "%IMG%" goto :img_ok
if exist "rootfs.img" (
  echo Using rootfs.img instead of %IMG%.
  set "IMG=rootfs.img"
  goto :img_ok
)
echo.
echo ERROR: %IMG% not found in this folder.
echo Extract it from ztOS-courbet-%VER%.tar.xz and put it here.
echo.
pause
exit /b 1
:img_ok

if not exist "%BOOT%" (
  echo.
  echo ERROR: %BOOT% not found in this folder.
  echo Extract it from the same archive and put it here.
  echo.
  pause
  exit /b 1
)

for %%F in ("%IMG%") do set "SIZE=%%~zF"
if not "%SIZE%"=="%IMG_SIZE%" (
  echo.
  echo ERROR: %IMG% is %SIZE% bytes, expected %IMG_SIZE%.
  echo The image is incomplete or not the right release.
  echo.
  pause
  exit /b 1
)
echo.
echo Image: %IMG%  (%SIZE% bytes) - OK
echo Boot:  %BOOT% - OK

set "FB="
if exist "platform-tools\fastboot.exe" set "FB=%~dp0platform-tools\fastboot.exe"
if not defined FB if exist "fastboot.exe" set "FB=%~dp0fastboot.exe"
if not defined FB goto :need34
"%FB%" --version > "%TMPD%\fbver.txt" 2>&1
findstr /i "version" "%TMPD%\fbver.txt" > "%TMPD%\fbver2.txt" 2>nul
set "FBVER="
for /f "usebackq tokens=3" %%V in ("%TMPD%\fbver2.txt") do set "FBVER=%%V"
if not defined FBVER goto :need34
echo %FBVER% | findstr /b "34." >nul
if errorlevel 1 goto :need34
goto :fb_ready

:need34
if exist "fastboot-34.0.5\platform-tools\fastboot.exe" goto :use34
echo.
echo This bootloader does not work with fastboot 35.x or newer.
echo Downloading platform-tools 34.0.5 from Google (about 6 MB)...
if not exist "fastboot-34.0.5" mkdir "fastboot-34.0.5" >nul 2>&1
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ProgressPreference='SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; try { Invoke-WebRequest -UseBasicParsing -Uri '%PT34_URL%' -OutFile 'fastboot-34.0.5.zip' } catch { Write-Host $_.Exception.Message; exit 1 }"
if errorlevel 1 (
  echo.
  echo ERROR: download failed.
  echo Download it manually: %PT34_URL%
  echo Extract the zip into "fastboot-34.0.5" and run this script again.
  echo.
  pause
  exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ProgressPreference='SilentlyContinue'; try { Expand-Archive -Path 'fastboot-34.0.5.zip' -DestinationPath 'fastboot-34.0.5' -Force } catch { Write-Host $_.Exception.Message; exit 1 }"
if errorlevel 1 (
  echo ERROR: could not extract platform-tools 34.0.5.
  echo.
  pause
  exit /b 1
)
del "fastboot-34.0.5.zip" >nul 2>&1
:use34
set "FB=%~dp0fastboot-34.0.5\platform-tools\fastboot.exe"
if not exist "%FB%" (
  echo ERROR: %FB% not found.
  echo.
  pause
  exit /b 1
)
echo.
echo Using platform-tools 34.0.5.
:fb_ready

echo.
echo Phone to fastboot mode:
echo   1. Power it off
echo   2. Hold Volume Down + Power until the fastboot screen appears
echo   or from Android: adb reboot bootloader
echo.
pause

"%FB%" devices > "%TMPD%\devices.txt" 2>&1
set "DEV="
for /f "usebackq tokens=1" %%D in ("%TMPD%\devices.txt") do if not defined DEV set "DEV=%%D"
if not defined DEV (
  echo.
  echo ERROR: no fastboot device found.
  echo Check the USB cable and the driver, then run again.
  echo.
  pause
  exit /b 1
)
echo Device: %DEV%

"%FB%" -s %DEV% getvar product > "%TMPD%\product.txt" 2>&1
findstr /b /i "product:" "%TMPD%\product.txt" > "%TMPD%\product2.txt" 2>nul
set "PRODUCT="
for /f "usebackq tokens=2" %%P in ("%TMPD%\product2.txt") do set "PRODUCT=%%P"
if not defined PRODUCT goto :skip_product
echo %PRODUCT% | findstr /i "courbet" >nul
if errorlevel 1 (
  echo.
  echo WARNING: the device reports product "%PRODUCT%", not courbet.
  choice /C YN /M "Flash anyway"
  if errorlevel 2 goto :cancel
)
:skip_product

"%FB%" -s %DEV% getvar unlocked > "%TMPD%\unlocked.txt" 2>&1
findstr /b /i "unlocked:" "%TMPD%\unlocked.txt" > "%TMPD%\unlocked2.txt" 2>nul
set "UNLOCKED="
for /f "usebackq tokens=2" %%U in ("%TMPD%\unlocked2.txt") do set "UNLOCKED=%%U"
if /i "%UNLOCKED%"=="no" (
  echo.
  echo ERROR: the bootloader is locked. Unlock it first.
  echo.
  pause
  exit /b 1
)

echo.
echo Flashing boot...
"%FB%" -s %DEV% flash boot "%BOOT%"
if errorlevel 1 goto :fail

echo.
echo Flashing the root filesystem (8 GiB).
echo This takes several minutes. Do not unplug the cable.
"%FB%" -s %DEV% flash userdata "%IMG%"
if errorlevel 1 goto :fail

echo.
echo Done. Rebooting...
"%FB%" -s %DEV% reboot
echo.
echo First boot takes about a minute.
echo Default accounts: alarm / alarm  and  root / root.
echo Change both:  passwd   and   sudo passwd root
echo Then grow the filesystem:
echo   sudo resize2fs /dev/disk/by-partlabel/userdata
echo.
pause
exit /b 0

:fail
echo.
echo FLASH FAILED.
echo If fastboot crashed with "Fetching super" or std::bad_alloc,
echo this folder still has a fastboot newer than 34.0.5.
echo.
pause
exit /b 1

:cancel
echo Cancelled.
pause
exit /b 1
