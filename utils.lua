-- Utility Functions
-- Hilfsfunktionen für das gesamte Cheat System

local Utils = {}

-- ==========================================
-- MATH UTILITIES
-- ==========================================

-- Linear Interpolation
function Utils.lerp(a, b, t)
    return a + (b - a) * t
end

-- Clamp Value
function Utils.clamp(value, min, max)
    return math.max(min, math.min(max, value))
end

-- Distance zwischen zwei Punkten
function Utils.distance(pos1, pos2)
    return #(pos1 - pos2)
end

-- Distance 2D (ignoriert Z)
function Utils.distance2D(pos1, pos2)
    local dx = pos1.x - pos2.x
    local dy = pos1.y - pos2.y
    return math.sqrt(dx * dx + dy * dy)
end

-- Normalize Angle (0-360)
function Utils.normalizeAngle(angle)
    while angle < 0 do angle = angle + 360 end
    while angle >= 360 do angle = angle - 360 end
    return angle
end

-- Random Float
function Utils.randomFloat(min, max)
    return min + (math.random() * (max - min))
end

-- ==========================================
-- COLOR UTILITIES
-- ==========================================

-- RGB to RGBA
function Utils.rgb(r, g, b, a)
    return {r, g, b, a or 255}
end

-- Hex to RGB
function Utils.hexToRgb(hex)
    hex = hex:gsub("#", "")
    return {
        tonumber("0x" .. hex:sub(1,2)),
        tonumber("0x" .. hex:sub(3,4)),
        tonumber("0x" .. hex:sub(5,6)),
        255
    }
end

-- Lerp Color
function Utils.lerpColor(color1, color2, t)
    return {
        Utils.lerp(color1[1], color2[1], t),
        Utils.lerp(color1[2], color2[2], t),
        Utils.lerp(color1[3], color2[3], t),
        Utils.lerp(color1[4], color2[4], t)
    }
end

-- ==========================================
-- STRING UTILITIES
-- ==========================================

-- String Split
function Utils.split(str, delimiter)
    local result = {}
    for match in (str .. delimiter):gmatch("(.-)" .. delimiter) do
        table.insert(result, match)
    end
    return result
end

-- String Trim
function Utils.trim(str)
    return str:match("^%s*(.-)%s*$")
end

-- String Contains
function Utils.contains(str, substr)
    return string.find(str:lower(), substr:lower(), 1, true) ~= nil
end

-- Format Time (Sekunden zu MM:SS)
function Utils.formatTime(seconds)
    local mins = math.floor(seconds / 60)
    local secs = seconds % 60
    return string.format("%02d:%02d", mins, secs)
end

-- Format Number with Commas
function Utils.formatNumber(num)
    local formatted = tostring(num)
    local k
    while true do
        formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", '%1,%2')
        if k == 0 then break end
    end
    return formatted
end

-- ==========================================
-- TABLE UTILITIES
-- ==========================================

-- Table Contains
function Utils.tableContains(table, element)
    for _, value in pairs(table) do
        if value == element then
            return true
        end
    end
    return false
end

-- Table Length
function Utils.tableLength(table)
    local count = 0
    for _ in pairs(table) do count = count + 1 end
    return count
end

-- Deep Copy Table
function Utils.deepCopy(orig)
    local copy
    if type(orig) == 'table' then
        copy = {}
        for k, v in next, orig, nil do
            copy[Utils.deepCopy(k)] = Utils.deepCopy(v)
        end
        setmetatable(copy, Utils.deepCopy(getmetatable(orig)))
    else
        copy = orig
    end
    return copy
end

-- Merge Tables
function Utils.mergeTables(t1, t2)
    for k, v in pairs(t2) do
        t1[k] = v
    end
    return t1
end

-- ==========================================
-- ENTITY UTILITIES
-- ==========================================

-- Is Entity Valid
function Utils.isEntityValid(entity)
    return entity and entity ~= 0 and DoesEntityExist(entity)
end

-- Get Entity Forward Vector
function Utils.getEntityForward(entity)
    local heading = GetEntityHeading(entity) * math.pi / 180
    return vector3(-math.sin(heading), math.cos(heading), 0)
end

-- Get Entity Right Vector
function Utils.getEntityRight(entity)
    local heading = GetEntityHeading(entity) * math.pi / 180
    return vector3(math.cos(heading), math.sin(heading), 0)
end

-- Is Entity on Screen
function Utils.isEntityOnScreen(entity)
    return IsEntityOnScreen(entity)
end

