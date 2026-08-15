-- Advanced Ghost Tracker
-- Tracked Ghost Position, Bewegung, Hunt Status und mehr

local GhostTracker = {}
GhostTracker.__index = GhostTracker

function GhostTracker:new()
    local self = setmetatable({}, GhostTracker)
    
    self.ghostData = {
        position = nil,
        lastPosition = nil,
        velocity = vector3(0, 0, 0),
        heading = 0,
        
        -- Status
        isHunting = false,
        huntStartTime = 0,
        huntDuration = 0,
        
        -- Activity
        lastActivity = 0,
        activityLevel = 0, -- 0-100
        activityHistory = {},
        
        -- Room
        currentRoom = "Unknown",
        favoriteRoom = "Unknown",
        roomHistory = {},
        
        -- Interactions
        lastInteraction = nil,
        interactionCount = 0,
        interactionTypes = {}
    }
    
    self.huntPrediction = {
        nextHuntProbability = 0,
        safetyLevel = 100, -- 0-100
        huntCooldown = 0,
        lastHuntTime = 0
    }
    
    self.tracking = {
        enabled = true,
        updateInterval = 100, -- ms
        lastUpdate = 0,
        trackingHistory = {}
    }
    
    -- Hunt Warning System
    self.huntWarning = {
        enabled = true,
        warningDistance = 20.0,
        dangerDistance = 10.0,
        soundEnabled = true,
        visualEnabled = true
    }
    
    print("[GHOST TRACKER] System initialisiert")
    return self
end

-- Main Update
function GhostTracker:update()
    if not self.tracking.enabled then return end
    
    local currentTime = GetGameTimer()
    if currentTime - self.tracking.lastUpdate < self.tracking.updateInterval then
        return
    end
    
    self.tracking.lastUpdate = currentTime
    
    -- Update Ghost Position
    self:updateGhostPosition()
    
    -- Update Hunt Status
    self:updateHuntStatus()
    
    -- Update Activity Level
    self:updateActivityLevel()
    
    -- Update Room Tracking
    self:updateRoomTracking()
    
    -- Hunt Prediction
    self:updateHuntPrediction()
    
    -- Hunt Warnings
    if self.ghostData.isHunting then
        self:checkHuntWarnings()
    end
end

-- Update Ghost Position
function GhostTracker:updateGhostPosition()
    -- In echtem Spiel: Finde Ghost Entity
    -- Hier simuliert
    
    local ghostEntity = self:findGhostEntity()
    
    if ghostEntity and DoesEntityExist(ghostEntity) then
        local newPos = GetEntityCoords(ghostEntity)
        
        -- Berechne Velocity
        if self.ghostData.position then
            local timeDelta = (GetGameTimer() - self.tracking.lastUpdate) / 1000
            self.ghostData.velocity = (newPos - self.ghostData.position) / timeDelta
        end
        
        self.ghostData.lastPosition = self.ghostData.position
        self.ghostData.position = newPos
        self.ghostData.heading = GetEntityHeading(ghostEntity)
        
        -- Track History
        table.insert(self.tracking.trackingHistory, {
            position = newPos,
            timestamp = GetGameTimer()
        })
        
        -- Limit History
        if #self.tracking.trackingHistory > 100 then
            table.remove(self.tracking.trackingHistory, 1)
        end
    end
end

-- Find Ghost Entity
function GhostTracker:findGhostEntity()
    -- Suche nach Ghost Entity
    -- In Phasmophobia ist der Ghost schwer zu finden
    -- Nutze verschiedene Methoden
    
    local peds = GetGamePool('CPed')
    
    for _, ped in ipairs(peds) do
        if DoesEntityExist(ped) then
            -- Prüfe auf Ghost-Eigenschaften
            if self:isGhostEntity(ped) then
                return ped
            end
        end
    end
    
    return nil
end

