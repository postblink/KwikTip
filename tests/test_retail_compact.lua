-- Offline Retail TOC, event and slash tests. WoW APIs and HUD drawing are stubbed.
local repo = (debug.getinfo(1, "S").source:match("^@(.*[/\\])") or "./") .. "../"
local addon, frames, chat = {}, {}, {}
local role, subzone = "TANK", "Silvermoon Pet Shop"
local instanceID = 2813
UIParent, SlashCmdList, StaticPopupDialogs = {}, {}, {}
function GetLocale() return arg[1] or "deDE" end
function GetInstanceInfo() return "Lokale Instanz", "party", 8, "Mythic+", 5, 0, false, instanceID end
function GetSubZoneText() return subzone end
function IsInInstance() return true, "party" end
function UnitGroupRolesAssigned(unit) assert(unit == "player"); return role end
function date() return "test" end
function print(line) chat[#chat + 1] = line end
C_Map = { GetBestMapForUnit = function() return 0 end }
local function noop() end
function CreateFrame(_, name)
    local frame = setmetatable({
        SetScript = function(self, event, fn) self[event] = fn end,
        SetChecked = function(self, checked) self.checked = checked end,
        GetChecked = function(self) return self.checked end,
        CreateTexture = function() return CreateFrame() end,
        CreateFontString = function() return CreateFrame() end,
    }, { __index = function() return noop end })
    if name == "KwikTipConfig" then frame.TitleText = CreateFrame() end
    if name then frames[name] = frame end
    return frame
end
for line in io.lines(repo .. "KwikTip.toc") do
    local file = line:match("^([^#].*%.lua)%s*$")
    if file then assert(loadfile(repo .. file:gsub("\\", "/")))("KwikTip", addon) end
end
addon.UpdateVisibility, addon.InitHUD = noop, noop
function addon:SetContent(text) self.text = text end
local function event(name, ...)
    local frame = frames.KwikTipCoreFrame
    frame:OnEvent(name, ...)
end
local function has(text) return addon.text:find(text, 1, true) ~= nil end
local cmd = SlashCmdList.KWIKTIP
addon:OnLoad()
assert(not KwikTipDB.compactCombat, "full by default")
cmd("  CoMpAcT   ON ")
assert(KwikTipDB.compactCombat == true, "compact on must opt in")
addon:OnLoad()
assert(KwikTipDB.compactCombat == true, "setting survives initialization")
cmd("compact bad")
assert(KwikTipDB.compactCombat and chat[#chat] == addon.L.CMD_COMPACT, "bad argument shows usage")
cmd("compact off")
assert(KwikTipDB.compactCombat == false, "compact off")
cmd("help")
assert(table.concat(chat, "\n"):find("/kwik compact", 1, true), "help lists compact")

local first = addon.BOSS_BY_ENCOUNTERID[3101].boss
local tankFull = first.notes[5].text
KwikTipDB.notes[addon:GetNoteKey()] = "Private marker"
local function checkNote()
    local _, count = addon.text:gsub("Private marker", "")
    assert(count == 1, "one personal note per render")
end
C_ChallengeMode = {
    GetActiveKeystoneInfo = function() return 7, { 99999 } end,
    GetAffixInfo = function() return "Local affix", "Local description", 236401 end,
}
LE_SCENARIO_TYPE_CHALLENGE_MODE = 1
C_ScenarioInfo = {
    GetScenarioInfo = function() return { type = 1 } end,
    GetScenarioStepInfo = function() return { numCriteria = 1 } end,
    GetCriteriaInfo = function() return { isWeightedProgress = true, quantityString = "64%" } end,
}
event("ENCOUNTER_START", 3101, "Lokaler Boss", 8, 5)
assert(has(tankFull), "full encounter by default")
local full = addon.text
checkNote()
cmd("compact on")
assert(#addon.text < #full and not has(tankFull), "switch active encounter to compact")
assert(has("Felshield") and has("Mirror Images") and not has("Destabilized"), "tank and interrupt cues only")
assert(has("Lokale Instanz") and has("Lokaler Boss") and has("Local affix") and has("64%"), "header and M+ context")
checkNote()
role = "HEALER"
event("PLAYER_ROLES_ASSIGNED")
assert(has("Destabilized") and not has("Felshield"), "refresh role in combat")
role = "NONE"
event("PLAYER_ROLES_ASSIGNED")
assert(has("Fel Nova") and has("Mirror Images") and not has("Destabilized") and not has("Felshield"), "unassigned: shared cues only")
role = "TANK"
cmd("compact off")
assert(addon.text == full, "off restores full text exactly")
event("ENCOUNTER_END", 3101, "Lokaler Boss", 8, 5, 0)
cmd("compact on")
addon:UpdateContent()
assert(has(tankFull), "room preview is full")
event("ENCOUNTER_START", 3101, "Lokaler Boss", 8, 5)
assert(not has(tankFull) and has("Felshield"), "compact at pull")
checkNote()
event("ENCOUNTER_END", 3101, "Lokaler Boss", 8, 5, 1)
assert(has(addon.BOSS_BY_ENCOUNTERID[3102].boss.notes[1].text), "next boss is full")
checkNote()

-- Enumerate shipped M+ encounters, not a second hand-maintained roster.
subzone = ""
local count, withRoles = 0, 0
local roles = { TANK = "tank", HEALER = "healer", DAMAGER = "dps", NONE = "none" }
for _, dungeon in ipairs(addon.DUNGEONS) do
    for _, boss in ipairs(dungeon.bosses or {}) do
        local card = addon.COMPACT_BY_ENCOUNTERID[boss.encounterID]
        if dungeon.mythicPlus then
            assert(card, "missing compact card: " .. boss.name)
            count = count + 1
            instanceID = dungeon.instanceID
            local included, assigned = {}, false
            for _, note in ipairs(card.notes) do
                included[note.role] = true
                if note.role ~= "general" and note.role ~= "interrupt" then assigned = true end
                assert(#note.text > 0 and #note.text <= 100, "concise cue: " .. boss.name)
            end
            assert(included.general, "missing shared advice: " .. boss.name)
            for _, note in ipairs(boss.notes or {}) do
                assert(included[note.role], boss.name .. " missing " .. note.role .. " guidance")
            end
            if assigned then withRoles = withRoles + 1 end
            event("ENCOUNTER_START", boss.encounterID, boss.name, 8, 5)
            for token, key in pairs(roles) do
                role = token
                event("PLAYER_ROLES_ASSIGNED")
                for _, note in ipairs(card.notes) do
                    local show = note.role == "general" or note.role == "interrupt" or note.role == key
                    assert(has(note.text) == show, boss.name .. " / " .. token .. " / " .. note.role)
                end
                cmd("compact off")
                assert(has(addon._FormatBossContent(dungeon, boss, 8)), "full fallback: " .. boss.name)
                cmd("compact on")
            end
            event("ENCOUNTER_END", boss.encounterID, boss.name, 8, 5, 0)
        else
            assert(not card, "unexpected compact card: " .. boss.name)
        end
    end
end
assert(count > 0 and withRoles == count, "each boss needs assigned-role guidance")

-- Localization, difficulty and missing-card fallback all use the ordinary renderer.
instanceID, subzone, role = 2813, "Silvermoon Pet Shop", "TANK"
local override = { notes = { { role = "general", text = "Ausweichen" },
                             { role = "tank", text = "" }, { role = "dps", text = "Schaden" } } }
addon.TIP_OVERRIDE_BY_ENCOUNTERID[3101] = override
event("ENCOUNTER_START", 3101, "Lokaler Boss", 8, 5)
assert(has("Ausweichen") and has("Felshield") and not has("Schaden") and not has("Fel Nova"))
assert(not has(tankFull), "missing translated tank falls back to compact English")
override.difficulties = { [8] = { tip = "Schwierigkeitsgrad" } }
addon:UpdateContent()
assert(has("Schwierigkeitsgrad") and not has("Ausweichen"), "translated difficulty wins")
role = "NONE"
override.difficulties[8] = { notes = { { role = "tank", text = "Nur Tank" } } }
addon:UpdateContent()
assert(has("Ausweichen") and not has("Nur Tank"), "unassigned skips role-only difficulty translations")
role = "TANK"
addon.TIP_OVERRIDE_BY_ENCOUNTERID[3101] = nil
local savedCard = addon.COMPACT_BY_ENCOUNTERID[3101]
addon.COMPACT_BY_ENCOUNTERID[3101] = nil
addon:UpdateContent()
assert(addon.text == full, "missing card restores full content")
addon.COMPACT_BY_ENCOUNTERID[3101] = savedCard

-- A restricted string must not be compared with a role token.
function issecretvalue(value) return value == "TANK" end
addon:UpdateContent()
assert(has("Fel Nova") and not has("Felshield"), "secret role treated as unassigned")
local getRole = UnitGroupRolesAssigned
UnitGroupRolesAssigned = function() error("unavailable") end
addon:UpdateContent()
assert(has("Fel Nova") and not has("Felshield"), "failed role read treated as unassigned")
UnitGroupRolesAssigned, issecretvalue = getRole, nil
addon:UpdateContent()
checkNote()

cmd("preview")
assert(has(addon.L.DEMO_TANK) and has(addon.L.DEMO_HEALER) and has(addon.L.DEMO_DPS), "full demo preview")
cmd("preview")
assert(has("Felshield") and not has(tankFull), "demo close restores active card")
event("ENCOUNTER_END", 3101, "Lokaler Boss", 8, 5, 0)
assert(has(tankFull), "wipe restores full area preview")
cmd("preview")
event("ENCOUNTER_START", 3101, "Lokaler Boss", 8, 5)
role = "HEALER"
event("PLAYER_ROLES_ASSIGNED")
assert(has("Destabilized") and not has("Felshield"), "pull dismisses demo before role changes")
event("ENCOUNTER_END", 3101, "Lokaler Boss", 8, 5, 0)
local last = addon.BOSS_BY_ENCOUNTERID[3105].boss
event("ENCOUNTER_START", 3105, last.name, 8, 5)
assert(not has(last.notes[5].text), "last boss compact during combat")
event("ENCOUNTER_END", 3105, last.name, 8, 5, 1)
assert(has(last.notes[5].text), "retained last tip is full after combat")
checkNote()

-- Exercise the actual config callbacks without drawing frames.
addon.ApplySettings = noop
addon:CreateConfigWindow()
addon:PopulateConfig()
local box = assert(frames.KwikTipCompactCombatCB, "Retail compact checkbox")
assert(box:GetChecked() == true, "config reflects saved choice")
cmd("compact off")
assert(box:GetChecked() == false, "slash updates open config")
event("ENCOUNTER_START", 3105, last.name, 8, 5)
box:SetChecked(true)
box:OnClick()
assert(KwikTipDB.compactCombat and not has(last.notes[5].text), "checkbox switches active encounter")
box:SetChecked(false)
box:OnClick()
assert(KwikTipDB.compactCombat == false and has(last.notes[5].text), "checkbox restores full content")
checkNote()
assert(not table.concat(chat):find("Private marker", 1, true), "compact command never prints personal notes")

event("ENCOUNTER_END", 3105, last.name, 8, 5, 0)
cmd("compact on")
local ordinary
for _, d in ipairs(addon.DUNGEONS) do
    if not d.mythicPlus and d.instanceID > 0 and d.bosses[1] and d.bosses[1].encounterID > 0 then
        ordinary = d
        break
    end
end
assert(ordinary, "need a non-M+ encounter")
instanceID, subzone = ordinary.instanceID, ""
local boss = ordinary.bosses[1]
event("ENCOUNTER_START", boss.encounterID, boss.name, 8, 5)
assert(has(addon._FormatBossContent(ordinary, boss, 8)), "non-M+ encounter stays full")

io.write(string.format("Retail compact: %d M+ bosses, %d with role cues; all four role paths passed.\n", count, withRoles))
