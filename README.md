# FF777 V2 CABIN LIGHT FIX

FlightFactor 777 v2（X-Plane 12）驾驶舱漏光修复 / Cabin light leak fix for FlightFactor 777 v2 (X-Plane 12)

![License](https://img.shields.io/badge/license-GPL--3.0--or--later-blue)

---

## 中文
注意！！！：补丁patchxplane因规避相关法律风险已删除
### 这是什么
修复 FlightFactor 777 v2 在 X-Plane 12 中**客舱点光（`LIGHT_PARAM`）照进驾驶舱**导致驾驶舱漏光/发绿的问题。
本仓库不再包含 `X-Plane.exe` 补丁工具；如你的本地修复包带有 `X-Plane.exe`（自行生成/自用），安装脚本仍会一并安装。

### 支持的机型
- 777-300ER（`773_Cabin_Lights.obj`，806 盏灯）
- 777-200ER / 777-200LR（`777_Cabin_Lights.obj`，710 盏灯）
- 777F（`f_cabin_lights.obj` 87 盏 + `f_crew_lamps.obj` 16 盏机组区灯）

其他飞机上脚本自动停用（`AIRCRAFT_PATH` 不含 `FlightFactor777` 时直接输出 0，不读取任何 777 数据）。

### 行为
| 条件 | 客舱灯 |
|---|---|
| 外部视角（追尾、机场等） | 显示 |
| 777-300ER / 200ER / 200LR：驾驶舱门打开（`1-sim/ckpt/door/anim > 0.0005`） | 立即显示（每帧判定） |
| 777F：帘子拉开（`1-sim/ckpt/door/anim` 或 `1-sim/anim/crewrestdoor` > 0.0005） | 立即显示 |
| 不在 3D 驾驶舱视角 / 不在驾驶舱范围内（客舱、过道、自由相机、外部等） | 显示（不隐藏、不写隐藏值） |
| 3D 驾驶舱视角 + 门/帘子关闭 + 相机越过边界进入驾驶舱 | 隐藏（不漏光） |
| 门/帘子关闭 + 相机在客舱一侧 | 显示 |
| 关门/合帘过程 | 预测剩余 ≤ 0.1 秒时提前隐藏 |

驾驶舱后边界按 `pilots_head_z` 实测（全部机型都做位置判定，不再使用 `wall_back` 公式）：
- 777-300ER：**−31.42 m**（实机测得舱门平面约 −31.37 m；相机在 −31.25 时还在门外过道能看到 CREW ONLY 门，−31.45 已在驾驶舱内）
- 777-200ER / 200LR：**−25.73 m**（与 300ER 共用 `cockpit777_xp12.obj` 舱门几何，按挂载 5.30 / CG 29.50 换算）
- 777F：**−25.25 m**（实机测得封闭帘子平面约 −25.2 m）

旧的 `wall_back` 公式（300ER −27.94、200ER/200LR/77F −22.25）把驾驶舱深度多算了约 3 m，会把门外过道也当成驾驶舱、关闭门/帘子后仍然隐藏灯光。
隐藏只在 `view_is_external == 0`、`view_type == 1026`（3D 驾驶舱）且 `-35 < pilots_head_z < 边界` 时生效；相机位置取自 `sim/graphics/view/pilots_head_z`。

### 原理
1. 777 的客舱照明是大量无遮挡的 `LIGHT_PARAM` 点光源，X-Plane 不会让它们被机身/舱壁遮挡，因此驾驶舱内也会被照亮。
2. `tools/patch_cabin_lights.py` 在原始 OBJ 外套一层全局隐藏组：

   ```
   ANIM_begin
   ANIM_hide 0.5 10 1-sim/ckpt/bLamps/cabinPassButton
   ... 原始内容不变 ...
   ANIM_end
   ```

3. `ff777_cabinlight_zone.lua`（FlyWithLua，`do_every_frame`）根据门/帘子开合和相机位置写 FF777 常驻可写 dataref
   `1-sim/ckpt/bLamps/cabinPassButton`（机模 OBJ 中无引用，不会和其它动画冲突）。用它而不是 FlyWithLua 自定义
   dataref，是因为 FlyWithLua 脚本在启动后首次加载飞机时要等 OBJ 解析之后才运行，自定义 dataref 当时还不存在，
   会导致首次加载无效、必须重载机模第二次才生效；1-sim 数据在 OBJ 解析时已存在，所以首次加载即生效。

### 仓库结构（文件均在仓库根目录）
```
ff777_cabinlight_zone.lua               FlyWithLua 脚本（GPL-3.0-or-later）
Install_FF777_V2_CABIN_LIGHT_FIX.bat    一键安装（管理员提权、备份、复制、SHA256 校验）
Restore_FF777_V2_CABIN_LIGHT_FIX.bat    一键还原
README_INSTALL.txt                      中英文安装说明
patch_cabin_lights.py                   从本机原版 OBJ 生成客舱灯补丁
build_payload.py                        汇总生成 payload/（补丁文件 + 脚本 + BAT）
```

### 使用（需要本机正版 X-Plane 12 + FF777 v2 + FlyWithLua）
仓库**不包含**任何 Laminar Research / FlightFactor 版权文件；被修改的客舱灯 OBJ 由工具从你本机正版文件生成。

```bat
:: 1. 生成 payload
python build_payload.py

:: 2. 关闭 X-Plane，右键以管理员身份运行
payload\Install_FF777_V2_CABIN_LIGHT_FIX.bat
```

从 GitHub 的 Release 下载 **Source code (zip)** 时，压缩包内**不含 OBJ**（版权原因）。可以直接双击根目录的 `Install_FF777_V2_CABIN_LIGHT_FIX.bat`：检测到缺 OBJ 且存在 `build_payload.py` 时，它会自动用你本机的正版文件生成 `payload\` 并继续安装（需要本机已安装 Python 3.10+）；也可按上面两步先手动生成。

还原：`payload\Restore_FF777_V2_CABIN_LIGHT_FIX.bat`。原文件备份在 `<X-Plane 12>\777V2_fixes_backup\<时间戳>\`。
安装/还原 BAT 与 `build_payload.py` 均**不写死安装目录**：自动探测（运行中的 X-Plane 进程、Steam 注册表与库、X-Plane 注册表、各盘常见位置），找不到时会提示输入；也可直接传目录（BAT）或 `--xplane "<目录>"`（脚本）。

### 注意
- 需要 FlyWithLua；没有它 OBJ 隐藏条件永远为 0（等于原厂状态）。
- 777 更新（X-Updater）可能覆盖 OBJ / exe，更新后需重新运行安装。
- 修改游戏可执行文件/机模文件可能违反相关许可协议，请自行评估并备份。

---

## English
Attention!!!: The patch 'patchxplane' has been removed to avoid related legal risks.
### What is this
Fixes cabin point lights (`LIGHT_PARAM`) leaking into the cockpit of the FlightFactor 777 v2 in X-Plane 12.
This repository no longer includes the `X-Plane.exe` patch tool; if a local payload still contains `X-Plane.exe` (built locally for personal use), the installer will install it as well.

### Supported variants
- 777-300ER (`773_Cabin_Lights.obj`, 806 lights)
- 777-200ER / 777-200LR (`777_Cabin_Lights.obj`, 710 lights)
- 777F (`f_cabin_lights.obj` 87 lights + `f_crew_lamps.obj` 16 crew-rest lamps)

On any other aircraft the script disables itself (when `AIRCRAFT_PATH` does not contain `FlightFactor777` it outputs 0 and never reads a 777 dataref).

### Behaviour
| Condition | Cabin lights |
|---|---|
| External view (chase, airport, ...) | ON |
| 777-300ER / 200ER / 200LR: cockpit door opening (`1-sim/ckpt/door/anim > 0.0005`) | ON immediately (per-frame) |
| 777F: curtain opening (`1-sim/ckpt/door/anim` or `1-sim/anim/crewrestdoor > 0.0005`) | ON immediately |
| Not in the 3D cockpit view / outside the cockpit bounds (cabin, corridor, free camera, external ...) | ON (no hiding, no switch write) |
| 3D cockpit view + door/curtain closed + camera past the boundary inside the cockpit | OFF (no leak) |
| Door/curtain closed and camera on the cabin side | ON |
| Door/curtain closing | OFF 0.1 s early, predicted from the closing speed |

The cockpit rear boundary is measured in-sim in `pilots_head_z` for every variant (the old `wall_back` formula is no longer used):
- 777-300ER: **−31.42 m** (closed cockpit door plane measured at about −31.37 m; at −31.25 the camera is still in the galley facing the
  CREW ONLY door, at −31.45 it is inside the cockpit)
- 777-200ER / 200LR: **−25.73 m** (shared `cockpit777_xp12.obj` door geometry, mount 5.30 / CG 29.50)
- 777F: **−25.25 m** (closed curtain plane measured at about −25.2 m)

The old `wall_back` formula (300ER −27.94, 200ER/200LR/77F −22.25) overestimated cockpit depth by ~3 m, wrongly treating the corridor
outside the door/curtain as cockpit and keeping lights hidden with the door/curtain closed.
Hiding only happens when `view_is_external == 0`, `view_type == 1026` (3D cockpit) and `-35 < pilots_head_z < boundary`.
Camera z comes from `sim/graphics/view/pilots_head_z`.

### How it works
1. Cabin lighting is a large set of unoccluded `LIGHT_PARAM` point lights; X-Plane does not occlude them against the fuselage, so they also light the cockpit.
2. `tools/patch_cabin_lights.py` wraps each original OBJ in one outer hidden group:

   ```
   ANIM_begin
   ANIM_hide 0.5 10 1-sim/ckpt/bLamps/cabinPassButton
   ... original content unchanged ...
   ANIM_end
   ```

3. `ff777_cabinlight_zone.lua` (FlyWithLua, `do_every_frame`) drives the always-present FF777 dataref `1-sim/ckpt/bLamps/cabinPassButton`
   from the door/curtain state and the camera position.

### Usage (requires your own licensed X-Plane 12 + FF777 v2 + FlyWithLua)
No Laminar Research or FlightFactor files are stored here — the patched cabin-light OBJs are generated locally from your own originals.

```bat
:: 1. build the payload from your own files
python build_payload.py

:: 2. close X-Plane, then right-click -> Run as administrator
payload\Install_FF777_V2_CABIN_LIGHT_FIX.bat
```

The GitHub Release **Source code (zip)** intentionally contains no OBJ files (copyright). You can run `Install_FF777_V2_CABIN_LIGHT_FIX.bat` from the extracted folder directly: when OBJ files are missing and `build_payload.py` is next to it, the BAT automatically builds `payload\` from your own licensed files and continues the install (requires Python 3.10+ on your PC). Or run the two steps above manually.

Restore: `payload\Restore_FF777_V2_CABIN_LIGHT_FIX.bat`. Originals are backed up under `<X-Plane 12>\777V2_fixes_backup\<timestamp>\`.
The installer/restore BATs and `build_payload.py` contain **no hardcoded install path**: they auto-detect X-Plane 12 (running X-Plane process, Steam registry/libraries, Laminar registry, drive scan) and prompt for input if not found (or pass a folder / `--xplane "<folder>"`).

### Notes
- Requires FlyWithLua; without it the OBJ hide condition stays 0 (stock behaviour).
- X-Plane / 777 updates (X-Updater) may overwrite OBJ / exe files; re-run the installer afterwards.
- Patching executables or aircraft files may conflict with their licenses; evaluate and back up first.

## License

Code and documentation: **GNU General Public License v3.0 or later (GPL-3.0-or-later)** — see [LICENSE](LICENSE).
Original X-Plane and FlightFactor files remain the property of their respective owners.
Unofficial project, not affiliated with Laminar Research or FlightFactor.
