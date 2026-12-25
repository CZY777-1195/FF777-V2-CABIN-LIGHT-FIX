@echo off
setlocal EnableExtensions EnableDelayedExpansion
title FF777 V2 Cabin Light Fix - Restore

net session >nul 2>&1
if errorlevel 1 (
    echo [INFO] Administrator rights are required. Click "Yes" in the UAC prompt...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

set "XPDIR=%~1"
if defined XPDIR set "XPDIR=!XPDIR:"=!"
if not defined XPDIR (
    for /f "delims=" %%D in ('powershell -NoProfile -ExecutionPolicy Bypass -EncodedCommand "JABFAHIAcgBvAHIAQQBjAHQAaQBvAG4AUAByAGUAZgBlAHIAZQBuAGMAZQA9ACcAUwBpAGwAZQBuAHQAbAB5AEMAbwBuAHQAaQBuAHUAZQAnAAoAJABjAD0AQAAoACkACgBHAGUAdAAtAFAAcgBvAGMAZQBzAHMAIABYAC0AUABsAGEAbgBlAHwAJQB7ACQAYwArAD0AKABTAHAAbABpAHQALQBQAGEAdABoACAAJABfAC4AUABhAHQAaAAgAC0AUABhAHIAZQBuAHQAKQB9AAoAQAAoACcASABLAEMAVQA6AFwAUwBvAGYAdAB3AGEAcgBlAFwATQBpAGMAcgBvAHMAbwBmAHQAXABXAGkAbgBkAG8AdwBzAFwAQwB1AHIAcgBlAG4AdABWAGUAcgBzAGkAbwBuAFwAVQBuAGkAbgBzAHQAYQBsAGwAXABTAHQAZQBhAG0AIABBAHAAcAAgADIAMAAxADQANwA4ADAAJwAsACcASABLAEwATQA6AFwAUwBPAEYAVABXAEEAUgBFAFwATQBpAGMAcgBvAHMAbwBmAHQAXABXAGkAbgBkAG8AdwBzAFwAQwB1AHIAcgBlAG4AdABWAGUAcgBzAGkAbwBuAFwAVQBuAGkAbgBzAHQAYQBsAGwAXABTAHQAZQBhAG0AIABBAHAAcAAgADIAMAAxADQANwA4ADAAJwAsACcASABLAEwATQA6AFwAUwBPAEYAVABXAEEAUgBFAFwAVwBPAFcANgA0ADMAMgBOAG8AZABlAFwATQBpAGMAcgBvAHMAbwBmAHQAXABXAGkAbgBkAG8AdwBzAFwAQwB1AHIAcgBlAG4AdABWAGUAcgBzAGkAbwBuAFwAVQBuAGkAbgBzAHQAYQBsAGwAXABTAHQAZQBhAG0AIABBAHAAcAAgADIAMAAxADQANwA4ADAAJwApAHwAJQB7ACQAYwArAD0AKABnAHAAIAAkAF8AKQAuAEkAbgBzAHQAYQBsAGwATABvAGMAYQB0AGkAbwBuAH0ACgBAACgAJwBIAEsAQwBVADoAXABTAG8AZgB0AHcAYQByAGUAXABMAGEAbQBpAG4AYQByACAAUgBlAHMAZQBhAHIAYwBoAFwAWAAtAFAAbABhAG4AZQAgADEAMgAnACwAJwBIAEsATABNADoAXABTAE8ARgBUAFcAQQBSAEUAXABMAGEAbQBpAG4AYQByACAAUgBlAHMAZQBhAHIAYwBoAFwAWAAtAFAAbABhAG4AZQAgADEAMgAnACwAJwBIAEsATABNADoAXABTAE8ARgBUAFcAQQBSAEUAXABXAE8AVwA2ADQAMwAyAE4AbwBkAGUAXABMAGEAbQBpAG4AYQByACAAUgBlAHMAZQBhAHIAYwBoAFwAWAAtAFAAbABhAG4AZQAgADEAMgAnACkAfAAlAHsAJAB2AD0AKABnAHAAIAAkAF8AKQAuAEkAbgBzAHQAYQBsAGwAZQByAFAAYQB0AGgAOwBpAGYAKAAkAHYAKQB7ACQAYwArAD0AUwBwAGwAaQB0AC0AUABhAHQAaAAgACQAdgAgAC0AUABhAHIAZQBuAHQAfQA7ACQAYwArAD0AKABnAHAAIAAkAF8AKQAuAFAAYQB0AGgAfQAKACQAcwA9ACgAZwBwACAAJwBIAEsAQwBVADoAXABTAG8AZgB0AHcAYQByAGUAXABWAGEAbAB2AGUAXABTAHQAZQBhAG0AJwApAC4AUwB0AGUAYQBtAFAAYQB0AGgACgBpAGYAKAAkAHMAKQB7ACQAYwArAD0AIgAkAHMAXABzAHQAZQBhAG0AYQBwAHAAcwBcAGMAbwBtAG0AbwBuAFwAWAAtAFAAbABhAG4AZQAgADEAMgAiADsAJAB2AD0AIgAkAHMAXABzAHQAZQBhAG0AYQBwAHAAcwBcAGwAaQBiAHIAYQByAHkAZgBvAGwAZABlAHIAcwAuAHYAZABmACIAOwBpAGYAKABUAGUAcwB0AC0AUABhAHQAaAAgACQAdgApAHsAUwBlAGwAZQBjAHQALQBTAHQAcgBpAG4AZwAgAC0AUABhAHQAaAAgACQAdgAgAC0AUABhAHQAdABlAHIAbgAgACcAIgBwAGEAdABoACIAXABzACsAIgAoAFsAXgAiAF0AKwApACIAJwAgAC0AQQBsAGwATQBhAHQAYwBoAGUAcwB8ACUAewAkAF8ALgBNAGEAdABjAGgAZQBzAH0AfAAlAHsAJABwAD0AJABfAC4ARwByAG8AdQBwAHMAWwAxAF0ALgBWAGEAbAB1AGUAIAAtAHIAZQBwAGwAYQBjAGUAIAAnAFwAXABcAFwAJwAsACcAXAAnADsAJABjACsAPQAiACQAcABcAHMAdABlAGEAbQBhAHAAcABzAFwAYwBvAG0AbQBvAG4AXABYAC0AUABsAGEAbgBlACAAMQAyACIAfQB9AH0ACgBHAGUAdAAtAFAAUwBEAHIAaQB2AGUAIAAtAFAAUwBQAHIAbwB2AGkAZABlAHIAIABGAGkAbABlAFMAeQBzAHQAZQBtAHwAJQB7ACQAcgA9ACQAXwAuAFIAbwBvAHQAOwBpAGYAKAAkAHIAKQB7AEcAZQB0AC0AQwBoAGkAbABkAEkAdABlAG0AIAAtAEwAaQB0AGUAcgBhAGwAUABhAHQAaAAgACQAcgAgAC0ARABpAHIAZQBjAHQAbwByAHkAIAAtAEYAaQBsAHQAZQByACAAJwAqAFgALQBQAGwAYQBuAGUAKgAnAHwAJQB7ACQAYwArAD0AJABfAC4ARgB1AGwAbABOAGEAbQBlAH0AOwAkAGMAKwA9ACIAJAByAFwAUwB0AGUAYQBtAFwAcwB0AGUAYQBtAGEAcABwAHMAXABjAG8AbQBtAG8AbgBcAFgALQBQAGwAYQBuAGUAIAAxADIAIgA7ACQAYwArAD0AIgAkAHIAXABQAHIAbwBnAHIAYQBtACAARgBpAGwAZQBzACAAKAB4ADgANgApAFwAUwB0AGUAYQBtAFwAcwB0AGUAYQBtAGEAcABwAHMAXABjAG8AbQBtAG8AbgBcAFgALQBQAGwAYQBuAGUAIAAxADIAIgA7ACQAYwArAD0AIgAkAHIAXABQAHIAbwBnAHIAYQBtACAARgBpAGwAZQBzAFwAUwB0AGUAYQBtAFwAcwB0AGUAYQBtAGEAcABwAHMAXABjAG8AbQBtAG8AbgBcAFgALQBQAGwAYQBuAGUAIAAxADIAIgA7ACQAYwArAD0AIgAkAHIAXABTAHQAZQBhAG0ATABpAGIAcgBhAHIAeQBcAHMAdABlAGEAbQBhAHAAcABzAFwAYwBvAG0AbQBvAG4AXABYAC0AUABsAGEAbgBlACAAMQAyACIAfQB9AAoAJABjAHwAPwB7ACQAXwB9AHwAJQB7AGkAZgAoAFQAZQBzAHQALQBQAGEAdABoACAALQBMAGkAdABlAHIAYQBsAFAAYQB0AGgAIAAiACQAXwBcAFgALQBQAGwAYQBuAGUALgBlAHgAZQAiACkAewAoAFIAZQBzAG8AbAB2AGUALQBQAGEAdABoACAALQBMAGkAdABlAHIAYQBsAFAAYQB0AGgAIAAkAF8AKQAuAFAAYQB0AGgAOwBlAHgAaQB0ACAAMAB9AH0ACgA="') do if not defined XPDIR set "XPDIR=%%D"
)
if defined XPDIR if not exist "!XPDIR!\X-Plane.exe" set "XPDIR="

echo.
echo ============================================
echo   FlightFactor 777V2 Cabin Light Fix - Restore
echo ============================================
echo.

if not defined XPDIR (
    echo X-Plane 12 folder was not detected automatically.
    echo.
    set /p "XPDIR=Paste the full X-Plane 12 folder path and press Enter: "
    set "XPDIR=!XPDIR:"=!"
)
if not exist "!XPDIR!\X-Plane.exe" (
    echo [ERROR] X-Plane.exe was not found in that folder. Restore aborted.
    pause
    exit /b 1
)
echo X-Plane folder: !XPDIR!
echo.

set "BKROOT=!XPDIR!\777V2_fixes_backup"
if not exist "!BKROOT!" (
    echo Backup folder was not found. Nothing to restore.
    pause
    exit /b 1
)

set "BK="
for /f "delims=" %%D in ('dir /b /ad /o-n "!BKROOT!" 2^>nul') do (
    if not defined BK (
        set "CAND=%%D"
        if not "!CAND:~-9!"=="_restored" set "BK=!BKROOT!\%%D"
    )
)
if not defined BK (
    echo No usable backup was found ^(already restored?^).
    pause
    exit /b 1
)
if not exist "!BK!\manifest.txt" (
    echo [ERROR] Backup is incomplete, manifest.txt is missing: !BK!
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

echo Using backup: !BK!
echo.
set /a RESTORED=0, REMOVED=0, FAIL=0
for /f "usebackq tokens=1,* delims=|" %%A in ("!BK!\manifest.txt") do (
    if /I "%%A"=="FILE" (
        echo   [RESTORE] %%B
        copy /Y /B "!BK!\%%B" "!XPDIR!\%%B" >nul
        if errorlevel 1 (
            echo   [FAIL] %%B
            set /a FAIL+=1
        ) else (
            set /a RESTORED+=1
        )
    ) else if /I "%%A"=="ABSENT" (
        echo   [REMOVE] %%B
        del /F /Q "!XPDIR!\%%B" >nul 2>&1
        set /a REMOVED+=1
    )
)

for %%B in ("!BK!") do ren "%%~fB" "%%~nxB_restored"

echo.
echo ================= Restore result =================
echo   Restored files:  %RESTORED%
echo   Removed new:     %REMOVED%
echo   Failed:          %FAIL%
echo ==================================================
echo.

if not "%FAIL%"=="0" (
    echo [INCOMPLETE] %FAIL% file^(s^) failed. Make sure X-Plane is fully closed and try again.
    pause
    exit /b 1
)

echo [DONE] Originals restored. Restart X-Plane 12.
echo.
pause
exit /b 0
