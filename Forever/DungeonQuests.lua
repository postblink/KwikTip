-- Authored WoW Forever routes; see docs/FOREVER_DUNGEON_QUESTS.md and FOREVER_MARAUDON_QUESTS.md.
-- luacheck: globals C_QuestLog UnitFactionGroup issecretvalue
local _, KwikTip = ...

-- Each variant has its own quest ID and giver; shared steps are written once.
local maraudon = {
    {
        name = "Shadowshard Fragments",
        variants = {
            { id = 7070, faction = "Alliance", giver = "Archmage Tervosh in Theramore, Dustwallow Marsh" },
            { id = 7068, faction = "Horde", giver = "Uthel'nay in the Valley of Spirits, Orgrimmar" },
        },
        route = { "Outer purple caves: loot 10 fragments from Shadowshard Rumblers and Smashers before the purple portal. No instance clear needed." },
    },
    {
        name = "Vyletongue Corruption",
        variants = {
            { id = 7041, faction = "Alliance", giver = "Talendria at Nijel's Point, Desolace" },
            { id = 7029, faction = "Horde", giver = "Vark Battlescar at Shadowprey Village, Desolace" },
        },
        route = {
            "Outer orange caves: if your vial is empty, fill the Coated Cerulean Vial at the orange-crystal pool before zoning in.",
            "Inside the orange wing: use the filled vial on Vylestem Vines and kill the Noxxious Scion that emerges. Heal 8 vines.",
        },
    },
    {
        name = "Twisted Evils",
        variants = { { id = 7028, giver = "Willow at Kormek's Hut, Desolace" } },
        route = { "Either wing: loot 25 Theradric Crystal Carvings from dungeon enemies as you clear." },
    },
    {
        name = "The Pariah's Instructions",
        variants = { { id = 7067, giver = "Centaur Pariah, who patrols southern Desolace" } },
        route = {
            "Read the instructions. In the outer caves, kill the Nameless Prophet near the stone doors for the Amulet of Spirits. Use it on each Khan, then defeat him and loot his gem.",
            "Before the portals: Kolk is near the shortcut shrine in the middle tunnel; Gelk is by the purple-side elementals; Magra is by the stairs on the orange approach.",
            "Inside: Maraudos patrols near the purple entrance; Veng patrols the orange wing on the way to Razorlash. Use a gem to combine all five into the Amulet of Union.",
        },
    },
    {
        name = "Legends of Maraudon",
        variants = { { id = 7044, giver = "Cavindra by the pool on the orange approach, before the portal" } },
        turnIn = "Celebras the Redeemed, who appears after Celebras the Cursed where the wings meet",
        route = { "Orange wing: loot the Celebrian Rod from Noxxion. Purple wing: loot the Celebrian Diamond from Lord Vyletongue. Both wings are needed; the inner shortcut skips them." },
    },
    {
        name = "The Scepter of Celebras",
        variants = { { id = 7046, giver = "Celebras the Redeemed, after turning in Legends of Maraudon" } },
        turnIn = "Celebras the Redeemed after the ritual",
        route = { "Where the wings meet: follow Celebras the Redeemed through his ritual, then speak to him again before leaving." },
    },
    {
        name = "Rot and Regret",
        variants = { { id = 93404, giver = "Woodwyrd at the Forlorn Gardens, Shen'dralas (follow-up after the Razorfen Downs step)" } },
        turnIn = "Woodwyrd at the Forlorn Gardens in Shen'dralas",
        route = { "Inner Maraudon: look in Rotgrip's pools below Earth Song Falls for the Vial of Earth Song Water. Bring it back to Woodwyrd to put out the flames." },
    },
    {
        name = "An'she's Radiance",
        variants = { { id = 96776, faction = "Horde", giver = "Olana Brighthoof on Skywatcher's Plateau, Mulgore" } },
        route = { "Inner Maraudon: past Earth Song Falls, look high in the white-crystal chamber behind Landslide for An'she's Radiance." },
    },
    {
        name = "Corruption of Earth and Seed",
        variants = {
            { id = 7065, faction = "Alliance", giver = "Keeper Marandis at Nijel's Point, Desolace" },
            { id = 7064, faction = "Horde", giver = "Selendra on the coast south of Shadowprey Village, Desolace" },
        },
        route = { "Inner Maraudon: defeat Princess Theradras at Zaetar's Grave. Check for Zaetar's Spirit before leaving." },
    },
    {
        name = "Seed of Life",
        variants = { { id = 7066, giver = "Zaetar's Spirit at Zaetar's Grave, after defeating Princess Theradras" } },
        turnIn = "Keeper Remulos in Moonglade",
        route = { "No further dungeon kills are needed; bring the Seed of Life to Moonglade." },
    },
}

