-- Player Cheats - Alle Spieler-bezogenen Cheats

local PlayerCheats = {}
PlayerCheats.__index = PlayerCheats

function PlayerCheats:new()
    local self = setmetatable({}, PlayerCheats)
    
    self.originalValues = {
        invincible = false,
        speed = 1.0
    }
    
    print("[PLAYER] Cheats initialisiert")
    return self
end

-- Main Update
function PlayerCheats:update(settings)
    local player = PlayerPedId()
    
    if not DoesEntityExist(player) then return end
    
    -- God Mode
    if settings.godMode then
        self:applyGodMode(player)
    else
        self:removeGodMode(player)
    end
    
    -- Infinite Stamina
    if settings.infiniteStamina then
        self:applyInfiniteStamina()
    end
    
    -- Speed Hack
    if settings.speedHack then
        self:applySpeedHack(player, settings.speedMultiplier)
    else
        self:removeSpeedHack(player)
    end
    
    -- No Clip
    if settings.noClip then
        self:applyNoClip(player)
    else
        self:removeNoClip(player)
    end
    
    -- Fly Mode
    if settings.flyMode then
        self:applyFlyMode(player)
    end
end

-- God Mode
function PlayerCheats:applyGodMode(player)
    SetEntityInvincible(player, true)
    SetPlayerInvincible(PlayerId(), true)
    SetEntityProofs(player, true, true, true, true, true, true, true, true)
end

function PlayerCheats:removeGodMode(player)
    SetEntityInvincible(player, false)
    SetPlayerInvincible(PlayerId(), false)
    SetEntityProofs(player, false, false, false, false, false, false, false, false)
end

-- Infinite Stamina
function PlayerCheats:applyInfiniteStamina()
    RestorePlayerStamina(PlayerId(), 1.0)
    ResetPlayerStamina(PlayerId())
end

-- Speed Hack
function PlayerCheats:applySpeedHack(player, multiplier)
    SetRunSprintMultiplierForPlayer(PlayerId(), multiplier)
    SetPedMoveRateOverride(player, multiplier)
end

function PlayerCheats:removeSpeedHack(player)
    SetRunSprintMultiplierForPlayer(PlayerId(), 1.0)
    SetPedMoveRateOverride(player, 1.0)
end

-- No Clip
function PlayerCheats:applyNoClip(player)
    SetEntityCollision(player, false, false)
    SetEntityVisible(player, false, false)
    SetEntityAlpha(player, 100, false)
end

function PlayerCheats:removeNoClip(player)
    SetEntityCollision(player, true, true)
    SetEntityVisible(player, true, false)
    ResetEntityAlpha(player)
end

-- Fly Mode
function PlayerCheats:applyFlyMode(player)
    local pos = GetEntityCoords(player)
    local heading = GetEntityHeading(player)
    
    -- Steuerung
    local speed = 2.0
    
    if IsControlPressed(0, 32) then -- W
        local forward = GetEntityForwardVector(player)
        pos = pos + forward * speed
    end
    
    if IsControlPressed(0, 33) then -- S
        local forward = GetEntityForwardVector(player)
        pos = pos - forward * speed
    end
    
    if IsControlPressed(0, 34) then -- A
        heading = heading + 2.0
    end
    
    if IsControlPressed(0, 35) then -- D
        heading = heading - 2.0
    end
    
    if IsControlPressed(0, 22) then -- SPACE (hoch)
        pos = vector3(pos.x, pos.y, pos.z + speed)
    end
    
    if IsControlPressed(0, 36) then -- CTRL (runter)
        pos = vector3(pos.x, pos.y, pos.z - speed)
    end
    
    SetEntityCoords(player, pos.x, pos.y, pos.z, false, false, false, false)
    SetEntityHeading(player, heading)
    SetEntityVelocity(player, 0.0, 0.0, 0.0)
end

-- Teleport
function PlayerCheats:teleportToWaypoint()
    local waypoint = GetFirstBlipInfoId(8) -- Waypoint Blip
    
    if not DoesBlipExist(waypoint) then
        print("[PLAYER] Kein Waypoint gesetzt!")
        return false
    end
    
    local coords = GetBlipInfoIdCoord(waypoint)
    local player = PlayerPedId()
    
    -- Finde Ground Z
    local _, groundZ = GetGroundZFor_3dCoord(coords.x, coords.y, 1000.0, false)
    
    SetEntityCoords(player, coords.x, coords.y, groundZ, false, false, false, false)
    print("[PLAYER] ✓ Teleportiert zum Waypoint")
    
    return true
end

-- Cleanup
function PlayerCheats:cleanup()
    local player = PlayerPedId()
    
    if DoesEntityExist(player) then
        self:removeGodMode(player)
        self:removeSpeedHack(player)
        self:removeNoClip(player)
    end
    
    print("[PLAYER] Cleanup abgeschlossen")
end

return PlayerCheats
