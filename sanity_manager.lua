-- Sanity Manager
-- Kontrolle und Monitoring von Sanity

local SanityManager = {}
SanityManager.__index = SanityManager

function SanityManager:new()
    local self = setmetatable({}, SanityManager)
    
    self.sanity = {
        current = 100,
        max = 100,
        drainRate = 0,
        
        -- Für alle Spieler
        players = {}
    }
    
    self.settings = {
        freezeSanity = false,
        infiniteSanity = false,
        customSanity = false,
        customValue = 100,
        
        showMonitor = true,
        warnOnLow = true,
        warningThreshold = 30
    }
    
    self.effects = {
        -- Sanity-based effects
        canHunt = true,
        huntProbability = 0,
        ghostActivity = 0
    }
    
    self.history = {}
    
    print("[SANITY MANAGER] System initialisiert")
    return self
end

-- Update
function SanityManager:update()
    -- Update Player Sanity
    self:updatePlayerSanity()
    
    -- Apply Settings
    if self.settings.freezeSanity then
        self:freezeSanity()
    end
    
    if self.settings.infiniteSanity then
        self:setSanity(100)
    end
    
    if self.settings.customSanity then
        self:setSanity(self.settings.customValue)
    end
    
    -- Calculate Effects
    self:calculateEffects()
    
    -- Low Sanity Warning
    if self.settings.warnOnLow and self.sanity.current <= self.settings.warningThreshold then
        self:showLowSanityWarning()
    end
    
    -- Track History
    self:trackHistory()
end

-- Update Player Sanity
function SanityManager:updatePlayerSanity()
    -- In echtem Spiel: Lese Sanity aus Memory/Game State
    -- Hier simuliert mit Random Drain
    
    if not self.settings.freezeSanity and not self.settings.infiniteSanity then
        -- Simuliere Sanity Drain
        local drain = math.random(0, 100) < 5 and -1 or 0 -- 5% Chance für -1
        self.sanity.current = math.max(0, math.min(100, self.sanity.current + drain))
    end
    
    -- Update für alle Spieler
    local players = GetActivePlayers()
    for _, playerId in ipairs(players) do
        if not self.sanity.players[playerId] then
            self.sanity.players[playerId] = {
                sanity = 100,
                name = GetPlayerName(playerId)
            }
        end
        
        -- Update (simuliert)
        if not self.settings.freezeSanity then
            local playerData = self.sanity.players[playerId]
            local drain = math.random(0, 100) < 3 and -1 or 0
            playerData.sanity = math.max(0, math.min(100, playerData.sanity + drain))
        end
    end
end

-- Set Sanity
function SanityManager:setSanity(value)
    self.sanity.current = math.max(0, math.min(100, value))
end

-- Freeze Sanity
function SanityManager:freezeSanity()
    -- Verhindere Sanity Änderungen
    -- In echtem Spiel: Hook Sanity Drain Functions
end

-- Get Sanity
function SanityManager:getSanity()
    return self.sanity.current
end

-- Get Sanity Color
function SanityManager:getSanityColor()
    local sanity = self.sanity.current
    
    if sanity > 70 then
        return {0, 255, 0, 255} -- Grün
    elseif sanity > 30 then
        return {255, 165, 0, 255} -- Orange
    else
        return {255, 0, 0, 255} -- Rot
    end
end

-- Calculate Effects
function SanityManager:calculateEffects()
    local sanity = self.sanity.current
    
    -- Hunt Probability steigt bei niedriger Sanity
    self.effects.huntProbability = math.floor((100 - sanity) * 0.8)
    
    -- Ghost Activity steigt
    self.effects.ghostActivity = math.floor((100 - sanity) * 0.6)
    
    -- Can Hunt Threshold
    self.effects.canHunt = sanity < 50 -- Meiste Geister unter 50%
end

-- Track History
function SanityManager:trackHistory()
    table.insert(self.history, {
        sanity = self.sanity.current,
        timestamp = GetGameTimer()
    })
    
    -- Limit History
    if #self.history > 300 then -- 5 Minuten bei 1 update/Sekunde
        table.remove(self.history, 1)
    end
end

-- Show Low Sanity Warning
function SanityManager:showLowSanityWarning()
    -- Visual Warning
    local alpha = math.floor(math.sin(GetGameTimer() / 200) * 30) + 50
    DrawRect(0.5, 0.5, 1.0, 1.0, 255, 0, 0, alpha)
    
    -- Text Warning
    SetTextFont(1)
    SetTextScale(0.6, 0.6)
    SetTextColour(255, 0, 0, 255)
    SetTextEntry("STRING")
    AddTextComponentString("⚠ LOW SANITY ⚠")
    DrawText(0.45, 0.05)
