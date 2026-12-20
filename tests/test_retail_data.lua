-- Run from any working directory with: lua5.1 tests/test_retail_data.lua
-- Loads the shipped Retail data files and checks the lookup tables Core.lua reads.
-- It checks routing between IDs and entries. It cannot tell whether an ID is the
-- one the client sends; that comes from DB2 rows and in-game logs.

local PASS, FAIL = 0, 0
local function ok(condition, message)
    if condition then PASS = PASS + 1 else FAIL = FAIL + 1; io.write("  FAIL  ", message, "\n") end
end

local source = debug.getinfo(1, "S").source
local testFile = source:sub(1, 1) == "@" and source:sub(2) or source
local repoDir = (testFile:match("^(.*[/\\])") or "./") .. ".."

local KwikTip = {}
for _, file in ipairs({ "DungeonData.lua", "DungeonData_Timewalking.lua" }) do
    assert(loadfile(repoDir .. "/" .. file))("KwikTip", KwikTip)
end

-- Every encounter ID belongs to one boss. The lookup is a flat table, so a
-- second claim would silently replace the first.
local owners, bossCount = {}, 0
for _, dungeon in ipairs(KwikTip.DUNGEONS) do
    ok(type(dungeon.instanceID) == "number" and type(dungeon.uiMapID) == "number", dungeon.name .. " has numeric map IDs")
    ok(type(dungeon.bosses) == "table" and #dungeon.bosses > 0, dungeon.name .. " has bosses")
    for _, boss in ipairs(dungeon.bosses) do
        bossCount = bossCount + 1
        -- A boss with no tip shows an empty window at the pull.
        ok(type(boss.tip) == "string" and #boss.tip >= 20, dungeon.name .. " / " .. boss.name .. " has a tip")
        local ids = { boss.encounterID }
        for _, id in ipairs(boss.altEncounterIDs or {}) do ids[#ids + 1] = id end
        for _, id in ipairs(ids) do
            ok(type(id) == "number", dungeon.name .. " / " .. boss.name .. " has a numeric encounter ID")
            if id ~= 0 then
                local label = dungeon.name .. " / " .. boss.name
                ok(owners[id] == nil, "encounter " .. id .. " is claimed by " .. tostring(owners[id]) .. " and " .. label)
                owners[id] = label
                local entry = KwikTip.BOSS_BY_ENCOUNTERID[id]
                ok(entry and entry.boss == boss and entry.dungeon == dungeon, "encounter " .. id .. " resolves to " .. label)
            end
        end
    end
end
ok(bossCount > 100, "boss data loaded")

-- Instance and map IDs belong to one entry each.
local instances, maps = {}, {}
for _, dungeon in ipairs(KwikTip.DUNGEONS) do
    if dungeon.instanceID ~= 0 then
        ok(instances[dungeon.instanceID] == nil, "instance " .. dungeon.instanceID .. " is claimed by " .. tostring(instances[dungeon.instanceID]) .. " and " .. dungeon.name)
        instances[dungeon.instanceID] = dungeon.name
        ok(KwikTip.DUNGEON_BY_INSTANCEID[dungeon.instanceID] == dungeon, "instance " .. dungeon.instanceID .. " resolves to " .. dungeon.name)
    end
    local ids = { dungeon.uiMapID }
    for _, id in ipairs(dungeon.altMapIDs or {}) do ids[#ids + 1] = id end
    for _, id in ipairs(ids) do
        if id ~= 0 then
            ok(maps[id] == nil, "map " .. id .. " is claimed by " .. tostring(maps[id]) .. " and " .. dungeon.name)
            maps[id] = dungeon.name
            ok(KwikTip.DUNGEON_BY_UIMAPID[id] == dungeon, "map " .. id .. " resolves to " .. dungeon.name)
        end
    end
end

-- IDs taken from DB2 rows and the BigWigs / LittleWigs modules for 12.1.x content.
local expected = {
    { 3513, "Kith'ix", "The Unbinding of Kith'ix", 3095 },
    { 3159, "Rotmire", "Sporefall", 1592 },
    { 3379, "Nymrissa Wavecaller", "The Tidebound Grotto", 2987 },
    { 3556, "Den'Zara", "The Labyrinth of Kindo'jan", 3043 },
    { 3548, "Kindo'jan", "The Labyrinth of Kindo'jan", 3043 },
    { 3535, "Drakta" }, { 3514, "Gnok" }, { 3515, "Gnok" },
    { 3512, "Gralka Snake-Eater" }, { 3560, "Osseous Amalgamation" },
    { 3398, "Esuritus" }, { 3417, "Esuritus" },
    { 521, "Grand Magus Telestra" }, { 2010, "Grand Magus Telestra" },
    { 522, "Anomalus" }, { 2009, "Anomalus" },
    { 524, "Ormorok the Tree-Shaper" }, { 2012, "Ormorok the Tree-Shaper" },
    { 527, "Keristrasza" }, { 2011, "Keristrasza" },
}
for _, row in ipairs(expected) do
    local id, boss, dungeon, instanceID = row[1], row[2], row[3], row[4]
    local entry = KwikTip.BOSS_BY_ENCOUNTERID[id]
    ok(entry and entry.boss.name == boss, "encounter " .. id .. " is " .. boss)
    if dungeon then
        ok(entry and entry.dungeon.name == dungeon and entry.dungeon.instanceID == instanceID, boss .. " is in " .. dungeon .. " (" .. instanceID .. ")")
    end
end
ok(KwikTip.BOSS_BY_ENCOUNTERID[2849] == nil, "journal row 2849 is not registered as an encounter ID")
for _, row in ipairs({ { 2669, 3095 }, { 2670, 3095 }, { 2427, 1592 }, { 2647, 3043 }, { 2648, 3043 }, { 2502, 2952 }, { 2632, 2987 } }) do
    local dungeon = KwikTip.DUNGEON_BY_UIMAPID[row[1]]
    ok(dungeon and dungeon.instanceID == row[2], "map " .. row[1] .. " belongs to instance " .. row[2])
end

-- Keep live Season 2 counterplay in both the fallback and the role notes
-- shown by the HUD. See docs/RETAIL_BOSS_REFRESH.md for source dispositions.
local function notesContain(boss, role, cue)
    for _, note in ipairs(boss.notes or {}) do
        if note.role == role and note.text:find(cue, 1, true) then return true end
    end
    return false
end

for _, row in ipairs({
    { 3105, "general", "overlap your circles", "Lithiel groups the four Imp spawns for cleave" },
    { 2623, "tank", "reposition Kyrakka", "Kyrakka can be repositioned when she lands in phase two" },
    { 2127, "general", "within 6 seconds", "Avatar soak deadline matches the live hotfix" },
    { 3200, "general", "group up for the roots", "Ikuzz's post-Stomp root grouping is visible to everyone" },
    { 3202, "general", "aim Concentrated Lightbeam", "Ziekket's beam target clears Dormant lashers" },
    { 3456, "tank", "Fresh Meat warning", "Rav'i's warning visual tells the tank when to move" },
}) do
    local boss = KwikTip.BOSS_BY_ENCOUNTERID[row[1]].boss
    ok(boss.tip:find(row[3], 1, true) and notesContain(boss, row[2], row[3]), row[4])
end
local lithiel = KwikTip.BOSS_BY_ENCOUNTERID[3105].boss
ok(lithiel.tip:find("four Wild Imps", 1, true) and notesContain(lithiel, "general", "four Wild Imps"),
    "Lithiel warns both views about the revised Imp count")

io.write(string.format("%d passed, %d failed\n", PASS, FAIL))
os.exit(FAIL == 0 and 0 or 1)
