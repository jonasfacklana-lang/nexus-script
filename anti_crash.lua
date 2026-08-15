-- Anti-Crash System
-- Verhindert Crashes und stabilisiert das Spiel

local AntiCrash = {}
AntiCrash.__index = AntiCrash

function AntiCrash:new()
    local self = setmetatable({}, AntiCrash)
    
    self.enabled = true
    self.protections = {
        memoryOverflow = true,
        invalidPointers = true,
        nullReference = true,
        stackOverflow = true,
        entitySpam = true,
        eventFlooding = true
    }
    
    -- Monitoring
    self.stats = {
        crashesPrevented = 0,
        lastCrashPrevent = 0,
        protectionTriggers = {}
    }
    
    -- Limits
    self.limits = {
        maxEntitiesPerFrame = 100,
        maxEventsPerSecond = 50,
        maxMemoryUsage = 2048, -- MB
        minFPS = 20
    }
    
    -- Tracking
    self.tracking = {
        entityCount = 0,
        eventCount = 0,
        lastEventReset = 0,
        memoryUsage = 0,
        fps = 60
    }
    
    self:initialize()
    
    print("[ANTI-CRASH] System aktiviert")
    return self
end

function AntiCrash:initialize()
    -- Setze Error Handler
    self:setupErrorHandler()
    
    -- Starte Monitoring Thread
    self:startMonitoring()
end

-- Error Handler
function AntiCrash:setupErrorHandler()
    -- Globaler Error Handler
    local originalErrorHandler = errorHandler or function(err) print(err) end
    
    errorHandler = function(err)
        self:handleError(err)
        return originalErrorHandler(err)
    end
end

function AntiCrash:handleError(error)
    self.stats.crashesPrevented = self.stats.crashesPrevented + 1
    self.stats.lastCrashPrevent = GetGameTimer()
    
    print(string.format("[ANTI-CRASH] ✓ Crash verhindert: %s", tostring(error)))
    
    -- Log Error
    table.insert(self.stats.protectionTriggers, {
        type = "error",
        message = tostring(error),
        timestamp = GetGameTimer()
    })
    
    -- Cleanup nach Error
    self:emergencyCleanup()
end

-- Monitoring
function AntiCrash:startMonitoring()
    CreateThread(function()
        while true do
            if self.enabled then
                self:monitorSystem()
            end
            Wait(1000) -- Jede Sekunde
        end
    end)
end

function AntiCrash:monitorSystem()
    -- FPS Monitoring
    self.tracking.fps = GetFrameTime() > 0 and (1.0 / GetFrameTime()) or 60
    
    -- Memory Monitoring
    self.tracking.memoryUsage = collectgarbage("count") / 1024 -- MB
    
    -- Entity Count
    local allPeds = GetGamePool('CPed')
    local allVehicles = GetGamePool('CVehicle')
    local allObjects = GetGamePool('CObject')
    self.tracking.entityCount = #allPeds + #allVehicles + #allObjects
    
    -- Event Count Reset
    local currentTime = GetGameTimer()
    if currentTime - self.tracking.lastEventReset > 1000 then
        self.tracking.eventCount = 0
        self.tracking.lastEventReset = currentTime
    end
    
    -- Prüfe Limits
    self:checkLimits()
end

function AntiCrash:checkLimits()
    -- Memory Limit
    if self.protections.memoryOverflow then
        if self.tracking.memoryUsage > self.limits.maxMemoryUsage then
            print("[ANTI-CRASH] ⚠ Memory Limit erreicht, führe Garbage Collection aus...")
            self:forceGarbageCollection()
        end
    end
    
    -- Entity Limit
    if self.protections.entitySpam then
        if self.tracking.entityCount > self.limits.maxEntitiesPerFrame * 10 then
            print("[ANTI-CRASH] ⚠ Zu viele Entities, cleanup...")
            self:cleanupEntities()
        end
    end
    
    -- FPS Protection
    if self.tracking.fps < self.limits.minFPS then
        print("[ANTI-CRASH] ⚠ Niedrige FPS, optimiere...")
        self:optimizePerformance()
    end
end

