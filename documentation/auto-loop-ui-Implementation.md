# Auto Loop UI - Implementation Documentation

## Overview

`auto-loop-ui.lua` is a modular auto-looting system for Ultima Online Sagas shard with an integrated UI. It automatically finds and loots corpses, collects specified items, and provides real-time statistics and monitoring through a graphical interface.

**Version**: 2.0  
**Purpose**: Automated corpse looting with item filtering and UI monitoring  
**Language**: Lua (UO Sagas SDK)

---

## Architecture

The script is organized into logical modules within a single file, following a clean separation of concerns:

```
┌─────────────────────────────────────────┐
│         MAIN SCRIPT                      │
│  - Initialization                        │
│  - Main Loop                             │
└─────────────────────────────────────────┘
           │
           ├──────────────────┬──────────────┐
           │                  │              │
    ┌──────▼──────┐   ┌──────▼──────┐  ┌───▼──────┐
    │   Config    │   │    State    │  │UIModule  │
    │   Module    │   │   Module    │  │  Module  │
    └──────┬──────┘   └──────┬──────┘  └───┬──────┘
           │                  │              │
           └──────────────────┴──────────────┘
                        │
              ┌─────────▼─────────┐
              │   LootEngine      │
              │   Module          │
              │ (Core Logic)      │
              └───────────────────┘
```

---

## Module Structure

### MODULE 1: Config (Configuration & Settings)

**Purpose**: Manages all configuration, item database, and settings.

**Key Components**:

#### Item Database Structure
```lua
Config.itemDatabase = {
    [0x9FF8] = {name = "Paragon Chest", category = "Rare"},
    [0x1F2F] = {name = "Recall Scroll", category = "Scrolls"},
    -- ... etc
}
```

#### Initialization Functions
- `Config.initRare()` - Defines rare items (Paragon Chest, Skill Scroll)
- `Config.initScrolls()` - Defines scrolls (Recall, Mark, Gate Travel, etc.)
- `Config.initReagents()` - Defines reagents (Garlic, Blood Moss, etc.)
- `Config.initMedical()` - Defines medical items (Bandages)
- `Config.initGems()` - Defines gems (Citrine, Ruby, Diamond, etc.)
- `Config.initWeapons()` - Defines weapons (Broadsword, Katana, etc.)
- `Config.initArmor()` - Defines armor pieces

#### Derived Data Structures
After initialization, `buildDerived()` creates:
- `Config.lootGraphics[]` - Array of all tracked graphic IDs
- `Config.itemList[]` - Array of all items with metadata
- `Config.itemsByCategory[]` - Items grouped by category

#### Configuration Settings
```lua
Config.UI_ENABLED = true          -- Enable/disable UI
Config.DEBUG_MODE = true          -- Enable debug messages
Config.searchRange = 5            -- Search range in tiles (1-5)
Config.scanInterval = 500         -- Main loop delay (ms)
Config.corpseOpenDelay = 800      -- Delay after opening corpse (ms)
Config.lootDelay = 600            -- Delay between looting actions (ms)
Config.maxCorpseHistory = 20      -- Max tracked corpses
```

#### Key Functions
- `Config.init()` - Initialize all configuration
- `Config.buildDerived()` - Build derived data structures from database
- `Config.addItemToDerived(graphic)` - Add single item to derived structures
- `Config.getCorpseFilter()` - Create filter for finding corpses
- `Config.getLootFilter(corpseSerial)` - Create filter for finding loot in corpse
- `Config.getItemName(graphic)` - Get item name from graphic ID
- `Config.getItemCategory(graphic)` - Get item category from graphic ID

---

### MODULE 2: State (Runtime State Management)

**Purpose**: Tracks runtime state, statistics, and activity logs.

#### State Structures
```lua
State.processedCorpses = {}       -- List of processed corpse serials
State.seenCorpses = {}            -- All unique corpses ever seen (for counting)
State.itemsFoundByType = {}       -- Count of items by graphic ID
State.stats = {
    corpsesFound = 0,
    corpsesProcessed = 0,
    itemsLooted = 0,
    sessionStartTime = os.time(),
    lastCorpseTime = 0
}
State.current = {
    status = "Ready",
    corpseSerial = nil,
    itemsFound = 0,
    itemsLooted = 0,
    progress = 0.0
}
State.activityLog = {}            -- Recent activity messages (ring buffer)
```

