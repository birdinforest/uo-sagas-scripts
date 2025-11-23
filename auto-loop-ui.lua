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

-- Initialize configuration with default values
function Config.init()
    -- Feature toggles
    Config.UI_ENABLED = true
    Config.DEBUG_MODE = true
    
    -- Operational settings
    Config.searchRange = 5  -- Start at max due to slider bug in game engine
    Config.maxCorpseHistory = 20
    Config.scanInterval = 500
    Config.corpseOpenDelay = 800
    Config.lootDelay = 600
    
    -- Runtime flags
    Config.isPaused = false
    
    -- Loot filter: Graphics IDs to loot
    Config.lootGraphics = {
        -- Scrolls
        0x1F2F, 0x1F3D, 0x1F33, 0x1F49, 0x1F3E, 0x1F3C,
        -- Reagents
        0x0F84, 0x0F7B, 0x0F85, 0x0F8C, 0x0F7A, 0x0F88, 0x0F86, 0x0F8D,
        -- Additional items
        0x0E21, 0x1078, 0x1079, 0x09F1, 0x1BD1, 0x09B9, 0x1081,
        0x0F0F, 0x0F10, 0x0F11, 0x0F13, 0x0F15, 0x0F16, 0x0F18,
        0x0F19, 0x0F25, 0x0EED, 0x0F5E, 0x13B9, 0x0F45, 0x0F5C,
        0x13B2, 0x13FD, 0x1410, 0x1412, 0x13BB, 0x13C6, 0x13E5
    }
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
    return {
        onground = true,
        rangemax = Config.getSearchRange(),
        graphics = {0x2006, 0x2007, 0x2008}
    }
end

-- Factory: Create loot filter for a specific corpse
function Config.getLootFilter(corpseSerial)
    return {
        RootContainer = corpseSerial,
        graphics = Config.lootGraphics
    }
end


-- ================================================================================
-- MODULE 2: STATE MANAGEMENT
-- ================================================================================
State = {}

-- Initialize state tracking
function State.init()
    -- Corpse tracking
    State.processedCorpses = {}
    State.seenCorpses = {}  -- Track all unique corpses ever seen (for accurate counting)
    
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
function State.incrementItemsLooted()
    State.stats.itemsLooted = State.stats.itemsLooted + 1
    State.current.itemsLooted = State.current.itemsLooted + 1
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
    
    State.incrementItemsLooted()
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

-- Initialize UI system
function UIModule.init()
    if not Config.UI_ENABLED then
        Messages.Print("UI Module: Disabled by configuration", 88)
        return false
    end
    
    -- Clean up any existing windows
    UI.DestroyAllWindows()
    
    -- Create main window
    uiWindow = UI.CreateWindow('autoLootDashboard', 'Auto Loot Monitor v2.0')
    uiWindow:SetPosition(100, 100)
    uiWindow:SetSize(420, 565)  -- Increased height to accommodate title bar spacing
    uiWindow:SetResizable(true)
    
    -- Build UI sections
    UIModule._buildStatusSection()
    UIModule._buildControlSection()
    UIModule._buildStatsSection()
    UIModule._buildProgressSection()
    UIModule._buildActivityLog()
    
    uiEnabled = true
    Messages.Print("UI Module: Initialized successfully", 68)  -- Green
    return true
end

-- Destroy UI
function UIModule.destroy()
    if uiWindow then
        UI.DestroyAllWindows()
        uiWindow = nil
        uiControls = {}
        uiEnabled = false
        Messages.Print("UI Module: Destroyed", 88)
    end
end

-- Check if UI is active
function UIModule.isEnabled()
    return uiEnabled and uiWindow ~= nil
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
    
    uiControls.progressBar = uiWindow:AddProgressBar(10, y, 390, 25)
    uiControls.progressBar:SetColor(0.5, 0.5, 0.5, 1)
    uiControls.progressBar:SetOverlay('Idle')
    
    y = y + 35
    
    -- Separator
    uiWindow:AddLabel(10, y, '-------------------------------------------')
end

-- Build activity log section
function UIModule._buildActivityLog()
    local y = 480  -- Adjusted for title bar spacing
    
    uiWindow:AddLabel(10, y, '--- Recent Activity ---')
    y = y + 25
    
    uiControls.logLabels = {}
    for i = 1, 4 do
        uiControls.logLabels[i] = uiWindow:AddLabel(15, y + (i-1) * 18, '')
    end
end


-- ================================================================================
-- MAIN SCRIPT
-- ================================================================================

-- Initialize all modules
Config.init()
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
