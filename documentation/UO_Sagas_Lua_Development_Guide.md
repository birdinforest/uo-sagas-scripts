# UO Sagas Shard - Lua Script Development Guide

## Overview

This guide documents specific limitations, patterns, and best practices for developing Lua scripts for the Ultima Online Sagas shard. Based on practical development experience and testing.

---

## Known Limitations & Issues

### 1. **Pairs() Function Limitations**

**Issue**: The `pairs()` function does not work reliably in the UO Sagas Lua engine.

**Impact**: Cannot iterate through dictionary/table key-value pairs in a predictable way.

**Solution**: 
- Use explicit arrays (`ipairs()`) instead of hash tables where order matters
- Manually maintain ordered lists of keys/graphics when needed
- Build ordered arrays during initialization where `pairs()` might work

**Example - DON'T DO THIS:**
```lua
for graphic, item in pairs(Config.itemDatabase) do
    -- May fail or return items in unpredictable order
end
```

**Example - DO THIS INSTEAD:**
```lua
-- Build ordered list during init
Config.itemOrder = {0x9FF8, 0xFF3A, 0x1F2F, ...}

-- Then iterate with ipairs()
for i, graphic in ipairs(Config.itemOrder) do
    local item = Config.itemDatabase[graphic]
    -- Process item
end
```

### 2. **UI Label Methods Not Available**

**Issue**: Certain UI label methods like `SetWordWrap()` are not available in the SDK.

**Error Example**: 
```
attempt to call a nil value (method 'SetWordWrap')
```

**Solution**:
- Check available methods before using them
- Use multiple labels instead of word-wrapping a single label
- Display text in multiple lines manually by creating separate label controls

**Example:**
```lua
-- DON'T DO THIS:
label:SetWordWrap(true)  -- Will fail

-- DO THIS INSTEAD:
-- Create multiple labels for multi-line text
for i = 1, lineCount do
    labels[i] = uiWindow:AddLabel(x, y + (i-1) * 18, textLines[i])
end
```

### 3. **Container Item Loading Delays**

**Issue**: Items in containers (corpses, backpacks) may not be immediately available after opening.

**Impact**: `Items.FindByFilter()` may return empty results immediately after opening a container.

**Solution**: 
- Add retry logic with delays
- Wait 500-800ms after opening containers before searching for items
- Verify items still exist before processing them

**Example:**
```lua
-- Open container
Player.UseObject(corpse.Serial)
Pause(800)  -- Wait for container to fully load

-- Retry if no items found
local items = Items.FindByFilter(filter)
if not items or #items == 0 then
    Pause(500)
    items = Items.FindByFilter(filter)  -- Retry
end
```

### 4. **Module/Require Not Supported**

**Issue**: The `require()` function for loading modules is disabled for security reasons.

**Impact**: Cannot split code into separate module files.

**Solution**:
- Keep all code in a single script file
- Use a global namespace object (e.g., `MyLib = {}`) for shared utilities
- Manually execute shared library scripts to populate globals before main script runs

---

## SDK Usage Patterns

### Item Finding Patterns

#### Finding Items by Container
```lua
-- Find all items in a specific container (backpack, corpse, etc.)
local filter = {
    RootContainer = containerSerial  -- Serial of the container
}
local items = Items.FindByFilter(filter)
```

#### Finding Items by Graphic ID
```lua
-- Find items by graphic type
local filter = {
    onground = false,  -- Items in containers, not on ground
    graphics = {0x0F0F, 0x0F10}  -- Array of graphic IDs
}
local items = Items.FindByFilter(filter)
```

#### Finding Player's Backpack
```lua
-- Method 1: Using Player.Backpack (preferred)
local backpack = Player.Backpack
if backpack and backpack.Serial then
    local backpackSerial = backpack.Serial
end

-- Method 2: Using layer
local backpack = Items.FindByLayer(21)  -- Backpack layer

-- Method 3: Using graphic ID
local filter = {
    onground = false,
    graphics = {0x0e75}  -- Backpack graphic
}
local items = Items.FindByFilter(filter)
if items and #items > 0 then
    local backpack = items[1]
end
```

### Skill Usage Patterns

#### Using Skills on Items
```lua
-- Use a skill that requires targeting an item
if Skills.Use("Item Identification") then
    if Targeting.WaitForTarget(2000) then
        Targeting.Target(item.Serial)
        Pause(1500)  -- Wait for skill to complete
    end
end
```

### UI Development Patterns

#### Creating a Window with Sections
```lua
-- Create main window
uiWindow = UI.CreateWindow('windowId', 'Window Title')
uiWindow:SetPosition(100, 100)
uiWindow:SetSize(500, 700)
uiWindow:SetResizable(true)

-- Build sections in order
local y = 35  -- Start below title bar
buildStatusSection(y)
y = y + 60
buildControlsSection(y)
y = y + 100
buildDataSection(y)
```

