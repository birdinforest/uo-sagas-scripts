-- ================================================================================
-- AUTO IDENTIFY ITEMS IN BACKPACK
-- ================================================================================
-- This script identifies all unidentified items in the player's backpack
-- using the Item Identification skill.
-- ================================================================================

-- Configuration
local BACKPACK_GRAPHIC = 0x0e75
local IDENTIFY_SKILL_NAME = "Item Identification"
local IDENTIFY_DELAY = 1500  -- Delay after using identification skill (ms)
local RETRY_DELAY = 500      -- Delay between retries if item still unidentified (ms)
local MAX_RETRIES = 20       -- Maximum attempts to identify a single item

-- Find player's backpack
local function getBackpack()
    -- Try using Player.Backpack first (preferred method)
    if Player.Backpack and Player.Backpack.Serial then
        return Player.Backpack
    end
    
    -- Fallback: Find backpack by layer
    local backpack = Items.FindByLayer(21)  -- Backpack layer
    if backpack and backpack.Serial then
        return backpack
    end
    
    -- Fallback: Find by graphic ID (not on ground, should be equipped/contained)
    local filter = {onground=false, graphics={BACKPACK_GRAPHIC}}
    local items = Items.FindByFilter(filter)
    if items and #items > 0 then
        -- Find the one that's our backpack (should be in backpack layer or have us as owner)
        for _, item in ipairs(items) do
            if item and item.Serial then
                return item
            end
        end
    end
    
    return nil
end

-- Get all items in backpack
local function getBackpackItems(backpackSerial)
    if not backpackSerial then
        return {}
    end
    
    local filter = {RootContainer = backpackSerial}
    local items = Items.FindByFilter(filter)
    
    -- Retry once if no items found (container might not be fully loaded)
    if not items or #items == 0 then
        Pause(500)
        items = Items.FindByFilter(filter)
    end
    
    return items or {}
end

-- Check if item name contains "Unidentified"
local function isUnidentified(item)
    if not item or not item.Name then
        return false
    end
    
    local name = string.lower(item.Name)
    return string.find(name, "unidentified") ~= nil
end

-- Identify a single item using Item Identification skill
local function identifyItem(item)
    if not item or not item.Serial then
        return false
    end
    
    -- Re-verify item still exists
    local currentItem = Items.FindBySerial(item.Serial)
    if not currentItem then
        Messages.Print("Item no longer exists, skipping", 33)  -- Red
        return false
    end
    
    -- Use Item Identification skill
    if not Skills.Use(IDENTIFY_SKILL_NAME) then
        Messages.Print("Failed to use " .. IDENTIFY_SKILL_NAME .. " skill", 33)
        return false
    end
    
    -- Wait for target cursor
    if not Targeting.WaitForTarget(2000) then
        Messages.Print("Target cursor timeout", 33)
        return false
    end
    
    -- Target the item
    if not Targeting.Target(item.Serial) then
        Messages.Print("Failed to target item", 33)
        return false
    end
    
    -- Wait for identification to complete
    Pause(IDENTIFY_DELAY)
    
    return true
end

-- Identify an item with retry logic
local function identifyItemWithRetry(item)
    if not item or not item.Serial then
        return false
    end
    
    local attempts = 0
    while attempts < MAX_RETRIES do
        -- Check if still unidentified
        local currentItem = Items.FindBySerial(item.Serial)
        if not currentItem then
            Messages.Print("Item no longer exists", 33)
            return false
        end
        
        if not isUnidentified(currentItem) then
            -- Item is now identified!
            Messages.Print("Successfully identified: " .. (currentItem.Name or "Unknown"), 68)  -- Green
            return true
        end
        
        -- Try to identify
        if identifyItem(currentItem) then
            attempts = attempts + 1
            Messages.Print("Identification attempt " .. attempts .. " on item...", 88)  -- Cyan
        else
            Messages.Print("Failed to identify item", 33)
            break
        end
        
        -- Wait before checking again
        Pause(RETRY_DELAY)
    end
    
    if attempts >= MAX_RETRIES then
        Messages.Print("Max retries reached for item " .. item.Serial, 33)
    end
    
    return false
end

-- Main identification routine
local function identifyAllItems()
    Messages.Print("=========================================", 68)  -- Green
    Messages.Print("  Starting Item Identification", 68)
    Messages.Print("=========================================", 68)
    
    -- Get backpack
    local backpack = getBackpack()
    if not backpack or not backpack.Serial then
        Messages.Print("ERROR: Could not find backpack!", 33)  -- Red
        return false
    end
    
    Messages.Print("Found backpack: Serial " .. backpack.Serial, 88)  -- Cyan
    
    -- Get all items in backpack
    local items = getBackpackItems(backpack.Serial)
    if not items or #items == 0 then
        Messages.Print("No items found in backpack", 88)
        return true  -- Success (nothing to identify)
    end
    
    Messages.Print("Found " .. #items .. " items in backpack", 88)
    
    -- Filter for unidentified items
    local unidentifiedItems = {}
    for _, item in ipairs(items) do
        if item and item.Serial and isUnidentified(item) then
            table.insert(unidentifiedItems, item)
        end
    end
    
    if #unidentifiedItems == 0 then
        Messages.Print("No unidentified items found!", 68)  -- Green
        return true
    end
    
    Messages.Print("Found " .. #unidentifiedItems .. " unidentified item(s)", 88)
    
    -- Identify each item
    local identifiedCount = 0
    for i, item in ipairs(unidentifiedItems) do
        Messages.Print(string.format("Processing item %d/%d...", i, #unidentifiedItems), 88)
        
        if identifyItemWithRetry(item) then
            identifiedCount = identifiedCount + 1
        end
        
        -- Small delay between items
        Pause(300)
    end
    
    -- Verify all items are identified
    Messages.Print("Verifying all items are identified...", 88)
    Pause(1000)  -- Wait for any pending identifications
    
    local remainingUnidentified = {}
    local allItems = getBackpackItems(backpack.Serial)
    for _, item in ipairs(allItems) do
        if item and item.Serial and isUnidentified(item) then
            table.insert(remainingUnidentified, item)
        end
    end
    
    -- Display results
    if #remainingUnidentified == 0 then
        Messages.Print("=========================================", 68)
        Messages.Print("  Great! All ID done", 68)
        Messages.Print("=========================================", 68)
        Messages.Print("Successfully identified " .. identifiedCount .. " item(s)", 68)
        return true
    else
        Messages.Print("WARNING: " .. #remainingUnidentified .. " item(s) still unidentified", 33)
        return false
    end
end

-- Run the identification routine
identifyAllItems()

