@echo off
chcp 65001 >nul
setlocal EnableExtensions EnableDelayedExpansion
title 777V2 修复一键安装

net session >nul 2>&1
if errorlevel 1 (
    echo [信息] 需要管理员权限，正在弹出授权窗口，请点击“是”...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

set "SRC=%~dp0"
set "XPDIR=%~1"
if defined XPDIR set "XPDIR=!XPDIR:"=!"
if not defined XPDIR (
    for /f "delims=" %%D in ('powershell -NoProfile -ExecutionPolicy Bypass -EncodedCommand JABFAHIAcgBvAHIAQQBjAHQAaQBvAG4AUAByAGUAZgBlAHIAZQBuAGMAZQA9ACcAUwBpAGwAZQBuAHQAbAB5AEMAbwBuAHQAaQBuAHUAZQAnAAoAJABjAD0AQAAoACkACgBHAGUAdAAtAFAAcgBvAGMAZQBzAHMAIABYAC0AUABsAGEAbgBlAHwAJQB7ACQAYwArAD0AKABTAHAAbABpAHQALQBQAGEAdABoACAAJABfAC4AUABhAHQAaAAgAC0AUABhAHIAZQBuAHQAKQB9AAoAQAAoACcASABLAEMAVQA6AFwAUwBvAGYAdAB3AGEAcgBlAFwATQBpAGMAcgBvAHMAbwBmAHQAXABXAGkAbgBkAG8AdwBzAFwAQwB1AHIAcgBlAG4AdABWAGUAcgBzAGkAbwBuAFwAVQBuAGkAbgBzAHQAYQBsAGwAXABTAHQAZQBhAG0AIABBAHAAcAAgADIAMAAxADQANwA4ADAAJwAsACcASABLAEwATQA6AFwAUwBPAEYAVABXAEEAUgBFAFwATQBpAGMAcgBvAHMAbwBmAHQAXABXAGkAbgBkAG8AdwBzAFwAQwB1AHIAcgBlAG4AdABWAGUAcgBzAGkAbwBuAFwAVQBuAGkAbgBzAHQAYQBsAGwAXABTAHQAZQBhAG0AIABBAHAAcAAgADIAMAAxADQANwA4ADAAJwAsACcASABLAEwATQA6AFwAUwBPAEYAVABXAEEAUgBFAFwAVwBPAFcANgA0ADMAMgBOAG8AZABlAFwATQBpAGMAcgBvAHMAbwBmAHQAXABXAGkAbgBkAG8AdwBzAFwAQwB1AHIAcgBlAG4AdABWAGUAcgBzAGkAbwBuAFwAVQBuAGkAbgBzAHQAYQBsAGwAXABTAHQAZQBhAG0AIABBAHAAcAAgADIAMAAxADQANwA4ADAAJwApAHwAJQB7ACQAYwArAD0AKABnAHAAIAAkAF8AKQAuAEkAbgBzAHQAYQBsAGwATABvAGMAYQB0AGkAbwBuAH0ACgBAACgAJwBIAEsAQwBVADoAXABTAG8AZgB0AHcAYQByAGUAXABMAGEAbQBpAG4AYQByACAAUgBlAHMAZQBhAHIAYwBoAFwAWAAtAFAAbABhAG4AZQAgADEAMgAnACwAJwBIAEsATABNADoAXABTAE8ARgBUAFcAQQBSAEUAXABMAGEAbQBpAG4AYQByACAAUgBlAHMAZQBhAHIAYwBoAFwAWAAtAFAAbABhAG4AZQAgADEAMgAnACwAJwBIAEsATABNADoAXABTAE8ARgBUAFcAQQBSAEUAXABXAE8AVwA2ADQAMwAyAE4AbwBkAGUAXABMAGEAbQBpAG4AYQByACAAUgBlAHMAZQBhAHIAYwBoAFwAWAAtAFAAbABhAG4AZQAgADEAMgAnACkAfAAlAHsAJAB2AD0AKABnAHAAIAAkAF8AKQAuAEkAbgBzAHQAYQBsAGwAZQByAFAAYQB0AGgAOwBpAGYAKAAkAHYAKQB7ACQAYwArAD0AUwBwAGwAaQB0AC0AUABhAHQAaAAgACQAdgAgAC0AUABhAHIAZQBuAHQAfQA7ACQAYwArAD0AKABnAHAAIAAkAF8AKQAuAFAAYQB0AGgAfQAKACQAcwA9ACgAZwBwACAAJwBIAEsAQwBVADoAXABTAG8AZgB0AHcAYQByAGUAXABWAGEAbAB2AGUAXABTAHQAZQBhAG0AJwApAC4AUwB0AGUAYQBtAFAAYQB0AGgACgBpAGYAKAAkAHMAKQB7ACQAYwArAD0AIgAkAHMAXABzAHQAZQBhAG0AYQBwAHAAcwBcAGMAbwBtAG0AbwBuAFwAWAAtAFAAbABhAG4AZQAgADEAMgAiADsAJAB2AD0AIgAkAHMAXABzAHQAZQBhAG0AYQBwAHAAcwBcAGwAaQBiAHIAYQByAHkAZgBvAGwAZABlAHIAcwAuAHYAZABmACIAOwBpAGYAKABUAGUAcwB0AC0AUABhAHQAaAAgACQAdgApAHsAUwBlAGwAZQBjAHQALQBTAHQAcgBpAG4AZwAgAC0AUABhAHQAaAAgACQAdgAgAC0AUABhAHQAdABlAHIAbgAgACcAIgBwAGEAdABoACIAXABzACsAIgAoAFsAXgAiAF0AKwApACIAJwAgAC0AQQBsAGwATQBhAHQAYwBoAGUAcwB8ACUAewAkAF8ALgBNAGEAdABjAGgAZQBzAH0AfAAlAHsAJABwAD0AJABfAC4ARwByAG8AdQBwAHMAWwAxAF0ALgBWAGEAbAB1AGUAIAAtAHIAZQBwAGwAYQBjAGUAIAAnAFwAXABcAFwAJwAsACcAXAAnADsAJABjACsAPQAiACQAcABcAHMAdABlAGEAbQBhAHAAcABzAFwAYwBvAG0AbQBvAG4AXABYAC0AUABsAGEAbgBlACAAMQAyACIAfQB9AH0ACgBHAGUAdAAtAFAAUwBEAHIAaQB2AGUAIAAtAFAAUwBQAHIAbwB2AGkAZABlAHIAIABGAGkAbABlAFMAeQBzAHQAZQBtAHwAJQB7ACQAcgA9ACQAXwAuAFIAbwBvAHQAOwBpAGYAKAAkAHIAKQB7AEcAZQB0AC0AQwBoAGkAbABkAEkAdABlAG0AIAAtAEwAaQB0AGUAcgBhAGwAUABhAHQAaAAgACQAcgAgAC0ARABpAHIAZQBjAHQAbwByAHkAIAAtAEYAaQBsAHQAZQByACAAJwAqAFgALQBQAGwAYQBuAGUAKgAnAHwAJQB7ACQAYwArAD0AJABfAC4ARgB1AGwAbABOAGEAbQBlAH0AOwAkAGMAKwA9ACIAJAByAFwAUwB0AGUAYQBtAFwAcwB0AGUAYQBtAGEAcABwAHMAXABjAG8AbQBtAG8AbgBcAFgALQBQAGwAYQBuAGUAIAAxADIAIgA7ACQAYwArAD0AIgAkAHIAXABQAHIAbwBnAHIAYQBtACAARgBpAGwAZQBzACAAKAB4ADgANgApAFwAUwB0AGUAYQBtAFwAcwB0AGUAYQBtAGEAcABwAHMAXABjAG8AbQBtAG8AbgBcAFgALQBQAGwAYQBuAGUAIAAxADIAIgA7ACQAYwArAD0AIgAkAHIAXABQAHIAbwBnAHIAYQBtACAARgBpAGwAZQBzAFwAUwB0AGUAYQBtAFwAcwB0AGUAYQBtAGEAcABwAHMAXABjAG8AbQBtAG8AbgBcAFgALQBQAGwAYQBuAGUAIAAxADIAIgA7ACQAYwArAD0AIgAkAHIAXABTAHQAZQBhAG0ATABpAGIAcgBhAHIAeQBcAHMAdABlAGEAbQBhAHAAcABzAFwAYwBvAG0AbQBvAG4AXABYAC0AUABsAGEAbgBlACAAMQAyACIAfQB9AAoAJABjAHwAPwB7ACQAXwB9AHwAJQB7AGkAZgAoAFQAZQBzAHQALQBQAGEAdABoACAALQBMAGkAdABlAHIAYQBsAFAAYQB0AGgAIAAiACQAXwBcAFgALQBQAGwAYQBuAGUALgBlAHgAZQAiACkAewAoAFIAZQBzAG8AbAB2AGUALQBQAGEAdABoACAALQBMAGkAdABlAHIAYQBsAFAAYQB0AGgAIAAkAF8AKQAuAFAAYQB0AGgAOwBlAHgAaQB0ACAAMAB9AH0ACgA=') do if not defined XPDIR set "XPDIR=%%D"
)
if defined XPDIR if not exist "!XPDIR!\X-Plane.exe" set "XPDIR="

echo.
echo ============================================
echo   FlightFactor 777V2 修复一键安装
echo ============================================
echo.

if not defined XPDIR (
    echo 未自动找到 X-Plane 12 安装目录。
    echo.
    set /p "XPDIR=请粘贴 X-Plane 12 安装目录后按回车: "
    set "XPDIR=!XPDIR:"=!"
)
if not exist "!XPDIR!\X-Plane.exe" (
    echo [错误] 该目录下没有 X-Plane.exe，安装中止。
    pause
    exit /b 1
)
echo X-Plane 目录：!XPDIR!
echo.

if not exist "!XPDIR!\Resources\plugins\FlyWithLua\Scripts" (
    echo [警告] 未找到 FlyWithLua 插件（Resources\plugins\FlyWithLua\Scripts）。
    echo        没有它，客舱灯隐藏脚本不会运行。
    choice /C YN /N /M "仍要继续安装其余文件吗？ Y=继续，N=取消: "
    if !errorlevel!==2 exit /b 0
    echo.
)

set "MISSING=0"
for %%S in ("773_Cabin_Lights.obj" "777_Cabin_Lights.obj" "f_cabin_lights.obj" "f_crew_lamps.obj" "ff777_cabinlight_zone.lua") do (
    if not exist "!SRC!%%~S" (
        echo [错误] 修复包文件缺失：!SRC!%%~S
        set "MISSING=1"
    )
)
if "%MISSING%"=="1" (
    if not exist "!SRC!build_payload.py" (
        echo        请把本 BAT 放在修复包文件夹内（解压完整）再运行。
        pause
        exit /b 1
    )
    echo.
    echo [提示] 当前文件夹是 GitHub 源码包（按版权要求不含改好的 OBJ 文件）。
    echo        正在调用 build_payload.py 用本机正版 X-Plane 文件生成 payload...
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
        echo [错误] 未找到 Python（需要 Python 3.10+）。
        echo        请先安装 Python，然后在本文件夹运行:
        echo            python build_payload.py
        echo        再运行生成的 payload\Install_FF777_V2_CABIN_LIGHT_FIX.bat。
        echo        也可以直接用带完整文件的本地安装包（FF777_V2_CABIN_LIGHT_FIX_INSTALLER.zip）。
        pause
        exit /b 1
    )
    if "!PY!"=="py -3" (
        py -3 "!SRC!build_payload.py"
    ) else (
        "!PY!" "!SRC!build_payload.py"
    )
    if errorlevel 1 (
        echo [错误] build_payload.py 执行失败，请查看上面的报错信息。
        pause
        exit /b 1
    )
    if exist "!SRC!payload\Install_FF777_V2_CABIN_LIGHT_FIX.bat" (
        echo.
        echo [完成] payload 已生成，继续安装...
        call "!SRC!payload\Install_FF777_V2_CABIN_LIGHT_FIX.bat"
        exit /b !errorlevel!
    )
    echo [错误] payload 生成后未找到安装脚本，请手动运行 payload 文件夹里的 BAT。
    pause
    exit /b 1
)

