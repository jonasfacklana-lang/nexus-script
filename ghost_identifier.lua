-- Ghost Identifier - Automatische Geist-Erkennung
-- Identifiziert den Geist-Typ basierend auf Evidence

local GhostIdentifier = {}
GhostIdentifier.__index = GhostIdentifier

-- Alle 24 Phasmophobia Geister mit ihren Evidence
local GhostDatabase = {
    {
        name = "Spirit",
        evidence = {"EMF", "SPIRIT_BOX", "GHOST_WRITING"},
        description = "Ein häufiger Geist, der auf Sanity reagiert",
        weakness = "Smudge Sticks verhindern Angriffe länger",
        strength = "Nichts spezielles"
    },
    {
        name = "Wraith",
        evidence = {"EMF", "SPIRIT_BOX", "DOTS"},
        description = "Kann durch Wände gehen",
        weakness = "Reagiert nicht auf Salz",
        strength = "Fliegt, hinterlässt keine UV-Spuren"
    },
    {
        name = "Phantom",
        evidence = {"SPIRIT_BOX", "FINGERPRINTS", "DOTS"},
        description = "Blick senkt Sanity stark",
        weakness = "Verschwindet bei Foto",
        strength = "Senkt Sanity sehr schnell"
    },
    {
        name = "Poltergeist",
        evidence = {"SPIRIT_BOX", "FINGERPRINTS", "GHOST_WRITING"},
        description = "Wirft viele Objekte gleichzeitig",
        weakness = "Ineffektiv in leeren Räumen",
        strength = "Wirft mehrere Objekte auf einmal"
    },
    {
        name = "Banshee",
        evidence = {"FINGERPRINTS", "GHOST_ORB", "DOTS"},
        description = "Jagt nur ein Ziel",
        weakness = "Crucifix Reichweite größer",
        strength = "Jagt ein Opfer bis zum Tod"
    },
    {
        name = "Jinn",
        evidence = {"EMF", "FINGERPRINTS", "FREEZING"},
        description = "Schneller bei eingeschalteter Strom",
        weakness = "Langsamer ohne Strom",
        strength = "Sehr schnell mit Strom"
    },
    {
        name = "Mare",
        evidence = {"SPIRIT_BOX", "GHOST_ORB", "GHOST_WRITING"},
        description = "Jagt häufiger im Dunkeln",
        weakness = "Weniger aggressiv bei Licht",
        strength = "Schaltet Lichter sofort aus"
    },
    {
        name = "Revenant",
        evidence = {"GHOST_ORB", "GHOST_WRITING", "FREEZING"},
        description = "Extrem schnell während Hunt",
        weakness = "Sehr langsam wenn kein Ziel",
        strength = "Schnellster Geist bei Hunt"
    },
    {
        name = "Shade",
        evidence = {"EMF", "GHOST_WRITING", "FREEZING"},
        description = "Sehr schüchtern",
        weakness = "Jagt selten",
        strength = "Schwer zu finden"
    },
    {
        name = "Demon",
        evidence = {"FINGERPRINTS", "GHOST_WRITING", "FREEZING"},
        description = "Sehr aggressiv",
        weakness = "Crucifix effektiver",
        strength = "Jagt sehr häufig"
    },
    {
        name = "Yurei",
        evidence = {"GHOST_ORB", "FREEZING", "DOTS"},
        description = "Senkt Sanity stark",
        weakness = "Smudging hält länger fest",
        strength = "Senkt Sanity sehr schnell"
    },
    {
        name = "Oni",
        evidence = {"EMF", "FREEZING", "DOTS"},
        description = "Sehr aktiv und sichtbar",
        weakness = "Mehr aktivität = leichter zu finden",
        strength = "Sehr aggressiv bei Gruppen"
    },
    {
        name = "Yokai",
        evidence = {"SPIRIT_BOX", "GHOST_ORB", "DOTS"},
        description = "Wird wütend bei Reden",
        weakness = "Kürzere Hunt-Sicht",
        strength = "Jagt bei viel Lärm"
    },
    {
        name = "Hantu",
        evidence = {"FINGERPRINTS", "GHOST_ORB", "FREEZING"},
        description = "Schneller in Kälte",
        weakness = "Langsamer in Wärme",
        strength = "Sehr schnell in kalten Räumen"
    },
    {
        name = "Goryo",
        evidence = {"EMF", "FINGERPRINTS", "DOTS"},
        description = "DOTS nur auf Kamera sichtbar",
        weakness = "Verlässt Raum selten",
        strength = "DOTS nur über Kamera"
    },
    {
        name = "Myling",
        evidence = {"EMF", "FINGERPRINTS", "GHOST_WRITING"},
        description = "Sehr leise Schritte",
        weakness = "Häufigere Para-Geräusche",
        strength = "Extrem leise bei Hunt"
    },
    {
        name = "Onryo",
        evidence = {"SPIRIT_BOX", "GHOST_ORB", "FREEZING"},
        description = "Jagt wenn Kerze ausgeht",
        weakness = "Kerzen verzögern Hunt",
        strength = "Erlöschte Flammen triggern Hunt"
    },
    {
        name = "The Twins",
        evidence = {"EMF", "SPIRIT_BOX", "FREEZING"},
        description = "Zwei getrennte Entitäten",
        weakness = "Verwirrendes Verhalten",
        strength = "Schnellere Interaktionen"
    },
    {
        name = "Raiju",
        evidence = {"EMF", "GHOST_ORB", "DOTS"},
        description = "Schneller bei Elektronik",
        weakness = "EMF leichter zu erkennen",
        strength = "Sehr schnell bei aktiven Geräten"
    },
    {
        name = "Obake",
        evidence = {"EMF", "FINGERPRINTS", "GHOST_ORB"},
        description = "Shapeshifter, verändert Form",
        weakness = "Fingerprints verschwinden schneller",
        strength = "6-Finger Prints, verändert Erscheinung"
    },
    {
        name = "The Mimic",
        evidence = {"SPIRIT_BOX", "FINGERPRINTS", "FREEZING", "GHOST_ORB"},
        description = "Imitiert andere Geister",
        weakness = "Hat immer Ghost Orbs (4. Evidence)",
        strength = "Kann alle Geister imitieren"
    },
    {
        name = "Moroi",
        evidence = {"SPIRIT_BOX", "GHOST_WRITING", "FREEZING"},
        description = "Schneller bei niedriger Sanity",
        weakness = "Smudging blind ihn",
        strength = "Extrem schnell bei 0% Sanity"
    },
    {
        name = "Deogen",
        evidence = {"SPIRIT_BOX", "GHOST_WRITING", "DOTS"},
        description = "Weiß immer wo du bist",
        weakness = "Sehr langsam wenn nah",
        strength = "Sieht durch Wände"
    },
    {
        name = "Thaye",
        evidence = {"GHOST_ORB", "GHOST_WRITING", "DOTS"},
        description = "Altert mit der Zeit",
        weakness = "Wird mit der Zeit passiver",
        strength = "Sehr aggressiv am Anfang"
    }
}