end

-- Draw Monitor
function SanityManager:drawMonitor(x, y)
    if not self.settings.showMonitor then return end
    
    local textY = y
    
    -- Sanity Bar Background
    local barWidth = 0.2
    local barHeight = 0.03
    DrawRect(x, textY, barWidth, barHeight, 40, 40, 40, 200)
    
    -- Sanity Bar Fill
    local fillWidth = barWidth * (self.sanity.current / 100)
    local color = self:getSanityColor()
    DrawRect(x - (barWidth - fillWidth) / 2, textY, fillWidth, barHeight, 
        color[1], color[2], color[3], 255)
    
    -- Sanity Text
    SetTextFont(1)
    SetTextScale(0.4, 0.4)
    SetTextColour(255, 255, 255, 255)
    SetTextEntry("STRING")
    AddTextComponentString(string.format("Sanity: %d%%", math.floor(self.sanity.current)))
    DrawText(x - 0.05, textY - 0.01)
    
    textY = textY + 0.05
    
    -- Effects Info
    SetTextScale(0.3, 0.3)
    SetTextColour(200, 200, 200, 255)
    SetTextEntry("STRING")
    AddTextComponentString(string.format("Hunt Chance: %d%% | Activity: %d%%", 
        self.effects.huntProbability,
        self.effects.ghostActivity
    ))
    DrawText(x - 0.08, textY)
    
    textY = textY + 0.03
    
    -- All Players Sanity
    SetTextEntry("STRING")
    AddTextComponentString("Team Sanity:")
    DrawText(x - 0.08, textY)
    textY = textY + 0.025
    
    for playerId, data in pairs(self.sanity.players) do
        local playerColor = data.sanity > 50 and {0, 255, 0, 255} or {255, 165, 0, 255}
        if data.sanity < 30 then playerColor = {255, 0, 0, 255} end
        
        SetTextColour(playerColor[1], playerColor[2], playerColor[3], playerColor[4])
        SetTextEntry("STRING")
        AddTextComponentString(string.format("  %s: %d%%", data.name, math.floor(data.sanity)))
        DrawText(x - 0.08, textY)
        textY = textY + 0.02
    end
end

-- Draw Graph (Optional)
function SanityManager:drawGraph(x, y, width, height)
    if #self.history < 2 then return end
    
    -- Background
    DrawRect(x, y, width, height, 20, 20, 20, 200)
    
    -- Plot History
    local stepX = width / #self.history
    
    for i = 1, #self.history - 1 do
        local point1 = self.history[i]
        local point2 = self.history[i + 1]
        
        local x1 = x - width/2 + (i - 1) * stepX
        local y1 = y + height/2 - (point1.sanity / 100) * height
        
        local x2 = x - width/2 + i * stepX
        local y2 = y + height/2 - (point2.sanity / 100) * height
        
        -- Draw Line (approximiert als kleine Rect)
        local color = self:getSanityColor()
        DrawRect((x1 + x2) / 2, (y1 + y2) / 2, 0.002, 0.01, 
            color[1], color[2], color[3], 255)
    end
end

-- Restore Full Sanity
function SanityManager:restoreFullSanity()
    self:setSanity(100)
    print("[SANITY MANAGER] ✓ Sanity restored to 100%")
    PlaySoundFrontend(-1, "CHECKPOINT_PERFECT", "HUD_MINI_GAME_SOUNDSET", true)
end

-- Drain Sanity (für Testing)
function SanityManager:drainSanity(amount)
    self:setSanity(self.sanity.current - amount)
    print(string.format("[SANITY MANAGER] Drained %d sanity (now: %d%%)", 
        amount, math.floor(self.sanity.current)))
end

-- Set Custom Sanity
function SanityManager:setCustomSanity(value)
    self.settings.customValue = math.max(0, math.min(100, value))
    if self.settings.customSanity then
        self:setSanity(self.settings.customValue)
    end
end

-- Get Effects
function SanityManager:getEffects()
    return self.effects
end

-- Get All Players Sanity
function SanityManager:getAllPlayersSanity()
    return self.sanity.players
end

-- Reset
function SanityManager:reset()
    self.sanity.current = 100
    self.sanity.players = {}
    self.history = {}
    print("[SANITY MANAGER] Reset")
end

return SanityManager
