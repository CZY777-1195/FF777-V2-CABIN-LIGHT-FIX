-- FF 777 cabin point-light zone control (v15: all variants use measured cockpit rear boundary)
--
-- The cabin point lights are wrapped in ONE outer group that is hidden while
-- 1-sim/ckpt/bLamps/cabinPassButton >= 0.5:
--   773_Cabin_Lights.obj  (777-300ER)
--   777_Cabin_Lights.obj  (777-200ER / 777-200LR / 777-200ER_xp12_lo)
--   f_cabin_lights.obj    (777F, cargo cabin lights)
--   f_crew_lamps.obj      (777F, crew rest lamps)
--
-- Why this dataref and not a FlyWithLua custom dataref:
--   a FlyWithLua script only starts after the aircraft OBJ files have been parsed
--   on the first load after X-Plane starts, so a "FlyWithLua/..." dataref does not
--   exist yet when X-Plane binds ANIM_hide, and the first load would not hide anything
--   (you had to reload the aircraft a second time). 1-sim/ckpt/bLamps/cabinPassButton
--   is an FF777 dataref that already exists when the aircraft loads (like every other
--   1-sim dataref used by the FF777 OBJ files), is unused by any FF777 OBJ/ACF
--   (0 references) and is not written by the FF777 plugin. This script drives it.
--
-- Cockpit rear boundary (measured in-sim in pilots_head_z coordinates, NOT the old
-- wall_back formula which put the boundary ~3 m too far aft and kept hiding lights
-- when the camera was already in the galley/corridor outside the cockpit door):
--   777-300ER                        -31.42 m  (closed cockpit door plane ~ -31.37 m)
--   777-200ER / 200LR                -25.73 m  (same cockpit door geometry, mount 5.30 / CG 29.50)
--   777-200ER_xp12_lo                -25.73 m
--   777F (curtain, measured earlier) -25.25 m
-- Hide only when the camera is inside 3D cockpit view AND -35 < pilots_head_z < boundary.
--
-- Rules (FF777 only):
--   * external view                                    -> lights ON   (hidden = 0)
--   * camera NOT in the 3D cockpit view (free camera, cabin walk, replay, ...)
--                                                      -> lights ON   (hidden = 0), no hiding at all
--   * cockpit door starts opening (anim > 0.0005)      -> lights ON immediately
--   * door closing: lights ON until the door is < 0.02 open OR predicted to be fully
--     closed within the next 0.1 s                      -> lights OFF in cockpit
--   * only the 3D cockpit camera (view_type == 1026) with the door closed and
--     camera > 0.05 m past the door into the cockpit (z < hide_z)
--                                                      -> lights OFF  (hidden = 1)
--   * door closed, camera on the cabin side of the door -> lights ON  (hidden = 0)
-- 777F has no cockpit door: a curtain in front of the crew rest. It uses the same
-- 1-sim/ckpt/door/anim channel as the door (0 = closed, > 0 = open); the curtain
-- dataref 1-sim/anim/crewrestdoor is OR-ed in as a fallback.
-- The 777F cockpit is shorter than the airliner flight deck: its closed curtain plane
-- was measured in the sim at pilots_head_z ~ -25.2 m (z=-25.0 shows the closed curtain
-- right in front of the camera; -24.2 and -23.1 are already outside in the crew corridor).
-- So 777F uses COCKPIT_REAR_Z_77F = -25.25 m as the cockpit boundary instead of the
-- wall_back-derived value.
-- Any other aircraft: script does nothing (does not read or write any FF777 dataref).

local HIDE_DR = "1-sim/ckpt/bLamps/cabinPassButton"

local DOOR_OPEN_ON    = 0.0005
local DOOR_CLOSE_OFF  = 0.02
local CLOSE_EARLY_SEC = 0.1
local COCKPIT_VIEW_TYPE = 1026   -- X-Plane 3D cockpit view (view_type)
local COCKPIT_NOSE_Z   = -35.0    -- safety lower bound
local COCKPIT_REAR_Z_300   = -31.42 -- 777-300ER cockpit door plane (measured)
local COCKPIT_REAR_Z_OTHER = -25.73 -- 777-200ER / 200LR cockpit door plane
local COCKPIT_REAR_Z_77F   = -25.25 -- 777F closed curtain plane (measured)

local path  = (type(AIRCRAFT_PATH) == "string") and AIRCRAFT_PATH or ""
local fname = (type(AIRCRAFT_FILENAME) == "string") and AIRCRAFT_FILENAME or ""
local IS_FF777 = string.find(string.lower(path), "flightfactor777", 1, true) ~= nil
local IS_77F = string.find(string.upper(fname), "777-F", 1, true) ~= nil
local DOOR_DR = "1-sim/ckpt/door/anim"
local DOOR_HIDE_Z = COCKPIT_REAR_Z_OTHER
if IS_77F then
    DOOR_HIDE_Z = COCKPIT_REAR_Z_77F
elseif string.find(fname, "300", 1, true) then
    DOOR_HIDE_Z = COCKPIT_REAR_Z_300
end

if IS_FF777 then
    logMsg(string.format("ff777_cabinlight_zone: active | %s | %s | hide_z=%.2f | switch=%s",
        fname, IS_77F and "curtain-aware mode (0=closed, >0=open)" or "door-aware mode",
        DOOR_HIDE_Z, HIDE_DR))

    local door_open = false
    local last_hide = nil
    local prev_door = nil
    local prev_t = nil
    local close_rate = nil

    function ff777_cabinlight_zone_update()
        local door = get(DOOR_DR)
        if IS_77F then
            -- 777F: the curtain uses the same orientation as the door (0 = closed, > 0 = open);
            -- whichever of the two channels moves is taken as the opening amount
            local curtain = get("1-sim/anim/crewrestdoor")
            if curtain ~= nil and curtain > door then door = curtain end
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
        -- Only hide when the camera is really inside the cockpit: 3D cockpit view AND
        -- position inside the cockpit bounds. Outside the cockpit - free camera, walking
        -- in the cabin/crew rest, replay, external views - never hide.
        local z = get("sim/graphics/view/pilots_head_z")
        if get("sim/graphics/view/view_is_external") == 0
            and get("sim/graphics/view/view_type") == COCKPIT_VIEW_TYPE
            and z ~= nil and z > COCKPIT_NOSE_Z and z < DOOR_HIDE_Z then
            if not door_open then
                hide = 1
            end
        end
        -- OBJ condition: ANIM_hide 0.5 10 1-sim/ckpt/bLamps/cabinPassButton -> hidden when 1.0
        set(HIDE_DR, hide + 0.0)
        if hide ~= last_hide then
            last_hide = hide
            logMsg(string.format("ff777_cabinlight_zone: hide=%d | door=%.3f | open=%.3f | crewrestdoor=%.3f | z=%.2f | vt=%.0f",
                hide, get("1-sim/ckpt/door/anim"), door, get("1-sim/anim/crewrestdoor"), get("sim/graphics/view/pilots_head_z"), get("sim/graphics/view/view_type")))
        end
    end
    do_every_frame("ff777_cabinlight_zone_update()")
else
    logMsg("ff777_cabinlight_zone: inactive (not a FlightFactor 777)")
end
