-- Item Manager
-- Equipment Management, Auto-Pickup, Item Spawner

local ItemManager = {}
ItemManager.__index = ItemManager

-- Item Database
local ItemDatabase = {
    -- Equipment
    {id = "emf_reader", name = "EMF Reader", category = "equipment", model = 0x12345678, price = 45},
    {id = "flashlight", name = "Flashlight", category = "equipment", model = 0x12345679, price = 30},
    {id = "photo_camera", name = "Photo Camera", category = "equipment", model = 0x1234567A, price = 40},
    {id = "lighter", name = "Lighter", category = "equipment", model = 0x1234567B, price = 20},
    {id = "candle", name = "Candle", category = "equipment", model = 0x1234567C, price = 15},
    {id = "uv_light", name = "UV Light", category = "equipment", model = 0x1234567D, price = 35},
    {id = "crucifix", name = "Crucifix", category = "equipment", model = 0x1234567E, price = 30},
    {id = "spirit_box", name = "Spirit Box", category = "equipment", model = 0x1234567F, price = 50},
    {id = "salt", name = "Salt", category = "equipment", model = 0x12345680, price = 15},
    {id = "smudge_sticks", name = "Smudge Sticks", category = "equipment", model = 0x12345681, price = 15},
    {id = "thermometer", name = "Thermometer", category = "equipment", model = 0x12345682, price = 30},
    {id = "sanity_pills", name = "Sanity Pills", category = "equipment", model = 0x12345683, price = 20},
    {id = "strong_flashlight", name = "Strong Flashlight", category = "equipment", model = 0x12345684, price = 50},
    {id = "motion_sensor", name = "Motion Sensor", category = "equipment", model = 0x12345685, price = 100},
    {id = "sound_sensor", name = "Sound Sensor", category = "equipment", model = 0x12345686, price = 80},
    {id = "tripod", name = "Tripod", category = "equipment", model = 0x12345687, price = 50},
    {id = "head_camera", name = "Head Camera", category = "equipment", model = 0x12345688, price = 60},
    {id = "video_camera", name = "Video Camera", category = "equipment", model = 0x12345689, price = 50},
    {id = "dots_projector", name = "D.O.T.S Projector", category = "equipment", model = 0x1234568A, price = 65},
    {id = "parabolic_mic", name = "Parabolic Microphone", category = "equipment", model = 0x1234568B, price = 50},
    {id = "ghost_writing_book", name = "Ghost Writing Book", category = "equipment", model = 0x1234568C, price = 40},
    
    -- Cursed Objects
    {id = "ouija_board", name = "Ouija Board", category = "cursed", model = 0x1234568D},
    {id = "tarot_cards", name = "Tarot Cards", category = "cursed", model = 0x1234568E},
    {id = "music_box", name = "Music Box", category = "cursed", model = 0x1234568F},
    {id = "voodoo_doll", name = "Voodoo Doll", category = "cursed", model = 0x12345690},
    {id = "haunted_mirror", name = "Haunted Mirror", category = "cursed", model = 0x12345691},
    {id = "summoning_circle", name = "Summoning Circle", category = "cursed", model = 0x12345692},
    {id = "monkey_paw", name = "Monkey Paw", category = "cursed", model = 0x12345693},
    
    -- Collectibles
    {id = "bone", name = "Bone", category = "collectible", model = 0x12345694},
    {id = "dirty_water", name = "Dirty Water", category = "collectible", model = 0x12345695}
}

function ItemManager:new()
    local self = setmetatable({}, ItemManager)
    
    self.inventory = {}
    self.nearbyItems = {}
    
    self.settings = {
        autoPickup = false,
        autoPickupRadius = 3.0,
        autoPickupItems = {
            equipment = true,
            cursed = false,
            collectible = true
        },
        
        infiniteItems = false,
        itemESP = true,
        espRadius = 100.0,
        
        itemSpawner = false
    }
    
    self.stats = {
        itemsPickedUp = 0,
        itemsSpawned = 0,
        cursedObjectsUsed = 0
    }
    
    print("[ITEM MANAGER] System initialisiert")
    return self
end

-- Main Update
function ItemManager:update()
    -- Scan nearby items
    self:scanNearbyItems()
    
    -- Auto Pickup
    if self.settings.autoPickup then
        self:autoPickupItems()
    end
    
    -- Infinite Items
    if self.settings.infiniteItems then
        self:maintainInfiniteItems()
    end
end

