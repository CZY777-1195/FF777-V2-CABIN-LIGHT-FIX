FlightFactor 777 v2 CABIN LIGHT FIX installer
==============================================
中文：
1. 先完全退出 X-Plane 12。
2. 右键 Install_FF777_V2_CABIN_LIGHT_FIX.bat → 以管理员身份运行（或双击后在授权窗口点“是”）。
3. 若提示 X-Plane 正在运行，可按 Y 自动结束进程，或手动关闭后继续。
4. 看到“修复已安装成功”后重新启动 X-Plane 12。
安装内容：X-Plane.exe（Steam 12.4.5：camera/minimum_agl 默认 -15000 + 教员台 ILS/VOR 崩溃修复）、
客舱灯 OBJ 补丁（777-300ER / 200ER / 200LR / 777F 的 CABIN LIGHTS）、FlyWithLua 脚本
ff777_cabinlight_zone.lua（驾驶舱门/帘子判定：门关且在驾驶舱不漏光，门/帘子一开立即显示；
777F 无门按帘子处理；其他飞机自动停用）。还原：运行 Restore_FF777_V2_CABIN_LIGHT_FIX.bat。
备份位置：<X-Plane 12>\777V2_fixes_backup\<时间戳>\
许可：脚本为 GPL-3.0-or-later；游戏/机模原文件版权归其各自权利人。

English:
1. Fully exit X-Plane 12 first.
2. Right-click Install_FF777_V2_CABIN_LIGHT_FIX.bat -> Run as administrator (or double-click and accept the UAC prompt).
3. If X-Plane is still running, press Y to end it automatically or close it manually and retry.
4. After "修复已安装成功" (installed successfully), start X-Plane 12 again.

Installed files: X-Plane.exe patch (Steam 12.4.5: camera/minimum_agl default -15000 and flight-instructor ILS/VOR crash fix),
patched CABIN LIGHT OBJ files (777-300ER / 777-200ER / 777-200LR / 777F), FlyWithLua script
ff777_cabinlight_zone.lua (door/curtain-aware cabin-light hiding; no leak in the cockpit, lights appear as soon as the
door/curtain opens; 777F has no door and uses its curtain; inactive on other aircraft).
Restore: run Restore_FF777_V2_CABIN_LIGHT_FIX.bat. Backup: <X-Plane 12>\777V2_fixes_backup\<timestamp>\
License: scripts are GPL-3.0-or-later; original game/aircraft files remain (c) their owners.
