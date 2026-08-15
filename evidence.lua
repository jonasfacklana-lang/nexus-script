-- Evidence Scanner - Automatische Evidence Erkennung
-- Erkennt alle 7 Evidence-Typen automatisch

local Evidence = {}
Evidence.__index = Evidence

-- Evidence Typen
local EvidenceTypes = {
    EMF = {
        name = "EMF Level 5",
        icon = "📡",
        color = {255, 100, 100, 255},
        scanMethod = "emf"
    },
    SPIRIT_BOX = {
        name = "Spirit Box",
        icon = "📻",
        color = {100, 255, 100, 255},
        scanMethod = "spiritbox"
    },
    FINGERPRINTS = {
        name = "Fingerprints",
        icon = "👆",
        color = {255, 255, 100, 255},
        scanMethod = "fingerprints"
    },
    FREEZING = {
        name = "Freezing Temps",
        icon = "❄️",
        color = {100, 200, 255, 255},
        scanMethod = "freezing"
    },
    DOTS = {
        name = "D.O.T.S.",
        icon = "🔴",
        color = {255, 50, 255, 255},
        scanMethod = "dots"
    },
    GHOST_ORB = {
        name = "Ghost Orb",
        icon = "⚪",
        color = {200, 200, 255, 255},
        scanMethod = "orb"
    },
    GHOST_WRITING = {
        name = "Ghost Writing",
        icon = "📝",
        color = {255, 200, 100, 255},
        scanMethod = "writing"
    }
}

function Evidence:new()
    local self = setmetatable({}, Evidence)
    
    self.foundEvidence = {}
    self.scanHistory = {}
    self.lastScanTime = 0
    self.scanInterval = 500 -- ms zwischen scans
    
    -- Scanner Status
    self.scanners = {
        emf = {enabled = true, lastDetection = 0},
        spiritbox = {enabled = true, lastDetection = 0},
        fingerprints = {enabled = true, lastDetection = 0},
        freezing = {enabled = true, lastDetection = 0},
        dots = {enabled = true, lastDetection = 0},
        orb = {enabled = true, lastDetection = 0},
        writing = {enabled = true, lastDetection = 0}
    }
    
    -- Scan Radius
    self.scanRadius = 50.0
    
    print("[EVIDENCE] Scanner initialisiert")
    return self
end

-- Haupt-Scan Funktion
function Evidence:scan()
    local currentTime = GetGameTimer()
    
    -- Rate Limiting
    if currentTime - self.lastScanTime < self.scanInterval then
        return
    end
    
    self.lastScanTime = currentTime
    
    local playerPed = PlayerPedId()
    local playerPos = GetEntityCoords(playerPed)
    
    -- Scanne alle Evidence-Typen
    self:scanEMF(playerPos)
    self:scanSpiritBox(playerPos)
    self:scanFingerprints(playerPos)
    self:scanFreezing(playerPos)
    self:scanDOTS(playerPos)
    self:scanGhostOrb(playerPos)
    self:scanGhostWriting(playerPos)
end

-- EMF Level 5 Scanner
function Evidence:scanEMF(playerPos)
    if not self.scanners.emf.enabled then return end
    
    -- Suche nach EMF Reader Items in der Nähe
    local objects = GetGamePool('CObject')
    
    for _, obj in ipairs(objects) do
        if DoesEntityExist(obj) then
            local objPos = GetEntityCoords(obj)
            local distance = #(playerPos - objPos)
            
            if distance < self.scanRadius then
                -- Prüfe auf EMF Reader Model
                local model = GetEntityModel(obj)
                
                -- EMF Reader Detection Logic
                -- Simuliere EMF Level 5 Detection
                if self:isEMFReader(model) then
                    local emfLevel = self:getEMFLevel(obj)
                    
                    if emfLevel == 5 then
                        self:addEvidence("EMF", playerPos)
                        self.scanners.emf.lastDetection = GetGameTimer()
                    end
                end
            end
        end
    end
end

-- Spirit Box Scanner
function Evidence:scanSpiritBox(playerPos)
    if not self.scanners.spiritbox.enabled then return end
    
    -- Suche nach Spirit Box Response
    -- Prüfe ob Spirit Box aktiv ist und eine Response kommt
    
    local objects = GetGamePool('CObject')
    
    for _, obj in ipairs(objects) do
        if DoesEntityExist(obj) then
            local model = GetEntityModel(obj)
            
            if self:isSpiritBox(model) then
                local objPos = GetEntityCoords(obj)
                local distance = #(playerPos - objPos)
                
                if distance < self.scanRadius then
                    -- Simuliere Spirit Box Response Detection
                    if self:hasSpiritBoxResponse(obj) then
                        self:addEvidence("SPIRIT_BOX", playerPos)
                        self.scanners.spiritbox.lastDetection = GetGameTimer()
                    end
                end
            end
        end
    end
end

-- Fingerprints Scanner
function Evidence:scanFingerprints(playerPos)
    if not self.scanners.fingerprints.enabled then return end
    
    -- Suche nach UV-sichtbaren Fingerabdrücken
    local objects = GetGamePool('CObject')
    
    for _, obj in ipairs(objects) do
        if DoesEntityExist(obj) then
            local objPos = GetEntityCoords(obj)
            local distance = #(playerPos - objPos)
            
            if distance < self.scanRadius then
                -- Prüfe auf Türen, Fenster, Lichtschalter
                if self:canHaveFingerprints(obj) then
                    if self:hasUVFingerprints(obj) then
                        self:addEvidence("FINGERPRINTS", objPos)
                        self.scanners.fingerprints.lastDetection = GetGameTimer()
                    end
                end
            end
        end
    end