:wait_xp
tasklist /FI "IMAGENAME eq X-Plane.exe" 2>nul | find /I "X-Plane.exe" >nul
if not errorlevel 1 (
    echo [警告] X-Plane 正在运行，文件被占用无法替换。
    choice /C YN /N /M "按 Y 自动结束 X-Plane 进程，或按 N 我手动关闭后再继续: "
    if !errorlevel!==1 (
        echo 正在结束 X-Plane...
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

echo 开始检查并安装...
if exist "!SRC!X-Plane.exe" call :install_one "X-Plane.exe" "X-Plane.exe"
call :install_one "773_Cabin_Lights.obj" "Aircraft\FlightFactor777_200ER\objects\777\cbn\773_Cabin_Lights.obj"
call :install_one "777_Cabin_Lights.obj" "Aircraft\FlightFactor777_200ER\objects\777\cbn\777_Cabin_Lights.obj"
call :install_one "f_cabin_lights.obj" "Aircraft\FlightFactor777_200ER\objects\777\cbn_cargo\f_cabin_lights.obj"
call :install_one "f_crew_lamps.obj" "Aircraft\FlightFactor777_200ER\objects\777\cbn_cargo\f_crew_lamps.obj"
call :install_one "ff777_cabinlight_zone.lua" "Resources\plugins\FlyWithLua\Scripts\ff777_cabinlight_zone.lua"

if exist "!XPDIR!\Resources\plugins\FlyWithLua\Scripts (Quarantine)" del /F /Q "!XPDIR!\Resources\plugins\FlyWithLua\Scripts (Quarantine)\*ff777_cabinlight_zone*" >nul 2>&1

if "%OK_NEW%"=="0" if exist "!BKROOT!" rmdir "!BKROOT!" >nul 2>&1

echo.
echo ================= 安装结果 =================
echo   新安装/更新：%OK_NEW% 个
echo   已是最新：    %OK_SAME% 个
echo   失败：        %FAIL% 个
echo ============================================
echo.

if not "%FAIL%"=="0" (
    echo [未完全成功] 有 %FAIL% 个文件失败。
    echo              请确认已完全退出 X-Plane 后重新运行本脚本。
    pause
    exit /b 1
)

echo [完成] 修复已安装成功。
if exist "!BK!\manifest.txt" echo        原文件已备份到：!BK!
echo        如需还原原版，运行同目录的 Restore_FF777_V2_CABIN_LIGHT_FIX.bat
echo        请完全退出并重新启动 X-Plane 12 使改动生效。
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
    echo   [已是最新] !RELPATH!
    set /a OK_SAME+=1
    exit /b 0
)
if not exist "!BK!" mkdir "!BK!"
if /I "!HD!"=="ABSENT" (
    echo ABSENT^|!RELPATH!>>"!MANIFEST!"
    echo   [新增] !RELPATH!
    set "DOCOPY=1"
) else (
    echo FILE^|!RELPATH!>>"!MANIFEST!"
    for %%P in ("!BK!\!RELPATH!") do mkdir "%%~dpP" 2>nul
    copy /Y /B "!XPDIR!\!RELPATH!" "!BK!\!RELPATH!" >nul
    if errorlevel 1 (
        echo   [失败] 备份原文件失败：!RELPATH!
        set /a FAIL+=1
        set "DOCOPY=0"
    ) else (
        echo   [备份] !RELPATH!
        set "DOCOPY=1"
    )
)
if "!DOCOPY!"=="1" (
    copy /Y /B "!SRC!!SRCFILE!" "!XPDIR!\!RELPATH!" >nul
    if errorlevel 1 (
        echo   [失败] 复制失败：!RELPATH!
        set /a FAIL+=1
    ) else (
        call :gethash "!XPDIR!\!RELPATH!"
        if /I "!HASH!"=="!HS!" (
            echo   [安装] !RELPATH!
            set /a OK_NEW+=1
        ) else (
            echo   [失败] 校验不一致：!RELPATH!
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
exit /b