local defiasEscort = "Complete the Defias Traitor escort in the Defias Brotherhood chain."
local wilder = "Wilder Thistlenettle in Stormwind"
local deadmines = {
    {
        name = "Collecting Memories",
        variants = { { id = 168, faction = "Alliance", giver = wilder } },
        route = { "Moonbrook mine, before the portal: loot 4 Miners' Union Cards from undead miners." },
    },
    {
        name = "Oh Brother...",
        variants = { { id = 167, faction = "Alliance", giver = wilder } },
        route = { "Before the portal: find Foreman Thistlenettle near the undead miners and loot his badge." },
    },
    {
        name = "Red Silk Bandanas",
        variants = { { id = 214, faction = "Alliance", giver = "Scout Riell at Sentinel Hill, Westfall" } },
        prerequisite = defiasEscort,
        route = { "Loot 10 Red Silk Bandanas from Defias inside the dungeon as you clear." },
    },
    {
        name = "Underground Assault",
        variants = { { id = 2040, faction = "Alliance", giver = "Shoni the Shilent in Stormwind" } },
        route = { "Inside the dungeon: loot the Gnoam Sprecklesprocket from Sneed's Shredder." },
    },
    {
        name = "Destruction in Deadmines",
        variants = { { id = 92753, faction = "Alliance", giver = "Alba Fairmoon in Westfall" } },
        prerequisite = "Start with Testing the Wells and finish the chain through Explosive Consultation (Stormwind City).",
        turnIn = "Alba Fairmoon at the Deadmines exit in the hills behind Moonbrook, Westfall",
        route = { "Inside the dungeon: plant the Extra-Destructive Explosives at the forge in Gilnid's room." },
    },
    {
        name = "The Defias Brotherhood",
        variants = { { id = 166, faction = "Alliance", giver = "Gryan Stoutmantle at Sentinel Hill, Westfall" } },
        prerequisite = defiasEscort,
        route = { "At the ship: defeat Edwin VanCleef and loot his head." },
    },
    {
        name = "The Unsent Letter",
        variants = { { id = 373, faction = "Alliance", giver = "An Unsent Letter, looted from Edwin VanCleef on the ship" } },
        prerequisite = "Use the looted letter to start the quest.",
        turnIn = "Baros Alexston in Stormwind's Cathedral Square",
        route = { "Take the letter straight to Stormwind; no further dungeon objectives." },
    },
}

local skull = " in the cave above the skull at the Wailing Caverns entrance, The Barrens"
local wailingCaverns = {
    {
        name = "Trouble at the Docks",
        variants = { { id = 959, giver = "Crane Operator Bigglefuzz on the docks in Ratchet, The Barrens" } },
        route = { "Follow the right-hand passage in the approach cave, before the portal. Loot the 99-Year-Old Port from Mad Magglish." },
    },
    {
        name = "Deviate Hides",
        variants = { { id = 1486, giver = "Nalpak" .. skull } },
        route = { "Loot 20 Deviate Hides from beasts in the approach cave or inside the dungeon." },
    },
    {
        name = "Smart Drinks",
        variants = { { id = 1491, giver = "Mebok Mizzyrix in Ratchet, The Barrens" } },
        prerequisite = "Turn in Raptor Horns to Mebok first.",
        route = { "Loot 6 Wailing Essence from ectoplasms in the approach cave or inside the dungeon." },
    },
    {
        name = "Deviate Eradication",
        variants = { { id = 1487, giver = "Ebru" .. skull } },
        route = { "Inside the portal: kill 7 each of Deviate Ravagers, Vipers, Shamblers, and Dreadfangs as you clear." },
    },
    {
        name = "Serpentbloom",
        variants = { { id = 962, faction = "Horde", giver = "Apothecary Zamah in Thunder Bluff" } },
        route = { "Pick 10 Serpentbloom from the ground in the approach cave or inside the dungeon." },
    },
    {
        name = "Leaders of the Fang",
        variants = { { id = 914, faction = "Horde", giver = "Nara Wildmane in Thunder Bluff" } },
        prerequisite = "Start with The Barrens Oases and finish the chain through Hamuul Runetotem and Nara Wildmane.",
        route = { "Inside the dungeon: defeat Cobrahn, Anacondra, Pythas, and Serpentis, and loot a gem from each." },
    },
    {
        name = "The Glowing Shard",
        variants = { { id = 6981, giver = "Glowing Shard, looted from Mutanus the Devourer" } },
        prerequisite = "Defeat all four Fang leaders, then start the Disciple of Naralex escort at the entrance to reach Mutanus. Use the shard to start the quest.",
        turnIn = "Falla Sagewind on the mountain above Wailing Caverns, The Barrens",
        route = { "Speak to Sputtervalve in Ratchet about the shard, then take it to the mountain above the cavern." },
    },
}

