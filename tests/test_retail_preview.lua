-- Load the Retail TOC; dispatch registered WoW events and slash commands.
-- The client/frame APIs are stubbed, but addon handlers and HUD rendering are real.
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
local dungeon = assert(addon.DUNGEON_BY_INSTANCEID[2813], "Murder Row fixture")
local first, second, third = unpack(dungeon.bosses)
enter(dungeon.instanceID, "party", "Localized instance title")
check(not addon.HUD:IsShown(), "default idle HUD is hidden")
slash("  BoSs  2  ")
check(addon.HUD:IsShown() and contains(addon._lastContent, second.name), "number previews the authored boss in the real HUD")
slash(" boss   " .. first.name:upper() .. "  ")
check(contains(addon._lastContent, first.name), "full name matches case-insensitively")
check(KwikTipDB.showInDungeon == false, "opening preview does not change the persistent window")
check(contains(slash("boss"), "[2] " .. second.name), "bare boss lists the authored roster")
check(contains(slash("boss 9999"), "/kwik boss") and contains(addon._lastContent, first.name), "invalid selection does not replace the preview")
slash("boss clear")
check(not addon.HUD:IsShown() and addon._lastContent == "", "clearing returns to the quiet state")
slash("boss 2")
slash("preview")
check(contains(addon._lastContent, addon.L.DEMO_BOSS), "the settings demo can still replace a manual preview")
slash("boss clear")
check(contains(addon._lastContent, addon.L.DEMO_BOSS), "clear only dismisses a manual boss preview")
slash("preview")
check(not addon.HUD:IsShown(), "closing the settings demo does not restore a previous manual selection")

-- Existing automatic room/trash routing and notes are not manual state.
KwikTipDB.showInDungeon = true
event("ZONE_CHANGED_NEW_AREA")
local idle = addon._lastContent
check(contains(idle, "Trash before " .. first.name), "normal trash routing is active")
KwikTipDB.notes[tostring(dungeon.instanceID)] = "privatefixture"
slash("boss 2")
check(count(addon._lastContent, "privatefixture") == 1, "manual preview includes the existing note exactly once")
addon.NoteBtn.scripts.OnClick()
for _, frame in ipairs(frames) do
    if frame.kind == "EditBox" and frame.parent.parent == KwikTipNotePopup then
        frame:SetText("editedfixture")
        frame.scripts.OnEnterPressed(frame)
    end
end
check(count(addon._lastContent, "editedfixture") == 1 and not contains(addon._lastContent, "privatefixture"), "saving through the note control refreshes the manual preview")
slash("boss clear")
check(contains(addon._lastContent, idle) and contains(addon._lastContent, "editedfixture"), "clear restores the same trash section and current note")
state.subzone = dungeon.areas[1].subzone
event("ZONE_CHANGED")
local room = addon._lastContent
slash("boss 2")
slash("boss clear")
check(addon._lastContent == room, "clear restores the automatic room tip")
state.subzone = ""
event("ZONE_CHANGED")

-- Combat first, then the pull; real boss and subsequent routing win.
slash("boss 3")
combat(true)
check(not contains(addon._lastContent, third.name), "ordinary combat discards the preview before any encounter starts")
slash("boss 3")
check(not contains(addon._lastContent, third.name), "lockdown refuses to select a preview")
start(first, "Localized actual encounter")
check(contains(addon._lastContent, "Localized actual encounter"), "actual encounter renders after combat first")
slash("boss clear")
check(contains(addon._lastContent, "Localized actual encounter"), "clear never dismisses a real encounter")
finish(first, true)
check(contains(addon._lastContent, second.name), "existing kill advances to the next boss tip")
combat(false)
event("ZONE_CHANGED")
check(contains(addon._lastContent, "Trash before " .. second.name), "encounter advancement selects the next trash section")

-- Pull first, then combat; unknown encounters must discard a manual preview too.
slash("boss 3")
start(first)
combat(true)
check(contains(addon._lastContent, first.name), "combat after encounter start leaves the encounter in the HUD")
finish(first, false)
combat(false)
check(contains(addon._lastContent, "Trash before " .. first.name), "wipe returns to automatic routing, not manual preview")
slash("boss 3")
local unknown = { encounterID = 999999, name = "Unknown event label" }
start(unknown)
check(not contains(addon._lastContent, third.name), "unmatched encounter start clears manual content")
slash("boss 3")
check(not contains(addon._lastContent, third.name), "encounter event alone blocks manual selection before lockdown")
finish(unknown, false)
slash("boss 3")
check(contains(addon._lastContent, third.name) and not contains(addon._lastContent, unknown.name), "manual preview has its authored name after an unknown encounter")

KwikTipDB.persistentHide = true
event("ZONE_CHANGED_NEW_AREA")
check(not addon.HUD:IsShown() and not contains(addon._lastContent, third.name), "disabling tips dismisses manual preview")
slash("boss 3")
KwikTipDB.persistentHide = false
event("ZONE_CHANGED_NEW_AREA")
check(not contains(addon._lastContent, third.name), "a disabled preview does not return when tips are enabled")
slash("boss 3")
enter(0, "none", "Outside", dungeon.uiMapID)
check(not addon.HUD:IsShown() and addon._lastContent == "", "leaving clears preview even if the map still points at the old dungeon")
enter(dungeon.instanceID, "party", "Localized instance title")
check(not contains(addon._lastContent, third.name), "re-entry does not resurrect a manual preview")
enter(0, "party", "Mapped instance title", dungeon.uiMapID)
slash("boss 3")
check(contains(addon._lastContent, third.name), "supported instances without an index match use the Retail map fallback")
state.map = nil
event("ZONE_CHANGED_NEW_AREA")
check(not addon.HUD:IsShown(), "an unsupported transition invalidates the preview without a world load")
enter(dungeon.instanceID, "party", "Localized instance title")

-- Prep is local, authored guidance rather than a copy of the HUD or notes.
dungeon.overview = "Authored preparation fixture."
slash("boss 3")
local preview = addon._lastContent
local output = slash("  PrEp  ")
check(contains(output, "Localized instance title") and contains(output, dungeon.overview), "prep prints the current instance title and authored guidance")
check(not contains(output, "editedfixture") and not contains(output, third.name), "prep does not echo the HUD, a boss preview, or notes")
check(addon._lastContent == preview and addon.HUD:IsShown() and KwikTipDB.showInDungeon, "prep leaves the preview, visibility and persistent setting alone")
combat(true)
check(not contains(slash("prep"), dungeon.overview), "prep is unavailable in combat")
combat(false)
enter(dungeon.instanceID, "scenario", "Disabled delve mode")
check(not contains(slash("prep"), dungeon.overview), "disabled scenario mode cannot show guidance")
enter(0, "none", "Outside", dungeon.uiMapID)
check(not contains(slash("prep"), dungeon.overview), "prep does not use stale instance-map context outside")
enter(dungeon.instanceID, "party", "Localized instance title")
dungeon.overview = nil
output = slash("prep")
check(contains(output, dungeon.location) and contains(output, "/kwik boss") and contains(output, "/kwik trash"),
    "shipped instances without bespoke overview get authored orientation and available tactics commands")
check(contains(slash("trash 2"), "Trash before " .. second.name), "previous slash handler still receives trash commands")
output = slash("help")
check(contains(output, "/kwik boss") and contains(output, "/kwik prep") and contains(output, "/kwik trash"), "help preserves prior commands and adds Retail help")

report(string.format("Retail preview runtime: %d checks passed", checks))