-- Is Ghost Entity
function GhostTracker:isGhostEntity(entity)
    -- Ghost Detection Logic
    -- Ghosts haben spezielle Eigenschaften:
    -- - Keine normale AI
    -- - Spezielle Models
    -- - Ungewöhnliche Bewegung
    
    if not DoesEntityExist(entity) then return false end
    if entity == PlayerPedId() then return false end
    if IsPedAPlayer(entity) then return false end
    
    -- Weitere Ghost-spezifische Checks
    local model = GetEntityModel(entity)
    local alpha = GetEntityAlpha(entity)
    
    -- Ghosts sind oft teilweise transparent
    if alpha < 255 and alpha > 0 then
        return true
    end
    
    -- Ghost Models (Platzhalter - echte Hashes müssen ermittelt werden)
    local ghostModels = {
        0x12345678, -- Ghost Model 1
        0x87654321  -- Ghost Model 2
    }
    
    for _, ghostModel in ipairs(ghostModels) do
        if model == ghostModel then
            return true
        end
    end
    
    return false
end

-- Update Hunt Status
function GhostTracker:updateHuntStatus()
    local wasHunting = self.ghostData.isHunting
    
    -- Hunt Detection
    -- In Phasmophobia: Lights flicker, Electronics off, etc.
    self.ghostData.isHunting = self:detectHunt()
    
    if self.ghostData.isHunting and not wasHunting then
        -- Hunt Started
        self.ghostData.huntStartTime = GetGameTimer()
        self.huntPrediction.lastHuntTime = GetGameTimer()
        
        print("[GHOST TRACKER] ⚠ HUNT STARTED!")
        PlaySoundFrontend(-1, "LOSER", "HUD_AWARDS", true)
        
    elseif not self.ghostData.isHunting and wasHunting then
        -- Hunt Ended
        self.ghostData.huntDuration = GetGameTimer() - self.ghostData.huntStartTime
        
        print(string.format("[GHOST TRACKER] ✓ Hunt ended (Duration: %.1fs)", 
            self.ghostData.huntDuration / 1000))
    end
end

-- Detect Hunt
function GhostTracker:detectHunt()
    -- Hunt Detection Methods:
    
    -- 1. Lights Flickering
    local lightsFlickering = self:areLightsFlickering()
    
    -- 2. Electronics Off
    local electronicsOff = self:areElectronicsOff()
    
    -- 3. Ghost Speed Increase
    local ghostSpeedIncrease = false
    if self.ghostData.velocity then
        local speed = #self.ghostData.velocity
        ghostSpeedIncrease = speed > 5.0 -- Threshold
    end
    
    -- 4. Hunt Sound/Music
    local huntMusic = self:isHuntMusicPlaying()
    
    -- Kombiniere Indikatoren
    local huntIndicators = 0
    if lightsFlickering then huntIndicators = huntIndicators + 1 end
    if electronicsOff then huntIndicators = huntIndicators + 1 end
    if ghostSpeedIncrease then huntIndicators = huntIndicators + 1 end
    if huntMusic then huntIndicators = huntIndicators + 1 end
    
    return huntIndicators >= 2
end

-- Detection Helper Functions
function GhostTracker:areLightsFlickering()
    -- Simuliert - in echtem Spiel: Prüfe Light States
    return math.random() < 0.01
end

function GhostTracker:areElectronicsOff()
    -- Simuliert - in echtem Spiel: Prüfe Electronics
    return math.random() < 0.01
end

function GhostTracker:isHuntMusicPlaying()
    -- Simuliert - in echtem Spiel: Prüfe Audio
    return math.random() < 0.01
end

