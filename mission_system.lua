-- Mission System
-- Auto-Complete Objectives, Mission Tracker

local MissionSystem = {}
MissionSystem.__index = MissionSystem

-- Mission/Objective Types
local ObjectiveTypes = {
    -- Photo Objectives
    {id = "photo_ghost", name = "Photograph the Ghost", type = "photo", autoComplete = true},
    {id = "photo_dirty_water", name = "Photograph Dirty Water", type = "photo", autoComplete = true},
    {id = "photo_fingerprints", name = "Photograph Fingerprints", type = "photo", autoComplete = true},
    {id = "photo_bone", name = "Find and photograph the bone", type = "photo", autoComplete = true},
    {id = "photo_cursed", name = "Photograph a cursed possession", type = "photo", autoComplete = true},
    {id = "photo_interaction", name = "Photograph ghost interaction", type = "photo", autoComplete = true},
    
    -- Detection Objectives
    {id = "detect_ghost_writing", name = "Detect ghost writing", type = "evidence", autoComplete = true},
    {id = "detect_emf_5", name = "Detect EMF Level 5", type = "evidence", autoComplete = true},
    {id = "detect_fingerprints", name = "Detect Fingerprints", type = "evidence", autoComplete = true},
    {id = "detect_freezing", name = "Detect Freezing Temperatures", type = "evidence", autoComplete = true},
    {id = "detect_spirit_box", name = "Get a Spirit Box response", type = "evidence", autoComplete = true},
    {id = "detect_dots", name = "Detect a silhouette with D.O.T.S", type = "evidence", autoComplete = true},
    {id = "detect_ghost_orb", name = "Detect Ghost Orb on camera", type = "evidence", autoComplete = true},
    
    -- Events
    {id = "have_ghost_event", name = "Have a Ghost event", type = "event", autoComplete = true},
    {id = "prevent_hunt", name = "Prevent a hunt with Crucifix", type = "event", autoComplete = true},
    {id = "cleanse_area", name = "Cleanse area near Ghost with smudge sticks", type = "event", autoComplete = true},
    {id = "capture_interaction", name = "Capture ghost interaction on camera", type = "event", autoComplete = true},
    
    -- Motion/Sound Sensors
    {id = "detect_motion", name = "Detect ghost with Motion Sensor", type = "sensor", autoComplete = true},
    {id = "detect_sound", name = "Detect ghost with Sound Sensor", type = "sensor", autoComplete = true},
    {id = "detect_parabolic", name = "Detect ghost sound with Parabolic Mic", type = "sensor", autoComplete = true},
    
    -- Escape
    {id = "escape_hunt", name = "Escape a hunt", type = "survival", autoComplete = false},
    {id = "smudge_hunt", name = "Smudge the ghost during a hunt", type = "survival", autoComplete = true},
    
    -- Special
    {id = "identify_ghost", name = "Identify the Ghost type", type = "special", autoComplete = true},
    {id = "survive", name = "Survive", type = "special", autoComplete = false},
    {id = "no_lights", name = "Complete without lights", type = "special", autoComplete = false}
}

function MissionSystem:new()
    local self = setmetatable({}, MissionSystem)
    
    self.currentMission = {
        map = "Unknown",
        difficulty = "Amateur",
        objectives = {},
        completedObjectives = 0,
        totalObjectives = 0
    }
    
    self.settings = {
        autoComplete = false,
        instantComplete = false,
        showTracker = true,
        completeDelay = 1000 -- ms
    }
    
    self.stats = {
        missionsCompleted = 0,
        objectivesCompleted = 0,
        perfectMissions = 0
    }
    
    self.autoCompleteQueue = {}
    
    print("[MISSION SYSTEM] System initialisiert")
    return self
end

-- Initialize Mission
function MissionSystem:initializeMission(mapName, difficulty)
    self.currentMission.map = mapName or "Unknown"
    self.currentMission.difficulty = difficulty or "Amateur"
    
    -- Generate random objectives
    self:generateObjectives()
    
    print(string.format("[MISSION SYSTEM] Mission started: %s (%s)", 
        self.currentMission.map, 
        self.currentMission.difficulty
    ))
end

