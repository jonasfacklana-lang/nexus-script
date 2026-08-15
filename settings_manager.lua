-- Settings Manager
-- Save/Load Configuration, Profiles

local SettingsManager = {}
SettingsManager.__index = SettingsManager

function SettingsManager:new()
    local self = setmetatable({}, SettingsManager)
    
    self.currentProfile = "default"
    self.profiles = {
        default = self:getDefaultSettings()
    }
    
    self.settingsFile = "cheat_settings.json"
    
    print("[SETTINGS MANAGER] System initialisiert")
    return self
end

-- Get Default Settings
function SettingsManager:getDefaultSettings()
    return {
        -- Player
        player = {
            godMode = false,
            infiniteStamina = false,
            speedHack = false,
            speedMultiplier = 1.0,
            noClip = false,
            flyMode = false
        },
        
        -- ESP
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
        
        -- Evidence
        evidence = {
            autoIdentify = true,
            scanInterval = 500,
            scanRadius = 50.0,
            audioFeedback = true
        },
        
        -- Ghost
        ghost = {
            showType = true,
            showEvidence = true,
            showHuntStatus = true,
            freezeGhost = false,
            forceHunt = false,
            preventHunt = false,
            trackGhost = true,
            huntWarnings = true
        },
        
        -- Protection
        protection = {
            antiCrash = true,
            antiAFK = true,
            afkMode = "smart"
        },
        
        -- Sanity
        sanity = {
            freezeSanity = false,
            infiniteSanity = false,
            customSanity = false,
            customValue = 100,
            showMonitor = true,
            warnOnLow = true
        },
        
        -- Items
        items = {
            autoPickup = false,
            infiniteItems = false,
            itemESP = true,
            autoPickupRadius = 3.0
        },
        
        -- Mission
        mission = {
            autoComplete = false,
            instantComplete = false,
            showTracker = true,
            completeDelay = 1000
        },
        
        -- UI
        ui = {
            menuPosition = {x = 100, y = 50},
            currentTab = "Evidence",
            theme = "dark"
        },
        
        -- Hotkeys
        hotkeys = {
            toggleMenu = 0x2D, -- INSERT
            toggleESP = 0x00,
            toggleGodMode = 0x00,
            toggleFly = 0x00
        }
    }
end

-- Save Settings
function SettingsManager:saveSettings()
    local success, err = pcall(function()
        local json = json.encode(self.profiles)
        
        -- Save to file
        SaveResourceFile(GetCurrentResourceName(), self.settingsFile, json, -1)
        
        print("[SETTINGS MANAGER] ✓ Settings saved")
        return true
    end)
    
    if not success then
        print("[SETTINGS MANAGER] ✗ Failed to save settings: " .. tostring(err))
        return false
    end
    
    return true
end

-- Load Settings
function SettingsManager:loadSettings()
    local success, err = pcall(function()
        local data = LoadResourceFile(GetCurrentResourceName(), self.settingsFile)
        
        if data then
            self.profiles = json.decode(data)
            print("[SETTINGS MANAGER] ✓ Settings loaded")
            return true
        else
            print("[SETTINGS MANAGER] No saved settings found, using defaults")
            return false
        end
    end)
    
    if not success then
        print("[SETTINGS MANAGER] ✗ Failed to load settings: " .. tostring(err))
        return false
    end
    
    return true
end

-- Get Current Settings
function SettingsManager:getCurrentSettings()
    return self.profiles[self.currentProfile]
end

-- Update Setting
function SettingsManager:updateSetting(category, key, value)
    local settings = self:getCurrentSettings()
    
    if settings[category] and settings[category][key] ~= nil then
        settings[category][key] = value
        print(string.format("[SETTINGS MANAGER] Updated %s.%s = %s", 
            category, key, tostring(value)))
        return true
    end
    
    print(string.format("[SETTINGS MANAGER] Unknown setting: %s.%s", category, key))
    return false
end

-- Get Setting
function SettingsManager:getSetting(category, key)
    local settings = self:getCurrentSettings()
    
    if settings[category] then
        return settings[category][key]
    end
    
    return nil
end