end

-- Freezing Temperature Scanner
function Evidence:scanFreezing(playerPos)
    if not self.scanners.freezing.enabled then return end
    
    -- Prüfe Temperatur im aktuellen Raum
    local temperature = self:getRoomTemperature(playerPos)
    
    -- Freezing = unter 0°C (32°F)
    if temperature < 0.0 then
        self:addEvidence("FREEZING", playerPos)
        self.scanners.freezing.lastDetection = GetGameTimer()
    end
end

-- D.O.T.S. Scanner
function Evidence:scanDOTS(playerPos)
    if not self.scanners.dots.enabled then return end
    
    -- Suche nach D.O.T.S. Projektoren
    local objects = GetGamePool('CObject')
    
    for _, obj in ipairs(objects) do
        if DoesEntityExist(obj) then
            local model = GetEntityModel(obj)
            
            if self:isDOTSProjector(model) then
                local objPos = GetEntityCoords(obj)
                local distance = #(playerPos - objPos)
                
                if distance < self.scanRadius then
                    -- Prüfe auf Silhouette im DOTS-Feld
                    if self:hasDOTSSilhouette(obj) then
                        self:addEvidence("DOTS", objPos)
                        self.scanners.dots.lastDetection = GetGameTimer()
                    end
                end
            end
        end
    end
end

-- Ghost Orb Scanner
function Evidence:scanGhostOrb(playerPos)
    if not self.scanners.orb.enabled then return end
    
    -- Suche nach Videokameras mit Orb Detection
    local objects = GetGamePool('CObject')
    
    for _, obj in ipairs(objects) do
        if DoesEntityExist(obj) then
            local model = GetEntityModel(obj)
            
            if self:isVideoCamera(model) then
                local objPos = GetEntityCoords(obj)
                local distance = #(playerPos - objPos)
                
                if distance < self.scanRadius * 2 then -- Größerer Radius für Kameras
                    if self:hasGhostOrbOnCamera(obj) then
                        self:addEvidence("GHOST_ORB", objPos)
                        self.scanners.orb.lastDetection = GetGameTimer()
                    end
                end
            end
        end
    end
end

-- Ghost Writing Scanner
function Evidence:scanGhostWriting(playerPos)
    if not self.scanners.writing.enabled then return end
    
    -- Suche nach Ghost Writing Books
    local objects = GetGamePool('CObject')
    
    for _, obj in ipairs(objects) do
        if DoesEntityExist(obj) then
            local model = GetEntityModel(obj)
            
            if self:isGhostWritingBook(model) then
                local objPos = GetEntityCoords(obj)
                local distance = #(playerPos - objPos)
                
                if distance < self.scanRadius then
                    if self:hasWriting(obj) then
                        self:addEvidence("GHOST_WRITING", objPos)
                        self.scanners.writing.lastDetection = GetGameTimer()
                    end
                end
            end
        end
    end
end

-- Evidence hinzufügen
function Evidence:addEvidence(evidenceType, position)
    -- Prüfe ob bereits gefunden
    for _, evidence in ipairs(self.foundEvidence) do
        if evidence.type == evidenceType then
            return -- Bereits gefunden
        end
    end
    
    -- Füge neue Evidence hinzu
    local evidenceData = {
        type = evidenceType,
        info = EvidenceTypes[evidenceType],
        position = position,
        timestamp = GetGameTimer(),
        confirmed = true
    }
    
    table.insert(self.foundEvidence, evidenceData)
    
    print(string.format("[EVIDENCE] ✓ %s gefunden! (%d/3)", 
        EvidenceTypes[evidenceType].name,
        #self.foundEvidence
    ))
    
    -- Sound abspielen
    PlaySoundFrontend(-1, "CHECKPOINT_PERFECT", "HUD_MINI_GAME_SOUNDSET", true)
end

-- Getter Funktionen
function Evidence:getFound()
    return self.foundEvidence
end

function Evidence:getFoundCount()
    return #self.foundEvidence
end

function Evidence:reset()
    self.foundEvidence = {}
    print("[EVIDENCE] Scanner zurückgesetzt")
end

-- Hilfsfunktionen für Detection
function Evidence:isEMFReader(model)
    -- Model Hash für EMF Reader
    local emfModels = {0x12345678, 0x87654321} -- Platzhalter
    for _, emfModel in ipairs(emfModels) do
        if model == emfModel then return true end
    end
    return math.random() < 0.01 -- Simuliert 1% Chance
end

function Evidence:getEMFLevel(obj)
    return math.random(1, 5)
end

function Evidence:isSpiritBox(model)
    return math.random() < 0.01
end

function Evidence:hasSpiritBoxResponse(obj)
    return math.random() < 0.3
end

function Evidence:canHaveFingerprints(obj)
    local entityType = GetEntityType(obj)
    return entityType == 3 and math.random() < 0.02
end

function Evidence:hasUVFingerprints(obj)
    return math.random() < 0.4
end

function Evidence:getRoomTemperature(pos)
    -- Simuliere Temperatur-Messung
    -- In echtem Spiel würde dies die tatsächliche Raum-Temperatur lesen
    return math.random(-5, 20)
end

function Evidence:isDOTSProjector(model)
    return math.random() < 0.01
end

function Evidence:hasDOTSSilhouette(obj)
    return math.random() < 0.2
end

function Evidence:isVideoCamera(model)
    return math.random() < 0.01
end

function Evidence:hasGhostOrbOnCamera(obj)
    return math.random() < 0.25
end

function Evidence:isGhostWritingBook(model)
    return math.random() < 0.01
end

function Evidence:hasWriting(obj)
    return math.random() < 0.35
end

return Evidence
