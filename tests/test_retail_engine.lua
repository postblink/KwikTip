-- Retail engine regressions: load the Retail TOC, then drive the registered
-- WoW events and slash commands. Client and frame APIs are stubs shaped like
-- Blizzard's API documentation for 12.1.7; addon handlers and HUD rendering
-- are real. Passing here does not establish behaviour in the live client.
local path = debug.getinfo(1, "S").source:sub(2)
local root = (path:match("^(.*[/\\])") or "./") .. ".."
local state = { inInstance = false, kind = "none", id = 0, difficulty = 23, subzone = "" }
local frames, messages, timers = {}, {}, {}
local methods, widget = {}, nil
local function noop() end
for name in ([[SetFrameStrata SetClampedToScreen SetMovable SetResizable SetResizeBounds
    SetBackdrop SetBackdropColor SetBackdropBorderColor SetClipsChildren SetJustifyH
    SetJustifyV SetWordWrap SetAllPoints SetColorTexture SetPassThroughButtons
    EnableMouseWheel RegisterForDrag RegisterForClicks SetFontObject SetAutoFocus
    SetMaxLetters SetMultiLine StartMoving StopMovingOrSizing StartSizing SetTextColor
    SetShadowOffset SetShadowColor SetBlendMode SetPoint ClearAllPoints SetFont
    SetTexture SetAlpha SetCursorPosition SetFocus EnableMouse SetVerticalScroll
    SetPropagateMouseClicks SetPropagateMouseMotion]]):gmatch("%S+") do methods[name] = noop end
function methods:SetScript(event, callback) self.scripts[event] = callback end
function methods:HookScript(event, callback)
    local previous = self.scripts[event]
    self.scripts[event] = function(...)
        if previous then previous(...) end
        callback(...)
    end