#### Dynamic Label Creation
```lua
-- Create labels dynamically based on data
local labels = {}
local y = 100

for i = 1, #dataArray do
    labels[i] = uiWindow:AddLabel(15, y, dataArray[i].name)
    y = y + 18  -- 18px spacing between lines
end
```

#### Updating UI in Main Loop
```lua
-- Update function called in main loop
function UIModule.update()
    if not UIModule.isEnabled() then
        return
    end
    
    local snapshot = State.getSnapshot()
    
    -- Update labels
    if uiControls.statusLabel then
        uiControls.statusLabel:SetText("Status: " .. snapshot.status)
    end
    
    -- Update multiple labels
    if uiControls.dataLabels then
        for i = 1, #uiControls.dataLabels do
            local value = dataArray[i] or ""
            uiControls.dataLabels[i]:SetText(value)
        end
    end
end

-- In main loop:
while true do
    -- Core logic
    processGameLogic()
    
    -- Update UI
    if UIModule.isEnabled() then
        UIModule.update()
    end
    
    Pause(500)  -- Required for UI rendering
end
```

---

## Best Practices

### 1. **Data Structure Organization**

**Use Ordered Arrays for Iteration:**
```lua
-- Prefer explicit ordered arrays
Config.itemOrder = {
    0x9FF8,  -- Rare items
    0xFF3A,
    0x1F2F,  -- Scrolls
    -- etc.
}

-- Then iterate with ipairs()
for i, graphic in ipairs(Config.itemOrder) do
    processItem(graphic)
end
```

**Build Derived Structures Explicitly:**
```lua
-- During initialization, build all needed structures
function Config.init()
    -- Primary storage
    Config.itemDatabase = {}
    
    -- Populate
    Config.initScrolls()
    Config.initWeapons()
    -- etc.
    
    -- Build derived structures
    Config.itemList = {}
    Config.itemsByCategory = {}
    Config.lootGraphics = {}
end

function Config.buildDerived()
    -- Explicitly build derived data in known order
    for i, graphic in ipairs(Config.itemOrder) do
        local item = Config.itemDatabase[graphic]
        if item then
            table.insert(Config.itemList, {
                graphic = graphic,
                name = item.name,
                category = item.category
            })
        end
    end
end
```

### 2. **Error Handling & Validation**

**Always Validate Items Before Use:**
```lua
function processItem(item)
    -- Re-verify item still exists
    local currentItem = Items.FindBySerial(item.Serial)
    if not currentItem then
        Messages.Print("Item no longer exists", 33)  -- Red
        return false
    end
    
    -- Verify item is still in expected location
    if currentItem.RootContainer ~= expectedContainer then
        Messages.Print("Item moved", 33)
        return false
    end
    
    -- Process item
    return true
end
```

**Add Retry Logic for Network Operations:**
```lua
function openAndLootCorpse(corpse)
    Player.UseObject(corpse.Serial)
    Pause(800)  -- Wait for container to open
    
    -- Retry finding items if first attempt fails
    local items = Items.FindByFilter(filter)
    if not items or #items == 0 then
        Pause(500)
        items = Items.FindByFilter(filter)  -- Retry
    end
    
    if items and #items > 0 then
        -- Process items
    end
end
```

### 3. **UI Development Best Practices**

**Separate UI Building from Logic:**
```lua
-- Separate modules for clarity
Config = {}    -- Configuration and data
State = {}     -- Runtime state
LootEngine = {}  -- Core game logic (UI-independent)
UIModule = {}  -- UI presentation only

-- UI should only display, not control core logic
```

**Use Color Codes for Messages:**
```lua
Messages.Print("Success message", 68)   -- Green
Messages.Print("Info message", 88)      -- Cyan
Messages.Print("Warning message", 33)   -- Red
Messages.Print("Error message", 33)     -- Red
```

**Position Elements with Consistent Spacing:**
```lua
-- Use consistent spacing values
local LABEL_HEIGHT = 18
local SECTION_SPACING = 25
local SUBSECTION_SPACING = 10

function buildSection(startY)
    local y = startY
    uiWindow:AddLabel(10, y, 'Section Header')
    y = y + SECTION_SPACING
    
    for i = 1, itemCount do
        uiWindow:AddLabel(15, y, itemNames[i])
        y = y + LABEL_HEIGHT
    end
    
    return y + SUBSECTION_SPACING  -- Return end position
end
```

### 4. **Script Organization Patterns**

