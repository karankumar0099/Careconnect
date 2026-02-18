@echo off
setlocal enabledelayedexpansion

echo ===========================================
echo   Android SDK Finder & Fixer
echo ===========================================
echo.

set "FOUND_SDK="

REM Check standard location 1: Local AppData
if exist "%LOCALAPPDATA%\Android\Sdk" (
    set "FOUND_SDK=%LOCALAPPDATA%\Android\Sdk"
    echo [Found] SDK found at default location: !FOUND_SDK!
    goto :configure
)

REM Check standard location 2: C:\Android
if exist "C:\Android\Sdk" (
    set "FOUND_SDK=C:\Android\Sdk"
    echo [Found] SDK found at C:\Android\Sdk
    goto :configure
)

REM Check standard location 3: C:\Program Files
if exist "C:\Program Files\Android\Android Studio\sdk" (
    set "FOUND_SDK=C:\Program Files\Android\Android Studio\sdk"
    goto :configure
)

echo [ERROR] Could not find Android SDK automatically.
echo.
echo Please enter your Android SDK path manually.
echo (Usually: C:\Users\YOUR_NAME\AppData\Local\Android\Sdk)
echo.
set /p "FOUND_SDK=Enter Path: "

:configure
if not exist "!FOUND_SDK!" (
    echo.
    echo [ERROR] The path "!FOUND_SDK!" does not exist.
    echo Please install Android Studio if you haven't.
    pause
    exit /b 1
)

echo.
echo [Configuring] Setting Flutter Android SDK path...
call flutter config --android-sdk "!FOUND_SDK!"

echo.
echo [Running] Checking licenses (Accept all if asked)...
echo y | call flutter doctor --android-licenses

echo.
echo [Building] Attempting to build APK...
call flutter build apk --release

:end
pause