-- ==========================================
-- WORLD UTILITIES
-- ==========================================

-- World to Screen
function Utils.worldToScreen(pos)
    local success, screenX, screenY = GetScreenCoordFromWorldCoord(pos.x, pos.y, pos.z)
    if success then
        return {x = screenX, y = screenY, onScreen = true}
    end
    return {x = 0, y = 0, onScreen = false}
end

-- Get Ground Z
function Utils.getGroundZ(x, y)
    local retval, groundZ = GetGroundZFor_3dCoord(x, y, 1000.0, false)
    return groundZ
end

-- Raycast Forward
function Utils.raycastForward(startPos, distance)
    local endPos = startPos + Utils.getEntityForward(PlayerPedId()) * distance
    local rayHandle = StartShapeTestRay(
        startPos.x, startPos.y, startPos.z,
        endPos.x, endPos.y, endPos.z,
        -1, PlayerPedId(), 0
    )
    
    local _, hit, hitPos, _, entity = GetShapeTestResult(rayHandle)
    return hit == 1, hitPos, entity
end

-- ==========================================
-- INPUT UTILITIES
-- ==========================================

-- Is Key Just Pressed
function Utils.isKeyJustPressed(key)
    return IsControlJustPressed(0, key)
end

-- Is Key Pressed
function Utils.isKeyPressed(key)
    return IsControlPressed(0, key)
end

-- Is Key Released
function Utils.isKeyReleased(key)
    return IsControlJustReleased(0, key)
end

-- Get Mouse Position
function Utils.getMousePos()
    local mouseX = GetControlNormal(0, 239) -- MOUSE_X
    local mouseY = GetControlNormal(0, 240) -- MOUSE_Y
    return {x = mouseX, y = mouseY}
end

-- ==========================================
-- NOTIFICATION UTILITIES
-- ==========================================

-- Simple Notification
function Utils.notify(message, type)
    SetNotificationTextEntry("STRING")
    AddTextComponentString(message)
    DrawNotification(false, false)
end

-- Advanced Notification
function Utils.notifyAdvanced(title, message, icon, iconType)
    SetNotificationTextEntry("STRING")
    AddTextComponentString(message)
    SetNotificationMessage(icon or "CHAR_DEFAULT", icon or "CHAR_DEFAULT", true, iconType or 0, title, "")
    DrawNotification(false, true)
end

-- ==========================================
-- SOUND UTILITIES
-- ==========================================

-- Play Sound Frontend
function Utils.playSound(soundName, soundSet)
    PlaySoundFrontend(-1, soundName, soundSet, true)
end

-- Play Sound Success
function Utils.playSoundSuccess()
    Utils.playSound("CHECKPOINT_PERFECT", "HUD_MINI_GAME_SOUNDSET")
end

-- Play Sound Error
function Utils.playSoundError()
    Utils.playSound("CHECKPOINT_MISSED", "HUD_MINI_GAME_SOUNDSET")
end

-- Play Sound Click
function Utils.playSoundClick()
    Utils.playSound("SELECT", "HUD_FRONTEND_DEFAULT_SOUNDSET")
end

-- ==========================================
-- DRAWING UTILITIES
-- ==========================================

-- Draw 3D Text
function Utils.draw3DText(pos, text, scale)
    local onScreen, _x, _y = World3dToScreen2d(pos.x, pos.y, pos.z)
    if onScreen then
        SetTextScale(scale or 0.35, scale or 0.35)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 255)
        SetTextEntry("STRING")
        SetTextCentre(true)
        AddTextComponentString(text)
        DrawText(_x, _y)
    end
end

-- Draw Marker
function Utils.drawMarker(pos, markerType, scale, color)
    DrawMarker(
        markerType or 1,
        pos.x, pos.y, pos.z,
        0.0, 0.0, 0.0,
        0.0, 0.0, 0.0,
        scale or 1.0, scale or 1.0, scale or 1.0,
        color[1], color[2], color[3], color[4] or 255,
        false, true, 2, false, nil, nil, false
    )
end

-- Draw Line 3D
function Utils.drawLine3D(from, to, color)
    DrawLine(
        from.x, from.y, from.z,
        to.x, to.y, to.z,
        color[1], color[2], color[3], color[4] or 255
    )
end

