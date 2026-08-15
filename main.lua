-- Phasmophobia Cheat System - Main Entry Point
-- Vollständiges System mit Auto-Evidence, Ghost Recognition, Anti-Crash & Anti-AFK

print("=================================")
print("  Phasmophobia Cheat System")
print("  Loading...")
print("=================================")

-- Module laden
local Utils = require("utils")
local UIFramework = require("ui_framework")
local Menu = require("menu")
local Evidence = require("evidence")
local GhostIdentifier = require("ghost_identifier")
local AntiCrash = require("anti_crash")
local AntiAFK = require("anti_afk")
local ESP = require("esp")
local PlayerCheats = require("player_cheats")
local GhostTracker = require("ghost_tracker")
local ItemManager = require("item_manager")
local MissionSystem = require("mission_system")
local SanityManager = require("sanity_manager")
local SettingsManager = require("settings_manager")
local AISystem = require("ai_system")
local AutomationEngine = require("automation_engine")

-- Globale Konfiguration
_G.CheatConfig = {
    version = "1.0.0",
    menuKey = 0x2D, -- INSERT Taste
    enabled = true,
    debug = false
}

-- Globaler State
_G.CheatState = {
    -- UI
    uiFramework = nil,
    menu = nil,
    
    -- Core Systems
    evidence = nil,
    ghostIdentifier = nil,
    antiCrash = nil,
    antiAFK = nil,
    esp = nil,
    playerCheats = nil,
    
    -- Advanced Systems
    ghostTracker = nil,
    itemManager = nil,
    missionSystem = nil,
    sanityManager = nil,
    settingsManager = nil,
    
    -- AI & Automation
    aiSystem = nil,
    automationEngine = nil,
    
    -- Runtime Status
    isRunning = false,
    frameCount = 0,
    lastUpdate = 0,
    lastAutoSave = 0,
    
    -- Performance
    fps = 0,
    lastFPSUpdate = 0
}

-- Initialisierung
local function Initialize()
    print("===========================================")
    print("  🚀 ULTIMATE PHASMOPHOBIA CHEAT SYSTEM")
    print("  Version 2.0 - AI Powered Edition")
    print("===========================================")
    print("[INIT] Starte alle Systeme...")
    
    -- UI Framework zuerst
    CheatState.uiFramework = UIFramework:new()
    print("[INIT] ✓ UI Framework geladen (5 Themes)")
    
    -- Settings Manager (lädt Einstellungen)
    CheatState.settingsManager = SettingsManager:new()
    CheatState.settingsManager:loadSettings()
    print("[INIT] ✓ Settings Manager")
    
    -- Core Systems
    CheatState.menu = Menu:new()
    CheatState.evidence = Evidence:new()
    CheatState.ghostIdentifier = GhostIdentifier:new()
    CheatState.antiCrash = AntiCrash:new()
    CheatState.antiAFK = AntiAFK:new()
    CheatState.esp = ESP:new()
    CheatState.playerCheats = PlayerCheats:new()
    print("[INIT] ✓ Core Systems (7 Module)")
    
    -- Advanced Systems
    CheatState.ghostTracker = GhostTracker:new()
    CheatState.itemManager = ItemManager:new()
    CheatState.missionSystem = MissionSystem:new()
    CheatState.sanityManager = SanityManager:new()
    print("[INIT] ✓ Advanced Systems (4 Module)")
    
    -- AI & Automation
    CheatState.aiSystem = AISystem:new()
    CheatState.aiSystem:initNeuralNetwork()
    CheatState.automationEngine = AutomationEngine:new()
    print("[INIT] ✓ AI System (Neural Network + Q-Learning)")
    print("[INIT] ✓ Automation Engine (Full Auto Gameplay)")
    
    -- Settings anwenden
    CheatState.settingsManager:applyToSystem()
    
    -- Initialize Mission
    CheatState.missionSystem:initializeMission("Tanglewood", "Amateur")
    
    CheatState.isRunning = true
    CheatState.lastAutoSave = GetGameTimer()
    CheatState.lastFPSUpdate = GetGameTimer()
    
    print("===========================================")
    print("[INIT] ✓✓✓ SYSTEM READY ✓✓✓")
    print("[INFO] Drücke INSERT um das Menü zu öffnen")
    print("[INFO] Features:")
    print("  • AI-Powered Ghost Prediction")
    print("  • Full Auto Gameplay Mode")
    print("  • 5 Professional UI Themes")
    print("  • Advanced Analytics")
    print("  • Auto-Save (alle 5 Min)")
    print("===========================================")
end

