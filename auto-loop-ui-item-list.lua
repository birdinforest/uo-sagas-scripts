-- ================================================================================
-- AUTO SKIN AND LOOT SYSTEM v2.0
-- ================================================================================
-- A modular auto-looting system with optional UI for enhanced user experience
-- 
-- Architecture: Even though this is a single file, it's organized into logical
-- modules for maintainability and separation of concerns:
--   - Config: Configuration and settings management
--   - State: Runtime state tracking and statistics
--   - LootEngine: Core looting logic (UI-independent)
--   - UIModule: Optional visual interface
--   - Main: Orchestration and main loop
-- ================================================================================

-- ================================================================================
-- MODULE 1: CONFIGURATION
-- ================================================================================
Config = {}

-- Helper functions to build item database (defined before Config.init)

-- Initialize Rare Items
function Config.initRare()
    local db = Config.itemDatabase
    local item

    item = {}
    item.name = "Paragon Chest"
    item.category = "Rare"
    db[0x9FF8] = item

    item = {}
    item.name = "A Skill Scroll (A)"
    item.category = "Rare"
    db[0xFF3A] = item
end

-- Initialize Scrolls
function Config.initScrolls()
    local db = Config.itemDatabase
    local item
    
    item = {}
    item.name = "Recall Scroll"
    item.category = "Scrolls"
    db[0x1F2F] = item
    
    item = {}
    item.name = "Mark Scroll"
    item.category = "Scrolls"
    db[0x1F3D] = item
    
    item = {}
    item.name = "Gate Travel Scroll"
    item.category = "Scrolls"
    db[0x1F33] = item
    
    item = {}
    item.name = "Summon Creature Scroll"
    item.category = "Scrolls"
    db[0x1F49] = item
    
    item = {}
    item.name = "Magic Reflection Scroll"
    item.category = "Scrolls"
    db[0x1F3E] = item
    
    item = {}
    item.name = "Mana Drain Scroll"
    item.category = "Scrolls"
    db[0x1F3C] = item
end

-- Initialize Reagents
function Config.initReagents()
    local db = Config.itemDatabase
    local item
    
    item = {}
    item.name = "Garlic"
    item.category = "Reagents"
    db[0x0F84] = item
    
    item = {}
    item.name = "Blood Moss"
    item.category = "Reagents"
    db[0x0F7B] = item
    
    item = {}
    item.name = "Ginseng"
    item.category = "Reagents"
    db[0x0F85] = item
    
    item = {}
    item.name = "Sulfurous Ash"
    item.category = "Reagents"
    db[0x0F8C] = item
    
    item = {}
    item.name = "Black Pearl"
    item.category = "Reagents"
    db[0x0F7A] = item
    
    item = {}
    item.name = "Nightshade"
    item.category = "Reagents"
    db[0x0F88] = item
    
    item = {}
    item.name = "Mandrake Root"
    item.category = "Reagents"
    db[0x0F86] = item
    
    item = {}
    item.name = "Spider Silk"
    item.category = "Reagents"
    db[0x0F8D] = item
end

-- Initialize Medical
function Config.initMedical()
    local db = Config.itemDatabase
    local item
    
    item = {}
    item.name = "Bandages"
    item.category = "Medical"
    db[0x0E21] = item
end

-- Initialize Gems
function Config.initGems()
    local db = Config.itemDatabase
    local item
    
    item = {}
    item.name = "Citrine"
    item.category = "Gems"
    db[0x1078] = item
    
    item = {}
    item.name = "Ruby"
    item.category = "Gems"
    db[0x1079] = item
    
    item = {}
    item.name = "Star Sapphire"
    item.category = "Gems"
    db[0x09F1] = item
    
    item = {}
    item.name = "Diamond"
    item.category = "Gems"
    db[0x1BD1] = item
    
    item = {}
    item.name = "Amber"
    item.category = "Gems"
    db[0x09B9] = item
    
    item = {}
    item.name = "Emerald"
    item.category = "Gems"
    db[0x1081] = item

    item = {}
    item.name = "Amethyst"
    item.category = "Gems"
    db[0x0F16] = item
end

