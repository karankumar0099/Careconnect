@echo off
setlocal
echo ===========================================
echo   CareConnect - Universal APK Builder
echo ===========================================
echo.

REM Try to find flutter in PATH
where flutter >nul 2>nul
if %errorlevel% equ 0 (
    echo [Check] Flutter found in global PATH!
    flutter build apk --release
    goto :success
)

REM Check local.properties for SDK path
if exist android\local.properties (
    for /f "tokens=1* delims==" %%A in (android\local.properties) do (
        if "%%A"=="flutter.sdk" set FLUTTER_SDK_PATH=%%B
    )
)

if defined FLUTTER_SDK_PATH (
    set "FLUTTER_SDK_PATH=%FLUTTER_SDK_PATH:\\=\%"
    echo [Check] Found config in local.properties: %FLUTTER_SDK_PATH%
    
    if exist "%FLUTTER_SDK_PATH%\bin\flutter.bat" (
        echo [Run] Building using configured SDK...
        call "%FLUTTER_SDK_PATH%\bin\flutter.bat" build apk --release
        goto :success
    )
)

REM Try common paths
set "COMMON_PATHS=C:\flutter;C:\src\flutter;C:\Users\%USERNAME%\flutter;D:\flutter"
for %%p in (%COMMON_PATHS%) do (
    if exist "%%p\bin\flutter.bat" (
        echo [Run] Found flutter at %%p
        call "%%p\bin\flutter.bat" build apk --release
        goto :success
    )
)

echo.
echo [ERROR] Could not find Flutter SDK!
echo Please ensure Flutter is installed and added to your PATH.
echo.
pause
exit /b 1

:success
echo.
echo ===========================================
echo   BUILD SUCCESSFUL!
echo ===========================================
echo APK location: build\app\outputs\flutter-apk\app-release.apk
echo.
echo You can copy this APK to your phone.
echo.
pause