-- Hauptschleife
local function MainLoop()
    if not CheatState.isRunning then return end
    
    CheatState.frameCount = CheatState.frameCount + 1
    local currentTime = GetGameTimer()
    
    -- FPS Berechnung
    if currentTime - CheatState.lastFPSUpdate > 1000 then
        CheatState.fps = CheatState.frameCount
        CheatState.frameCount = 0
        CheatState.lastFPSUpdate = currentTime
    end
    
    -- Menu Toggle (INSERT Taste)
    if IsKeyJustPressed(CheatConfig.menuKey) then
        CheatState.menu:toggle()
    end
    
    -- UI Framework Update (höchste Priorität für Animationen)
    CheatState.uiFramework:update()
    
    -- Anti-Crash (höchste Priorität für Stabilität)
    CheatState.antiCrash:update()
    
    -- Anti-AFK
    CheatState.antiAFK:update()
    
    -- AI System Update
    local gameState = {
        ghostActivity = CheatState.ghostTracker:getActivityLevel(),
        sanity = CheatState.sanityManager:getSanity(),
        evidence = CheatState.evidence:getFound(),
        isHunting = CheatState.ghostTracker:isGhostHunting(),
        playerHealth = 100, -- Placeholder
        timePlayed = (currentTime - (CheatState.lastUpdate or currentTime)) / 1000,
        ghostPosition = CheatState.ghostTracker:getGhostPosition(),
        ghostRoom = CheatState.ghostTracker:getGhostRoom(),
        rooms = {"Living Room", "Kitchen", "Bedroom"},
        playerAlive = true,
        objectivesComplete = CheatState.missionSystem:getProgress().completed,
        timeSinceLastHunt = 0 -- TODO
    }
    
    CheatState.aiSystem:update(gameState)
    
    -- Automation Engine Update
    if CheatState.automationEngine.enabled then
        CheatState.automationEngine:update()
    end
    
    -- Evidence Scanner (automatisch)
    if CheatState.menu.state.cheats.ghost.autoIdentify then
        CheatState.evidence:scan()
        CheatState.ghostIdentifier:update(CheatState.evidence:getFound())
        
        -- Auto-complete Mission Objectives basierend auf Evidence
        local foundEvidence = CheatState.evidence:getFound()
        for _, ev in ipairs(foundEvidence) do
            CheatState.missionSystem:autoCompleteByEvidence(ev.type)
        end
    end
    
    -- Ghost Tracker
    CheatState.ghostTracker:update()
    
    -- Item Manager
    CheatState.itemManager:update()
    CheatState.itemManager:drawItemESP()
    
    -- Mission System
    CheatState.missionSystem:update()
    
    -- Sanity Manager
    CheatState.sanityManager:update()
    
    -- Player Cheats
    CheatState.playerCheats:update(CheatState.menu.state.cheats.player)
    
    -- ESP Rendering
    if CheatState.menu.state.cheats.esp.enabled then
        CheatState.esp:render(CheatState.menu.state.cheats.esp)
    end
    
    -- Menu Rendering (immer zuletzt)
    CheatState.menu:render()
    
    -- Auto-Save (alle 5 Minuten)
    if currentTime - CheatState.lastAutoSave > 300000 then
        CheatState.settingsManager:autoSave()
        CheatState.lastAutoSave = currentTime
        CheatState.uiFramework:showNotification("Settings Auto-Saved", "success", 2000)
    end
    
    -- Debug Info (erweitert)
    if CheatConfig.debug and CheatState.frameCount % 60 == 0 then
        local aiStats = CheatState.aiSystem:getStats()
        local autoStats = CheatState.automationEngine:getStats()
        
        print("===========================================")
        print(string.format("[DEBUG] FPS: %d | Evidence: %d/3", CheatState.fps, #CheatState.evidence:getFound()))
        print(string.format("[DEBUG] Hunt: %s | Sanity: %d%%", 
            CheatState.ghostTracker:isGhostHunting() and "YES" or "NO",
            math.floor(CheatState.sanityManager:getSanity())
        ))
        print(string.format("[DEBUG] AI Accuracy: %d%% | Episodes: %d", aiStats.accuracy, aiStats.episodes))
        print(string.format("[DEBUG] Auto Missions: %d | Success: %d%%", autoStats.missions, autoStats.successRate))
        print("===========================================")
    end
    
    CheatState.lastUpdate = currentTime
end

-- Shutdown
local function Shutdown()
    print("[SHUTDOWN] Beende Cheat System...")
    CheatState.isRunning = false
    
    -- Cleanup
    if CheatState.playerCheats then
        CheatState.playerCheats:cleanup()
    end
    
    print("[SHUTDOWN] ✓ System beendet")
end

-- Event Handler
AddEventHandler("onResourceStart", function(resourceName)
    if GetCurrentResourceName() == resourceName then
        Initialize()
    end
end)

AddEventHandler("onResourceStop", function(resourceName)
    if GetCurrentResourceName() == resourceName then
        Shutdown()
    end
end)

-- Main Thread
CreateThread(function()
    while true do
        if CheatState.isRunning then
            MainLoop()
        end
        Wait(0) -- Jedes Frame
    end
end)

print("[MAIN] ✓ Cheat System gestartet")