-- Scan Nearby Items
function ItemManager:scanNearbyItems()
    self.nearbyItems = {}
    
    local player = PlayerPedId()
    local playerPos = GetEntityCoords(player)
    
    local objects = GetGamePool('CObject')
    
    for _, obj in ipairs(objects) do
        if DoesEntityExist(obj) then
            local objPos = GetEntityCoords(obj)
            local distance = #(playerPos - objPos)
            
            if distance <= self.settings.espRadius then
                local itemData = self:identifyItem(obj)
                
                if itemData then
                    table.insert(self.nearbyItems, {
                        entity = obj,
                        data = itemData,
                        position = objPos,
                        distance = distance
                    })
                end
            end
        end
    end
end

-- Identify Item
function ItemManager:identifyItem(entity)
    local model = GetEntityModel(entity)
    
    for _, item in ipairs(ItemDatabase) do
        if item.model == model then
            return item
        end
    end
    
    return nil
end

-- Auto Pickup
function ItemManager:autoPickupItems()
    local player = PlayerPedId()
    local playerPos = GetEntityCoords(player)
    
    for _, item in ipairs(self.nearbyItems) do
        if item.distance <= self.settings.autoPickupRadius then
            local category = item.data.category
            
            if self.settings.autoPickupItems[category] then
                self:pickupItem(item.entity, item.data)
            end
        end
    end
end

-- Pickup Item
function ItemManager:pickupItem(entity, itemData)
    if not DoesEntityExist(entity) then return false end
    
    -- Add to inventory
    self:addToInventory(itemData)
    
    -- Delete entity
    if NetworkHasControlOfEntity(entity) then
        DeleteEntity(entity)
    end
    
    self.stats.itemsPickedUp = self.stats.itemsPickedUp + 1
    
    print(string.format("[ITEM MANAGER] Picked up: %s", itemData.name))
    PlaySoundFrontend(-1, "PICK_UP", "HUD_FRONTEND_DEFAULT_SOUNDSET", true)
    
    return true
end

-- Add to Inventory
function ItemManager:addToInventory(itemData)
    if not self.inventory[itemData.id] then
        self.inventory[itemData.id] = {
            data = itemData,
            count = 0
        }
    end
    
    self.inventory[itemData.id].count = self.inventory[itemData.id].count + 1
end

-- Maintain Infinite Items
function ItemManager:maintainInfiniteItems()
    -- Stelle sicher dass wichtige Items immer verfügbar sind
    local essentialItems = {
        "emf_reader", "flashlight", "spirit_box", 
        "thermometer", "uv_light", "photo_camera"
    }
    
    for _, itemId in ipairs(essentialItems) do
        if not self.inventory[itemId] or self.inventory[itemId].count == 0 then
            self:spawnItem(itemId)
        end
    end
end

-- Spawn Item
function ItemManager:spawnItem(itemId, position)
    local itemData = nil
    
    for _, item in ipairs(ItemDatabase) do
        if item.id == itemId then
            itemData = item
            break
        end
    end
    
    if not itemData then
        print("[ITEM MANAGER] Unknown item: " .. itemId)
        return nil
    end
    
    -- Position
    local spawnPos = position
    if not spawnPos then
        local player = PlayerPedId()
        local playerPos = GetEntityCoords(player)
        local forward = GetEntityForwardVector(player)
        spawnPos = playerPos + forward * 2.0
    end
    
    -- Spawn
    local model = itemData.model
    
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(10)
    end
    
    local object = CreateObject(model, spawnPos.x, spawnPos.y, spawnPos.z, true, true, true)
    
    if DoesEntityExist(object) then
        PlaceObjectOnGroundProperly(object)
        FreezeEntityPosition(object, false)
        
        self.stats.itemsSpawned = self.stats.itemsSpawned + 1
        
        print(string.format("[ITEM MANAGER] Spawned: %s", itemData.name))
        
        return object
    end
    
    return nil
end

-- Spawn Equipment Set
function ItemManager:spawnEquipmentSet()
    local player = PlayerPedId()
    local playerPos = GetEntityCoords(player)
    local forward = GetEntityForwardVector(player)
    local right = vector3(-forward.y, forward.x, 0)
    
    local essentialItems = {
        "emf_reader", "flashlight", "spirit_box", "thermometer",
        "uv_light", "photo_camera", "dots_projector", "ghost_writing_book"
    }
    
    for i, itemId in ipairs(essentialItems) do
        local offset = right * ((i % 4) - 2) + forward * math.floor(i / 4) * 1.5
        local spawnPos = playerPos + offset
        self:spawnItem(itemId, spawnPos)
    end
    
    print("[ITEM MANAGER] ✓ Equipment set spawned")