**Modular Structure (Single File):**
```lua
-- ================================================================================
-- MODULE 1: CONFIGURATION
-- ================================================================================
Config = {}

function Config.init()
    -- Configuration initialization
end

-- ================================================================================
-- MODULE 2: STATE MANAGEMENT
-- ================================================================================
State = {}

function State.init()
    -- State initialization
end

-- ================================================================================
-- MODULE 3: CORE LOGIC
-- ================================================================================
LootEngine = {}

function LootEngine.process()
    -- Core game logic
end

-- ================================================================================
-- MODULE 4: UI
-- ================================================================================
UIModule = {}

function UIModule.init()
    -- UI initialization
end

-- ================================================================================
-- MAIN SCRIPT
-- ================================================================================
Config.init()
State.init()
UIModule.init()

while true do
    LootEngine.process()
    UIModule.update()
    Pause(500)
end
```

### 5. **Item Name Checking Patterns**

**Case-Insensitive String Matching:**
```lua
function isUnidentified(item)
    if not item or not item.Name then
        return false
    end
    
    local name = string.lower(item.Name)
    return string.find(name, "unidentified") ~= nil
end
```

### 6. **Main Loop Patterns**

**Always Include Pause in Loops:**
```lua
while true do
    -- Process game logic
    processGameLogic()
    
    -- Update UI if enabled
    if UIModule.isEnabled() then
        UIModule.update()
    end
    
    -- REQUIRED: Pause for UI rendering and to prevent CPU overload
    Pause(Config.scanInterval)
end
```

---

## Common SDK Functions Reference

### Items
- `Items.FindByLayer(layer)` - Find item by equipment layer
- `Items.FindBySerial(serial)` - Find item by serial number
- `Items.FindByType(graphic)` - Find item by graphic ID
- `Items.FindByName(name)` - Find item by name
- `Items.FindByFilter(filter)` - Find items matching filter criteria

### Player Actions
- `Player.UseObject(serial)` - Use/interact with object
- `Player.PickUp(serial, amount)` - Pick up item
- `Player.DropInBackpack()` - Drop held item into backpack
- `Player.ClickObject(serial)` - Click on object

### Skills
- `Skills.Use(skillName)` - Use a skill (returns boolean)
- `Skills.GetValue(skillName)` - Get skill value

### Targeting
- `Targeting.WaitForTarget(timeoutMs)` - Wait for target cursor
- `Targeting.Target(serial)` - Target an object
- `Targeting.TargetSelf()` - Target self
- `Targeting.TargetLast()` - Target last target

### UI
- `UI.CreateWindow(id, title)` - Create a window
- `uiWindow:AddLabel(x, y, text)` - Add label
- `uiWindow:AddButton(x, y, text, width, height)` - Add button
- `uiWindow:AddCheckbox(x, y, text, checked)` - Add checkbox
- `uiWindow:AddProgressBar(x, y, width, height)` - Add progress bar
- `UI.DestroyAllWindows()` - Destroy all windows

### Messages
- `Messages.Print(text, color)` - Print message with color code

---

## Debugging Tips

1. **Use Color-Coded Messages:**
   ```lua
   Messages.Print("[DEBUG] Processing item: " .. item.Name, 88)  -- Cyan
   Messages.Print("[ERROR] Failed to process", 33)  -- Red
   ```

2. **Add Status Messages in State:**
   ```lua
   function State.setStatus(status)
       State.current.status = status
       State.addToLog(status)  -- Track in activity log
   end
   ```

3. **Validate Data Structures:**
   ```lua
   if not Config.itemDatabase then
       Messages.Print("[ERROR] Item database not initialized!", 33)
       return
   end
   ```

4. **Test with Small Data Sets First:**
   - Start with 2-3 items in each category
   - Verify display and processing works
   - Then add full item lists

---

## Performance Considerations

1. **Minimize Items.FindByFilter() Calls:**
   - Cache results when possible
   - Batch operations together
   - Don't search repeatedly in tight loops

2. **Use Appropriate Delays:**
   ```lua
   Config.scanInterval = 500      -- Main loop pause
   Config.corpseOpenDelay = 800   -- Wait for container to open
   Config.lootDelay = 600         -- Delay between looting actions
   ```

3. **Limit UI Updates:**
   - Only update UI in main loop
   - Don't recreate UI elements unnecessarily
   - Update only changed values

---

## Conclusion

This guide captures the specific quirks and patterns that work well with the UO Sagas shard's Lua implementation. When in doubt, test with small examples and build up gradually. The SDK has some limitations, but with proper patterns and workarounds, you can build robust and maintainable scripts.

**Key Takeaways:**
- Avoid `pairs()` - use ordered arrays with `ipairs()` instead
- Add delays and retries for container/item operations
- Validate items before processing them
- Use modular code structure even in single files
- Test UI methods before using them
- Always include pauses in loops

---

*Last Updated: Based on development experience with auto-loop-ui.lua and id-all-stuff-in-bag.lua scripts*

