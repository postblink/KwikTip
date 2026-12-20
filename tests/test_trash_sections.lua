-- Run from any working directory with: lua5.1 tests/test_trash_sections.lua
-- Loads the shipped data, locale files and Core.lua, then drives trash-section
-- display through the production entry points (UpdateContent, the encounter
-- handlers and the slash command). Client APIs are mocked; this does not show
-- how the HUD looks or behaves in the game client.

local PASS, FAIL = 0, 0
local function ok(condition, message)
    if condition then PASS = PASS + 1 else FAIL = FAIL + 1; io.write("  FAIL  ", message, "\n") end
end
local function has(value, expected) return value ~= nil and value:find(expected, 1, true) ~= nil end

local source = debug.getinfo(1, "S").source
local testFile = source:sub(1, 1) == "@" and source:sub(2) or source
local repoDir = (testFile:match("^(.*[/\\])") or "./") .. ".."

local function newRuntime(locale)
    local state = { locale = locale, instanceName = "", instanceType = "party", difficultyID = 23,
                    instanceID = 2813, mapID = 0, subzone = "", inInstance = true }
    local printed = {}
    UIParent = {}
    SlashCmdList = {}
    C_Timer = { After = function(_, callback) callback() end }
    C_Map = { GetBestMapForUnit = function() return state.mapID end, GetPlayerMapPosition = function() return nil end }
    C_ChallengeMode = nil
    GetLocale = function() return state.locale end
    UnitGroupRolesAssigned = function() return "DAMAGER" end
    IsInInstance = function() return state.inInstance, state.instanceType end
    GetSubZoneText = function() return state.subzone end
    GetInstanceInfo = function()
        return state.instanceName, state.instanceType, state.difficultyID, "Difficulty", 5, 0, false, state.instanceID
    end
    UnitCanAttack = function() return false end
    UnitIsPlayer = function() return false end
    date = function() return "test-time" end
    print = function(...)
        local parts = {}
        for i = 1, select("#", ...) do parts[i] = tostring(select(i, ...)) end
        printed[#printed + 1] = table.concat(parts, "\t")
    end
    CreateFrame = function()
        return { RegisterEvent = function() end, UnregisterEvent = function() end, SetScript = function() end }
    end

    local addon = { DEFAULTS = {} }
    local function load(relative) return assert(loadfile(repoDir .. "/" .. relative))("KwikTip", addon) end
    for _, file in ipairs({ "Locale/enUS.lua", "Locale/Locales.lua", "Locale/deDE.lua", "DungeonData.lua",
                            "DungeonData_Timewalking.lua", "Locale/tips_enUS.lua", "Locale/tips_deDE.lua" }) do
        load(file)
    end
    function addon:SetContent(content) self.captured = content end
    function addon:UpdateVisibility() end
    function addon:InitHUD() end
    KwikTipDB = { showInDungeon = true, delves = true, debugLog = false, notes = {}, mapIDLog = {},
                  encounterLog = {}, keystoneLog = {}, spellLog = {}, debugSnapshots = {} }
    load("Core.lua")
    return addon, state, printed
end

local addon, state, printed = newRuntime("enUS")
local murderRow = addon.DUNGEON_BY_INSTANCEID[2813]
assert(murderRow and murderRow.name == "Murder Row", "Murder Row data missing")

local function sectionMobs(dungeon, section)
    local mobs = {}
    for _, mob in ipairs(dungeon.trash) do if mob.section == section then mobs[#mobs + 1] = mob end end
    return mobs
end
local first, second, third = sectionMobs(murderRow, 1), sectionMobs(murderRow, 2), sectionMobs(murderRow, 3)
assert(#first > 6 and #second > 0 and #second <= 2 and #third > 0, "fixture assumptions about Murder Row sections changed")

-- How many leading entries of a section a rendered block lists, and their tip length.
local function listed(content, mobs)
    local count, chars, gap = 0, 0, false
    for _, mob in ipairs(mobs) do
        if has(content, mob.name .. "|r: ") then
            if gap then return nil end  -- not a prefix of the section
            count, chars = count + 1, chars + #mob.tip
        else
            gap = true
        end
    end
    return count, chars
end

-- Data: every section names a boss, and every dungeon with trash has sections.
local sectioned, unsectioned = 0, 0
for _, dungeon in ipairs(addon.DUNGEONS) do
    if dungeon.trash and #dungeon.trash > 0 then
        local any = false
        for _, mob in ipairs(dungeon.trash) do
            if mob.section ~= nil then
                any = true
                sectioned = sectioned + 1
                ok(type(mob.section) == "number" and dungeon.bosses[mob.section] ~= nil,
                    dungeon.name .. " / " .. mob.name .. " section names a boss")
            else
                unsectioned = unsectioned + 1
            end
        end
        ok(any, dungeon.name .. " has at least one sectioned trash entry")
    end
end
ok(sectioned >= 200, "most trash entries carry a section (" .. sectioned .. " do, " .. unsectioned .. " do not)")

-- Between fights with the Persistent Tip Window on: first section, capped.
addon:UpdateContent()
ok(has(addon.captured, "Trash before " .. murderRow.bosses[1].name), "first section is shown on entry")
local shown, chars = listed(addon.captured, first)
ok(shown ~= nil and shown >= 2 and shown <= 6, "the HUD lists between two and six leading entries (" .. tostring(shown) .. ")")
ok(shown == 2 or chars <= 500, "the listed tips stay within the character budget (" .. tostring(chars) .. ")")
ok(shown < #first and (shown == 6 or chars + #first[shown + 1].tip > 500), "the HUD stops only at a limit")
ok(has(addon.captured, "+" .. (#first - shown) .. " more"), "the HUD says how many entries are not shown")
ok(not has(addon.captured, second[1].name .. "|r: "), "entries from a later section are not shown")
ok(addon.dungeonActive == true and addon.areaActive == false, "trash display uses the between-fights state")

-- Every section in the shipped data respects the HUD limits.
local tallest = 0
for _, dungeon in ipairs(addon.DUNGEONS) do
    if dungeon.trash then
        for section = 1, #dungeon.bosses do
            local mobs = sectionMobs(dungeon, section)
            if #mobs > 0 then
                state.instanceID = dungeon.instanceID
                addon:SetTrashSection(dungeon, section)
                addon:UpdateContent()
                local count, used = listed(addon.captured, mobs)
                ok(count ~= nil and count >= math.min(2, #mobs) and count <= 6 and (count <= 2 or used <= 500),
                    dungeon.name .. " section " .. section .. " respects the HUD limits")
                ok((count == #mobs) == (not has(addon.captured, " more")), dungeon.name .. " section " .. section .. " reports overflow correctly")
                if #addon.captured > tallest then tallest = #addon.captured end
            end
        end
    end
end
state.instanceID = 2813
addon:SetTrashSection(murderRow, 1)
addon:UpdateContent()

-- Limits the shipped data does not reach, on a synthetic instance: six short
-- entries at most, and two entries at least however long they are.
do
    local long = string.rep("x", 400)
    local synthetic = {
        instanceID = 990001, uiMapID = 0, name = "Synthetic", mythicPlus = false,
        bosses = { { encounterID = 990101, name = "Short Boss", tip = "t" }, { encounterID = 990102, name = "Long Boss", tip = "t" } },
        trash = {},
    }
    for i = 1, 8 do synthetic.trash[#synthetic.trash + 1] = { name = "Short" .. i, section = 1, tip = "tip " .. i } end
    for i = 1, 3 do synthetic.trash[#synthetic.trash + 1] = { name = "Long" .. i, section = 2, tip = long } end
    addon.DUNGEON_BY_INSTANCEID[990001] = synthetic
    state.instanceID = 990001
    addon:SetTrashSection(synthetic, 1)
    addon:UpdateContent()
    ok(listed(addon.captured, sectionMobs(synthetic, 1)) == 6 and has(addon.captured, "+2 more"), "eight short entries are cut to six")
    addon:SetTrashSection(synthetic, 2)
    addon:UpdateContent()
    ok(listed(addon.captured, sectionMobs(synthetic, 2)) == 2 and has(addon.captured, "+1 more"), "two entries are listed even when they exceed the character budget")
    addon.DUNGEON_BY_INSTANCEID[990001] = nil
end
state.instanceID = 2813
addon:SetTrashSection(murderRow, 1)
addon:UpdateContent()

-- The window is opt-in: nothing between fights when it is off.
KwikTipDB.showInDungeon = false
addon:UpdateContent()
ok(addon.captured == "", "nothing is shown between fights when the Persistent Tip Window is off")
KwikTipDB.showInDungeon = true

-- A mapped boss room still shows the boss tip.
state.subzone = murderRow.areas[1].subzone
addon:UpdateContent()
ok(has(addon.captured, murderRow.bosses[1].name) and not has(addon.captured, "Trash before"), "a boss room shows the boss tip, not trash")
state.subzone = ""

-- Pull and kill the first boss: next boss preview, then the second section.
addon:OnEncounterStart(murderRow.bosses[1].encounterID, murderRow.bosses[1].name, 23, 5)
ok(addon.bossActive and not has(addon.captured, "Trash before"), "an encounter shows the boss tip")
addon:OnEncounterEnd(1)
ok(has(addon.captured, murderRow.bosses[2].name) and not has(addon.captured, "Trash before"), "a kill previews the next boss")
addon:UpdateContent()
ok(has(addon.captured, "Trash before " .. murderRow.bosses[2].name), "the next zone change shows the second section")
for _, mob in ipairs(second) do ok(has(addon.captured, mob.name .. "|r: "), mob.name .. " is listed in the second section") end
ok(not has(addon.captured, " more"), "a short section has no overflow line")
ok(not has(addon.captured, first[1].name .. "|r: "), "the first section is no longer shown")

-- A wipe keeps the section of the boss that was pulled.
addon:OnEncounterStart(murderRow.bosses[2].encounterID, murderRow.bosses[2].name, 23, 5)
addon:OnEncounterEnd(0)
ok(has(addon.captured, "Trash before " .. murderRow.bosses[2].name), "a wipe does not advance the section")

-- Pulling a later boss resynchronises even when the pull ends in a wipe,
-- which is how the section recovers after a reload.
addon:SetTrashSection(murderRow, 1)
addon:OnEncounterStart(murderRow.bosses[3].encounterID, murderRow.bosses[3].name, 23, 5)
addon:OnEncounterEnd(0)
ok(has(addon.captured, "Trash before " .. murderRow.bosses[3].name), "a pull moves the section to that boss")

-- Pulling a later boss out of order resynchronises.
addon:OnEncounterStart(murderRow.bosses[3].encounterID, murderRow.bosses[3].name, 23, 5)
addon:OnEncounterEnd(1)
addon:UpdateContent()
ok(addon:GetTrashSection(murderRow) == 4, "killing the third boss moves to the fourth section")

-- After the last boss there is no section; the earlier holding message returns.
addon:OnEncounterStart(murderRow.bosses[4].encounterID, murderRow.bosses[4].name, 23, 5)
addon:OnEncounterEnd(1)
addon:UpdateContent()
ok(addon.captured == "|cffbbbbbb" .. addon.L.WAITING_ENCOUNTER .. "|r", "past the last boss the holding message is unchanged")

-- Leaving the instance resets progress for the next visit.
state.inInstance = false
addon:UpdateContent()
ok(addon.captured == "" and addon._trashProgress == nil, "leaving the instance clears progress")
state.inInstance = true
addon:UpdateContent()
ok(has(addon.captured, "Trash before " .. murderRow.bosses[1].name), "a new visit starts at the first section")

-- A new key starts at the first section even without leaving.
addon:SetTrashSection(murderRow, 3)
addon:OnChallengeModeStart()
ok(has(addon.captured, "Trash before " .. murderRow.bosses[1].name), "starting a key returns to the first section")

-- /kwik trash prints the whole current section.
local function lastPrinted() return printed[#printed] end
SlashCmdList.KWIKTIP("trash")
ok(has(lastPrinted(), "Trash before " .. murderRow.bosses[1].name), "/kwik trash prints the current section")
for _, mob in ipairs(first) do ok(has(lastPrinted(), mob.name .. "|r: "), "/kwik trash lists " .. mob.name) end
ok(not has(lastPrinted(), " more"), "/kwik trash is not capped")

-- /kwik trash <n> switches the section in the HUD too.
SlashCmdList.KWIKTIP("trash 3")
ok(has(lastPrinted(), "Trash before " .. murderRow.bosses[3].name), "/kwik trash 3 prints the third section")
ok(has(addon.captured, "Trash before " .. murderRow.bosses[3].name), "/kwik trash 3 switches the HUD")
local count = #printed
SlashCmdList.KWIKTIP("trash 9")
ok(#printed == count + 1 and has(lastPrinted(), "1 " .. murderRow.bosses[1].name) and has(lastPrinted(), "4 " .. murderRow.bosses[4].name),
    "an unknown section lists the valid ones")
ok(addon:GetTrashSection(murderRow) == 3, "an unknown section changes nothing")
SlashCmdList.KWIKTIP("trash x")
ok(has(lastPrinted(), "/kwik trash <number>"), "a non-numeric section lists the valid ones")
SlashCmdList.KWIKTIP("TRASH 2")
ok(addon:GetTrashSection(murderRow) == 2, "the command is case-insensitive")

-- Live Season 2 guides document a Golden Serpent approach and a separate
-- Mchimba approach. Check the actual slash output, including manual selection.
state.instanceID = 1762
addon._trashProgress = nil
addon:UpdateContent()
ok(has(addon.captured, "Risen Hexer") and has(addon.captured, "Hex Volley"),
    "Golden Serpent HUD prioritizes the Hex Volley interrupt")
SlashCmdList.KWIKTIP("trash 1")
ok(has(lastPrinted(), "Trash before The Golden Serpent") and has(lastPrinted(), "Bound by Shadow"),
    "Golden Serpent section explains the Minion of Zul shield")
ok(not has(lastPrinted(), "Interment Construct"), "Mchimba trash does not leak into the Golden Serpent section")
SlashCmdList.KWIKTIP("trash 2")
ok(has(lastPrinted(), "Trash before Mchimba the Embalmer") and has(lastPrinted(), "Entomb"),
    "Mchimba section explains the Interment Construct rescue")
ok(has(addon.captured, "Wretched Discharge"), "the manual Mchimba HUD includes the mummy interrupt")

-- Ikuzz has no separate documented trash segment; an empty section says so.
state.instanceID = 2859
addon._trashProgress = nil
SlashCmdList.KWIKTIP("trash 2")
ok(has(lastPrinted(), "no trash tips before Ikuzz the Light Hunter"), "an empty section is reported")

-- Guide-backed approach cues are shown in the right section. Exercise the
-- capped HUD so priority guidance cannot slip into slash-only overflow.
for _, case in ipairs({
    { 2859, 1, "Radiant Spellsower", "Interrupt Light Bolt Volley" },
    { 2859, 3, "Lightwarden's Blight", "on death" },
    { 2521, 1, "Defier Draghar", "Steel Barrage" },
    { 2825, 2, "The Winter Squall", "stops Harsh Winds" },
    { 2813, 1, "Seductive Sayaad", "Seduction" },
    { 2923, 3, "Devouring Brutalizer", "all three" },
    { 1877, 4, "Eyes of Sethraliss", "Siphon Energy" },
    { 2993, 1, "Caustic Mist Totems", "all six" },
    { 2993, 3, "Infusion Totems", "all four" },
}) do
    local instanceID, section, name, cue = unpack(case)
    state.instanceID = instanceID
    addon._trashProgress = nil
    SlashCmdList.KWIKTIP("trash " .. section)
    local dungeon = addon.DUNGEON_BY_INSTANCEID[instanceID]
    local heading = "Trash before " .. dungeon.bosses[section].name
    local entry = name .. "|r: "
    local function hasEntry(content)
        local _, finish = content:find(entry, 1, true)
        return finish and has(content:sub(finish + 1):match("[^\n]+"), cue)
    end
    ok(has(lastPrinted(), heading) and hasEntry(lastPrinted()),
        dungeon.name .. " section " .. section .. " prints " .. name .. " counterplay")
    ok(has(addon.captured, heading) and hasEntry(addon.captured),
        dungeon.name .. " section " .. section .. " shows " .. name .. " counterplay on the HUD")
end

-- Instances without sectioned trash behave as before.
local raid = addon.DUNGEON_BY_INSTANCEID[3095]
state.instanceID, state.instanceType = 3095, "raid"
addon._trashProgress = nil
addon:UpdateContent()
ok(raid ~= nil and addon.captured == "", "an instance without trash sections shows nothing between fights")
SlashCmdList.KWIKTIP("trash")
ok(has(lastPrinted(), addon.L.TRASH_NONE_HERE), "/kwik trash says when an instance has no trash tips")
state.inInstance = false
SlashCmdList.KWIKTIP("trash")
ok(has(lastPrinted(), addon.L.TRASH_NONE_HERE), "/kwik trash outside an instance says there are none")

-- A Timewalking pull shows the boss tip through the same handlers.
do
    local furnace = addon.DUNGEON_BY_INSTANCEID[542]
    state.inInstance, state.instanceType, state.instanceID = true, "party", 542
    addon._trashProgress = nil
    addon:OnEncounterStart(furnace.bosses[1].encounterID, furnace.bosses[1].name, 24, 5)
    ok(addon.bossActive and has(addon.captured, furnace.bosses[1].tip), "a Timewalking pull shows its boss tip")
    addon:OnEncounterEnd(1)
    addon:UpdateContent()
    ok(not has(addon.captured or "", "Trash before"), "a Timewalking dungeon has no trash section")
    state.inInstance = false
    addon:UpdateContent()
end

-- The help text lists the command.
SlashCmdList.KWIKTIP("help")
local listed = false
for _, line in ipairs(printed) do if line == addon.L.CMD_TRASH then listed = true end end
ok(listed, "/kwik help lists /kwik trash")

-- German interface strings.
local deAddon, deState, dePrinted = newRuntime("deDE")
deAddon:UpdateContent()
ok(has(deAddon.captured, "Trash vor " .. murderRow.bosses[1].name), "the heading is localized")
ok(has(deAddon.captured, "weitere"), "the overflow line is localized")
for _, key in ipairs({ "CMD_TRASH", "TRASH_HEADING", "TRASH_MORE", "TRASH_NONE_HERE", "TRASH_EMPTY_SECTION", "TRASH_SECTIONS" }) do
    ok(type(deAddon.L[key]) == "string" and deAddon.L[key] ~= addon.L[key], key .. " has a German string")
end

io.write(string.format("%d passed, %d failed\n", PASS, FAIL))
os.exit(FAIL == 0 and 0 or 1)