local guides = {
    { name = "Maraudon", instanceID = 349, quests = maraudon },
    { name = "Deadmines", instanceID = 36, quests = deadmines },
    { name = "Wailing Caverns", instanceID = 43, quests = wailingCaverns },
}
local byInstance, byName = {}, {}
for _, guide in ipairs(guides) do
    byInstance[guide.instanceID] = guide
    byName[guide.name:lower()] = guide
end

local function readable(value, kind)
    return (not issecretvalue or not issecretvalue(value)) and type(value) == kind
end

local function read(fn, kind, ...)
    if type(fn) ~= "function" then return end
    local ok, value = pcall(fn, ...)
    if ok and readable(value, kind) then return value end
end

local function questRead(method, kind, id)
    return read(C_QuestLog and C_QuestLog[method], kind, id)
end

local function visitActive(guide, visitor)
    local count, incomplete = 0, false
    for _, quest in ipairs(guide.quests) do
        for _, variant in ipairs(quest.variants) do
            local active = questRead("IsOnQuest", "boolean", variant.id)
            if active then
                count = count + 1
                if visitor then visitor(quest, variant) end
            elseif active == nil then
                incomplete = true
            end
        end
    end
    return count, incomplete
end

function KwikTip:HasDungeonQuestGuide(instanceID)
    return byInstance[instanceID] ~= nil
end

function KwikTip:DungeonQuestHint(instanceID)
    local guide = byInstance[instanceID]
    if not guide then return end
    local count, incomplete = visitActive(guide)
    if incomplete then return guide.name .. " quests\nUse /kwik quests" end
    if count == 0 then return guide.name .. " quest pickups\nUse /kwik quests pickup" end
    return ("%s quests: %d in your log\nUse /kwik quests"):format(guide.name, count)
end

local function printActive(quest, variant)
    local turnIn = quest.turnIn or variant.giver
    if questRead("ReadyForTurnIn", "boolean", variant.id) then
        print(quest.name .. " — Ready to turn in: " .. turnIn .. ".")
        return
    end
    print(quest.name .. " — From: " .. variant.giver .. ".")
    for _, line in ipairs(quest.route) do print("  " .. line) end
    for _, objective in ipairs(questRead("GetQuestObjectives", "table", variant.id) or {}) do
        if readable(objective, "table") and readable(objective.finished, "boolean") and not objective.finished
            and readable(objective.text, "string") and objective.text ~= "" then
            print("  Quest log: " .. objective.text)
        end
    end
    print("  Turn in: " .. turnIn .. ".")
end

local function printPickups(guide, faction)
    local shown, incomplete = false, false
    for _, quest in ipairs(guide.quests) do
        for _, variant in ipairs(quest.variants) do
            if not variant.faction or variant.faction == faction then
                local active = questRead("IsOnQuest", "boolean", variant.id)
                local complete = questRead("IsQuestFlaggedCompleted", "boolean", variant.id)
                if not active and not complete then
                    if not shown then print(guide.name .. ":") end
                    shown = true
                    if active == nil or complete == nil then incomplete = true end
                    print("  " .. quest.name .. " — " .. variant.giver .. ".")
                    if quest.prerequisite then print("    Before pickup: " .. quest.prerequisite) end
                end
            end
        end
    end
    return shown, incomplete
end

function KwikTip:HandleDungeonQuestCommand(arg)
    arg = arg:gsub("%s+", " ")
    local pickup = arg == "pickup" or arg:sub(1, 7) == "pickup "
    local name = pickup and arg:sub(8) or arg
    local guide = byName[name]
    if name ~= "" and not guide then
        print("Usage: /kwik quests [pickup] [dungeon]")
        for _, entry in ipairs(guides) do print("  " .. entry.name) end
        return
    end
    local selection = guide and { guide } or guides
    local shown, incomplete = false, false
    if pickup then
        local faction = read(UnitFactionGroup, "string", "player")
        print("Dungeon quest pickups (level and prerequisite checks still apply):")
        for _, entry in ipairs(selection) do
            local hasPickups, unknown = printPickups(entry, faction)
            shown, incomplete = shown or hasPickups, incomplete or unknown
        end
        if incomplete then print("Quest status unavailable for some entries; already held or completed quests may be listed.") end
        if faction ~= "Alliance" and faction ~= "Horde" then print("Faction unavailable; only shared pickups shown.") end
        if not shown then print("No additional covered pickups found.") end
    else
        for _, entry in ipairs(selection) do
            local hasActive = false
            local _, unknown = visitActive(entry, function(quest, variant)
                if not hasActive then print(entry.name .. ":") end
                hasActive = true
                printActive(quest, variant)
            end)
            shown, incomplete = shown or hasActive, incomplete or unknown
        end
        if incomplete then print("Quest log unavailable or incomplete; some quests may be missing.") end
        if not shown and not incomplete then
            print("No covered " .. (guide and guide.name or "dungeon") .. " quests in your log.")
        end
        print("Need a quest? /kwik quests pickup" .. (guide and " " .. guide.name or ""))
    end
end
