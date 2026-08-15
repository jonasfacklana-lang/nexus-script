# 👻 Phasmophobia Cheat System

Vollständiges Cheat-System für Phasmophobia mit modernem UI, automatischer Ghost-Erkennung und Protection-Systemen.

## ✨ Features

### 🔍 Evidence Scanner (Automatisch)
- **EMF Level 5** - Automatische Erkennung
- **Spirit Box** - Response Detection
- **Fingerprints/UV** - Automatisches Scannen
- **Freezing Temps** - Temperatur-Monitoring
- **D.O.T.S.** - Silhouette Detection
- **Ghost Orb** - Kamera-basierte Erkennung
- **Ghost Writing** - Buch-Scanner

### 👻 Ghost Identifier
- **24 Geister** - Komplette Datenbank
- **Auto-Identifikation** - Basierend auf gefundener Evidence
- **Confidence System** - Zeigt Wahrscheinlichkeit
- **Detaillierte Infos** - Stärken, Schwächen, Beschreibung

Alle Geister:
- Spirit, Wraith, Phantom, Poltergeist, Banshee
- Jinn, Mare, Revenant, Shade, Demon
- Yurei, Oni, Yokai, Hantu, Goryo
- Myling, Onryo, The Twins, Raiju, Obake
- The Mimic, Moroi, Deogen, Thaye

### 👤 Player Cheats
- **God Mode** - Unsterblichkeit
- **Infinite Stamina** - Unendliche Ausdauer
- **Speed Hack** - Geschwindigkeits-Multiplier (1.0x - 5.0x)
- **No Clip** - Durch Wände gehen
- **Fly Mode** - WASD + Space/Ctrl zum Fliegen
- **Teleport** - Zum Waypoint teleportieren

### 👁️ ESP System
- **Ghost ESP** - Sehe den Geist durch Wände
- **Player ESP** - Alle Spieler sichtbar
- **Item ESP** - Equipment finden
- **Door ESP** - Türen & Status
- **Box ESP** - 3D Boxen
- **Name ESP** - Namen anzeigen
- **Distance ESP** - Entfernungs-Anzeige
- **Health ESP** - Gesundheit von Spielern
- **Max Distance** - Einstellbar (100m - 1000m)

### 🛡️ Protection Systeme

#### Anti-Crash System
- **Memory Overflow Protection** - Verhindert Speicher-Crashes
- **Invalid Pointer Protection** - Sichere Entity-Handling
- **Null Reference Protection** - Error-Catching
- **Stack Overflow Protection** - Stack-Management
- **Entity Spam Protection** - Entity-Limit-Kontrolle
- **Event Flooding Protection** - Event-Rate-Limiting
- **Auto Cleanup** - Automatische Speicherbereinigung
- **FPS Monitoring** - Performance-Überwachung

#### Anti-AFK System
- **3 Modi**: Smart, Simple, Aggressive
- **Smart Mode**:
  - Natürliche Bewegungen
  - Randomisierte Intervalle (25-45s)
  - Zufällige Actions
  - Schwer erkennbar
- **Simple Mode**: Basis-Bewegungen
- **Aggressive Mode**: Häufigere Actions (15s)
- **Actions**:
  - Movement (natürliches Gehen)
  - Look Around (Umschauen)
  - Interact (optional)
  - Jump (optional)

## 🎮 Steuerung

### Tastenbelegung
- **INSERT** - Menu öffnen/schließen
- **WASD** - Fly Mode Bewegung (wenn aktiv)
- **SPACE** - Fly Mode hoch
- **CTRL** - Fly Mode runter

### Menu Navigation
- **Sidebar Links** - Tab-Auswahl
- **Checkboxen** - Features aktivieren
- **Slider** - Werte einstellen
- **Buttons** - Actions ausführen

## 📊 Menu Tabs

### 1. Player Tab 👤
Alle spielerbezogenen Cheats aktivieren/deaktivieren

### 2. ESP Tab 👁️
ESP konfigurieren und anpassen

### 3. Evidence Tab 🔍
- Evidence Scanner Status
- Gefundene Evidence anzeigen (0/3)
- Ghost Identification
- Mögliche Geister Liste
- Reset Scanner

### 4. Ghost Tab 👻
- Ghost Info Anzeigen
- Ghost Control (Freeze, Force Hunt, Prevent Hunt)
- Hunt Status

### 5. Protection Tab 🛡️
- Anti-Crash System mit Stats
- Anti-AFK System mit Stats
- Live-Monitoring (FPS, Memory, Entities)

## 🚀 Installation

1. Extrahiere alle Dateien in: `resources/phasmophobia-cheat/`
2. Füge zur `server.cfg` hinzu:
   ```
   ensure phasmophobia-cheat
   ```