-- Initialize Weapons
function Config.initWeapons()
    local db = Config.itemDatabase
    local item
    
    item = {}
    item.name = "Broadsword"
    item.category = "Weapons"
    db[0x0F0F] = item
    
    item = {}
    item.name = "Double Axe"
    item.category = "Weapons"
    db[0x0F10] = item
    
    item = {}
    item.name = "Viking Sword"
    item.category = "Weapons"
    db[0x0F11] = item
    
    item = {}
    item.name = "Katana"
    item.category = "Weapons"
    db[0x0F13] = item
    
    item = {}
    item.name = "War Mace"
    item.category = "Weapons"
    db[0x0F15] = item
    
    item = {}
    item.name = "Longsword"
    item.category = "Weapons"
    db[0x0F18] = item
    
    item = {}
    item.name = "Scimitar"
    item.category = "Weapons"
    db[0x0F19] = item
    
    item = {}
    item.name = "Halberd"
    item.category = "Weapons"
    db[0x0F25] = item
    
    item = {}
    item.name = "Bardiche"
    item.category = "Weapons"
    db[0x0EED] = item
    
    item = {}
    item.name = "Spear"
    item.category = "Weapons"
    db[0x0F5E] = item
    
    item = {}
    item.name = "Bow"
    item.category = "Weapons"
    db[0x13B9] = item
    
    item = {}
    item.name = "Executioner's Axe"
    item.category = "Weapons"
    db[0x0F45] = item
    
    item = {}
    item.name = "Mace"
    item.category = "Weapons"
    db[0x0F5C] = item
end

-- Initialize Armor
function Config.initArmor()
    local db = Config.itemDatabase
    local item
    
    item = {}
    item.name = "Chainmail Coif"
    item.category = "Armor"
    db[0x13B2] = item
    
    item = {}
    item.name = "Ringmail Gloves"
    item.category = "Armor"
    db[0x13FD] = item
    
    item = {}
    item.name = "Plate Arms"
    item.category = "Armor"
    db[0x1410] = item
    
    item = {}
    item.name = "Plate Legs"
    item.category = "Armor"
    db[0x1412] = item
    
    item = {}
    item.name = "Chainmail Leggings"
    item.category = "Armor"
    db[0x13BB] = item
    
    item = {}
    item.name = "Leather Gorget"
    item.category = "Armor"
    db[0x13C6] = item
    
    item = {}
    item.name = "Studded Tunic"
    item.category = "Armor"
    db[0x13E5] = item
end

-- Initialize configuration with default values (calls helper functions above)
function Config.init()
    -- Feature toggles
    Config.UI_ENABLED = true
    Config.DEBUG_MODE = true
    
    -- Operational settings
    Config.searchRange = 5
    Config.maxCorpseHistory = 20
    Config.scanInterval = 500
    Config.corpseOpenDelay = 800
    Config.lootDelay = 600
    
    -- Runtime flags
    Config.isPaused = false
    
    -- Item database
    Config.itemDatabase = {}
    
    -- Build database using helper functions defined above
    Config.initRare()
    Config.initScrolls()
    Config.initReagents()
    Config.initMedical()
    Config.initGems()
    Config.initWeapons()
    Config.initArmor()
    
    -- Initialize derived data structures
    Config.lootGraphics = {}
    Config.itemList = {}
    Config.itemsByCategory = {}
    Config.itemsByCategory["Rare"] = {}
    Config.itemsByCategory["Scrolls"] = {}
    Config.itemsByCategory["Reagents"] = {}
    Config.itemsByCategory["Medical"] = {}
    Config.itemsByCategory["Gems"] = {}
    Config.itemsByCategory["Weapons"] = {}
    Config.itemsByCategory["Armor"] = {}
end

-- Helper function to add item to derived structures (called after init)
function Config.addItemToDerived(graphic)
    local item = Config.itemDatabase[graphic]
    if item then
        table.insert(Config.lootGraphics, graphic)
        
        local listItem = {}
        listItem.graphic = graphic
        listItem.name = item.name
        listItem.category = item.category
        table.insert(Config.itemList, listItem)
        
        local cat = item.category
        if Config.itemsByCategory[cat] then
            table.insert(Config.itemsByCategory[cat], item.name)
        end
    end
end

