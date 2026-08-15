-- Modern Menu System mit Tabs
-- UI für alle Cheat-Features

local Menu = {}
Menu.__index = Menu

-- Konfiguration
local Config = {
    width = 850,
    height = 650,
    sidebarWidth = 220,
    
    colors = {
        background = {15, 15, 20, 245},
        sidebar = {20, 20, 28, 255},
        accent = {88, 101, 242, 255},
        accentHover = {108, 121, 255, 255},
        text = {255, 255, 255, 255},
        textDim = {150, 150, 160, 255},
        border = {40, 40, 50, 255},
        success = {67, 181, 129, 255},
        danger = {240, 71, 71, 255},
        warning = {250, 166, 26, 255},
        info = {100, 200, 255, 255}
    }
}

-- Tabs
local Tabs = {
    {name = "Player", icon = "👤", color = {88, 101, 242, 255}},
    {name = "ESP", icon = "👁️", color = {67, 181, 129, 255}},
    {name = "Evidence", icon = "🔍", color = {250, 166, 26, 255}},
    {name = "Ghost", icon = "👻", color = {240, 71, 71, 255}},
    {name = "Protection", icon = "🛡️", color = {100, 200, 255, 255}}
}

function Menu:new()
    local self = setmetatable({}, Menu)
    
    self.state = {
        isOpen = true,
        currentTab = "Evidence",
        position = {x = 100, y = 50},
        
        cheats = {
            player = {
                godMode = false,
                infiniteStamina = false,
                speedHack = false,
                speedMultiplier = 1.0,
                noClip = false,
                flyMode = false
            },
            esp = {
                enabled = false,
                showGhost = true,
                showPlayers = true,
                showItems = true,
                showDoors = true,
                boxESP = true,
                nameESP = true,
                distanceESP = true,
                healthESP = true,
                maxDistance = 500
            },
            ghost = {
                autoIdentify = true,
                showType = true,
                showEvidence = true,
                showHuntStatus = true,
                freezeGhost = false,
                forceHunt = false,
                preventHunt = false
            },
            protection = {
                antiCrash = true,
                antiAFK = true,
                afkMode = "smart"
            }
        }
    }
    
    print("[MENU] System initialisiert")
    return self
end

-- Main Render
function Menu:render()
    if not self.state.isOpen then return end
    
    local x, y = self.state.position.x, self.state.position.y
    
    -- Background mit Schatten
    DrawRect(x - 2, y - 2, Config.width + 4, Config.height + 4, 0, 0, 0, 120)
    DrawRect(x, y, Config.width, Config.height, table.unpack(Config.colors.background))
    
    -- Sidebar
    DrawRect(x, y, Config.sidebarWidth, Config.height, table.unpack(Config.colors.sidebar))
    
    -- Header
    self:drawHeader(x, y)
    
    -- Sidebar Tabs
    self:drawSidebar(x, y)
    
    -- Content
    self:drawContent(x + Config.sidebarWidth, y)
end

-- Header
function Menu:drawHeader(x, y)
    local headerHeight = 70
    DrawRect(x + Config.sidebarWidth, y, Config.width - Config.sidebarWidth, headerHeight, 
        table.unpack(Config.colors.border))
    
    -- Titel
    self:drawText(x + Config.sidebarWidth + 25, y + 15, "Phasmophobia Cheat Menu", 1.1, Config.colors.text, true)
    
    -- Version
    self:drawText(x + Config.sidebarWidth + 25, y + 45, "v1.0.0 | INSERT = Toggle Menu", 
        0.7, Config.colors.textDim)
end

-- Sidebar
function Menu:drawSidebar(x, y)
    local startY = y + 100
    local tabHeight = 70
    
    for i, tab in ipairs(Tabs) do
        local tabY = startY + (i - 1) * tabHeight
        local isActive = self.state.currentTab == tab.name
        
        -- Background
        if isActive then
            local bgColor = {tab.color[1] * 0.2, tab.color[2] * 0.2, tab.color[3] * 0.2, 100}
            DrawRect(x, tabY, Config.sidebarWidth, tabHeight, table.unpack(bgColor))
            DrawRect(x, tabY, 4, tabHeight, table.unpack(tab.color))
        end
        
        -- Icon & Text
        local textX = x + 20
        local textY = tabY + 15
        
        self:drawText(textX, textY, tab.icon, 1.3, Config.colors.text)
        
        local textColor = isActive and Config.colors.text or Config.colors.textDim
        self:drawText(textX + 40, textY + 5, tab.name, 0.85, textColor, true)
        
        -- Click (simuliert - in echtem System mit Mouse Input)
    end
end

-- Content
function Menu:drawContent(x, y)
    y = y + 90
    
    if self.state.currentTab == "Player" then
        self:drawPlayerTab(x, y)
    elseif self.state.currentTab == "ESP" then
        self:drawESPTab(x, y)
    elseif self.state.currentTab == "Evidence" then
        self:drawEvidenceTab(x, y)
    elseif self.state.currentTab == "Ghost" then
        self:drawGhostTab(x, y)
    elseif self.state.currentTab == "Protection" then
        self:drawProtectionTab(x, y)
    end
