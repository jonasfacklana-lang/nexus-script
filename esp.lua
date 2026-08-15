-- ESP System - Extra Sensory Perception
-- Zeigt Geister, Spieler, Items durch Wände

local ESP = {}
ESP.__index = ESP

function ESP:new()
    local self = setmetatable({}, ESP)
    
    self.enabled = false
    
    -- ESP Colors
    self.colors = {
        ghost = {255, 50, 50, 255},
        player = {50, 255, 50, 255},
        item = {255, 255, 50, 255},
        door = {50, 50, 255, 255},
        evidence = {255, 100, 255, 255}
    }
    
    -- Tracking
    self.entities = {
        ghosts = {},
        players = {},
        items = {},
        doors = {}
    }
    
    print("[ESP] System initialisiert")
    return self
end

-- Main Render
function ESP:render(settings)
    if not settings.enabled then return end
    
    local playerPed = PlayerPedId()
    local playerPos = GetEntityCoords(playerPed)
    
    -- Aktualisiere Entity Listen
    self:updateEntities(playerPos, settings)
    
    -- Zeichne ESP
    if settings.showGhost then
        self:drawGhostESP(playerPos, settings)
    end
    
    if settings.showPlayers then
        self:drawPlayerESP(playerPos, settings)
    end
    
    if settings.showItems then
        self:drawItemESP(playerPos, settings)
    end
    
    if settings.showDoors then
        self:drawDoorESP(playerPos, settings)
    end
end

-- Update Entities
function ESP:updateEntities(playerPos, settings)
    -- Ghosts (simuliert, da Ghost-Entity schwer zu finden)
    self.entities.ghosts = {}
    -- In echtem Spiel würde hier Ghost-Entity Detection sein
    
    -- Players
    self.entities.players = {}
    local allPlayers = GetActivePlayers()
    for _, playerId in ipairs(allPlayers) do
        if playerId ~= PlayerId() then
            local ped = GetPlayerPed(playerId)
            if DoesEntityExist(ped) then
                local pos = GetEntityCoords(ped)
                local distance = #(playerPos - pos)
                
                if distance <= settings.maxDistance then
                    table.insert(self.entities.players, {
                        ped = ped,
                        pos = pos,
                        distance = distance,
                        name = GetPlayerName(playerId),
                        health = GetEntityHealth(ped)
                    })
                end
            end
        end
    end
    
    -- Items
    self.entities.items = {}
    local objects = GetGamePool('CObject')
    for _, obj in ipairs(objects) do
        if DoesEntityExist(obj) then
            local pos = GetEntityCoords(obj)
            local distance = #(playerPos - pos)
            
            if distance <= settings.maxDistance then
                if self:isImportantItem(obj) then
                    table.insert(self.entities.items, {
                        entity = obj,
                        pos = pos,
                        distance = distance,
                        name = self:getItemName(obj)
                    })
                end
            end
        end
    end
    
    -- Doors
    self.entities.doors = {}
    for _, obj in ipairs(objects) do
        if DoesEntityExist(obj) then
            local pos = GetEntityCoords(obj)
            local distance = #(playerPos - pos)
            
            if distance <= settings.maxDistance then
                if self:isDoor(obj) then
                    table.insert(self.entities.doors, {
                        entity = obj,
                        pos = pos,
                        distance = distance,
                        locked = self:isDoorLocked(obj)
                    })
                end
            end
        end
    end
end

-- Draw Ghost ESP
function ESP:drawGhostESP(playerPos, settings)
    -- Ghost Position (simuliert)
    -- In echtem Spiel würde hier die tatsächliche Ghost-Position verwendet
    
    for _, ghost in ipairs(self.entities.ghosts) do
        local pos = ghost.pos
        local distance = ghost.distance
        
        -- Box ESP
        if settings.boxESP then
            self:drawBox(pos, self.colors.ghost)
        end
        
        -- Name ESP
        if settings.nameESP then
            local screenPos = self:worldToScreen(pos)
            if screenPos then
                DrawText(screenPos.x, screenPos.y - 30, "👻 GHOST", 
                    table.unpack(self.colors.ghost), 0.9, true)
            end
        end
        
        -- Distance ESP
        if settings.distanceESP then
            local screenPos = self:worldToScreen(pos)
            if screenPos then
                DrawText(screenPos.x, screenPos.y - 15, 
                    string.format("%.1fm", distance), 
                    255, 255, 255, 255, 0.7)
            end
        end
    end
end