end
function methods:RegisterEvent(event) self.events[event] = true end
function methods:UnregisterEvent(event) self.events[event] = nil end
function methods:SetSize(width, height) self.width, self.height = width, height end
function methods:SetWidth(width) self.width = width end
function methods:Show() self.shown = true end
function methods:Hide() self.shown = false end
function methods:IsShown() return self.shown end
function methods:SetText(text) self.text = text end
function methods:GetText() return self.text end
function methods:GetNumLetters() return #self.text end
function methods:GetWidth() return self.width or 220 end
function methods:SetHeight(height) self.height = height end
function methods:GetHeight() return self.height or 80 end
function methods:GetStringHeight() return 24 end
function methods:GetVerticalScroll() return 0 end
function methods:GetVerticalScrollRange() return 0 end
function methods:GetFrameLevel() return self.level or 1 end
function methods:SetFrameLevel(level) self.level = level end
function methods:SetScrollChild(child) self.child = child end
function methods:CreateTexture() return widget("Texture", self) end
function methods:CreateFontString() return widget("FontString", self) end
widget = function(kind, parent)
    local frame = setmetatable({ kind = kind, parent = parent, scripts = {}, events = {}, shown = true }, { __index = methods })
    frames[#frames + 1] = frame
    return frame
end
CreateFrame = function(kind, name, parent)
    local frame = widget(kind, parent)
    if name then _G[name] = frame end
    return frame
end
UIParent = CreateFrame("Frame")
GameFontNormal, SlashCmdList, StaticPopupDialogs = {}, {}, {}
GetLocale = function() return "enUS" end
IsInInstance = function() return state.inInstance, state.kind end
GetInstanceInfo = function()
    return state.title, state.kind, state.difficulty, "Test difficulty", 5, 0, false, state.id
end
GetSubZoneText = function() return state.subzone end
InCombatLockdown = function() return state.combat == true end
IsShiftKeyDown = function() return false end
UnitGroupRolesAssigned = function() return "HEALER" end
C_Map = { GetBestMapForUnit = function() return state.map end }
C_Timer = { After = function(_, callback) timers[#timers + 1] = callback end }
date = function() return "test-time" end
SendChatMessage = function() error("preview/prep must not send network chat") end
local report = print
print = function(...) messages[#messages + 1] = table.concat({ ... }, " ") end

local addon = {}
for line in io.lines(root .. "/KwikTip.toc") do
    local file = line:gsub("\\", "/"):match("^%s*([^#].-%.lua)%s*$")
    if file then assert(loadfile(root .. "/" .. file))("KwikTip", addon) end
end
local function event(name, ...)
    for _, frame in ipairs(frames) do
        if frame.events[name] then frame.scripts.OnEvent(frame, name, ...) end
    end
    local pending = timers
    timers = {}
    for _, callback in ipairs(pending) do callback() end
end
local function slash(command)
    messages = {}
    SlashCmdList.KWIKTIP(command)
    return table.concat(messages, "\n")
end
local function contains(value, expected) return value and value:find(expected, 1, true) ~= nil end
local checks = 0
local function check(condition, message)
    assert(condition, message)
    checks = checks + 1
end
local function count(value, needle)
    local _, n = value:gsub(needle, "")
    return n
end
local function enter(id, kind, title, map)
    state.id, state.kind, state.title, state.map = id, kind, title, map
    state.inInstance, state.subzone = kind ~= "none", ""
    event("PLAYER_ENTERING_WORLD")
end
local function combat(active)
    state.combat = active
    event(active and "PLAYER_REGEN_DISABLED" or "PLAYER_REGEN_ENABLED")
end
local function start(boss, name)
    event("ENCOUNTER_START", boss.encounterID, name or boss.name, state.difficulty, 5)
end
local function finish(boss, killed)
    event("ENCOUNTER_END", boss.encounterID, boss.name, state.difficulty, 5, killed and 1 or 0)
end

event("ADDON_LOADED", "KwikTip")
local murderRow = assert(addon.DUNGEON_BY_INSTANCEID[2813], "Murder Row fixture")
local spire = assert(addon.DUNGEON_BY_INSTANCEID[2805], "Windrunner Spire fixture")

-- An encounter whose ENCOUNTER_END never arrives must not outlive the instance.
enter(murderRow.instanceID, "party", "Murder Row")
start(murderRow.bosses[1])
check(addon.bossActive and addon.HUD:IsShown() and contains(addon._lastContent, murderRow.bosses[1].name),
    "pull locks the boss tip")
state.subzone = "Somewhere else in the same instance"
event("ZONE_CHANGED")
check(addon.bossActive and contains(addon._lastContent, murderRow.bosses[1].name),
    "moving inside the instance keeps the fight")
enter(0, "none", "Eversong Woods", 2395)
check(not addon.bossActive and addon._activeEncounterID == nil, "leaving the instance ends a fight with no ENCOUNTER_END")
check(addon._lastContent == "" and not addon.HUD:IsShown(), "no boss tip follows the player outside")
enter(murderRow.instanceID, "party", "Murder Row")
start(murderRow.bosses[1])
enter(spire.instanceID, "party", "Windrunner Spire")
state.subzone = spire.areas[1].subzone
event("ZONE_CHANGED")
check(not addon.bossActive and not contains(addon._lastContent, murderRow.bosses[1].name),
    "another instance is not locked to the previous instance's boss")
check(contains(addon._lastContent, spire.areas[1].tip), "area routing resumes in the next instance")
event("ENCOUNTER_START", 999999, "Unlisted encounter", state.difficulty, 5)
check(addon._activeEncounterID == 999999, "an unlisted encounter is still tracked while it runs")
enter(0, "none", "Eversong Woods", 2395)
enter(murderRow.instanceID, "party", "Murder Row")
check(not contains(slash("boss 1"), addon.L.RETAIL_PREVIEW_COMBAT) and contains(addon._lastContent, murderRow.bosses[1].name),
    "a fight left behind does not block later previews")
slash("boss clear")

-- A refresh during a fight outside Mythic+ must repaint the boss tip, not blank it.
local raid
for _, candidate in ipairs(addon.DUNGEONS) do
    if candidate.type == "raid" and not candidate.mythicPlus then raid = candidate break end
end
assert(raid, "raid fixture")
local raidBoss = raid.bosses[1]
enter(raid.instanceID, "raid", raid.name)
start(raidBoss)
check(contains(addon._lastContent, raidBoss.tip) or contains(addon._lastContent, raidBoss.notes[1].text), "raid pull shows the boss tip")
local locked = addon._lastContent
slash("preview")
check(contains(addon._lastContent, addon.L.DEMO_BOSS), "the settings demo can be opened mid-fight")
slash("preview")
check(addon._lastContent == locked and addon.HUD:IsShown(), "closing the settings demo restores the raid boss tip")
KwikTipDB.notes[addon:GetNoteKey()] = "Raid marker"
addon:UpdateContent()
check(count(addon._lastContent, "Raid marker") == 1, "a note saved mid-fight appears on the raid boss tip")
KwikTipDB.notes[addon:GetNoteKey()] = nil
finish(raidBoss, false)
check(not addon.bossActive, "wipe releases the raid boss tip")

-- Affix names and descriptions come from C_ChallengeMode.GetAffixInfo, which
-- returns name, description, fileDataID. 148 has no authored entry in AFFIXES.
local affixCalls = {}
C_ChallengeMode = {
    GetActiveKeystoneInfo = function() return 11, { 9, 148 }, true end,
    GetAffixInfo = function(id)
        affixCalls[#affixCalls + 1] = id
        if id == 9 then return "Tyrannical", "Bosses are stronger.", 236401 end
        return "Client Affix Name", "Client affix description text.", 4352494
    end,
}
enter(murderRow.instanceID, "party", "Murder Row")
event("CHALLENGE_MODE_START")
local logged = KwikTipDB.keystoneLog[#KwikTipDB.keystoneLog]
check(logged.level == 11 and logged.affixes[2].id == 148 and logged.affixes[2].name == "Client Affix Name",
    "the keystone log records the client's affix name")
start(murderRow.bosses[1])
check(contains(addon._lastContent, "+11") and contains(addon._lastContent, "Client Affix Name"),
    "the affix bar names an affix that has no authored entry")
check(not contains(addon._lastContent, "Affix#"), "no placeholder name when the client supplies one")
finish(murderRow.bosses[1], false)
KwikTipDB.showInDungeon = true
addon:SetTrashSection(murderRow, #murderRow.bosses + 1)
addon:UpdateContent()
check(contains(addon._lastContent, string.format(addon.L.AFFIX_HEADING, 11)), "between fights the key shows its affix details")
check(contains(addon._lastContent, addon.AFFIXES[9].tip), "an authored affix keeps its authored tip")
check(contains(addon._lastContent, "Client Affix Name") and contains(addon._lastContent, "Client affix description text."),
    "an affix with no authored tip falls back to the client's name and description")
C_ChallengeMode.GetAffixInfo = function() return nil end
addon._lastContent = nil
addon:UpdateContent()
check(contains(addon._lastContent, "Affix#148"), "the placeholder remains for an affix the client cannot name")
KwikTipDB.showInDungeon = false
C_ChallengeMode = nil
enter(0, "none", "Eversong Woods", 2395)

-- Banked Enemy Forces: C_ScenarioInfo returns tables. The scenario type is
-- GetScenarioInfo().type and the criteria count GetScenarioStepInfo().numCriteria.
LE_SCENARIO_TYPE_CHALLENGE_MODE = 1
local scenario = { type = 1, criteria = {
    { isWeightedProgress = false, quantityString = "0/1", quantity = 0, totalQuantity = 1 },
    { isWeightedProgress = true, quantityString = "63%", quantity = 63, totalQuantity = 100 },
} }
C_ScenarioInfo = {
    GetScenarioInfo = function() return { name = "Key", currentStage = 1, numStages = 1, type = scenario.type } end,
    GetScenarioStepInfo = function() return { title = "Step", numCriteria = #scenario.criteria } end,
    GetCriteriaInfo = function(index) return scenario.criteria[index] end,
}
C_ChallengeMode = {
    GetActiveKeystoneInfo = function() return 11, { 9 }, true end,
    GetAffixInfo = function() return "Tyrannical", "Bosses are stronger.", 236401 end,
}
enter(murderRow.instanceID, "party", "Murder Row")
start(murderRow.bosses[1])
check(contains(addon._lastContent, addon.L.MPLUS_PROGRESS) and contains(addon._lastContent, "63%"),
    "a key shows the banked Enemy Forces footer")
scenario.criteria[2].quantityString = "71%"
event("SCENARIO_CRITERIA_UPDATE", 1)
check(contains(addon._lastContent, "71%") and not contains(addon._lastContent, "63%"), "the footer follows criteria updates")
local debugOut = slash("debug")
check(contains(debugOut, "weighted=true") and contains(debugOut, "71%"), "/kwik debug reports the weighted criterion")
check(contains(debugOut, "mapIDLog="), "/kwik debug runs to its counts line")
check(KwikTipDB.debugSnapshots[#KwikTipDB.debugSnapshots].instanceID == murderRow.instanceID, "/kwik debug saves its snapshot")
scenario.type = 2
event("SCENARIO_CRITERIA_UPDATE", 1)
check(not contains(addon._lastContent, addon.L.MPLUS_PROGRESS), "no footer outside a challenge-mode scenario")
scenario.type = 1
C_ScenarioInfo.GetScenarioStepInfo = function() error("scenario step unavailable") end
event("SCENARIO_CRITERIA_UPDATE", 1)
check(addon.bossActive and not contains(addon._lastContent, addon.L.MPLUS_PROGRESS), "a failing scenario query drops the footer without an error")
check(contains(slash("debug"), "scenario query failed"), "/kwik debug reports a failing scenario query")
finish(murderRow.bosses[1], false)
C_ScenarioInfo, C_ChallengeMode = nil, nil
enter(0, "none", "Eversong Woods", 2395)

-- Moving or locking the HUD while a tall tip is showing keeps the saved height.
local textHeight = 188
methods.GetStringHeight = function() return textHeight end
methods.GetLeft = function() return 300 end
methods.GetBottom = function() return 200 end
enter(murderRow.instanceID, "party", "Murder Row")
check(KwikTipDB.height == 80 and KwikTipDB.autoExpand ~= false, "default saved height and auto-expand")
slash("boss 1")
check(addon.HUD:GetHeight() == 200, "a tall tip expands the HUD past the saved height")
slash("move")
check(addon.moveMode, "move mode on")
addon.HUD.scripts.OnMouseUp(addon.HUD)
check(KwikTipDB.height == 80, "dragging the expanded HUD keeps the saved height")
slash("move")
check(not addon.moveMode and KwikTipDB.height == 80, "locking the expanded HUD keeps the saved height")
slash("move")
addon.HUD:SetHeight(140)
addon.HUD.scripts.OnMouseUp(addon.HUD)
check(KwikTipDB.height == 140, "a resize while expanded is saved")
slash("move")
slash("boss clear")
textHeight = 24
slash("boss 2")
check(addon.HUD:GetHeight() == 140, "a short tip returns to the saved height")
slash("move")
addon.HUD:SetHeight(90)
slash("move")
check(KwikTipDB.height == 90, "a resize at the saved height is saved on lock")
slash("boss clear")
KwikTipDB.height = 80
enter(0, "none", "Eversong Woods", 2395)

report(string.format("Retail engine: %d checks passed", checks))