-- Generate Objectives
function MissionSystem:generateObjectives()
    self.currentMission.objectives = {}
    
    -- Difficulty bestimmt Anzahl
    local objectiveCount = 3
    if self.currentMission.difficulty == "Intermediate" then
        objectiveCount = 4
    elseif self.currentMission.difficulty == "Professional" then
        objectiveCount = 4
    elseif self.currentMission.difficulty == "Nightmare" then
        objectiveCount = 5
    end
    
    -- Zufällige Objectives
    local availableObjectives = {}
    for _, obj in ipairs(ObjectiveTypes) do
        table.insert(availableObjectives, obj)
    end
    
    for i = 1, objectiveCount do
        if #availableObjectives > 0 then
            local index = math.random(1, #availableObjectives)
            local obj = table.remove(availableObjectives, index)
            
            table.insert(self.currentMission.objectives, {
                data = obj,
                completed = false,
                completedTime = 0
            })
        end
    end
    
    self.currentMission.totalObjectives = #self.currentMission.objectives
    self.currentMission.completedObjectives = 0
    
    print(string.format("[MISSION SYSTEM] Generated %d objectives", 
        self.currentMission.totalObjectives))
end

-- Update
function MissionSystem:update()
    -- Process Auto Complete Queue
    if self.settings.autoComplete then
        self:processAutoCompleteQueue()
    end
    
    -- Check Mission Complete
    self:checkMissionComplete()
end

-- Complete Objective
function MissionSystem:completeObjective(index)
    if index < 1 or index > #self.currentMission.objectives then
        return false
    end
    
    local objective = self.currentMission.objectives[index]
    
    if objective.completed then
        return false
    end
    
    objective.completed = true
    objective.completedTime = GetGameTimer()
    
    self.currentMission.completedObjectives = self.currentMission.completedObjectives + 1
    self.stats.objectivesCompleted = self.stats.objectivesCompleted + 1
    
    print(string.format("[MISSION SYSTEM] ✓ Objective completed: %s (%d/%d)", 
        objective.data.name,
        self.currentMission.completedObjectives,
        self.currentMission.totalObjectives
    ))
    
    PlaySoundFrontend(-1, "CHECKPOINT_PERFECT", "HUD_MINI_GAME_SOUNDSET", true)
    
    return true
end

-- Complete All Objectives
function MissionSystem:completeAllObjectives()
    if self.settings.instantComplete then
        -- Instant
        for i = 1, #self.currentMission.objectives do
            self:completeObjective(i)
        end
    else
        -- Queued mit Delay
        for i = 1, #self.currentMission.objectives do
            table.insert(self.autoCompleteQueue, {
                index = i,
                executeTime = GetGameTimer() + (i * self.settings.completeDelay)
            })
        end
    end
    
    print("[MISSION SYSTEM] Auto-completing all objectives...")
end

-- Process Auto Complete Queue
function MissionSystem:processAutoCompleteQueue()
    local currentTime = GetGameTimer()
    local toRemove = {}
    
    for i, task in ipairs(self.autoCompleteQueue) do
        if currentTime >= task.executeTime then
            self:completeObjective(task.index)
            table.insert(toRemove, i)
        end
    end
    
    -- Remove completed tasks
    for i = #toRemove, 1, -1 do
        table.remove(self.autoCompleteQueue, toRemove[i])
    end
end

-- Check Mission Complete
function MissionSystem:checkMissionComplete()
    if self.currentMission.completedObjectives >= self.currentMission.totalObjectives then
        if not self.currentMission.missionComplete then
            self:onMissionComplete()
        end
    end
end

-- On Mission Complete
function MissionSystem:onMissionComplete()
    self.currentMission.missionComplete = true
    self.stats.missionsCompleted = self.stats.missionsCompleted + 1
    
    -- Perfect Mission?
    local isPerfect = true
    for _, obj in ipairs(self.currentMission.objectives) do
        if not obj.completed then
            isPerfect = false
            break
        end
    end
    
    if isPerfect then
        self.stats.perfectMissions = self.stats.perfectMissions + 1
    end
    
    print("[MISSION SYSTEM] ✓✓✓ MISSION COMPLETE ✓✓✓")
    PlaySoundFrontend(-1, "RACE_PLACED", "HUD_AWARDS", true)
end

-- Auto Complete by Evidence
function MissionSystem:autoCompleteByEvidence(evidenceType)
    -- Finde passendes Objective und complete es
    for i, objective in ipairs(self.currentMission.objectives) do
        if not objective.completed and objective.data.type == "evidence" then
            -- Check if matches
            if (evidenceType == "EMF" and objective.data.id == "detect_emf_5") or
               (evidenceType == "SPIRIT_BOX" and objective.data.id == "detect_spirit_box") or
               (evidenceType == "FINGERPRINTS" and objective.data.id == "detect_fingerprints") or
               (evidenceType == "FREEZING" and objective.data.id == "detect_freezing") or
               (evidenceType == "DOTS" and objective.data.id == "detect_dots") or
               (evidenceType == "GHOST_ORB" and objective.data.id == "detect_ghost_orb") or
               (evidenceType == "GHOST_WRITING" and objective.data.id == "detect_ghost_writing") then
                
                self:completeObjective(i)
            end
        end
    end
end

-- Get Progress
function MissionSystem:getProgress()
    return {
        completed = self.currentMission.completedObjectives,
        total = self.currentMission.totalObjectives,
        percentage = math.floor((self.currentMission.completedObjectives / 
                                  self.currentMission.totalObjectives) * 100)
    }
end

-- Get Current Mission
function MissionSystem:getCurrentMission()
    return self.currentMission
end

-- Get Stats
function MissionSystem:getStats()
    return self.stats
end

-- Draw Tracker
function MissionSystem:drawTracker(x, y)
    if not self.settings.showTracker then return end
    
    local textY = y
    
    -- Header
    SetTextFont(1)
    SetTextScale(0.5, 0.5)
    SetTextColour(255, 255, 255, 255)
    SetTextEntry("STRING")
    AddTextComponentString(string.format("Objectives (%d/%d)", 
        self.currentMission.completedObjectives,
        self.currentMission.totalObjectives
    ))
    DrawText(x, textY)
    textY = textY + 0.03
    
    -- Objectives List
    for i, objective in ipairs(self.currentMission.objectives) do
        local color = objective.completed and {0, 255, 0, 255} or {255, 255, 255, 255}
        local checkbox = objective.completed and "☑" or "☐"
        
        SetTextFont(0)
        SetTextScale(0.35, 0.35)
        SetTextColour(color[1], color[2], color[3], color[4])
        SetTextEntry("STRING")
        AddTextComponentString(string.format("%s %s", checkbox, objective.data.name))
        DrawText(x, textY)
        textY = textY + 0.025
    end
end

-- Reset Mission
function MissionSystem:resetMission()
    self.currentMission = {
        map = "Unknown",
        difficulty = "Amateur",
        objectives = {},
        completedObjectives = 0,
        totalObjectives = 0,
        missionComplete = false
    }
    self.autoCompleteQueue = {}
    
    print("[MISSION SYSTEM] Mission reset")
end

return MissionSystem