-- Create Profile
function SettingsManager:createProfile(name)
    if self.profiles[name] then
        print("[SETTINGS MANAGER] Profile already exists: " .. name)
        return false
    end
    
    self.profiles[name] = self:getDefaultSettings()
    print("[SETTINGS MANAGER] ✓ Profile created: " .. name)
    return true
end

-- Delete Profile
function SettingsManager:deleteProfile(name)
    if name == "default" then
        print("[SETTINGS MANAGER] Cannot delete default profile")
        return false
    end
    
    if not self.profiles[name] then
        print("[SETTINGS MANAGER] Profile not found: " .. name)
        return false
    end
    
    self.profiles[name] = nil
    
    if self.currentProfile == name then
        self.currentProfile = "default"
    end
    
    print("[SETTINGS MANAGER] ✓ Profile deleted: " .. name)
    return true
end

-- Switch Profile
function SettingsManager:switchProfile(name)
    if not self.profiles[name] then
        print("[SETTINGS MANAGER] Profile not found: " .. name)
        return false
    end
    
    self.currentProfile = name
    print("[SETTINGS MANAGER] ✓ Switched to profile: " .. name)
    return true
end

-- Get All Profiles
function SettingsManager:getAllProfiles()
    local profiles = {}
    for name, _ in pairs(self.profiles) do
        table.insert(profiles, name)
    end
    return profiles
end

-- Reset to Defaults
function SettingsManager:resetToDefaults()
    self.profiles[self.currentProfile] = self:getDefaultSettings()
    print("[SETTINGS MANAGER] ✓ Reset to defaults")
end

-- Export Profile
function SettingsManager:exportProfile(name)
    local profile = self.profiles[name]
    if not profile then
        print("[SETTINGS MANAGER] Profile not found: " .. name)
        return nil
    end
    
    local json = json.encode(profile)
    return json
end

-- Import Profile
function SettingsManager:importProfile(name, jsonData)
    local success, profile = pcall(function()
        return json.decode(jsonData)
    end)
    
    if not success then
        print("[SETTINGS MANAGER] Failed to import profile")
        return false
    end
    
    self.profiles[name] = profile
    print("[SETTINGS MANAGER] ✓ Profile imported: " .. name)
    return true
end

-- Apply Settings to System
function SettingsManager:applyToSystem()
    local settings = self:getCurrentSettings()
    
    -- Apply zu allen Systemen
    if _G.CheatState then
        -- Player
        if _G.CheatState.menu then
            _G.CheatState.menu.state.cheats.player = settings.player
            _G.CheatState.menu.state.cheats.esp = settings.esp
            _G.CheatState.menu.state.cheats.ghost = settings.ghost
            _G.CheatState.menu.state.cheats.protection = settings.protection
        end
        
        -- Evidence
        if _G.CheatState.evidence then
            _G.CheatState.evidence.scanInterval = settings.evidence.scanInterval
            _G.CheatState.evidence.scanRadius = settings.evidence.scanRadius
        end
        
        -- Item Manager
        if _G.CheatState.itemManager then
            _G.CheatState.itemManager.settings = settings.items
        end
        
        -- Mission System
        if _G.CheatState.missionSystem then
            _G.CheatState.missionSystem.settings = settings.mission
        end
        
        -- Sanity Manager
        if _G.CheatState.sanityManager then
            _G.CheatState.sanityManager.settings = settings.sanity
        end
    end
    
    print("[SETTINGS MANAGER] ✓ Settings applied to system")
end

-- Get Settings from System
function SettingsManager:getFromSystem()
    if not _G.CheatState then return end
    
    local settings = self:getCurrentSettings()
    
    -- Lese von allen Systemen
    if _G.CheatState.menu then
        settings.player = _G.CheatState.menu.state.cheats.player
        settings.esp = _G.CheatState.menu.state.cheats.esp
        settings.ghost = _G.CheatState.menu.state.cheats.ghost
        settings.protection = _G.CheatState.menu.state.cheats.protection
    end
    
    print("[SETTINGS MANAGER] ✓ Settings loaded from system")
end

-- Auto Save (periodisch aufrufen)
function SettingsManager:autoSave()
    self:getFromSystem()
    self:saveSettings()
end

return SettingsManager
