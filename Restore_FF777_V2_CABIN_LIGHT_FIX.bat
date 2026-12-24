@echo off
chcp 65001 >nul
setlocal EnableExtensions EnableDelayedExpansion
title 777V2 修复还原

net session >nul 2>&1
if errorlevel 1 (
    echo [信息] 需要管理员权限，正在弹出授权窗口，请点击“是”...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

set "XPDIR=%~1"
if defined XPDIR set "XPDIR=!XPDIR:"=!"
if not defined XPDIR set "XPDIR=C:\Program Files (x86)\Steam\steamapps\common\X-Plane 12"

echo.
echo ============================================
echo   FlightFactor 777V2 修复还原
echo ============================================
echo.

if not exist "!XPDIR!\X-Plane.exe" (
    echo 未在默认位置找到 X-Plane 12：
    echo   !XPDIR!
    echo.
    set /p "XPDIR=请粘贴 X-Plane 12 安装目录后按回车: "
    set "XPDIR=!XPDIR:"=!"
    if not exist "!XPDIR!\X-Plane.exe" (
        echo [错误] 该目录下没有 X-Plane.exe，还原中止。
        pause
        exit /b 1
    )
)
echo X-Plane 目录：!XPDIR!
echo.

set "BKROOT=!XPDIR!\777V2_fixes_backup"
if not exist "!BKROOT!" (
    echo 未找到备份目录，没有可还原的内容。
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
    echo 没有可用的备份（可能已经还原过）。
    pause
    exit /b 1
)
if not exist "!BK!\manifest.txt" (
    echo [错误] 备份不完整，缺少 manifest.txt：!BK!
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

echo 使用备份：!BK!
echo.
set /a RESTORED=0, REMOVED=0, FAIL=0
for /f "usebackq tokens=1,* delims=|" %%A in ("!BK!\manifest.txt") do (
    if /I "%%A"=="FILE" (
        echo   [还原] %%B
        copy /Y /B "!BK!\%%B" "!XPDIR!\%%B" >nul
        if errorlevel 1 (
            echo   [失败] %%B
            set /a FAIL+=1
        ) else (
            set /a RESTORED+=1
        )
    ) else if /I "%%A"=="ABSENT" (
        echo   [删除] %%B
        del /F /Q "!XPDIR!\%%B" >nul 2>&1
        set /a REMOVED+=1
    )
)

for %%B in ("!BK!") do ren "%%~fB" "%%~nxB_restored"

echo.
echo ================= 还原结果 =================
echo   还原文件：%RESTORED% 个
echo   删除新增：%REMOVED% 个
echo   失败：    %FAIL% 个
echo ============================================
echo.

if not "%FAIL%"=="0" (
    echo [未完全成功] 有 %FAIL% 个文件失败，请确认已完全退出 X-Plane 后重试。
    pause
    exit /b 1
)

echo [完成] 已还原到安装前的状态，请重新启动 X-Plane 12。
echo.
pause
exit /b 0
