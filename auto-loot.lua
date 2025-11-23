-- Configuration
local DEBUG_MODE = true  -- Set to false to disable debug messages
local MAX_CORPSE_HISTORY = 20

-- Array to store processed corpse serials (max 20)
local processedCorpses = {}

-- Debug print function
local function debugPrint(message)
    if DEBUG_MODE then
        Messages.Print("[DEBUG] " .. message, 88)  -- 88 = cyan color for debug messages
    end
end

-- Function to check if a corpse has already been processed
local function isCorpseProcessed(corpseSerial)
    for _, serial in ipairs(processedCorpses) do
        if serial == corpseSerial then
            return true
        end
    end
    return false
end

-- Function to add a corpse to the processed list
local function addProcessedCorpse(corpseSerial)
    -- If array is full (20 corpses), remove the first (oldest) one
    if #processedCorpses >= MAX_CORPSE_HISTORY then
        table.remove(processedCorpses, 1)
    end
    -- Add the new corpse serial to the end
    table.insert(processedCorpses, corpseSerial)
end

local function lookForCorpses()
    local filter = { onground=true, rangemax=2, graphics={0x2006, 0x2007, 0x2008} }
    local corpses = Items.FindByFilter(filter)
    return corpses
end    

while true do
    local corpses = lookForCorpses()
    
    if corpses and #corpses > 0 then
        -- Count new corpses before spamming debug messages
        local newCorpseCount = 0
        for _, corpse in ipairs(corpses) do
            if not isCorpseProcessed(corpse.Serial) then
                newCorpseCount = newCorpseCount + 1
            end
        end
        
        if newCorpseCount > 0 then
            debugPrint("Found " .. newCorpseCount .. " new corpse(s) out of " .. #corpses .. " total")
        end
        
        -- Process each corpse found
        for _, corpse in ipairs(corpses) do
            -- Check if this is a new corpse (not already processed)
            if not isCorpseProcessed(corpse.Serial) then
                debugPrint("Processing corpse: " .. corpse.Serial)
                
                Pause(500)
                
                -- Re-check the corpse: verify it still exists AND is in range
                local freshCorpse = Items.FindBySerial(corpse.Serial)
                if freshCorpse and freshCorpse.Distance <= 2 then
                    debugPrint("Corpse in range, opening...")
                    
                    -- Mark this corpse as processed (only after confirming we can reach it)
                    addProcessedCorpse(corpse.Serial)
                    
                    -- IMPORTANT: Open the corpse container before looting
                    Player.UseObject(corpse.Serial)
                    Pause(800)  -- Wait for corpse to open
                    
                    local lootFilter = { 
                        RootContainer = corpse.Serial, graphics = { 
                            -- scroll
                            0x1F2F,0x1F3D,0x1F33,0x1F49,0x1F3E,0x1F3C,
                            -- reg
                            0x0F84,0x0F7B,0x0F85, 0x0F8C, 0x0F7A,
                            0x0F88, 0x0E21, 0x1078,  0x1079, 0x09F1, 0x1BD1, 0x09B9, 0x1081,  0x0F0F, 0x0F10, 0x0F11, 0x0F13, 0x0F15, 0x0F16, 0x0F18, 0x0F19, 0x0F25, 0x0EED, 0x0F5E, 0x13B9, 0x0F45, 0x0F5C, 0x13B2, 0x13FD, 0x1410, 0x1412, 0x13BB, 0x13C6, 0x13E5} }
                    local items = Items.FindByFilter(lootFilter)
                    if not items or #items == 0 then
                        Pause(500)
                        items = Items.FindByFilter(lootFilter)
                    end
                    
                    if items and #items > 0 then
                        -- Count valid items that can actually be looted
                        local validItemCount = 0
                        local lootedCount = 0
                        
                        for _, item in ipairs(items) do
                            if item and item.Serial and item.RootContainer == corpse.Serial then
                                validItemCount = validItemCount + 1
                            end
                        end
                        
                        debugPrint("Found " .. #items .. " total items, " .. validItemCount .. " valid to loot")
                        
                        for _, item in ipairs(items) do
                            -- Validate item exists and has a valid serial
                            if item and item.Serial then
                                -- Check if item is still in the corpse (not already moved)
                                if item.RootContainer == corpse.Serial then
                                    -- Re-verify item still exists before picking up
                                    local currentItem = Items.FindBySerial(item.Serial)
                                    if currentItem and currentItem.RootContainer == corpse.Serial then
                                        Player.PickUp(item.Serial, 1000)
                                        Pause(600)  -- Wait for pickup to complete
                                        Player.DropInBackpack()
                                        Pause(600)  -- Wait before next action to avoid "must wait" message
                                        lootedCount = lootedCount + 1
                                    else
                                        debugPrint("Item " .. item.Serial .. " moved or gone, skipping")
                                    end
                                end
                            end
                        end
                        debugPrint("Successfully looted " .. lootedCount .. " items from corpse")
                    end
                else
                    debugPrint("Corpse too far (distance: " .. (freshCorpse and freshCorpse.Distance or "gone") .. ")")
                    -- Don't mark as processed so we can retry when closer
                end
                
                -- Pause between processing different corpses
                Pause(300)
            end
        end
    end
    
    Pause(500)
end