function GhostIdentifier:new()
    local self = setmetatable({}, GhostIdentifier)
    
    self.possibleGhosts = {}
    self.identifiedGhost = nil
    self.confidence = 0
    
    self:reset()
    
    print("[GHOST ID] Identifier initialisiert")
    return self
end

-- Update basierend auf gefundener Evidence
function GhostIdentifier:update(foundEvidence)
    if #foundEvidence == 0 then
        return
    end
    
    -- Extrahiere Evidence Types
    local evidenceTypes = {}
    for _, evidence in ipairs(foundEvidence) do
        table.insert(evidenceTypes, evidence.type)
    end
    
    -- Filtere mögliche Geister
    self.possibleGhosts = {}
    
    for _, ghost in ipairs(GhostDatabase) do
        if self:matchesEvidence(ghost.evidence, evidenceTypes) then
            table.insert(self.possibleGhosts, ghost)
        end
    end
    
    -- Wenn nur noch ein Geist möglich ist
    if #self.possibleGhosts == 1 then
        self.identifiedGhost = self.possibleGhosts[1]
        self.confidence = 100
        
        print(string.format("[GHOST ID] ✓✓✓ GEIST IDENTIFIZIERT: %s ✓✓✓", self.identifiedGhost.name))
        
        -- Großer Success Sound
        PlaySoundFrontend(-1, "RACE_PLACED", "HUD_AWARDS", true)
    elseif #self.possibleGhosts > 1 then
        self.confidence = math.floor(100 - (#self.possibleGhosts * 10))
        print(string.format("[GHOST ID] Mögliche Geister: %d (Confidence: %d%%)", 
            #self.possibleGhosts, self.confidence))
    end
end

-- Prüfe ob Evidence matched
function GhostIdentifier:matchesEvidence(ghostEvidence, foundEvidence)
    -- Alle gefundenen Evidence müssen im Ghost Evidence sein
    for _, found in ipairs(foundEvidence) do
        local matches = false
        for _, ghostEv in ipairs(ghostEvidence) do
            if found == ghostEv then
                matches = true
                break
            end
        end
        if not matches then
            return false
        end
    end
    return true
end

-- Getter
function GhostIdentifier:getIdentified()
    return self.identifiedGhost
end

function GhostIdentifier:getPossible()
    return self.possibleGhosts
end

function GhostIdentifier:getConfidence()
    return self.confidence
end

-- Reset
function GhostIdentifier:reset()
    self.possibleGhosts = {}
    for _, ghost in ipairs(GhostDatabase) do
        table.insert(self.possibleGhosts, ghost)
    end
    self.identifiedGhost = nil
    self.confidence = 0
    
    print("[GHOST ID] Identifier zurückgesetzt")
end

-- Utility: Alle Geister abrufen
function GhostIdentifier:getAllGhosts()
    return GhostDatabase
end

return GhostIdentifier