-- Update Activity Level
function GhostTracker:updateActivityLevel()
    -- Activity basierend auf:
    -- - Interaktionen
    -- - Bewegung
    -- - Sounds
    -- - Events
    
    local currentTime = GetGameTimer()
    local timeSinceActivity = currentTime - self.ghostData.lastActivity
    
    -- Decay over time
    if timeSinceActivity > 5000 then -- 5 Sekunden
        self.ghostData.activityLevel = math.max(0, self.ghostData.activityLevel - 1)
    end
    
    -- Track history
    table.insert(self.ghostData.activityHistory, {
        level = self.ghostData.activityLevel,
        timestamp = currentTime
    })
    
    if #self.ghostData.activityHistory > 60 then
        table.remove(self.ghostData.activityHistory, 1)
    end
end

-- Register Interaction
function GhostTracker:registerInteraction(interactionType, position)
    self.ghostData.lastInteraction = {
        type = interactionType,
        position = position,
        timestamp = GetGameTimer()
    }
    
    self.ghostData.interactionCount = self.ghostData.interactionCount + 1
    self.ghostData.activityLevel = math.min(100, self.ghostData.activityLevel + 10)
    self.ghostData.lastActivity = GetGameTimer()
    
    -- Track interaction types
    if not self.ghostData.interactionTypes[interactionType] then
        self.ghostData.interactionTypes[interactionType] = 0
    end
    self.ghostData.interactionTypes[interactionType] = 
        self.ghostData.interactionTypes[interactionType] + 1
    
    print(string.format("[GHOST TRACKER] Interaction: %s (Activity: %d%%)", 
        interactionType, self.ghostData.activityLevel))
end

-- Update Room Tracking
function GhostTracker:updateRoomTracking()
    if not self.ghostData.position then return end
    
    local currentRoom = self:determineRoom(self.ghostData.position)
    
    if currentRoom ~= self.ghostData.currentRoom then
        self.ghostData.currentRoom = currentRoom
        
        -- Update Room History
        table.insert(self.ghostData.roomHistory, {
            room = currentRoom,
            timestamp = GetGameTimer()
        })
        
        -- Update Favorite Room
        self:updateFavoriteRoom()
    end
end