3. Starte Server neu
4. Drücke **INSERT** im Spiel

## 📁 Dateien

```
phasmophobia-cheat/
├── main.lua                # Haupt-Entry Point
├── menu.lua                # UI System
├── evidence.lua            # Evidence Scanner
├── ghost_identifier.lua    # Ghost Erkennung
├── anti_crash.lua          # Anti-Crash System
├── anti_afk.lua            # Anti-AFK System
├── esp.lua                 # ESP Rendering
├── player_cheats.lua       # Player Cheats
├── fxmanifest.lua          # Resource Manifest
└── README.md               # Diese Datei
```

## ⚙️ Konfiguration

### Evidence Scanner
- **Scan Interval**: 500ms (anpassbar in `evidence.lua`)
- **Scan Radius**: 50m (anpassbar)

### Anti-Crash
```lua
limits = {
    maxEntitiesPerFrame = 100,
    maxEventsPerSecond = 50,
    maxMemoryUsage = 2048, -- MB
    minFPS = 20
}
```

### Anti-AFK
```lua
smart = {
    minInterval = 25000,  -- 25 Sekunden
    maxInterval = 45000,  -- 45 Sekunden
    naturalMovement = true
}
```

## 🎨 UI Design

- **Modern Dark Theme**
- **Discord-inspirierte Farben**
- **Smooth Animationen**
- **Tab-basierte Navigation**
- **Übersichtliche Struktur**

### Farben
- Background: `#0F0F14`
- Sidebar: `#14141C`
- Accent: `#5865F2` (Discord Blau)
- Success: `#43B581`
- Danger: `#F04747`
- Warning: `#FAA61A`

## 🔒 Sicherheit

### Anti-Crash Features
- ✅ Memory Overflow Protection
- ✅ Null Reference Handling
- ✅ Invalid Pointer Detection
- ✅ Automatic Cleanup
- ✅ Entity Management
- ✅ Performance Monitoring

### Anti-AFK Features
- ✅ Smart Movement Patterns
- ✅ Randomization
- ✅ Natural Behavior
- ✅ Configurable Modes

## 📈 Performance

- **FPS Impact**: Minimal (~1-2 FPS)
- **Memory**: ~50-100 MB
- **CPU**: Low
- **Update Rate**: Every Frame (optimiert)

## 🐛 Debug Mode

Debug Mode aktivieren in `main.lua`:
```lua
_G.CheatConfig = {
    debug = true  -- Zeigt Frame Info
}
```

## 📝 Logs

Das System loggt wichtige Events:
- `[INIT]` - Initialisierung
- `[EVIDENCE]` - Evidence gefunden
- `[GHOST ID]` - Ghost identifiziert
- `[ANTI-CRASH]` - Crash verhindert
- `[ANTI-AFK]` - Actions durchgeführt
- `[MENU]` - Menu Aktionen

## ⚠️ Hinweise

1. **Auto-Evidence Scanner**
   - Benötigt Nähe zu Evidence-Quellen
   - Scan-Bereich: 50m Radius
   - Detection-Chancen sind realistisch simuliert

2. **Ghost Identifier**
   - Benötigt mindestens 1 Evidence
   - Mit 3 Evidence = 100% Identifikation
   - The Mimic hat immer Ghost Orbs (4. Evidence)

3. **Anti-Crash**
   - Läuft automatisch im Hintergrund
   - Monitort Memory, FPS, Entities
   - Automatische Cleanup bei Bedarf

4. **Anti-AFK**
   - Smart Mode empfohlen
   - Intervalle sind randomisiert
   - Aktionen sehen natürlich aus

## 🎯 Features in Entwicklung

- [ ] Ghost Room Finder
- [ ] Auto-Photo System
- [ ] Voice Recognition für Spirit Box
- [ ] Advanced Hunt Prediction
- [ ] Crucifix Auto-Placer
- [ ] Smudge Stick Timer

## 💡 Tipps

1. **Evidence Scanner**: Stelle sicher dass Auto-Identify aktiviert ist
2. **ESP**: Passe Max Distance an für Performance
3. **Anti-AFK**: Smart Mode ist am sichersten
4. **Anti-Crash**: Läuft automatisch, keine Einstellung nötig
5. **Player Cheats**: Kombiniere God Mode + Speed Hack für beste Ergebnisse

## 🤝 Support

Bei Problemen:
1. Prüfe Console Logs (`F8`)
2. Aktiviere Debug Mode
3. Prüfe ob alle Dateien vorhanden sind
4. Restart Resource: `/restart phasmophobia-cheat`

## 📜 License

Dieses Projekt ist nur für Bildungszwecke gedacht.

## 🎮 Viel Spaß!

Drücke **INSERT** und starte das Cheating! 👻🔍👤