#### Key Functions
- `State.init()` - Initialize all state structures
- `State.isCorpseProcessed(serial)` - Check if corpse already processed
- `State.markCorpseSeen(serial)` - Mark corpse as seen (returns true if first time)
- `State.addProcessedCorpse(serial)` - Add corpse to processed list
- `State.setStatus(status)` - Update current status
- `State.beginCorpseProcessing(corpseSerial)` - Start processing a corpse
- `State.updateProgress(current, total)` - Update progress (0.0-1.0)
- `State.incrementItemsLooted(itemGraphic)` - Increment item counters
- `State.addToLog(message)` - Add entry to activity log
- `State.getSnapshot()` - Get read-only snapshot for UI

---

### MODULE 3: LootEngine (Core Looting Logic)

**Purpose**: Core looting functionality, independent of UI. This module handles all game interactions.

#### Key Functions

**`LootEngine.findCorpses()`**
- Finds all corpses in search range
- Counts only NEW (unique) corpses
- Returns array of corpse objects

**`LootEngine.processCorpse(corpse)`**
- Validates corpse is still available
- Marks corpse as processed
- Opens corpse container
- Calls `lootItems()` to loot all items
- Returns true if successful

**`LootEngine.lootItems(corpseSerial)`**
- Creates filter for items in corpse
- Finds all lootable items
- Retries if no items found (container loading delay)
- Validates items are still in corpse
- Calls `lootSingleItem()` for each item
- Returns count of successfully looted items

**`LootEngine.lootSingleItem(item, corpseSerial)`**
- Verifies item still exists and is in corpse
- Picks up item
- Drops in backpack
- Updates state counters
- Returns true if successful

**`LootEngine.scanAndProcess()`**
- Main scanning and processing routine
- Checks pause state
- Scans for corpses
- Processes each new corpse found
- Updates status messages

#### Process Flow
```
scanAndProcess()
  └─> findCorpses()
  └─> For each new corpse:
        └─> processCorpse()
              └─> UseObject() - Open corpse
              └─> lootItems()
                    └─> For each item:
                          └─> lootSingleItem()
                                └─> PickUp()
                                └─> DropInBackpack()
```

---

### MODULE 4: UIModule (User Interface)

**Purpose**: Provides graphical interface for monitoring and control.

#### UI Structure

The main window is organized into sections:

1. **Status Section** - Current status display
2. **Control Section** - Pause/Resume button, Debug toggle, Range slider
3. **Statistics Section** - Corpses found, items looted, session time, etc.
4. **Progress Section** - Progress bar for current corpse processing
5. **Recent Activity Section** - Last 4 activity log entries
6. **Tracked Items Section** - List of all tracked items (one per line)

#### UI Controls Structure
```lua
uiControls = {
    -- Status
    statusLabel = UI.Label,
    
    -- Controls
    pauseButton = UI.Button,
    debugCheckbox = UI.Checkbox,
    rangeSlider = UI.Slider,
    rangeLabel = UI.Label,
    
    -- Statistics
    corpsesFoundLabel = UI.Label,
    corpsesProcessedLabel = UI.Label,
    itemsLootedLabel = UI.Label,
    historyLabel = UI.Label,
    sessionLabel = UI.Label,
    rateLabel = UI.Label,
    
    -- Progress
    progressBar = UI.ProgressBar,
    
    -- Activity Log
    logLabels = {UI.Label, UI.Label, UI.Label, UI.Label},
    
    -- Items List
    itemsLabels = {UI.Label, ...},  -- Dynamic array, one per item
    itemsCountLabel = UI.Label
}
```

#### Key Functions

**`UIModule.init()`**
- Creates main window
- Builds all UI sections in order
- Sets window size and position
- Returns true if successful

**`UIModule.update()`**
- Called in main loop
- Updates all UI elements from current state
- Reads state snapshot and updates labels/bars

**`UIModule._buildStatusSection()`**
- Creates status label at top of window

**`UIModule._buildControlSection()`**
- Creates pause/resume button
- Creates debug mode checkbox
- Creates range slider (with button fallback if slider fails)
- Handles button click callbacks

**`UIModule._buildStatsSection()`**
- Creates all statistic labels
- Displays: corpses found, processed, items looted, session time, loot rate

**`UIModule._buildProgressSection()`**
- Creates progress bar for current corpse processing
- Shows percentage and color-coded status

**`UIModule._buildActivityLog()`**
- Creates 4 labels for recent activity
- Shows last 4 entries from activity log
- Adds separator after

**`UIModule._buildItemsSection()`**
- Creates labels dynamically for all tracked items
- One label per item, displays as `> Item Name`
- Shows total count at bottom
- Items are displayed in the order they're defined

**`UIModule.destroy()`**
- Cleans up all UI windows
- Resets UI state

#### UI Update Cycle
```
Main Loop
  └─> LootEngine.scanAndProcess()
  └─> UIModule.update()
        └─> Get state snapshot
        └─> Update status label
        └─> Update statistic labels
        └─> Update progress bar
        └─> Update activity log labels
        └─> Update items count
```