-- Determine Room
function GhostTracker:determineRoom(position)
    -- In echtem Spiel: Nutze Map Data / Zones
    -- Hier simuliert mit Namen
    local rooms = {
        "Living Room", "Kitchen", "Bedroom", "Bathroom",
        "Hallway", "Basement", "Attic", "Garage"
    }
    
    return rooms[math.random(1, #rooms)]
end

-- Update Favorite Room (Ghost Room)
function GhostTracker:updateFavoriteRoom()
    -- Zähle Aufenthalte pro Raum
    local roomCounts = {}
    
    for _, entry in ipairs(self.ghostData.roomHistory) do
        if not roomCounts[entry.room] then
            roomCounts[entry.room] = 0
        end
        roomCounts[entry.room] = roomCounts[entry.room] + 1
    end
    
    -- Finde häufigsten Raum
    local maxCount = 0
    local favoriteRoom = "Unknown"
    
    for room, count in pairs(roomCounts) do
        if count > maxCount then
            maxCount = count
            favoriteRoom = room
        end
    end
    
    if favoriteRoom ~= self.ghostData.favoriteRoom then
        self.ghostData.favoriteRoom = favoriteRoom
        print(string.format("[GHOST TRACKER] Ghost Room identified: %s", favoriteRoom))
    end
end

-- Update Hunt Prediction
function GhostTracker:updateHuntPrediction()
    local currentTime = GetGameTimer()
    
    -- Hunt Cooldown
    if self.huntPrediction.lastHuntTime > 0 then
        local timeSinceHunt = currentTime - self.huntPrediction.lastHuntTime
        self.huntPrediction.huntCooldown = math.max(0, 25000 - timeSinceHunt) -- 25s Cooldown
    end
    
    -- Calculate Next Hunt Probability
    local probability = 0
    
    -- Faktoren:
    -- 1. Zeit seit letztem Hunt
    if self.huntPrediction.huntCooldown == 0 then
        probability = probability + 30
    end
    
    -- 2. Activity Level
    probability = probability + (self.ghostData.activityLevel * 0.5)
    
    -- 3. Sanity Level (simuliert)
    local sanity = 50 -- Platzhalter
    probability = probability + (100 - sanity) * 0.3
    
    self.huntPrediction.nextHuntProbability = math.min(100, probability)
    
    -- Safety Level (invers)
    self.huntPrediction.safetyLevel = 100 - self.huntPrediction.nextHuntProbability
end

-- Hunt Warnings
function GhostTracker:checkHuntWarnings()
    if not self.huntWarning.enabled then return end
    if not self.ghostData.position then return end
    
    local player = PlayerPedId()
    local playerPos = GetEntityCoords(player)
    local distance = #(self.ghostData.position - playerPos)
    
    -- Danger Level
    if distance < self.huntWarning.dangerDistance then
        -- Critical Danger
        if self.huntWarning.visualEnabled then
            self:drawHuntWarning("DANGER", {255, 0, 0, 255})
        end
        if self.huntWarning.soundEnabled then
            PlaySoundFrontend(-1, "CHECKPOINT_MISSED", "HUD_MINI_GAME_SOUNDSET", false)
        end
        
    elseif distance < self.huntWarning.warningDistance then
        -- Warning
        if self.huntWarning.visualEnabled then
            self:drawHuntWarning("WARNING", {255, 165, 0, 255})
        end
    end
end

-- Draw Hunt Warning
function GhostTracker:drawHuntWarning(text, color)
    -- Screen Flash
    DrawRect(0.5, 0.5, 1.0, 1.0, color[1], color[2], color[3], 30)
    
    -- Warning Text
    SetTextFont(1)
    SetTextScale(1.5, 1.5)
    SetTextColour(color[1], color[2], color[3], 255)
    SetTextEntry("STRING")
    AddTextComponentString(text)
    DrawText(0.45, 0.45)
end

-- Getters
function GhostTracker:getGhostPosition()
    return self.ghostData.position
end

function GhostTracker:isGhostHunting()
    return self.ghostData.isHunting
end

function GhostTracker:getGhostRoom()
    return self.ghostData.favoriteRoom
end

function GhostTracker:getActivityLevel()
    return self.ghostData.activityLevel
end

function GhostTracker:getHuntPrediction()
    return self.huntPrediction
end

function GhostTracker:getSafetyLevel()
    return self.huntPrediction.safetyLevel
end

-- Display Info
function GhostTracker:displayInfo(x, y)
    local textY = y
    
    -- Position
    if self.ghostData.position then
        local pos = self.ghostData.position
        DrawText(x, textY, string.format("Ghost Position: %.1f, %.1f, %.1f", pos.x, pos.y, pos.z))
        textY = textY + 20
    end
    
    -- Hunt Status
    local huntText = self.ghostData.isHunting and "🔴 HUNTING" or "✓ Passive"
    local huntColor = self.ghostData.isHunting and {255, 0, 0, 255} or {0, 255, 0, 255}
    DrawText(x, textY, "Hunt: " .. huntText)
    textY = textY + 20
    
    -- Room
    DrawText(x, textY, "Ghost Room: " .. self.ghostData.favoriteRoom)
    textY = textY + 20
    
    -- Activity
    DrawText(x, textY, string.format("Activity: %d%%", self.ghostData.activityLevel))
    textY = textY + 20
    
    -- Hunt Prediction
    DrawText(x, textY, string.format("Hunt Probability: %d%%", 
        math.floor(self.huntPrediction.nextHuntProbability)))
    textY = textY + 20
    
    -- Safety
    local safetyColor = self.huntPrediction.safetyLevel > 70 and {0, 255, 0, 255} or 
                        self.huntPrediction.safetyLevel > 30 and {255, 165, 0, 255} or 
                        {255, 0, 0, 255}
    DrawText(x, textY, string.format("Safety Level: %d%%", 
        math.floor(self.huntPrediction.safetyLevel)))
end

return GhostTracker