-- Build derived structures (called after init)
function Config.buildDerived()
    -- Manually add each graphic (avoiding pairs() which the game Lua doesn't support well)
    Config.addItemToDerived(0x9FF8)
    Config.addItemToDerived(0xFF3A)
    Config.addItemToDerived(0x1F2F)
    Config.addItemToDerived(0x1F3D)
    Config.addItemToDerived(0x1F33)
    Config.addItemToDerived(0x1F49)
    Config.addItemToDerived(0x1F3E)
    Config.addItemToDerived(0x1F3C)
    Config.addItemToDerived(0x0F84)
    Config.addItemToDerived(0x0F7B)
    Config.addItemToDerived(0x0F85)
    Config.addItemToDerived(0x0F8C)
    Config.addItemToDerived(0x0F7A)
    Config.addItemToDerived(0x0F88)
    Config.addItemToDerived(0x0F86)
    Config.addItemToDerived(0x0F8D)
    Config.addItemToDerived(0x0E21)
    Config.addItemToDerived(0x1078)
    Config.addItemToDerived(0x1079)
    Config.addItemToDerived(0x09F1)
    Config.addItemToDerived(0x1BD1)
    Config.addItemToDerived(0x09B9)
    Config.addItemToDerived(0x1081)
    Config.addItemToDerived(0x0F16)
    Config.addItemToDerived(0x0F0F)
    Config.addItemToDerived(0x0F10)
    Config.addItemToDerived(0x0F11)
    Config.addItemToDerived(0x0F13)
    Config.addItemToDerived(0x0F15)
    Config.addItemToDerived(0x0F18)
    Config.addItemToDerived(0x0F19)
    Config.addItemToDerived(0x0F25)
    Config.addItemToDerived(0x0EED)
    Config.addItemToDerived(0x0F5E)
    Config.addItemToDerived(0x13B9)
    Config.addItemToDerived(0x0F45)
    Config.addItemToDerived(0x0F5C)
    Config.addItemToDerived(0x13B2)
    Config.addItemToDerived(0x13FD)
    Config.addItemToDerived(0x1410)
    Config.addItemToDerived(0x1412)
    Config.addItemToDerived(0x13BB)
    Config.addItemToDerived(0x13C6)
    Config.addItemToDerived(0x13E5)
end

-- Getters with validation
function Config.getSearchRange()
    return math.max(1, math.min(5, Config.searchRange))
end

function Config.setSearchRange(value)
    Config.searchRange = math.max(1, math.min(5, math.floor(value)))
end

function Config.togglePause()
    Config.isPaused = not Config.isPaused
    return Config.isPaused
end

function Config.toggleDebug()
    Config.DEBUG_MODE = not Config.DEBUG_MODE
    return Config.DEBUG_MODE
end

-- Factory: Create corpse filter
function Config.getCorpseFilter()
    local filter = {}
    filter.onground = true
    filter.rangemax = Config.getSearchRange()
    filter.graphics = {}
    filter.graphics[1] = 0x2006
    filter.graphics[2] = 0x2007
    filter.graphics[3] = 0x2008
    return filter
end

-- Factory: Create loot filter for a specific corpse
function Config.getLootFilter(corpseSerial)
    local filter = {}
    filter.RootContainer = corpseSerial
    filter.graphics = Config.lootGraphics
    return filter
end

-- Get item name from graphic ID
function Config.getItemName(graphic)
    local item = Config.itemDatabase[graphic]
    if item then
        return item.name
    end
    return "Unknown Item (0x" .. string.format("%X", graphic) .. ")"
end

-- Get item category from graphic ID
function Config.getItemCategory(graphic)
    local item = Config.itemDatabase[graphic]
    if item then
        return item.category
    end
    return "Unknown"
end

-- Note: getItemsByCategory() and getCategorySummary() removed due to game Lua engine 
-- limitations with pairs(). Category info is pre-built in Config.itemsByCategory instead.


-- ================================================================================
-- MODULE 2: STATE MANAGEMENT
-- ================================================================================
State = {}

-- Initialize state tracking
function State.init()
    -- Corpse tracking
    State.processedCorpses = {}
    State.seenCorpses = {}  -- Track all unique corpses ever seen (for accurate counting)
    
    -- Item tracking (which item types have been found)
    State.itemsFoundByType = {}  -- Dictionary: graphic ID -> count
    
    -- Session statistics
    State.stats = {
        corpsesFound = 0,
        corpsesProcessed = 0,
        itemsLooted = 0,
        sessionStartTime = os.time(),
        lastCorpseTime = 0,
    }
    
    -- Current operation state
    State.current = {
        status = "Initializing",
        corpseSerial = nil,
        itemsFound = 0,
        itemsLooted = 0,
        progress = 0.0,
    }
    
    -- Activity log (ring buffer)
    State.activityLog = {}
    State.maxLogSize = 8
end

-- Check if corpse has been processed
function State.isCorpseProcessed(serial)
    for _, s in ipairs(State.processedCorpses) do
        if s == serial then
            return true
        end
    end
    return false
end

-- Check if corpse has been seen before (for accurate counting)
function State.hasSeenCorpse(serial)
    return State.seenCorpses[serial] ~= nil
end

-- Mark corpse as seen (returns true if this is first time seeing it)
function State.markCorpseSeen(serial)
    if not State.seenCorpses[serial] then
        State.seenCorpses[serial] = true
        State.stats.corpsesFound = State.stats.corpsesFound + 1
        return true  -- New corpse
    end
    return false  -- Already seen
end

-- Add corpse to processed list
function State.addProcessedCorpse(serial)
    -- Remove oldest if at max capacity
    if #State.processedCorpses >= Config.maxCorpseHistory then
        table.remove(State.processedCorpses, 1)
    end
    
    table.insert(State.processedCorpses, serial)
    State.stats.corpsesProcessed = State.stats.corpsesProcessed + 1
    State.stats.lastCorpseTime = os.time()
end

-- Update current status
function State.setStatus(status)
    State.current.status = status
    State.addToLog(status)
end

-- Begin processing a corpse
function State.beginCorpseProcessing(corpseSerial)
    State.current.corpseSerial = corpseSerial
    State.current.itemsFound = 0
    State.current.itemsLooted = 0
    State.current.progress = 0.0
end

-- Update progress (0.0 to 1.0)
function State.updateProgress(current, total)
    if total > 0 then
        State.current.progress = current / total
    else
        State.current.progress = 0.0
    end
end

-- Increment items looted counter
function State.incrementItemsLooted(itemGraphic)
    State.stats.itemsLooted = State.stats.itemsLooted + 1
    State.current.itemsLooted = State.current.itemsLooted + 1
    
    -- Track item by type
    if itemGraphic then
        State.itemsFoundByType[itemGraphic] = (State.itemsFoundByType[itemGraphic] or 0) + 1
    end
end

-- Add entry to activity log
function State.addToLog(message)
    local timestamp = os.date("%H:%M:%S")
    local entry = string.format("[%s] %s", timestamp, message)
    
    -- Insert at beginning
    table.insert(State.activityLog, 1, entry)
    
    -- Keep only last N entries
    while #State.activityLog > State.maxLogSize do
        table.remove(State.activityLog)
    end
end

-- Get session duration in seconds
function State.getSessionDuration()
    return os.time() - State.stats.sessionStartTime
end

-- Calculate items looted per minute
function State.getItemsPerMinute()
    local duration = State.getSessionDuration()
    if duration > 0 then
        return (State.stats.itemsLooted / duration) * 60
    end
    return 0
end

-- Get read-only snapshot for UI
function State.getSnapshot()
    return {
        status = State.current.status,
        corpsesFound = State.stats.corpsesFound,
        corpsesProcessed = State.stats.corpsesProcessed,
        itemsLooted = State.stats.itemsLooted,
        historySize = #State.processedCorpses,
        maxHistory = Config.maxCorpseHistory,
        progress = State.current.progress,
        activityLog = State.activityLog,
        sessionDuration = State.getSessionDuration(),
        itemsPerMinute = State.getItemsPerMinute(),
    }
end


-- ================================================================================
-- MODULE 3: LOOT ENGINE (Core Logic - UI Independent)
-- ================================================================================
LootEngine = {}

-- Debug print utility
local function debugPrint(message)
    if Config.DEBUG_MODE then
        Messages.Print("[DEBUG] " .. message, 88)  -- Cyan
    end
    State.addToLog(message)
end

-- Find corpses in range using configured filter
function LootEngine.findCorpses()
    local filter = Config.getCorpseFilter()
    local corpses = Items.FindByFilter(filter)
    
    if corpses and #corpses > 0 then
        -- Count only NEW (unique) corpses
        local newCorpseCount = 0
        for _, corpse in ipairs(corpses) do
            if State.markCorpseSeen(corpse.Serial) then
                newCorpseCount = newCorpseCount + 1
            end
        end
        
        if newCorpseCount > 0 then
            debugPrint("Found " .. newCorpseCount .. " NEW corpse(s) out of " .. #corpses .. " total")
        end
    end
    
    return corpses or {}
end

-- Process a single corpse
function LootEngine.processCorpse(corpse)
    -- Skip if already processed
    if State.isCorpseProcessed(corpse.Serial) then
        return false
    end
    
    debugPrint("Processing corpse: " .. corpse.Serial)
    State.beginCorpseProcessing(corpse.Serial)
    State.setStatus("Processing corpse")
    
    Pause(500)
    
    -- Re-verify corpse still exists and is in range
    local freshCorpse = Items.FindBySerial(corpse.Serial)
    if not freshCorpse or freshCorpse.Distance > Config.getSearchRange() then
        local dist = freshCorpse and freshCorpse.Distance or "gone"
        debugPrint("Corpse out of range (distance: " .. dist .. ")")
        State.setStatus("Corpse unreachable")
        return false
    end
    
    -- Mark as processed (before opening to avoid re-processing)
    State.addProcessedCorpse(corpse.Serial)
    
    -- Open corpse container
    debugPrint("Opening corpse...")
    Player.UseObject(corpse.Serial)
    Pause(Config.corpseOpenDelay)
    
    -- Loot all items from corpse
    local lootedCount = LootEngine.lootItems(corpse.Serial)
    
    debugPrint("Looted " .. lootedCount .. " items from corpse")
    State.setStatus("Corpse processed")
    Pause(300)
    
    return true
end

-- Loot all items from a corpse
function LootEngine.lootItems(corpseSerial)
    local lootFilter = Config.getLootFilter(corpseSerial)
    local items = Items.FindByFilter(lootFilter)
    
    -- Retry once if no items found (container might not be fully loaded)
    if not items or #items == 0 then
        Pause(500)
        items = Items.FindByFilter(lootFilter)
    end
    
    if not items or #items == 0 then
        debugPrint("No items to loot")
        return 0
    end
    
    -- Filter valid items (still in corpse)
    local validItems = {}
    for _, item in ipairs(items) do
        if item and item.Serial and item.RootContainer == corpseSerial then
            table.insert(validItems, item)
        end
    end
    
    State.current.itemsFound = #validItems
    debugPrint("Found " .. #validItems .. " items to loot")
    
    -- Loot each item
    local lootedCount = 0
    for i, item in ipairs(validItems) do
        if LootEngine.lootSingleItem(item, corpseSerial) then
            lootedCount = lootedCount + 1
        end
        State.updateProgress(i, #validItems)
    end
    
    return lootedCount
end

-- Loot a single item with validation
function LootEngine.lootSingleItem(item, corpseSerial)
    -- Verify item still in corpse
    if item.RootContainer ~= corpseSerial then
        debugPrint("Item not in corpse, skipping")
        return false
    end
    
    -- Re-verify item still exists
    local currentItem = Items.FindBySerial(item.Serial)
    if not currentItem or currentItem.RootContainer ~= corpseSerial then
        debugPrint("Item moved or gone, skipping")
        return false
    end
    
    -- Pick up and drop in backpack
    Player.PickUp(item.Serial, 1000)
    Pause(Config.lootDelay)
    Player.DropInBackpack()
    Pause(Config.lootDelay)
    
    State.incrementItemsLooted(item.Graphic)
    return true
end

-- Main scan and process routine (single iteration)
function LootEngine.scanAndProcess()
    -- Check pause state
    if Config.isPaused then
        State.setStatus("Paused")
        return
    end
    
    -- Scan for corpses
    State.setStatus("Scanning...")
    local corpses = LootEngine.findCorpses()
    
    if #corpses == 0 then
        State.setStatus("Idle - No corpses")
        return
    end
    
    -- Count new (unprocessed) corpses
    local newCount = 0
    for _, corpse in ipairs(corpses) do
        if not State.isCorpseProcessed(corpse.Serial) then
            newCount = newCount + 1
        end
    end
    
    if newCount > 0 then
        debugPrint(newCount .. " new corpse(s) found")
    end
    
    -- Process each new corpse
    for _, corpse in ipairs(corpses) do
        -- Check pause between corpses
        if Config.isPaused then
            State.setStatus("Paused")
            break
        end
        
        LootEngine.processCorpse(corpse)
    end
    
    State.setStatus("Idle")
end


-- ================================================================================
-- MODULE 4: UI MODULE (Optional Visual Interface)
-- ================================================================================
UIModule = {}

-- Private UI state
local uiWindow = nil
local uiControls = {}
local uiEnabled = false

-- Item Filters Window (separate)
local itemWindow = nil
local itemControls = {}
local itemWindowVisible = false

-- Initialize UI system
function UIModule.init()
    if not Config.UI_ENABLED then
        Messages.Print("UI Module: Disabled by configuration", 88)
        return false
    end
    
    -- Clean up any existing windows
    UI.DestroyAllWindows()
    
    -- Create main window (with items list)
    uiWindow = UI.CreateWindow('autoLootDashboard', 'Auto Loot Monitor v2.0')
    uiWindow:SetPosition(100, 100)
    uiWindow:SetSize(500, 700)  -- Larger to accommodate items list
    uiWindow:SetResizable(true)
    
    -- Build UI sections
    UIModule._buildStatusSection()
    UIModule._buildControlSection()
    UIModule._buildStatsSection()
    UIModule._buildProgressSection()
    UIModule._buildActivityLog()
    UIModule._buildItemsSection()
    
    uiEnabled = true
    Messages.Print("UI Module: Initialized successfully", 68)  -- Green
    return true
end

-- Destroy UI
function UIModule.destroy()
    if uiWindow or itemWindow then
        UI.DestroyAllWindows()
        uiWindow = nil
        uiControls = {}
        itemWindow = nil
        itemControls = {}
        uiEnabled = false
        itemWindowVisible = false
        Messages.Print("UI Module: Destroyed", 88)
    end
end

-- Check if UI is active
function UIModule.isEnabled()
    return uiEnabled and uiWindow ~= nil
end

-- Toggle item filters window
function UIModule.toggleItemWindow()
    if not uiEnabled then
        return
    end
    
    if itemWindowVisible and itemWindow then
        -- Hide item window
        itemWindow:Hide()
        itemWindowVisible = false
        if uiControls.showFiltersButton then
            uiControls.showFiltersButton:SetText('Show Item Filters')
        end
        Messages.Print("Item Filters window hidden", 88)
    else
        -- Show or create item window
        if not itemWindow then
            UIModule._initItemWindow()
        else
            itemWindow:Show()
        end
        itemWindowVisible = true
        if uiControls.showFiltersButton then
            uiControls.showFiltersButton:SetText('Hide Item Filters')
        end
        Messages.Print("Item Filters window shown", 68)
    end
end

-- Initialize item filters window
function UIModule._initItemWindow()
    itemWindow = UI.CreateWindow('itemFiltersWindow', 'Item Filters & Categories')
    itemWindow:SetPosition(530, 100)  -- Position to the right of main window
    itemWindow:SetSize(400, 800)  -- Taller to show all items
    itemWindow:SetResizable(true)
    
    -- Build item filters content
    UIModule._buildItemFiltersWindow()
    
    itemWindowVisible = true
    Messages.Print("Item Filters window created successfully", 68)
end

-- Update UI from current state (call in main loop)
function UIModule.update()
    if not UIModule.isEnabled() then
        return
    end
    
    local snapshot = State.getSnapshot()
    
    -- Update status label
    if uiControls.statusLabel then
        local statusText = "Status: " .. snapshot.status
        if Config.isPaused then
            statusText = statusText .. " [PAUSED]"
        end
        uiControls.statusLabel:SetText(statusText)
    end
    
    -- Update statistics labels
    if uiControls.corpsesFoundLabel then
        uiControls.corpsesFoundLabel:SetText("Unique Corpses Found: " .. snapshot.corpsesFound)
    end
    
    if uiControls.corpsesProcessedLabel then
        uiControls.corpsesProcessedLabel:SetText("Corpses Processed: " .. snapshot.corpsesProcessed)
    end
    
    if uiControls.itemsLootedLabel then
        uiControls.itemsLootedLabel:SetText("Items Looted: " .. snapshot.itemsLooted)
    end
    
    if uiControls.historyLabel then
        uiControls.historyLabel:SetText(string.format("History Buffer: %d/%d", 
            snapshot.historySize, snapshot.maxHistory))
    end
    
    -- Update session info
    if uiControls.sessionLabel then
        local minutes = math.floor(snapshot.sessionDuration / 60)
        local seconds = snapshot.sessionDuration % 60
        uiControls.sessionLabel:SetText(string.format("Session Time: %dm %ds", minutes, seconds))
    end
    
    if uiControls.rateLabel then
        uiControls.rateLabel:SetText(string.format("Loot Rate: %.1f items/min", 
            snapshot.itemsPerMinute))
    end
    
    -- Update progress bar
    if uiControls.progressBar then
        uiControls.progressBar:SetValue(snapshot.progress)
        local percent = math.floor(snapshot.progress * 100)
        
        if snapshot.progress >= 1.0 then
            uiControls.progressBar:SetOverlay("Complete")
            uiControls.progressBar:SetColor(0, 1, 0, 1)  -- Green
        elseif snapshot.progress > 0 then
            uiControls.progressBar:SetOverlay(percent .. "%")
            uiControls.progressBar:SetColor(1, 1, 0, 1)  -- Yellow
        else
            uiControls.progressBar:SetOverlay("Idle")
            uiControls.progressBar:SetColor(0.5, 0.5, 0.5, 1)  -- Gray
        end
    end
    
    -- Update activity log
    if uiControls.logLabels then
        for i = 1, #uiControls.logLabels do
            local logEntry = snapshot.activityLog[i] or ""
            uiControls.logLabels[i]:SetText(logEntry)
        end
    end
    
    -- Update range label (works with both slider and button fallback)
    if uiControls.rangeLabel then
        uiControls.rangeLabel:SetText('Search Range: ' .. Config.getSearchRange() .. ' tiles')
    end
    
    -- Update items list (labels are created during build, just update count if needed)
    if uiControls.itemsCountLabel and Config.itemList then
        local count = Config.itemList and #Config.itemList or 0
        uiControls.itemsCountLabel:SetText("Total: " .. tostring(count) .. " items")
    end
end

-- Build status section (top of window)
function UIModule._buildStatusSection()
    local y = 35  -- Increased from 10 to avoid window title bar overlap
    
    -- Main status indicator
    uiControls.statusLabel = uiWindow:AddLabel(10, y, 'Status: Initializing')
    y = y + 35
    
    -- Separator
    uiWindow:AddLabel(10, y, '-------------------------------------------')
    y = y + 25
end

-- Build control section (buttons and settings)
function UIModule._buildControlSection()
    local y = 95  -- Adjusted for title bar spacing
    
    -- Pause/Resume button
    uiControls.pauseButton = uiWindow:AddButton(10, y, 'Pause', 100, 30)
    uiControls.pauseButton:SetOnClick(function()
        local isPaused = Config.togglePause()
        uiControls.pauseButton:SetText(isPaused and 'Resume' or 'Pause')
        Messages.Print(isPaused and "[PAUSED] Script paused" or "[RESUMED] Script running", 
            isPaused and 33 or 68)
    end)
    
    -- Debug mode checkbox
    uiControls.debugCheckbox = uiWindow:AddCheckbox(120, y + 5, 'Debug Mode', Config.DEBUG_MODE)
    uiControls.debugCheckbox:SetOnCheckedChanged(function(checked)
        Config.DEBUG_MODE = checked
        Messages.Print('Debug mode: ' .. (checked and 'ON' or 'OFF'), 88)
    end)
    
    y = y + 45
    
    -- Range slider with label
    uiControls.rangeLabel = uiWindow:AddLabel(10, y, 'Search Range: ' .. Config.searchRange .. ' tiles')
    y = y + 25
    
    -- Try to create slider (may fail due to game engine bug)
    local sliderSuccess, sliderError = pcall(function()
        uiControls.rangeSlider = uiWindow:AddSlider(10, y, 1, 5, Config.searchRange, 380, 20)
        uiControls.rangeSlider:SetOnValueChanged(function(value)
            Config.setSearchRange(value)
            -- Label will update in main update loop
        end)
    end)
    
    -- Fallback: Create buttons if slider fails
    if not sliderSuccess then
        Messages.Print("Slider creation failed (game bug), using buttons instead", 33)
        local buttonX = 10
        for i = 1, 5 do
            local btn = uiWindow:AddButton(buttonX, y, tostring(i), 35, 20)
            btn:SetOnClick(function()
                Config.setSearchRange(i)
                Messages.Print("Search range set to " .. i, 88)
            end)
            buttonX = buttonX + 40
        end
    end
    
    y = y + 35
    
    -- Separator
    uiWindow:AddLabel(10, y, '-------------------------------------------')
end

-- Build statistics section
function UIModule._buildStatsSection()
    local y = 235  -- Adjusted for title bar spacing
    
    uiWindow:AddLabel(10, y, '--- Statistics ---')
    y = y + 25
    
    uiControls.corpsesFoundLabel = uiWindow:AddLabel(20, y, 'Unique Corpses Found: 0')
    y = y + 22
    
    uiControls.corpsesProcessedLabel = uiWindow:AddLabel(20, y, 'Corpses Processed: 0')
    y = y + 22
    
    uiControls.itemsLootedLabel = uiWindow:AddLabel(20, y, 'Items Looted: 0')
    y = y + 22
    
    uiControls.historyLabel = uiWindow:AddLabel(20, y, 'History Buffer: 0/20')
    y = y + 22
    
    uiControls.sessionLabel = uiWindow:AddLabel(20, y, 'Session Time: 0m 0s')
    y = y + 22
    
    uiControls.rateLabel = uiWindow:AddLabel(20, y, 'Loot Rate: 0.0 items/min')
    y = y + 30
    
    -- Separator
    uiWindow:AddLabel(10, y, '-------------------------------------------')
end

-- Build progress section
function UIModule._buildProgressSection()
    local y = 410  -- Adjusted for title bar spacing
    
    uiWindow:AddLabel(10, y, '--- Current Corpse Progress ---')
    y = y + 25
    
    uiControls.progressBar = uiWindow:AddProgressBar(10, y, 470, 25)
    uiControls.progressBar:SetColor(0.5, 0.5, 0.5, 1)
    uiControls.progressBar:SetOverlay('Idle')
    
    y = y + 35
    
    -- Separator
    uiWindow:AddLabel(10, y, '-------------------------------------------')
end

-- Build items list section (in main window)
function UIModule._buildItemsSection()
    local y = 600  -- After activity log section (with proper spacing)
    
    uiWindow:AddLabel(10, y, '--- Tracked Items ---')
    y = y + 25
    
    -- Create labels for each item dynamically based on actual item count
    uiControls.itemsLabels = {}
    local itemList = Config.itemList
    local itemCount = 0
    
    if itemList and #itemList > 0 then
        -- Create a label for each item
        for i = 1, #itemList do
            local listItem = itemList[i]
            if listItem and listItem.name then
                uiControls.itemsLabels[i] = uiWindow:AddLabel(15, y, '> ' .. listItem.name)
                y = y + 18  -- Space for each item line
                itemCount = itemCount + 1
            end
        end
    else
        -- No items configured
        uiControls.itemsLabels[1] = uiWindow:AddLabel(15, y, 'No items configured')
        y = y + 18
    end
    
    -- Total count label
    uiControls.itemsCountLabel = uiWindow:AddLabel(15, y, 'Total: ' .. tostring(itemCount) .. ' items')
end

-- Build item filters window with direct item list  
function UIModule._buildItemFiltersWindow()
    local y = 45  -- Start below title bar
    
    itemWindow:AddLabel(10, y, 'Loot Filter - All Tracked Items:')
    y = y + 30
    
    -- Check if database exists
    if not Config.itemDatabase then
        itemWindow:AddLabel(10, y, 'ERROR: Item database not initialized!')
        return
    end
    
    -- Initialize itemControls if needed
    if not itemControls then
        itemControls = {}
    end
    
    itemControls.itemLabels = {}
    local itemCount = 0
    
    -- Define categories in order
    local categoryOrder = {"Rare", "Scrolls", "Reagents", "Medical", "Gems", "Weapons", "Armor"}
    
    -- Add items by category (using pre-built lists - NO iteration needed!)
    for _, categoryName in ipairs(categoryOrder) do
        Messages.Print("[INFO] Processing category: " .. tostring(categoryName), 88)
        
        -- Get pre-built category list (built during Config.init where pairs() works)
        local categoryItems = Config.itemsByCategory[categoryName]
        
        if not categoryItems then
            Messages.Print("[WARN] No items list for category: " .. categoryName, 33)
            categoryItems = {}
        end
        
        local categoryCount = #categoryItems
        Messages.Print("[INFO] Found " .. tostring(categoryCount) .. " items in " .. categoryName, 88)
        
        -- Only show category if it has items
        if categoryCount > 0 then
            -- Category header
            itemWindow:AddLabel(10, y, '--- ' .. categoryName .. ' (' .. tostring(categoryCount) .. ' types) ---')
            y = y + 25
            
            Messages.Print("[INFO] Adding " .. tostring(categoryCount) .. " item labels for " .. categoryName, 88)
            
            -- Add each item
            for i = 1, categoryCount do
                local itemName = categoryItems[i]
                if itemName and type(itemName) == "string" then
                    itemWindow:AddLabel(25, y, '> ' .. itemName)
                else
                    itemWindow:AddLabel(25, y, '> [Invalid Item]')
                end
                y = y + 20
                itemCount = itemCount + 1
            end
            
            Messages.Print("[INFO] Finished adding items for " .. categoryName, 68)
            
            y = y + 10  -- Extra space between categories
        end
    end
    
    
    y = y + 10
    
    -- Add total count (just use itemCount we already have)
    itemControls.totalFilterLabel = itemWindow:AddLabel(10, y, 'Total: ' .. tostring(itemCount) .. ' item types')
    
    y = y + 30
    
    -- Separator
    itemWindow:AddLabel(10, y, '-------------------------------------------')
    y = y + 30
    
    -- Summary stats
    itemWindow:AddLabel(10, y, 'Session Statistics:')
    y = y + 25
    
    itemControls.itemsLootedTotal = itemWindow:AddLabel(20, y, 'Total Items Looted: 0')
    y = y + 22
    
    itemControls.mostLootedCategory = itemWindow:AddLabel(20, y, 'Most Looted Category: N/A')
    
    Messages.Print("Item window built successfully with " .. tostring(itemCount) .. " items", 68)
end

-- No longer needed - removed expand/collapse functionality

-- Build activity log section
function UIModule._buildActivityLog()
    local y = 480  -- After progress section
    
    uiWindow:AddLabel(10, y, '--- Recent Activity ---')
    y = y + 25
    
    uiControls.logLabels = {}
    for i = 1, 4 do
        uiControls.logLabels[i] = uiWindow:AddLabel(15, y + (i-1) * 18, '')
    end
    
    -- Add separator after activity log to separate from tracked items
    -- Last label ends at: y + (4-1)*18 + 18 = y + 72
    -- Separator should be after that
    y = y + (4 * 18) + 15  -- After all 4 log labels + extra spacing
    uiWindow:AddLabel(10, y, '-------------------------------------------')
end


-- ================================================================================
-- MAIN SCRIPT
-- ================================================================================

-- Initialize all modules
Config.init()
Config.buildDerived()
State.init()

-- Try to initialize UI (gracefully fails if disabled)
UIModule.init()

-- Print startup banner
Messages.Print("=========================================", 68)
Messages.Print("  Auto Loot System v2.0 - STARTED", 68)
Messages.Print("=========================================", 68)
Messages.Print("UI: " .. (UIModule.isEnabled() and "ENABLED" or "DISABLED"), 68)
Messages.Print("Debug: " .. (Config.DEBUG_MODE and "ON" or "OFF"), 88)
Messages.Print("Range: " .. Config.getSearchRange() .. " tiles", 88)
Messages.Print("=========================================", 68)

-- Mark as ready
State.setStatus("Ready")

-- ================================================================================
-- MAIN LOOP
-- ================================================================================
while true do
    -- Core functionality (always runs regardless of UI)
    LootEngine.scanAndProcess()
    
    -- Update UI if enabled
    if UIModule.isEnabled() then
        UIModule.update()
    end
    
    -- Wait before next iteration (required for UI rendering)
    Pause(Config.scanInterval)
end

-- ================================================================================
-- END OF SCRIPT
-- ================================================================================
-- Note: Cleanup code here would never execute due to infinite loop above.
-- To stop script, use the game's script stop command.
-- ================================================================================
