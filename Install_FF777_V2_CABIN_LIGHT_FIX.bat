@echo off
setlocal EnableExtensions EnableDelayedExpansion
title FF777 V2 Cabin Light Fix - Installer

net session >nul 2>&1
if errorlevel 1 (
    echo [INFO] Administrator rights are required. Click "Yes" in the UAC prompt...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

set "SRC=%~dp0"
set "XPDIR=%~1"
if defined XPDIR set "XPDIR=!XPDIR:"=!"
if not defined XPDIR (
    for /f "delims=" %%D in ('powershell -NoProfile -ExecutionPolicy Bypass -EncodedCommand "JABFAHIAcgBvAHIAQQBjAHQAaQBvAG4AUAByAGUAZgBlAHIAZQBuAGMAZQA9ACcAUwBpAGwAZQBuAHQAbAB5AEMAbwBuAHQAaQBuAHUAZQAnAAoAJABjAD0AQAAoACkACgBHAGUAdAAtAFAAcgBvAGMAZQBzAHMAIABYAC0AUABsAGEAbgBlAHwAJQB7ACQAYwArAD0AKABTAHAAbABpAHQALQBQAGEAdABoACAAJABfAC4AUABhAHQAaAAgAC0AUABhAHIAZQBuAHQAKQB9AAoAQAAoACcASABLAEMAVQA6AFwAUwBvAGYAdAB3AGEAcgBlAFwATQBpAGMAcgBvAHMAbwBmAHQAXABXAGkAbgBkAG8AdwBzAFwAQwB1AHIAcgBlAG4AdABWAGUAcgBzAGkAbwBuAFwAVQBuAGkAbgBzAHQAYQBsAGwAXABTAHQAZQBhAG0AIABBAHAAcAAgADIAMAAxADQANwA4ADAAJwAsACcASABLAEwATQA6AFwAUwBPAEYAVABXAEEAUgBFAFwATQBpAGMAcgBvAHMAbwBmAHQAXABXAGkAbgBkAG8AdwBzAFwAQwB1AHIAcgBlAG4AdABWAGUAcgBzAGkAbwBuAFwAVQBuAGkAbgBzAHQAYQBsAGwAXABTAHQAZQBhAG0AIABBAHAAcAAgADIAMAAxADQANwA4ADAAJwAsACcASABLAEwATQA6AFwAUwBPAEYAVABXAEEAUgBFAFwAVwBPAFcANgA0ADMAMgBOAG8AZABlAFwATQBpAGMAcgBvAHMAbwBmAHQAXABXAGkAbgBkAG8AdwBzAFwAQwB1AHIAcgBlAG4AdABWAGUAcgBzAGkAbwBuAFwAVQBuAGkAbgBzAHQAYQBsAGwAXABTAHQAZQBhAG0AIABBAHAAcAAgADIAMAAxADQANwA4ADAAJwApAHwAJQB7ACQAYwArAD0AKABnAHAAIAAkAF8AKQAuAEkAbgBzAHQAYQBsAGwATABvAGMAYQB0AGkAbwBuAH0ACgBAACgAJwBIAEsAQwBVADoAXABTAG8AZgB0AHcAYQByAGUAXABMAGEAbQBpAG4AYQByACAAUgBlAHMAZQBhAHIAYwBoAFwAWAAtAFAAbABhAG4AZQAgADEAMgAnACwAJwBIAEsATABNADoAXABTAE8ARgBUAFcAQQBSAEUAXABMAGEAbQBpAG4AYQByACAAUgBlAHMAZQBhAHIAYwBoAFwAWAAtAFAAbABhAG4AZQAgADEAMgAnACwAJwBIAEsATABNADoAXABTAE8ARgBUAFcAQQBSAEUAXABXAE8AVwA2ADQAMwAyAE4AbwBkAGUAXABMAGEAbQBpAG4AYQByACAAUgBlAHMAZQBhAHIAYwBoAFwAWAAtAFAAbABhAG4AZQAgADEAMgAnACkAfAAlAHsAJAB2AD0AKABnAHAAIAAkAF8AKQAuAEkAbgBzAHQAYQBsAGwAZQByAFAAYQB0AGgAOwBpAGYAKAAkAHYAKQB7ACQAYwArAD0AUwBwAGwAaQB0AC0AUABhAHQAaAAgACQAdgAgAC0AUABhAHIAZQBuAHQAfQA7ACQAYwArAD0AKABnAHAAIAAkAF8AKQAuAFAAYQB0AGgAfQAKACQAcwA9ACgAZwBwACAAJwBIAEsAQwBVADoAXABTAG8AZgB0AHcAYQByAGUAXABWAGEAbAB2AGUAXABTAHQAZQBhAG0AJwApAC4AUwB0AGUAYQBtAFAAYQB0AGgACgBpAGYAKAAkAHMAKQB7ACQAYwArAD0AIgAkAHMAXABzAHQAZQBhAG0AYQBwAHAAcwBcAGMAbwBtAG0AbwBuAFwAWAAtAFAAbABhAG4AZQAgADEAMgAiADsAJAB2AD0AIgAkAHMAXABzAHQAZQBhAG0AYQBwAHAAcwBcAGwAaQBiAHIAYQByAHkAZgBvAGwAZABlAHIAcwAuAHYAZABmACIAOwBpAGYAKABUAGUAcwB0AC0AUABhAHQAaAAgACQAdgApAHsAUwBlAGwAZQBjAHQALQBTAHQAcgBpAG4AZwAgAC0AUABhAHQAaAAgACQAdgAgAC0AUABhAHQAdABlAHIAbgAgACcAIgBwAGEAdABoACIAXABzACsAIgAoAFsAXgAiAF0AKwApACIAJwAgAC0AQQBsAGwATQBhAHQAYwBoAGUAcwB8ACUAewAkAF8ALgBNAGEAdABjAGgAZQBzAH0AfAAlAHsAJABwAD0AJABfAC4ARwByAG8AdQBwAHMAWwAxAF0ALgBWAGEAbAB1AGUAIAAtAHIAZQBwAGwAYQBjAGUAIAAnAFwAXABcAFwAJwAsACcAXAAnADsAJABjACsAPQAiACQAcABcAHMAdABlAGEAbQBhAHAAcABzAFwAYwBvAG0AbQBvAG4AXABYAC0AUABsAGEAbgBlACAAMQAyACIAfQB9AH0ACgBHAGUAdAAtAFAAUwBEAHIAaQB2AGUAIAAtAFAAUwBQAHIAbwB2AGkAZABlAHIAIABGAGkAbABlAFMAeQBzAHQAZQBtAHwAJQB7ACQAcgA9ACQAXwAuAFIAbwBvAHQAOwBpAGYAKAAkAHIAKQB7AEcAZQB0AC0AQwBoAGkAbABkAEkAdABlAG0AIAAtAEwAaQB0AGUAcgBhAGwAUABhAHQAaAAgACQAcgAgAC0ARABpAHIAZQBjAHQAbwByAHkAIAAtAEYAaQBsAHQAZQByACAAJwAqAFgALQBQAGwAYQBuAGUAKgAnAHwAJQB7ACQAYwArAD0AJABfAC4ARgB1AGwAbABOAGEAbQBlAH0AOwAkAGMAKwA9ACIAJAByAFwAUwB0AGUAYQBtAFwAcwB0AGUAYQBtAGEAcABwAHMAXABjAG8AbQBtAG8AbgBcAFgALQBQAGwAYQBuAGUAIAAxADIAIgA7ACQAYwArAD0AIgAkAHIAXABQAHIAbwBnAHIAYQBtACAARgBpAGwAZQBzACAAKAB4ADgANgApAFwAUwB0AGUAYQBtAFwAcwB0AGUAYQBtAGEAcABwAHMAXABjAG8AbQBtAG8AbgBcAFgALQBQAGwAYQBuAGUAIAAxADIAIgA7ACQAYwArAD0AIgAkAHIAXABQAHIAbwBnAHIAYQBtACAARgBpAGwAZQBzAFwAUwB0AGUAYQBtAFwAcwB0AGUAYQBtAGEAcABwAHMAXABjAG8AbQBtAG8AbgBcAFgALQBQAGwAYQBuAGUAIAAxADIAIgA7ACQAYwArAD0AIgAkAHIAXABTAHQAZQBhAG0ATABpAGIAcgBhAHIAeQBcAHMAdABlAGEAbQBhAHAAcABzAFwAYwBvAG0AbQBvAG4AXABYAC0AUABsAGEAbgBlACAAMQAyACIAfQB9AAoAJABjAHwAPwB7ACQAXwB9AHwAJQB7AGkAZgAoAFQAZQBzAHQALQBQAGEAdABoACAALQBMAGkAdABlAHIAYQBsAFAAYQB0AGgAIAAiACQAXwBcAFgALQBQAGwAYQBuAGUALgBlAHgAZQAiACkAewAoAFIAZQBzAG8AbAB2AGUALQBQAGEAdABoACAALQBMAGkAdABlAHIAYQBsAFAAYQB0AGgAIAAkAF8AKQAuAFAAYQB0AGgAOwBlAHgAaQB0ACAAMAB9AH0ACgA="') do if not defined XPDIR set "XPDIR=%%D"
)
if defined XPDIR if not exist "!XPDIR!\X-Plane.exe" set "XPDIR="

echo.
echo ============================================
echo   FlightFactor 777V2 Cabin Light Fix - Installer
echo ============================================
echo.

if not defined XPDIR (
    echo X-Plane 12 folder was not detected automatically.
    echo.
    set /p "XPDIR=Paste the full X-Plane 12 folder path and press Enter: "
    set "XPDIR=!XPDIR:"=!"
)
if not exist "!XPDIR!\X-Plane.exe" (
    echo [ERROR] X-Plane.exe was not found in that folder. Installation aborted.
    pause
    exit /b 1
)
echo X-Plane folder: !XPDIR!
echo.

if not exist "!XPDIR!\Resources\plugins\FlyWithLua\Scripts" (
    echo [WARN] FlyWithLua plugin was not found ^(Resources\plugins\FlyWithLua\Scripts^).
    echo        Without it the cabin light hiding script will not run.
    choice /C YN /N /M "Continue installing the other files? Y=Continue, N=Cancel: "
    if !errorlevel!==2 exit /b 0
    echo.
)

set "MISSING=0"
for %%S in ("773_Cabin_Lights.obj" "777_Cabin_Lights.obj" "f_cabin_lights.obj" "f_crew_lamps.obj" "ff777_cabinlight_zone.lua") do (
    if not exist "!SRC!%%~S" (
        echo [ERROR] Missing file in the fix package: !SRC!%%~S
        set "MISSING=1"
    )
)
if "%MISSING%"=="1" (
    if not exist "!SRC!build_payload.py" (
        echo        Put this BAT inside the extracted fix package folder and run it again.
        pause
        exit /b 1
    )
    echo.
    echo [NOTE] This folder is the GitHub source package ^(patched OBJ files are not included^).
    echo        Calling build_payload.py to generate payload from your local X-Plane 12 files...
    set "PY="
    where py >nul 2>&1
    if not errorlevel 1 set "PY=py -3"
    if not defined PY (
        for /f "delims=" %%W in ('where python 2^>nul') do if not defined PY set "PY=%%W"
    )
    if not defined PY (
        for /d %%P in ("%LOCALAPPDATA%\Programs\Python\Python*") do if not defined PY if exist "%%~P\python.exe" set "PY=%%~P\python.exe"
    )
    if not defined PY (
        echo [ERROR] Python was not found ^(Python 3.10+ is required^).
        echo         Install Python, then run this in the package folder:
        echo            python build_payload.py
        echo         and then run payload\Install_FF777_V2_CABIN_LIGHT_FIX.bat
        echo         Or use the full local installer zip ^(FF777_V2_CABIN_LIGHT_FIX_INSTALLER.zip^).
        pause
        exit /b 1
    )
    if "!PY!"=="py -3" (
        py -3 "!SRC!build_payload.py"
    ) else (
        "!PY!" "!SRC!build_payload.py"
    )
    if errorlevel 1 (
        echo [ERROR] build_payload.py failed. See the messages above.
        pause
        exit /b 1
    )
    if exist "!SRC!payload\Install_FF777_V2_CABIN_LIGHT_FIX.bat" (
        echo.
        echo [DONE] Payload generated. Continuing installation...
        call "!SRC!payload\Install_FF777_V2_CABIN_LIGHT_FIX.bat" "!XPDIR!"
        exit /b !errorlevel!
    )
    echo [ERROR] Install BAT was not found in payload after generation. Run it manually.
    pause
    exit /b 1
)

:wait_xp
tasklist /FI "IMAGENAME eq X-Plane.exe" 2>nul | find /I "X-Plane.exe" >nul
if not errorlevel 1 (
    echo [WARN] X-Plane is running and the files are locked.
    choice /C YN /N /M "Press Y to end X-Plane automatically, or N to close it manually first: "
    if !errorlevel!==1 (
        echo Closing X-Plane...
        taskkill /F /IM X-Plane.exe /T >nul 2>&1
        timeout /t 2 /nobreak >nul
    )
    echo.
    goto wait_xp
)

set "BKROOT=!XPDIR!\777V2_fixes_backup"
for /f "delims=" %%T in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd-HHmmss"') do set "TS=%%T"
set "BK=!BKROOT!\!TS!"
set "MANIFEST=!BK!\manifest.txt"
set /a OK_NEW=0, OK_SAME=0, FAIL=0

echo Checking and installing...
if exist "!SRC!X-Plane.exe" call :install_one "X-Plane.exe" "X-Plane.exe"
call :install_one "773_Cabin_Lights.obj" "Aircraft\FlightFactor777_200ER\objects\777\cbn\773_Cabin_Lights.obj"
call :install_one "777_Cabin_Lights.obj" "Aircraft\FlightFactor777_200ER\objects\777\cbn\777_Cabin_Lights.obj"
call :install_one "f_cabin_lights.obj" "Aircraft\FlightFactor777_200ER\objects\777\cbn_cargo\f_cabin_lights.obj"
call :install_one "f_crew_lamps.obj" "Aircraft\FlightFactor777_200ER\objects\777\cbn_cargo\f_crew_lamps.obj"
call :install_one "ff777_cabinlight_zone.lua" "Resources\plugins\FlyWithLua\Scripts\ff777_cabinlight_zone.lua"

if exist "!XPDIR!\Resources\plugins\FlyWithLua\Scripts (Quarantine)" del /F /Q "!XPDIR!\Resources\plugins\FlyWithLua\Scripts (Quarantine)\*ff777_cabinlight_zone*" >nul 2>&1

if "%OK_NEW%"=="0" if exist "!BKROOT!" rmdir "!BKROOT!" >nul 2>&1

echo.
echo ================= Install result =================
echo   Installed/updated: %OK_NEW%
echo   Already current:   %OK_SAME%
echo   Failed:            %FAIL%
echo ==================================================
echo.

if not "%FAIL%"=="0" (
    echo [INCOMPLETE] %FAIL% file^(s^) failed.
    echo              Make sure X-Plane is fully closed and run this script again.
    pause
    exit /b 1
)

echo [DONE] Cabin light fix installed successfully.
if exist "!BK!\manifest.txt" echo        Originals backed up to: !BK!
echo        To restore originals, run Restore_FF777_V2_CABIN_LIGHT_FIX.bat
echo        Fully exit and restart X-Plane 12 to apply the changes.
echo.
pause
exit /b 0

:install_one
set "SRCFILE=%~1"
set "RELPATH=%~2"
call :gethash "!SRC!!SRCFILE!"
set "HS=!HASH!"
set "HD=ABSENT"
if exist "!XPDIR!\!RELPATH!" (
    call :gethash "!XPDIR!\!RELPATH!"
    set "HD=!HASH!"
)
if /I "!HS!"=="!HD!" (
    echo   [OK] !RELPATH!
    set /a OK_SAME+=1
    exit /b 0
)
if not exist "!BK!" mkdir "!BK!"
if /I "!HD!"=="ABSENT" (
    echo ABSENT^|!RELPATH!>>"!MANIFEST!"
    echo   [ADD] !RELPATH!
    set "DOCOPY=1"
) else (
    echo FILE^|!RELPATH!>>"!MANIFEST!"
    for %%P in ("!BK!\!RELPATH!") do mkdir "%%~dpP" 2>nul
    copy /Y /B "!XPDIR!\!RELPATH!" "!BK!\!RELPATH!" >nul
    if errorlevel 1 (
        echo   [FAIL] Backup failed: !RELPATH!
        set /a FAIL+=1
        set "DOCOPY=0"
    ) else (
        echo   [BAK] !RELPATH!
        set "DOCOPY=1"
    )
)
if "!DOCOPY!"=="1" (
    copy /Y /B "!SRC!!SRCFILE!" "!XPDIR!\!RELPATH!" >nul
    if errorlevel 1 (
        echo   [FAIL] Copy failed: !RELPATH!
        set /a FAIL+=1
    ) else (
        call :gethash "!XPDIR!\!RELPATH!"
        if /I "!HASH!"=="!HS!" (
            echo   [SET] !RELPATH!
            set /a OK_NEW+=1
        ) else (
            echo   [FAIL] SHA256 mismatch: !RELPATH!
            set /a FAIL+=1
        )
    )
)
exit /b 0

:gethash
set "HASH="
for /f "delims=" %%L in ('certutil -hashfile "%~1" SHA256 2^>nul ^| findstr /R "^[0-9a-fA-F][0-9a-fA-F ]*$"') do (
    if not defined HASH set "HASH=%%L"
)
set "HASH=!HASH: =!"
exit /b 0