end

-- Player Tab
function Menu:drawPlayerTab(x, y)
    self:drawText(x + 20, y, "Player Cheats", 1.0, Config.colors.text, true)
    y = y + 40
    
    local settings = self.state.cheats.player
    
    y = self:drawCheckbox(x + 20, y, "God Mode", settings.godMode)
    y = self:drawCheckbox(x + 20, y, "Infinite Stamina", settings.infiniteStamina)
    y = self:drawCheckbox(x + 20, y, "Speed Hack", settings.speedHack)
    
    if settings.speedHack then
        y = self:drawSlider(x + 40, y, "Speed", settings.speedMultiplier, 1.0, 5.0)
    end
    
    y = self:drawCheckbox(x + 20, y, "No Clip", settings.noClip)
    y = self:drawCheckbox(x + 20, y, "Fly Mode (WASD + Space/Ctrl)", settings.flyMode)
    
    y = y + 30
    y = self:drawButton(x + 20, y, "Teleport to Waypoint", Config.colors.accent)
end

-- ESP Tab
function Menu:drawESPTab(x, y)
    self:drawText(x + 20, y, "ESP Settings", 1.0, Config.colors.text, true)
    y = y + 40
    
    local settings = self.state.cheats.esp
    
    y = self:drawCheckbox(x + 20, y, "Enable ESP", settings.enabled)
    
    if settings.enabled then
        y = y + 20
        self:drawText(x + 20, y, "Show:", 0.8, Config.colors.textDim)
        y = y + 30
        
        y = self:drawCheckbox(x + 40, y, "👻 Ghost", settings.showGhost)
        y = self:drawCheckbox(x + 40, y, "👥 Players", settings.showPlayers)
        y = self:drawCheckbox(x + 40, y, "📦 Items", settings.showItems)
        y = self:drawCheckbox(x + 40, y, "🚪 Doors", settings.showDoors)
        
        y = y + 20
        self:drawText(x + 20, y, "Options:", 0.8, Config.colors.textDim)
        y = y + 30
        
        y = self:drawCheckbox(x + 40, y, "Box ESP", settings.boxESP)
        y = self:drawCheckbox(x + 40, y, "Name ESP", settings.nameESP)
        y = self:drawCheckbox(x + 40, y, "Distance ESP", settings.distanceESP)
        y = self:drawCheckbox(x + 40, y, "Health ESP", settings.healthESP)
        
        y = y + 20
        y = self:drawSlider(x + 40, y, "Max Distance", settings.maxDistance, 100, 1000)
    end
end

-- Evidence Tab
function Menu:drawEvidenceTab(x, y)
    self:drawText(x + 20, y, "Evidence Scanner", 1.0, Config.colors.text, true)
    y = y + 40
    
    -- Auto-Identify Toggle
    y = self:drawCheckbox(x + 20, y, "Auto-Identify Ghost", 
        self.state.cheats.ghost.autoIdentify)
    
    y = y + 30
    
    -- Evidence Display
    local evidence = CheatState.evidence:getFound()
    local ghostData = CheatState.ghostIdentifier
    
    -- Evidence Box
    DrawRect(x + 20, y, 580, 200, table.unpack(Config.colors.border))
    
    self:drawText(x + 35, y + 15, "Found Evidence (" .. #evidence .. "/3)", 
        0.9, Config.colors.accent, true)
    
    local evY = y + 45
    if #evidence == 0 then
        self:drawText(x + 35, evY, "Keine Evidence gefunden...", 0.75, Config.colors.textDim)
    else
        for i, ev in ipairs(evidence) do
            local icon = ev.info.icon
            local name = ev.info.name
            self:drawText(x + 35, evY, icon .. " " .. name, 0.8, ev.info.color, true)
            evY = evY + 25
        end
    end
    
    y = y + 220
    
    -- Ghost Identification
    DrawRect(x + 20, y, 580, 180, table.unpack(Config.colors.border))
    
    self:drawText(x + 35, y + 15, "Ghost Identification", 0.9, Config.colors.warning, true)
    
    local identified = ghostData:getIdentified()
    local possible = ghostData:getPossible()
    
    if identified then
        -- Geist identifiziert!
        self:drawText(x + 35, y + 50, "✓ IDENTIFIZIERT: " .. identified.name, 
            1.0, Config.colors.success, true)
        self:drawText(x + 35, y + 80, "Info: " .. identified.description, 
            0.7, Config.colors.text)
        self:drawText(x + 35, y + 105, "Stärke: " .. identified.strength, 
            0.7, Config.colors.danger)
        self:drawText(x + 35, y + 130, "Schwäche: " .. identified.weakness, 
            0.7, Config.colors.success)
    else
        self:drawText(x + 35, y + 50, "Mögliche Geister: " .. #possible, 
            0.8, Config.colors.text)
        
        if #possible <= 5 and #possible > 0 then
            local listY = y + 80
            for i, ghost in ipairs(possible) do
                if i <= 5 then
                    self:drawText(x + 35, listY, "• " .. ghost.name, 0.7, Config.colors.textDim)
                    listY = listY + 20
                end
            end
        else
            self:drawText(x + 35, y + 80, "Sammle mehr Evidence...", 0.75, Config.colors.textDim)
        end
    end
    
    y = y + 200
    y = self:drawButton(x + 20, y, "Reset Evidence Scanner", Config.colors.danger)