---

## Data Flow

### Initialization Flow
```
1. Config.init()
   └─> Initialize itemDatabase = {}
   └─> Call initRare(), initScrolls(), etc.
   └─> Initialize derived structures

2. Config.buildDerived()
   └─> For each graphic ID (in order):
         └─> Config.addItemToDerived(graphic)
               └─> Add to lootGraphics[]
               └─> Add to itemList[]
               └─> Add to itemsByCategory[]

3. State.init()
   └─> Initialize all state structures
   └─> Set initial values

4. UIModule.init()
   └─> Create window
   └─> Build all sections
   └─> Create item labels dynamically from Config.itemList
```

### Runtime Flow (Main Loop)
```
while true:
  1. LootEngine.scanAndProcess()
     ├─> Find corpses
     ├─> For each new corpse:
     │     ├─> Validate and mark processed
     │     ├─> Open corpse
     │     ├─> Find lootable items
     │     └─> For each item:
     │           ├─> Pick up
     │           ├─> Drop in backpack
     │           └─> Update state
     └─> Update status

  2. UIModule.update()
     └─> Update all UI elements from state

  3. Pause(scanInterval)
```

---

## Adding New Items

### Step-by-Step Guide

#### 1. Add Item to Appropriate Init Function

Find the appropriate category function (e.g., `Config.initWeapons()`) and add:

```lua
item = {}
item.name = "Item Name"
item.category = "CategoryName"
db[0xGRAPHIC] = item
```

#### 2. Add Graphic ID to buildDerived()

In `Config.buildDerived()`, add:
```lua
Config.addItemToDerived(0xGRAPHIC)
```

**Important**: Add it in the correct order (same order as init functions).

#### 3. Test

The item will automatically:
- Appear in the loot filter
- Be looted from corpses
- Display in the UI items list

---

## Configuration Options

### Operational Settings

```lua
Config.searchRange = 5            -- Tiles to search for corpses (1-5)
Config.scanInterval = 500         -- Main loop delay (ms)
Config.corpseOpenDelay = 800      -- Wait after opening corpse (ms)
Config.lootDelay = 600            -- Delay between loot actions (ms)
Config.maxCorpseHistory = 20      -- Track last N corpses
```

### Feature Toggles

```lua
Config.UI_ENABLED = true          -- Enable/disable UI completely
Config.DEBUG_MODE = true          -- Show debug messages
```

### Adjusting Delays

If you experience issues:
- **Items not found**: Increase `corpseOpenDelay` (800 → 1000)
- **Too fast, errors**: Increase `lootDelay` (600 → 800)
- **UI laggy**: Increase `scanInterval` (500 → 750)
- **Miss corpses**: Increase `searchRange` (if within 5 tile limit)

---

## UI Layout

### Window Dimensions
- **Size**: 500x700 pixels
- **Position**: (100, 100)
- **Resizable**: Yes

### Section Positions (Y coordinates)

1. **Status Section**: y = 35
2. **Control Section**: y = 95
3. **Statistics Section**: y = 235
4. **Progress Section**: y = 410
5. **Recent Activity**: y = 480
6. **Tracked Items**: y = 600

### Label Spacing
- **Standard spacing**: 22-25px between labels
- **Item list spacing**: 18px per item
- **Section headers**: 25px spacing

---

## Extension Points

### Adding New Categories