-- Draw Player ESP
function ESP:drawPlayerESP(playerPos, settings)
    for _, player in ipairs(self.entities.players) do
        local pos = player.pos
        
        -- Box ESP
        if settings.boxESP then
            self:drawBox(pos, self.colors.player)
        end
        
        -- Name ESP
        if settings.nameESP then
            local screenPos = self:worldToScreen(pos)
            if screenPos then
                DrawText(screenPos.x, screenPos.y - 30, player.name, 
                    table.unpack(self.colors.player), 0.8, true)
            end
        end
        
        -- Health ESP
        if settings.healthESP then
            local screenPos = self:worldToScreen(pos)
            if screenPos then
                local healthPercent = (player.health / 200) * 100
                DrawText(screenPos.x, screenPos.y - 15, 
                    string.format("HP: %d%%", healthPercent), 
                    100, 255, 100, 255, 0.7)
            end
        end
        
        -- Distance ESP
        if settings.distanceESP then
            local screenPos = self:worldToScreen(pos)
            if screenPos then
                DrawText(screenPos.x, screenPos.y, 
                    string.format("%.1fm", player.distance), 
                    255, 255, 255, 255, 0.6)
            end
        end
    end
end

-- Draw Item ESP
function ESP:drawItemESP(playerPos, settings)
    for _, item in ipairs(self.entities.items) do
        local pos = item.pos
        
        if settings.boxESP then
            self:drawBox(pos, self.colors.item)
        end
        
        if settings.nameESP then
            local screenPos = self:worldToScreen(pos)
            if screenPos then
                DrawText(screenPos.x, screenPos.y - 20, item.name, 
                    table.unpack(self.colors.item), 0.7, true)
            end
        end
        
        if settings.distanceESP then
            local screenPos = self:worldToScreen(pos)
            if screenPos then
                DrawText(screenPos.x, screenPos.y - 5, 
                    string.format("%.1fm", item.distance), 
                    255, 255, 255, 255, 0.6)
            end
        end
    end
end

-- Draw Door ESP
function ESP:drawDoorESP(playerPos, settings)
    for _, door in ipairs(self.entities.doors) do
        local pos = door.pos
        local color = door.locked and {255, 100, 100, 255} or self.colors.door
        
        if settings.boxESP then
            self:drawBox(pos, color)
        end
        
        if settings.nameESP then
            local screenPos = self:worldToScreen(pos)
            if screenPos then
                local text = door.locked and "🔒 LOCKED" or "🚪 Door"
                DrawText(screenPos.x, screenPos.y - 15, text, 
                    table.unpack(color), 0.7, true)
            end
        end
    end
end

-- Draw 3D Box
function ESP:drawBox(pos, color)
    local size = 1.0
    
    -- 8 Ecken des Würfels
    local corners = {
        vector3(pos.x - size/2, pos.y - size/2, pos.z - size/2),
        vector3(pos.x + size/2, pos.y - size/2, pos.z - size/2),
        vector3(pos.x + size/2, pos.y + size/2, pos.z - size/2),
        vector3(pos.x - size/2, pos.y + size/2, pos.z - size/2),
        vector3(pos.x - size/2, pos.y - size/2, pos.z + size/2),
        vector3(pos.x + size/2, pos.y - size/2, pos.z + size/2),
        vector3(pos.x + size/2, pos.y + size/2, pos.z + size/2),
        vector3(pos.x - size/2, pos.y + size/2, pos.z + size/2)
    }
    
    -- Zeichne Kanten
    -- Unten
    self:drawLine(corners[1], corners[2], color)
    self:drawLine(corners[2], corners[3], color)
    self:drawLine(corners[3], corners[4], color)
    self:drawLine(corners[4], corners[1], color)
    
    -- Oben
    self:drawLine(corners[5], corners[6], color)
    self:drawLine(corners[6], corners[7], color)
    self:drawLine(corners[7], corners[8], color)
    self:drawLine(corners[8], corners[5], color)
    
    -- Vertikal
    self:drawLine(corners[1], corners[5], color)
    self:drawLine(corners[2], corners[6], color)
    self:drawLine(corners[3], corners[7], color)
    self:drawLine(corners[4], corners[8], color)
end

-- Draw Line in 3D
function ESP:drawLine(from, to, color)
    DrawLine(from.x, from.y, from.z, to.x, to.y, to.z, 
        color[1], color[2], color[3], color[4])
end

-- World to Screen
function ESP:worldToScreen(pos)
    local _, screenX, screenY = GetScreenCoordFromWorldCoord(pos.x, pos.y, pos.z)
    
    if screenX and screenY then
        return {x = screenX * 1920, y = screenY * 1080} -- Anpassen an Resolution
    end
    
    return nil
end

-- Helper Functions
function ESP:isImportantItem(entity)
    -- Prüfe ob Entity ein wichtiges Item ist
    -- EMF Reader, Spirit Box, Thermometer, etc.
    return math.random() < 0.05 -- Simuliert 5% Chance
end

function ESP:getItemName(entity)
    -- Item Namen basierend auf Model
    local names = {
        "EMF Reader", "Spirit Box", "Thermometer", 
        "UV Light", "Video Camera", "DOTS Projector",
        "Photo Camera", "Crucifix", "Candle"
    }
    return names[math.random(1, #names)]
end

function ESP:isDoor(entity)
    -- Prüfe ob Entity eine Tür ist
    return math.random() < 0.02
end

function ESP:isDoorLocked(entity)
    -- Prüfe ob Tür verschlossen
    return math.random() < 0.3
end

return ESP
