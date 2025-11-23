I mean, this always worked for me:
local G = require("Data/Profiles/Scripts/Lib/Global")
local printItemFn = require("Data/Profiles/Scripts/Lib/Print")
local mergeOreFn = require("Data/Profiles/Scripts/Lib/MergeOre")
local getOreFn = require("Data/Profiles/Scripts/Lib/Ore")
local itemTypes = require("Data/Profiles/Scripts/Lib/ItemCategory")
local findTinkerToolFn = require("Data/Profiles/Scripts/Lib/FindTinkerTool")


function makeLast()
    -- Wait maximum 2 seconds for the gump to open
    if Gumps.WaitForGump(G.ToolGump, 2000) then
        Pause(1400)
        -- Sends a button click to the gump
        Gumps.PressButton(G.ToolGump, 21) -- 21 == Make Last
    end

end

function main()
    Journal.Clear()

    while findTinkerToolFn() do
        makeLast()
    end

end

main()
anxi — 7/13/2025 2:58 AM
yeah, but you can't require modules anymore
I'd say the best approach is to combine all of the files into a single file like "lib.lua" or something and make a global MyLib and insert all those Prints etc inside it
then you can do MyLib.Print etc..
but atm you have to manually execute the lib.lua to get the global, since there is no way to execute scripts inside a script
anxi — 7/13/2025 3:13 AM
maybe it would be pretty nice if there was a directory like scripts/lib where all files would get automatically executed once when you start the game
so you could set some globals there
it would be a bit similar to how wow handles addons
[Urk] Nazgok — 7/13/2025 4:00 AM
awww man you're kidding we can't do that anymore? This sucks...
@Monkey any reason why? It was so useful to be able to compose functions and reuse them elsewhere... :/
Monkey — 7/13/2025 4:22 AM
For the moment we had to deactivate it due to security reasons. I'll activate it for own scripts.
This is at least planned
Gasty — 7/13/2025 4:28 AM
Couldn’t you just do that by defining it in a library script and make it global
Instead of having to import anything
Coolskin

 — 7/13/2025 4:39 PM
There is a way a clean way to get a vendor back pack serial or it s not legal?
Kalen — 7/13/2025 11:48 PM
It worked. But now i need to have everything in one file and remember to start the script each time my client crashes :p TY for solution ❤️
anxi — 7/13/2025 11:57 PM
a way to execute that lua script automatically during startup or w/e would be pretty nice 🙂

**An example:**
https://discord.com/channels/903311689112518708/1373789482846916730/1373789482846916730