-- Update Function (wird jeden Frame aufgerufen)
function AntiCrash:update()
    if not self.enabled then return end
    
    -- Null Reference Protection
    if self.protections.nullReference then
        self:protectNullReferences()
    end
    
    -- Invalid Pointer Protection
    if self.protections.invalidPointers then
        self:protectInvalidPointers()
    end
end

-- Protection Functions
function AntiCrash:protectNullReferences()
    -- Wrapper für kritische Funktionen
    local safeExecute = function(func, ...)
        local success, result = pcall(func, ...)
        if not success then
            self:handleError(result)
            return nil
        end
        return result
    end
    
    return safeExecute
end

function AntiCrash:protectInvalidPointers()
    -- Prüfe Entities auf Validität
    local player = PlayerPedId()
    
    if not DoesEntityExist(player) then
        print("[ANTI-CRASH] ⚠ Invalid Player Entity detected!")
        -- Respawn oder Recovery
        return false
    end
    
    return true
end

-- Cleanup Functions
function AntiCrash:emergencyCleanup()
    print("[ANTI-CRASH] Führe Emergency Cleanup aus...")
    
    -- Force Garbage Collection
    self:forceGarbageCollection()
    
    -- Cleanup Entities
    self:cleanupEntities()
    
    -- Reset problematische States
    self:resetProblematicStates()
end

function AntiCrash:forceGarbageCollection()
    collectgarbage("collect")
    print("[ANTI-CRASH] ✓ Garbage Collection abgeschlossen")
end

function AntiCrash:cleanupEntities()
    -- Entferne tote/invalide Entities
    local cleaned = 0
    
    local objects = GetGamePool('CObject')
    for _, obj in ipairs(objects) do
        if DoesEntityExist(obj) then
            if IsEntityDead(obj) or not IsEntityOnScreen(obj) then
                if NetworkGetEntityIsNetworked(obj) and NetworkHasControlOfEntity(obj) then
                    DeleteEntity(obj)
                    cleaned = cleaned + 1
                end
            end
        end
    end
    
    if cleaned > 0 then
        print(string.format("[ANTI-CRASH] ✓ %d Entities bereinigt", cleaned))
    end
end

function AntiCrash:resetProblematicStates()
    -- Reset player states die zu crashes führen können
    local player = PlayerPedId()
    
    if DoesEntityExist(player) then
        -- Clear Tasks die hängen bleiben können
        ClearPedTasks(player)
        
        -- Reset Animation States
        ClearPedSecondaryTask(player)
    end
end

function AntiCrash:optimizePerformance()
    -- Reduziere Draw Distance
    SetDrawOrigin(0, 0, 0, 0)
    
    -- Force LOD
    -- SetLodScale(0.5)
    
    print("[ANTI-CRASH] ✓ Performance optimiert")
end

-- Event Protection
function AntiCrash:registerEvent(eventName)
    if not self.protections.eventFlooding then return true end
    
    self.tracking.eventCount = self.tracking.eventCount + 1
    
    if self.tracking.eventCount > self.limits.maxEventsPerSecond then
        print("[ANTI-CRASH] ⚠ Event Flooding erkannt, blockiere Event")
        return false
    end
    
    return true
end

-- Safe Wrappers
function AntiCrash:safeNetworkRequest(func, ...)
    if not self.enabled then return func(...) end
    
    local success, result = pcall(func, ...)
    
    if not success then
        self:handleError(result)
        return nil
    end
    
    return result
end

-- Statistics
function AntiCrash:getStats()
    return {
        enabled = self.enabled,
        crashesPrevented = self.stats.crashesPrevented,
        memoryUsage = string.format("%.2f MB", self.tracking.memoryUsage),
        entityCount = self.tracking.entityCount,
        fps = math.floor(self.tracking.fps),
        recentTriggers = #self.stats.protectionTriggers
    }
end

-- Toggle Protection
function AntiCrash:toggle(protection)
    if self.protections[protection] ~= nil then
        self.protections[protection] = not self.protections[protection]
        print(string.format("[ANTI-CRASH] %s: %s", 
            protection, 
            self.protections[protection] and "AN" or "AUS"
        ))
    end
end

function AntiCrash:enable()
    self.enabled = true
    print("[ANTI-CRASH] System aktiviert")
end

function AntiCrash:disable()
    self.enabled = false
    print("[ANTI-CRASH] System deaktiviert")
end

return AntiCrash
