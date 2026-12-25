-- FF 777 cabin point-light zone control (v10: all FF777 variants, 777F curtain polarity fixed)
-- Cabin point lights are wrapped in one outer group that is hidden while
-- FlyWithLua/ff777_cabinlight_hide == 1:
--   773_Cabin_Lights.obj  (777-300ER)
--   777_Cabin_Lights.obj  (777-200ER / 777-200LR / 777-200ER_xp12_lo)
--   f_cabin_lights.obj    (777F, cargo cabin lights)
--
-- Door plane (metres measured from the nose):
--   wall_back.obj main plane = 2.00 m behind its mount point.
--   777-300ER mount = 4.91 (door plane 6.91); 777-200ER/200LR/777F mount = 5.30 (door plane 7.30).
--   acf_cgZ_original (feet, from the same reference) -> CG distance from nose
--   (777-300ER 114.18 ft = 34.80 m; 777-200ER/200LR/777F 96.78 ft = 29.50 m).
--   hide_z = door_plane - CG_distance - 0.05 m.
--
-- Rules (FF777 only):
--   * external view                                    -> lights ON   (hide = 0)
--   * cockpit door starts opening (anim > 0.0005)      -> lights ON immediately
--   * door closing: lights ON until the door is < 0.02 open OR predicted to be fully
--     closed within the next 0.1 s                      -> lights OFF in cockpit
--   * door closed, camera > 0.05 m past the door into the cockpit (z < hide_z)
--                                                      -> lights OFF  (hide = 1)
--   * door closed, camera on the cabin side of the door -> lights ON  (hide = 0)
-- 777F has no cockpit door but a curtain in front of the crew rest. Its 1-sim/ckpt/door/anim
-- runs the other way round compared with the door: 0 = curtain open, 1 = curtain closed
-- (verified visually in the 77F cockpit). It is therefore inverted to an "open fraction"
-- before the rules above are applied: curtain open -> lights ON, curtain closed -> hidden.
-- Any other aircraft: script does nothing (custom dataref stays 0, no FF777 datarefs are read).

local WALL_PLANE_Z    = 2.00
local MOUNT_300       = 4.91   -- 777-300ER
local MOUNT_OTHER     = 5.30   -- 777-200ER / 777-200LR / 777F
local CG_DEFAULT_M    = 34.80
local DOOR_MARGIN     = 0.05
local DOOR_OPEN_ON    = 0.0005
local DOOR_CLOSE_OFF  = 0.02
local CLOSE_EARLY_SEC = 0.1

local path  = (type(AIRCRAFT_PATH) == "string") and AIRCRAFT_PATH or ""
local fname = (type(AIRCRAFT_FILENAME) == "string") and AIRCRAFT_FILENAME or ""
local IS_FF777 = string.find(string.lower(path), "flightfactor777", 1, true) ~= nil
local IS_77F = string.find(string.upper(fname), "777-F", 1, true) ~= nil
local DOOR_DR = "1-sim/ckpt/door/anim"   -- 77F: OR-ed with the curtain dataref below
local wall_mount = MOUNT_OTHER
if string.find(fname, "300", 1, true) then wall_mount = MOUNT_300 end

local cg_m = CG_DEFAULT_M
if IS_FF777 then
    local cgz = get("sim/aircraft/weight/acf_cgZ_original")   -- feet
    if cgz ~= nil and cgz > 60 and cgz < 150 then
        cg_m = cgz * 0.3048
    end
end
local DOOR_HIDE_Z = (wall_mount + WALL_PLANE_Z) - cg_m - DOOR_MARGIN

ff777_cabin_hide = create_dataref_table("FlyWithLua/ff777_cabinlight_hide", "Int")
if ff777_cabin_hide == nil then
    logMsg("ff777_cabinlight_zone: failed to create custom dataref")
else
    ff777_cabin_hide[0] = 0
    if IS_FF777 then
        logMsg(string.format("ff777_cabinlight_zone: active | %s | %s | mount=%.2f cg=%.2f m hide_z=%.2f",
            fname, IS_77F and "curtain-aware mode (inverted: 0=open, 1=closed)" or "door-aware mode", wall_mount, cg_m, DOOR_HIDE_Z))
    else
        logMsg("ff777_cabinlight_zone: inactive (not a FlightFactor 777)")
    end

    local door_open = false
    local last_hide = nil
    local prev_door = nil
    local prev_t = nil
    local close_rate = nil

    function ff777_cabinlight_zone_update()
        if not IS_FF777 then
            ff777_cabin_hide[0] = 0
            return
        end
        local door = get(DOOR_DR)
        if IS_77F then
            -- 777F curtain: anim 0 = curtain open, 1 = curtain closed -> convert to openness
            local curtain = get("1-sim/anim/crewrestdoor")
            if curtain ~= nil and curtain > door then door = curtain end
            door = 1.0 - door
        end
        local t = get("sim/time/total_running_time_sec")

        -- closing speed (negative = closing), smoothed
        local moving_open = false
        if prev_door == nil then
            moving_open = true
        else
            moving_open = door > prev_door + 0.000001
        end
        if prev_door ~= nil and prev_t ~= nil and t ~= nil and t > prev_t then
            local dt = t - prev_t
            if dt > 0 and dt < 0.3 then
                local rate = (door - prev_door) / dt
                if close_rate == nil then
                    close_rate = rate
                else
                    close_rate = close_rate * 0.5 + rate * 0.5
                end
            end
        end

        -- predict whether the closing door will reach 0 within the next 0.1 s
        local early_close = false
        if close_rate ~= nil and close_rate < -0.01 and door > 0 then
            local eta = door / (-close_rate)
            if eta <= CLOSE_EARLY_SEC then early_close = true end
        end

        prev_door = door
        prev_t = t

        if door > DOOR_OPEN_ON and (moving_open or door_open) then
            door_open = true
        elseif early_close or door < DOOR_CLOSE_OFF then
            door_open = false
        end

        local hide = 0
        if get("sim/graphics/view/view_is_external") == 0 then
            if (not door_open) and get("sim/graphics/view/pilots_head_z") < DOOR_HIDE_Z then
                hide = 1
            end
        end
        ff777_cabin_hide[0] = hide
        if hide ~= last_hide then
            last_hide = hide
            logMsg(string.format("ff777_cabinlight_zone: hide=%d | door=%.3f | open=%.3f | crewrestdoor=%.3f | z=%.2f",
                hide, get("1-sim/ckpt/door/anim"), door, get("1-sim/anim/crewrestdoor"), get("sim/graphics/view/pilots_head_z")))
        end
    end
    do_every_frame("ff777_cabinlight_zone_update()")
end