1. Create `Config.initNewCategory()` function
2. Add category to `Config.itemsByCategory``
3. Call init function in `Config.init()`
4. Add items to `Config.buildDerived()` in order

### Adding New UI Sections

1. Create `UIModule._buildNewSection()` function
2. Calculate Y position based on previous section
3. Call in `UIModule.init()`
4. Add update logic in `UIModule.update()`

### Customizing Loot Logic

Modify `LootEngine.lootSingleItem()` to:
- Add custom validation
- Change pickup/drop behavior
- Add special handling for certain items

### Adding Statistics

1. Add field to `State.stats` in `State.init()`
2. Update in appropriate LootEngine function
3. Add to `State.getSnapshot()`
4. Create UI label in `_buildStatsSection()`
5. Update in `UIModule.update()`

---

## Error Handling

### Item Validation
All item operations validate:
- Item still exists (`Items.FindBySerial()`)
- Item in expected location (`RootContainer`)
- Item still valid before use

### Retry Logic
- Corpse item searches retry once if empty (container loading delay)
- All operations check pause state
- Status messages indicate failures

### UI Error Handling
- UI gracefully handles missing data
- Labels show "No items configured" if empty
- Slider has button fallback if creation fails

---

## Performance Considerations

### Optimization Strategies

1. **Limit UI Updates**: Only update changed values
2. **Cache State**: Use snapshot pattern for UI reads
3. **Batch Operations**: Process all items in one pass
4. **Delay Management**: Balance speed vs. reliability

### Memory Management

- `processedCorpses` uses ring buffer (max 20 entries)
- `activityLog` uses ring buffer (max 8 entries)
- UI labels are created once during initialization

---

## Debugging

### Debug Mode

Enable `Config.DEBUG_MODE = true` to see:
- Corpse finding messages
- Item processing messages
- Retry attempts
- Validation failures

### Activity Log

Check the "Recent Activity" section in UI to see:
- Last 4 status changes
- Timestamped entries
- Current operation status

### Console Messages

The script prints:
- Startup banner with configuration
- Status changes (color-coded)
- Errors (red) and warnings (cyan/green)

---

## Common Issues & Solutions

### Issue: Items Not Being Looted

**Causes:**
- Item not in `Config.itemDatabase`
- Graphic ID not added to `buildDerived()`
- Item filtered out by RootContainer check

**Solution:**
- Verify item is in init function
- Verify graphic ID is in `buildDerived()`
- Check debug messages

### Issue: Corpses Not Found

**Causes:**
- Search range too small
- Corpses already processed
- Out of range

**Solution:**
- Increase `searchRange` (max 5)
- Check `processedCorpses` list
- Verify player position

### Issue: UI Not Updating

**Causes:**
- UI disabled in config
- Missing `Pause()` in main loop
- Update function not called

**Solution:**
- Check `Config.UI_ENABLED`
- Ensure main loop has `Pause(scanInterval)`
- Verify `UIModule.update()` is called

### Issue: Items Overlap in UI

**Causes:**
- Y positioning too close
- Section spacing incorrect

**Solution:**
- Adjust Y positions in build functions
- Increase spacing between sections

---

## Code Examples

### Example: Adding a New Weapon

```lua
-- In Config.initWeapons()
item = {}
item.name = "War Hammer"
item.category = "Weapons"
db[0x1439] = item

-- In Config.buildDerived() (in weapons section)
Config.addItemToDerived(0x1439)
```

### Example: Adding Custom Loot Logic

```lua
-- In LootEngine.lootSingleItem()
function LootEngine.lootSingleItem(item, corpseSerial)
    -- ... existing validation ...
    
    -- Custom logic for specific items
    if item.Graphic == 0x9FF8 then  -- Paragon Chest
        -- Special handling
        Messages.Print("Found rare item: " .. item.Name, 68)
    end
    
    -- ... rest of function ...
end
```

### Example: Adding New Statistic

```lua
-- In State.init()
State.stats.goldFound = 0

-- In LootEngine (where gold is found)
State.stats.goldFound = State.stats.goldFound + goldAmount

-- In State.getSnapshot()
goldFound = State.stats.goldFound

-- In UIModule._buildStatsSection()
uiControls.goldFoundLabel = uiWindow:AddLabel(20, y, 'Gold Found: 0')

-- In UIModule.update()
if uiControls.goldFoundLabel then
    uiControls.goldFoundLabel:SetText("Gold Found: " .. snapshot.goldFound)
end
```

---

## Maintenance Notes

### File Organization

The script is organized for maintainability:
- Clear module separation
- Functions grouped by purpose
- Comments mark major sections
- Consistent naming conventions

### Adding Items Checklist

When adding new items:
- [ ] Add to appropriate init function
- [ ] Add graphic ID to `buildDerived()` in correct order
- [ ] Test in game
- [ ] Verify appears in UI
- [ ] Verify loots correctly

### Testing Checklist

Before deploying changes:
- [ ] Test with empty backpack
- [ ] Test with full backpack
- [ ] Test with multiple corpses
- [ ] Test UI displays correctly
- [ ] Test pause/resume functionality
- [ ] Test range slider/buttons
- [ ] Test debug mode toggle

---

## Version History

### Version 2.0
- Integrated UI into main window
- Dynamic item list display
- Improved state management
- Better error handling
- Category-based item organization

### Key Features
- Modular architecture
- UI-independent core logic
- Real-time statistics
- Activity logging
- Configurable settings
- Pause/resume functionality

---

## Future Enhancement Ideas

1. **Item Category Filtering**: Toggle categories on/off for looting
2. **Per-Item Enable/Disable**: Individual item toggles in UI
3. **Sound Notifications**: Alert for rare items found
4. **Export Statistics**: Save session stats to file
5. **Corpse Skip List**: Manually mark corpses to ignore
6. **Auto-Sell Options**: Sell unwanted items automatically

---

*Last Updated: Based on auto-loop-ui.lua v2.0 implementation*  
*For UO Sagas Shard Lua Script Development*