end

-- Spawn Cursed Object
function ItemManager:spawnCursedObject(objectType)
    if not objectType then
        local cursedObjects = {
            "ouija_board", "tarot_cards", "music_box", "voodoo_doll",
            "haunted_mirror", "summoning_circle", "monkey_paw"
        }
        objectType = cursedObjects[math.random(1, #cursedObjects)]
    end
    
    return self:spawnItem(objectType)
end

-- Get Item Count
function ItemManager:getItemCount(itemId)
    if self.inventory[itemId] then
        return self.inventory[itemId].count
    end
    return 0
end

-- Get Nearby Items by Category
function ItemManager:getNearbyItemsByCategory(category)
    local items = {}
    
    for _, item in ipairs(self.nearbyItems) do
        if item.data.category == category then
            table.insert(items, item)
        end
    end
    
    return items
end

-- Find Cursed Objects
function ItemManager:findCursedObjects()
    return self:getNearbyItemsByCategory("cursed")
end

-- Find Bone
function ItemManager:findBone()
    for _, item in ipairs(self.nearbyItems) do
        if item.data.id == "bone" then
            return item
        end
    end
    return nil
end

-- Teleport to Item
function ItemManager:teleportToItem(itemId)
    for _, item in ipairs(self.nearbyItems) do
        if item.data.id == itemId then
            local player = PlayerPedId()
            SetEntityCoords(player, item.position.x, item.position.y, item.position.z, 
                false, false, false, false)
            
            print(string.format("[ITEM MANAGER] Teleported to: %s", item.data.name))
            return true
        end
    end
    
    print("[ITEM MANAGER] Item not found: " .. itemId)
    return false
end

-- Teleport to Bone
function ItemManager:teleportToBone()
    local bone = self:findBone()
    if bone then
        local player = PlayerPedId()
        SetEntityCoords(player, bone.position.x, bone.position.y, bone.position.z, 
            false, false, false, false)
        print("[ITEM MANAGER] ✓ Teleported to bone")
        return true
    end
    
    print("[ITEM MANAGER] Bone not found")
    return false
end

-- Teleport to Cursed Object
function ItemManager:teleportToCursedObject()
    local cursed = self:findCursedObjects()
    if #cursed > 0 then
        local obj = cursed[1]
        local player = PlayerPedId()
        SetEntityCoords(player, obj.position.x, obj.position.y, obj.position.z, 
            false, false, false, false)
        print(string.format("[ITEM MANAGER] ✓ Teleported to: %s", obj.data.name))
        return true
    end
    
    print("[ITEM MANAGER] No cursed objects found")
    return false
end

-- Draw Item ESP
function ItemManager:drawItemESP()
    if not self.settings.itemESP then return end
    
    for _, item in ipairs(self.nearbyItems) do
        local pos = item.position
        local screenPos = self:worldToScreen(pos)
        
        if screenPos and screenPos.onScreen then
            -- Icon basierend auf Kategorie
            local icon = "📦"
            local color = {255, 255, 100, 255}
            
            if item.data.category == "cursed" then
                icon = "💀"
                color = {255, 50, 255, 255}
            elseif item.data.id == "bone" then
                icon = "🦴"
                color = {255, 255, 255, 255}
            end
            
            -- Draw
            SetTextFont(0)
            SetTextScale(0.4, 0.4)
            SetTextColour(color[1], color[2], color[3], color[4])
            SetTextEntry("STRING")
            AddTextComponentString(string.format("%s %s\n%.1fm", 
                icon, item.data.name, item.distance))
            DrawText(screenPos.x, screenPos.y)
        end
    end
end

-- World to Screen
function ItemManager:worldToScreen(pos)
    local success, screenX, screenY = GetScreenCoordFromWorldCoord(pos.x, pos.y, pos.z)
    if success then
        return {x = screenX, y = screenY, onScreen = true}
    end
    return {x = 0, y = 0, onScreen = false}
end

-- Get All Items Database
function ItemManager:getAllItems()
    return ItemDatabase
end

-- Get Inventory
function ItemManager:getInventory()
    return self.inventory
end

-- Get Stats
function ItemManager:getStats()
    return self.stats
end

-- Clear Inventory
function ItemManager:clearInventory()
    self.inventory = {}
    print("[ITEM MANAGER] Inventory cleared")
end

return ItemManager