-- Draw Box 3D
function Utils.drawBox3D(pos, width, height, depth, color)
    local w = width / 2
    local h = height / 2
    local d = depth / 2
    
    -- Define 8 corners
    local corners = {
        vector3(pos.x - w, pos.y - d, pos.z - h),
        vector3(pos.x + w, pos.y - d, pos.z - h),
        vector3(pos.x + w, pos.y + d, pos.z - h),
        vector3(pos.x - w, pos.y + d, pos.z - h),
        vector3(pos.x - w, pos.y - d, pos.z + h),
        vector3(pos.x + w, pos.y - d, pos.z + h),
        vector3(pos.x + w, pos.y + d, pos.z + h),
        vector3(pos.x - w, pos.y + d, pos.z + h)
    }
    
    -- Draw edges
    Utils.drawLine3D(corners[1], corners[2], color)
    Utils.drawLine3D(corners[2], corners[3], color)
    Utils.drawLine3D(corners[3], corners[4], color)
    Utils.drawLine3D(corners[4], corners[1], color)
    
    Utils.drawLine3D(corners[5], corners[6], color)
    Utils.drawLine3D(corners[6], corners[7], color)
    Utils.drawLine3D(corners[7], corners[8], color)
    Utils.drawLine3D(corners[8], corners[5], color)
    
    Utils.drawLine3D(corners[1], corners[5], color)
    Utils.drawLine3D(corners[2], corners[6], color)
    Utils.drawLine3D(corners[3], corners[7], color)
    Utils.drawLine3D(corners[4], corners[8], color)
end

-- ==========================================
-- DEBUG UTILITIES
-- ==========================================

-- Print Table
function Utils.printTable(tbl, indent)
    indent = indent or 0
    for k, v in pairs(tbl) do
        local formatting = string.rep("  ", indent) .. k .. ": "
        if type(v) == "table" then
            print(formatting)
            Utils.printTable(v, indent + 1)
        else
            print(formatting .. tostring(v))
        end
    end
end

-- Draw Debug Sphere
function Utils.drawDebugSphere(pos, radius, color)
    DrawMarker(
        28, -- Sphere
        pos.x, pos.y, pos.z,
        0.0, 0.0, 0.0,
        0.0, 0.0, 0.0,
        radius, radius, radius,
        color[1], color[2], color[3], color[4] or 100,
        false, true, 2, false, nil, nil, false
    )
end

-- FPS Counter
local lastFrameTime = 0
local fps = 0
function Utils.getFPS()
    local currentTime = GetGameTimer()
    if currentTime - lastFrameTime > 0 then
        fps = math.floor(1000 / (currentTime - lastFrameTime))
    end
    lastFrameTime = currentTime
    return fps
end

-- ==========================================
-- TIMER UTILITIES
-- ==========================================

local timers = {}

function Utils.setTimeout(callback, delay)
    local id = #timers + 1
    timers[id] = {
        callback = callback,
        endTime = GetGameTimer() + delay,
        active = true
    }
    return id
end

function Utils.clearTimeout(id)
    if timers[id] then
        timers[id].active = false
    end
end

-- Timer Update (muss in Main Loop aufgerufen werden)
function Utils.updateTimers()
    local currentTime = GetGameTimer()
    for id, timer in pairs(timers) do
        if timer.active and currentTime >= timer.endTime then
            timer.callback()
            timers[id] = nil
        end
    end
end

-- ==========================================
-- PLAYER UTILITIES
-- ==========================================

-- Get Player Heading Direction
function Utils.getPlayerHeadingDirection()
    local player = PlayerPedId()
    local heading = GetEntityHeading(player)
    
    if heading >= 315 or heading < 45 then return "North"
    elseif heading >= 45 and heading < 135 then return "East"
    elseif heading >= 135 and heading < 225 then return "South"
    else return "West"
    end
end

-- Get Closest Player
function Utils.getClosestPlayer(maxDistance)
    local player = PlayerPedId()
    local playerPos = GetEntityCoords(player)
    local closestPlayer = nil
    local closestDistance = maxDistance or 1000
    
    for _, playerId in ipairs(GetActivePlayers()) do
        if playerId ~= PlayerId() then
            local targetPed = GetPlayerPed(playerId)
            local targetPos = GetEntityCoords(targetPed)
            local distance = #(playerPos - targetPos)
            
            if distance < closestDistance then
                closestPlayer = playerId
                closestDistance = distance
            end
        end
    end
    
    return closestPlayer, closestDistance
end

-- Is Player Alive
function Utils.isPlayerAlive(playerId)
    local ped = playerId and GetPlayerPed(playerId) or PlayerPedId()
    return not IsEntityDead(ped)
end

-- ==========================================
-- EXPORT UTILITIES
-- ==========================================

return Utils