end

-- Ghost Tab
function Menu:drawGhostTab(x, y)
    self:drawText(x + 20, y, "Ghost Control", 1.0, Config.colors.text, true)
    y = y + 40
    
    local settings = self.state.cheats.ghost
    
    y = self:drawCheckbox(x + 20, y, "Show Ghost Type", settings.showType)
    y = self:drawCheckbox(x + 20, y, "Show Evidence", settings.showEvidence)
    y = self:drawCheckbox(x + 20, y, "Show Hunt Status", settings.showHuntStatus)
    
    y = y + 30
    self:drawText(x + 20, y, "⚠ Ghost Control:", 0.85, Config.colors.warning, true)
    y = y + 35
    
    y = self:drawCheckbox(x + 40, y, "Freeze Ghost", settings.freezeGhost)
    y = self:drawCheckbox(x + 40, y, "Prevent Hunt", settings.preventHunt)
    
    y = y + 20
    y = self:drawButton(x + 40, y, "Force Hunt", Config.colors.danger)
end

-- Protection Tab
function Menu:drawProtectionTab(x, y)
    self:drawText(x + 20, y, "Protection Systems", 1.0, Config.colors.text, true)
    y = y + 40
    
    local settings = self.state.cheats.protection
    
    -- Anti-Crash
    y = self:drawCheckbox(x + 20, y, "Anti-Crash System", settings.antiCrash)
    
    if CheatState.antiCrash then
        local stats = CheatState.antiCrash:getStats()
        DrawRect(x + 20, y, 550, 100, table.unpack(Config.colors.border))
        self:drawText(x + 35, y + 10, "Crashes Prevented: " .. stats.crashesPrevented, 
            0.7, Config.colors.success)
        self:drawText(x + 35, y + 30, "Memory: " .. stats.memoryUsage, 0.7, Config.colors.text)
        self:drawText(x + 35, y + 50, "FPS: " .. stats.fps, 0.7, Config.colors.text)
        self:drawText(x + 35, y + 70, "Entities: " .. stats.entityCount, 0.7, Config.colors.text)
        y = y + 120
    end
    
    -- Anti-AFK
    y = self:drawCheckbox(x + 20, y, "Anti-AFK System", settings.antiAFK)
    
    if CheatState.antiAFK then
        local stats = CheatState.antiAFK:getStats()
        DrawRect(x + 20, y, 550, 80, table.unpack(Config.colors.border))
        self:drawText(x + 35, y + 10, "Mode: " .. stats.mode, 0.7, Config.colors.info)
        self:drawText(x + 35, y + 30, "Actions: " .. stats.actionsPerformed, 0.7, Config.colors.text)
        self:drawText(x + 35, y + 50, "Uptime: " .. stats.uptime .. "s", 0.7, Config.colors.text)
        y = y + 100
    end
    
    y = self:drawButton(x + 20, y, "Change AFK Mode", Config.colors.accent)
end

-- UI Components
function Menu:drawCheckbox(x, y, label, checked)
    local size = 20
    
    local color = checked and Config.colors.success or Config.colors.border
    DrawRect(x, y, size, size, table.unpack(color))
    
    if checked then
        self:drawText(x + 3, y - 2, "✓", 0.85, Config.colors.text, true)
    end
    
    self:drawText(x + 30, y + 2, label, 0.75, Config.colors.text)
    
    return y + 30
end

function Menu:drawSlider(x, y, label, value, min, max)
    local width = 300
    local height = 8
    
    self:drawText(x, y, string.format("%s: %.1f", label, value), 0.7, Config.colors.text)
    y = y + 22
    
    DrawRect(x, y, width, height, table.unpack(Config.colors.border))
    
    local fillWidth = ((value - min) / (max - min)) * width
    DrawRect(x - width/2 + fillWidth/2, y, fillWidth, height, table.unpack(Config.colors.accent))
    
    return y + 25
end

function Menu:drawButton(x, y, label, color)
    local width = 220
    local height = 35
    
    DrawRect(x + width/2, y + height/2, width, height, table.unpack(color))
    
    self:drawText(x + 10, y + 8, label, 0.75, Config.colors.text, true)
    
    return y + height + 15
end

function Menu:drawText(x, y, text, scale, color, bold)
    SetTextFont(bold and 1 or 0)
    SetTextScale(scale, scale)
    SetTextColour(color[1], color[2], color[3], color[4])
    SetTextEntry("STRING")
    AddTextComponentString(text)
    DrawText(x / 1920, y / 1080) -- Normalize to screen
end

-- Toggle Menu
function Menu:toggle()
    self.state.isOpen = not self.state.isOpen
    print(string.format("[MENU] Menu: %s", self.state.isOpen and "AN" or "AUS"))
end

return Menu
