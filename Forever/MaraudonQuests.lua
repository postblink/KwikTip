-- Authored WoW Forever routes; see docs/FOREVER_MARAUDON_QUESTS.md.
-- luacheck: globals C_QuestLog UnitFactionGroup issecretvalue
local _, KwikTip = ...

-- Each variant has its own quest ID and giver; shared steps are written once.
local quests = {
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

local function visitActive(visitor)
    local count, incomplete = 0, false
    for _, quest in ipairs(quests) do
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

function KwikTip:MaraudonQuestHint()
    local count, incomplete = visitActive()
    if incomplete then return "Maraudon quests\nUse /kwik quests" end
    if count == 0 then return "Maraudon quest pickups\nUse /kwik quests pickup" end
    return ("Maraudon quests: %d in your log\nUse /kwik quests"):format(count)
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

function KwikTip:HandleMaraudonQuestCommand(arg)
    if arg == "pickup" then
        local faction = read(UnitFactionGroup, "string", "player")
        print("Maraudon quest pickups (level and prerequisite checks still apply):")
        local count = 0
        for _, quest in ipairs(quests) do
            for _, variant in ipairs(quest.variants) do
                if (not variant.faction or variant.faction == faction)
                    and not questRead("IsOnQuest", "boolean", variant.id)
                    and not questRead("IsQuestFlaggedCompleted", "boolean", variant.id) then
                    print("  " .. quest.name .. " — " .. variant.giver .. ".")
                    count = count + 1
                end
            end
        end
        if count == 0 then print("No additional covered pickups found.") end
    elseif arg == "" then
        local count, incomplete = visitActive(printActive)
        if incomplete then print("Quest log unavailable or incomplete; some quests may be missing.") end
        if count == 0 and not incomplete then print("No covered Maraudon quests in your log.") end
        print("Need a quest? /kwik quests pickup")
    else
        print("Usage: /kwik quests [pickup]")
    end
end
