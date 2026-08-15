-- Anti-AFK System
-- Verhindert dass der Spieler als AFK gekickt wird

local AntiAFK = {}
AntiAFK.__index = AntiAFK

function AntiAFK:new()
    local self = setmetatable({}, AntiAFK)
    
    self.enabled = true
    self.mode = "smart" -- "smart", "simple", "aggressive"
    
    -- Timing
    self.lastAction = 0
    self.actionInterval = 30000 -- 30 Sekunden
    
    -- Actions
    self.actions = {
        movement = true,
        lookAround = true,
        interact = false, -- Vorsichtig, könnte auffallen
        jump = false
    }
    
    -- Smart Mode Settings
    self.smart = {
        randomizeInterval = true,
        randomizeAction = true,
        minInterval = 25000,
        maxInterval = 45000,
        naturalMovement = true
    }
    
    -- Statistics
    self.stats = {
        actionsPerformed = 0,
        kicksPrevented = 0,
        uptime = 0,
        startTime = GetGameTimer()
    }
    
    print("[ANTI-AFK] System initialisiert")
    return self
end

-- Main Update
function AntiAFK:update()
    if not self.enabled then return end
    
    local currentTime = GetGameTimer()
    self.stats.uptime = math.floor((currentTime - self.stats.startTime) / 1000)
    
    -- Prüfe ob Action nötig
    if currentTime - self.lastAction >= self:getNextInterval() then
        self:performAction()
        self.lastAction = currentTime
    end
end

-- Get Next Interval (mit Randomisierung für Smart Mode)
function AntiAFK:getNextInterval()
    if self.mode == "smart" and self.smart.randomizeInterval then
        return math.random(self.smart.minInterval, self.smart.maxInterval)
    end
    return self.actionInterval
end

-- Perform Anti-AFK Action
function AntiAFK:performAction()
    local player = PlayerPedId()
    
    if not DoesEntityExist(player) then return end
    
    local actionType = self:selectAction()
    
    if self.mode == "smart" then
        self:performSmartAction(player, actionType)
    else
        self:performSimpleAction(player, actionType)
    end
    
    self.stats.actionsPerformed = self.stats.actionsPerformed + 1
    
    if self.stats.actionsPerformed % 10 == 0 then
        print(string.format("[ANTI-AFK] %d Actions durchgeführt, Uptime: %ds", 
            self.stats.actionsPerformed, 
            self.stats.uptime
        ))
    end
end

-- Select Action Type
function AntiAFK:selectAction()
    local availableActions = {}
    
    if self.actions.movement then table.insert(availableActions, "movement") end
    if self.actions.lookAround then table.insert(availableActions, "lookAround") end
    if self.actions.interact then table.insert(availableActions, "interact") end
    if self.actions.jump then table.insert(availableActions, "jump") end
    
    if #availableActions == 0 then
        return "movement" -- Fallback
    end
    
    if self.mode == "smart" and self.smart.randomizeAction then
        return availableActions[math.random(1, #availableActions)]
    end
    
    return availableActions[1]
end

-- Simple Action (offensichtlich)
function AntiAFK:performSimpleAction(player, actionType)
    if actionType == "movement" then
        -- Einfache Vor-/Zurück Bewegung
        TaskGoStraightToCoord(player, 0, 0, 0, 1.0, 100, 0.0, 0.0)
        Wait(100)
        ClearPedTasks(player)
        
    elseif actionType == "lookAround" then
        -- Einfaches Kopf drehen
        local currentHeading = GetEntityHeading(player)
        SetEntityHeading(player, currentHeading + 45)
        Wait(100)
        SetEntityHeading(player, currentHeading)
        
    elseif actionType == "jump" then
        TaskJump(player, false, false, false)
        
    elseif actionType == "interact" then
        -- Simuliere Interact-Taste
        TaskStartScenarioInPlace(player, "WORLD_HUMAN_STAND_MOBILE", 0, false)
        Wait(100)
        ClearPedTasks(player)
    end
end

-- Smart Action (natürlicher, weniger auffällig)
function AntiAFK:performSmartAction(player, actionType)
    if actionType == "movement" then
        self:smartMovement(player)
        
    elseif actionType == "lookAround" then
        self:smartLookAround(player)
        
    elseif actionType == "jump" then
        -- Nur springen wenn es natürlich aussieht
        if math.random() < 0.3 then
            TaskJump(player, false, false, false)
        end
        
    elseif actionType == "interact" then
        self:smartInteract(player)
    end
end

-- Smart Movement (natürliche Bewegung)
function AntiAFK:smartMovement(player)
    local pos = GetEntityCoords(player)
    
    -- Zufällige kleine Bewegung
    local angle = math.random() * math.pi * 2
    local distance = math.random(1, 3)
    
    local targetX = pos.x + math.cos(angle) * distance
    local targetY = pos.y + math.sin(angle) * distance
    local targetZ = pos.z
    
    -- Natürliche Gehgeschwindigkeit
    TaskGoToCoordAnyMeans(player, targetX, targetY, targetZ, 1.0, 0, false, 786603, 0.0)
    
    -- Lasse Bewegung für kurze Zeit laufen
    Wait(math.random(500, 1500))
    ClearPedTasks(player)
end

-- Smart Look Around (natürliches Umschauen)
function AntiAFK:smartLookAround(player)
    local currentHeading = GetEntityHeading(player)
    
    -- Sanfte Rotation
    local rotationAmount = math.random(-90, 90)
    local steps = 10
    
    for i = 1, steps do
        local newHeading = currentHeading + (rotationAmount / steps) * i
        SetEntityHeading(player, newHeading)
        Wait(50)
    end
    
    -- Zurück zur Original-Richtung
    Wait(math.random(500, 1000))
    for i = steps, 1, -1 do
        local newHeading = currentHeading + (rotationAmount / steps) * i
        SetEntityHeading(player, newHeading)
        Wait(50)
    end
end

-- Smart Interact
function AntiAFK:smartInteract(player)
    -- Nur wenn in der Nähe von interaktiven Objekten
    local pos = GetEntityCoords(player)
    local objects = GetGamePool('CObject')
    
    for _, obj in ipairs(objects) do
        if DoesEntityExist(obj) then
            local objPos = GetEntityCoords(obj)
            local distance = #(pos - objPos)
            
            if distance < 2.0 then
                -- Schaue Objekt an
                TaskTurnPedToFaceEntity(player, obj, 1000)
                Wait(1000)
                return
            end
        end
    end
end

-- Mode Setters
function AntiAFK:setMode(mode)
    if mode == "smart" or mode == "simple" or mode == "aggressive" then
        self.mode = mode
        print(string.format("[ANTI-AFK] Mode geändert zu: %s", mode))
        
        if mode == "aggressive" then
            self.actionInterval = 15000 -- Alle 15 Sekunden
        elseif mode == "simple" then
            self.actionInterval = 30000
        else -- smart
            self.actionInterval = 35000
        end
    end
end

-- Toggle Actions
function AntiAFK:toggleAction(action, state)
    if self.actions[action] ~= nil then
        self.actions[action] = state
        print(string.format("[ANTI-AFK] Action '%s': %s", action, state and "AN" or "AUS"))
    end
end

-- Statistics
function AntiAFK:getStats()
    return {
        enabled = self.enabled,
        mode = self.mode,
        actionsPerformed = self.stats.actionsPerformed,
        uptime = self.stats.uptime,
        nextAction = math.floor((self:getNextInterval() - (GetGameTimer() - self.lastAction)) / 1000)
    }
end

-- Toggle
function AntiAFK:toggle()
    self.enabled = not self.enabled
    print(string.format("[ANTI-AFK] System: %s", self.enabled and "AN" or "AUS"))
end

function AntiAFK:enable()
    self.enabled = true
    self.lastAction = GetGameTimer()
    print("[ANTI-AFK] System aktiviert")
end

function AntiAFK:disable()
    self.enabled = false
    print("[ANTI-AFK] System deaktiviert")
end

return AntiAFK
