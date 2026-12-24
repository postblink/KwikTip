-- Offline integration check: load the actual generated addon in TOC order.
-- Usage: lua5.1 tests/test_forever_runtime.lua <KwikTip_Forever directory> [locale]
-- WoW APIs/frame geometry are stubs; this does not establish client compatibility.
-- Synthetic routing fixtures below never enter a distributed package.

local packageDir = assert(arg[1], "expected generated KwikTip_Forever directory")
local locale = arg[2] or "enUS"
local ADDON_NAME = "KwikTip_Forever"
local checks = 0
local function check(value, message)
    checks = checks + 1
    assert(value, message)
end
local function contains(value, expected)
    return type(value) == "string" and value:find(expected, 1, true) ~= nil
end

local state = {
    inInstance = false, instanceType = "none", instanceID = 0,
    mapID = nil, subzone = "", instanceName = "Outside", difficultyID = 1,
}
local frames, textures = {}, {}
local Methods = {}
local newObject
local function noop() end
-- Unknown methods remain nil, so missing WoW dependencies fail explicitly.
for name in ([[SetFrameStrata SetClampedToScreen SetMovable SetResizable
    SetResizeBounds SetBackdrop SetBackdropColor SetBackdropBorderColor
    SetClipsChildren SetJustifyH SetJustifyV SetWordWrap SetAllPoints
    SetColorTexture SetPassThroughButtons EnableMouseWheel RegisterForDrag
    RegisterForClicks SetFontObject SetAutoFocus SetMaxLetters SetMultiLine
    StartMoving StopMovingOrSizing StartSizing SetTextColor SetShadowOffset
    SetShadowColor SetBlendMode SetOrientation SetObeyStepOnDrag SetThumbTexture
    LockHighlight UnlockHighlight ClearFocus HighlightText SetFocus
    SetCursorPosition SetOwner ClearLines AddLine]]):gmatch("%S+") do
    Methods[name] = noop
end
function Methods:SetScript(event, callback) self.scripts[event] = callback end
function Methods:HookScript(event, callback)
    local previous = self.scripts[event]
    self.scripts[event] = function(...)
        if previous then previous(...) end
        callback(...)
    end
end
function Methods:GetScript(event) return self.scripts[event] end
function Methods:RegisterEvent(event) self.events[event] = true end
function Methods:UnregisterEvent(event) self.events[event] = nil end
function Methods:SetPoint(...) self.point = { ... } end
function Methods:ClearAllPoints() self.point = nil end
function Methods:GetPoint()
    local unpackArgs = unpack or table.unpack
    return unpackArgs(self.point or { "CENTER", UIParent, "CENTER", 0, 0 })
end
function Methods:GetParent() return self.parent end
function Methods:SetSize(width, height) self.width, self.height = width, height end
function Methods:SetWidth(value) self.width = value end
function Methods:SetHeight(value) self.height = value end
function Methods:GetWidth() return self.width end
function Methods:GetHeight() return self.height end
function Methods:GetLeft() return 0 end
function Methods:GetBottom() return 0 end
function Methods:GetCenter() return self.width / 2, self.height / 2 end
function Methods:GetEffectiveScale() return 1 end
function Methods:SetFrameLevel(value) self.level = value end
function Methods:GetFrameLevel() return self.level end
function Methods:EnableMouse(value) self.mouseEnabled = value end
function Methods:IsMouseEnabled() return self.mouseEnabled end
function Methods:Show()
    local changed = not self.shown
    self.shown = true
    if changed and self.scripts.OnShow then self.scripts.OnShow(self) end
end
function Methods:Hide()
    local changed = self.shown
    self.shown = false
    if changed and self.scripts.OnHide then self.scripts.OnHide(self) end
end
function Methods:SetShown(value) if value then self:Show() else self:Hide() end end
function Methods:IsShown() return self.shown end
function Methods:SetEnabled(value) self.enabled = value end
function Methods:IsEnabled() return self.enabled ~= false end
function Methods:SetAlpha(value) self.alpha = value end
function Methods:GetAlpha() return self.alpha end
function Methods:SetText(value) self.text = tostring(value or "") end
function Methods:GetText() return self.text end
function Methods:GetNumLetters() return #self.text end
function Methods:GetStringHeight()
    local _, count = self.text:gsub("\n", "\n")
    return (count + 1) * 12
end
function Methods:GetStringWidth() return #self.text * 6 end
function Methods:SetFont(...) self.font = { ... } end
function Methods:GetFont()
    local unpackArgs = unpack or table.unpack
    return unpackArgs(self.font or { "Fonts\\FRIZQT__.TTF", 11, "" })
end
function Methods:SetChecked(value) self.checked = value end
function Methods:GetChecked() return self.checked end
function Methods:SetMinMaxValues(minimum, maximum) self.minimum, self.maximum = minimum, maximum end
function Methods:SetValueStep(value) self.step = value end
function Methods:GetValueStep() return self.step end
function Methods:SetValue(value)
    self.value = value
    if self.scripts.OnValueChanged then self.scripts.OnValueChanged(self, value) end
end
function Methods:GetValue() return self.value end
function Methods:SetScrollChild(value) self.scrollChild = value end
function Methods:GetVerticalScrollRange()
    return self.scrollChild and math.max(0, self.scrollChild:GetHeight() - self.height) or 0
end
function Methods:SetVerticalScroll(value) self.scroll = value end
function Methods:GetVerticalScroll() return self.scroll end
function Methods:CreateFontString(name)
    local child = newObject("FontString", name, self)
    return child
end
function Methods:CreateTexture(name)
    return newObject("Texture", name, self)
end
function Methods:SetTexture(path)
    self.texture = path
    if type(path) == "string" then textures[#textures + 1] = path end
end
newObject = function(kind, name, parent)
    local object = setmetatable({
        kind = kind, name = name, parent = parent, scripts = {}, events = {},
        width = 220, height = 80, shown = true, alpha = 1, level = 1,
        text = "", scroll = 0, value = 0, step = 1,
    }, { __index = Methods })
    frames[#frames + 1] = object
    if name then _G[name] = object end
    return object
end

UIParent = newObject("Frame", "UIParent")
UIParent:SetSize(1920, 1080)
Minimap = newObject("Frame", "Minimap", UIParent)
Minimap:SetSize(140, 140)
GameTooltip = newObject("Tooltip", "GameTooltip", UIParent)
GameFontNormal = {}
SlashCmdList = {}
StaticPopupDialogs = {}
CLOSE = "Close"
StaticPopup_Show = noop
CreateFrame = function(kind, name, parent, template)
    local object = newObject(kind, name, parent)
    if template == "BasicFrameTemplate" or template == "BasicFrameTemplateWithInset" then
        object.TitleText = object:CreateFontString(nil)
    end
    return object
end
GetLocale = function() return locale end
GetBuildInfo = function() return "1.60.1", "70707", "test-date", 16001 end
IsInInstance = function() return state.inInstance, state.instanceType end
GetInstanceInfo = function()
    return state.instanceName, state.instanceType, state.difficultyID,
        "Normal", 5, 0, false, state.instanceID
end
GetSubZoneText = function() return state.subzone end
UnitGroupRolesAssigned = function() return "HEALER" end
UnitCanAttack = function() return false end
UnitIsPlayer = function() return false end
InCombatLockdown = function() return false end
GetCursorPosition = function() return 0, 0 end
IsShiftKeyDown = function() return false end
date = function() return "test-time" end
C_Map = {
    GetBestMapForUnit = function() return state.mapID end,
    GetPlayerMapPosition = function() return nil end,
}
C_Timer = {
    After = function(_, callback) callback() end,
    NewTimer = function() return { Cancel = noop } end,
}
UIFrameFadeIn = function(object, _, _, alpha) object:SetAlpha(alpha) end
UIFrameFadeOut = UIFrameFadeIn
LibStub = nil
C_ChallengeMode = nil
C_ScenarioInfo = nil
KwikTip = nil
KwikTipDB = nil

local addon = {}
local toc = assert(io.open(packageDir .. "/" .. ADDON_NAME .. ".toc", "r"))
local manifestFiles = {}
for line in toc:lines() do
    local relative = line:gsub("\r$", ""):match("^%s*(.-)%s*$")
    if relative:match("%.lua$") then manifestFiles[#manifestFiles + 1] = relative:gsub("\\", "/") end
end
toc:close()
check(#manifestFiles > 0, "TOC contains Lua files")
for _, relative in ipairs(manifestFiles) do
    local chunk, loadError = loadfile(packageDir .. "/" .. relative)
    assert(chunk, loadError)
    local success, result = pcall(chunk, ADDON_NAME, addon)
    assert(success, relative .. ": " .. tostring(result))
end
check(_G.KwikTip == nil, "addon namespace must remain private")
for _, name in ipairs({ "DUNGEON_BY_INSTANCEID", "DUNGEON_BY_UIMAPID", "BOSS_BY_ENCOUNTERID" }) do
    check(type(addon[name]) == "table", "package initializes " .. name)
end
check(type(addon.DUNGEONS) == "table", "Forever data table exists")
do
    local dungeons, raids = 0, 0
    for _, entry in ipairs(addon.DUNGEONS) do
        if entry.type == "raid" then raids = raids + 1 else dungeons = dungeons + 1 end
    end
    check(dungeons == 28, "candidate contains exactly twenty-eight dungeon records")
    check(raids == 2, "candidate contains exactly two raid records")
end
local hall = addon.DUNGEON_BY_INSTANCEID[3065]
local ragefire = addon.DUNGEON_BY_INSTANCEID[389]
local stockade = addon.DUNGEON_BY_INSTANCEID[34]
local deadmines = addon.DUNGEON_BY_INSTANCEID[36]
local caverns = addon.DUNGEON_BY_INSTANCEID[43]
local dalaran = addon.DUNGEON_BY_INSTANCEID[2959]
local excavation = addon.DUNGEON_BY_INSTANCEID[2998]
local ruins = addon.DUNGEON_BY_INSTANCEID[2999]
check(hall ~= nil and ragefire ~= nil and stockade ~= nil,
    "alpha manifest indexes Hall, Ragefire, and Stockade by verified instance identity")
local expectedIDs = { 3493, 3495, 3494, 3496 } -- Wago build 70707 OrderIndex
check(#hall.bosses == #expectedIDs, "all four Hall encounter records are present")
for i, encounterID in ipairs(expectedIDs) do
    check(hall.bosses[i].encounterID == encounterID, "Hall encounter order matches raw DB2")
end
local expectedRagefireIDs = { 2732, 2733, 2734, 2735 }
local expectedRagefireNames = { "Oggleflint", "Taragaman the Hungerer", "Jergosh the Invoker", "Bazzalan" }
check(#ragefire.bosses == #expectedRagefireIDs, "all four Ragefire encounter records are present")
for i, encounterID in ipairs(expectedRagefireIDs) do
    check(ragefire.bosses[i].encounterID == encounterID, "Ragefire encounter identity matches raw DB2")
    check(ragefire.bosses[i].name == expectedRagefireNames[i], "Ragefire encounter name matches verified source record")
end
local expectedStockadeIDs = { 2756, 2757, 2758, 2759, 2760 }
local expectedStockadeNames = { "Targorr the Dread", "Kam Deepfury", "Hamhock", "Dextren Ward", "Bazil Thredd" }
check(#stockade.bosses == #expectedStockadeIDs, "Stockade ships only the five source-backed baseline encounters")
for i, encounterID in ipairs(expectedStockadeIDs) do
    check(stockade.bosses[i].encounterID == encounterID, "Stockade encounter identity matches raw DB2")
    check(stockade.bosses[i].name == expectedStockadeNames[i], "Stockade encounter name matches verified source record")
end
check(ruins ~= nil, "Ruins is indexed by exact instance ID")
local ruinsIDs = { 3353, 3357, 3411, 3412, 3354, 3355 }
check(#ruins.bosses == #ruinsIDs, "Ruins includes the observed Butcher event")
for i, id in ipairs(ruinsIDs) do
    check(ruins.bosses[i].encounterID == id, "Ruins ID matches preserved DB2")
end
check(addon.BOSS_BY_ENCOUNTERID[3355] ~= nil and addon.BOSS_BY_ENCOUNTERID[3408] == nil,
    "The Butcher is bound, but the rare Captain remains excluded")
check(ruins.uiMapID == nil and ruins.areas == nil, "no guessed Ruins map/area routing")
check(excavation ~= nil and #excavation.bosses == 4, "Excavation has four admitted event records")
for i, id in ipairs({3480, 3481, 3644, 3482}) do
    check(excavation.bosses[i].encounterID == id, "Excavation matches preserved DB2 IDs")
end
check(excavation.uiMapID == nil and excavation.areas == nil, "no guessed Excavation routing")
check(not contains(excavation.bosses[2].tip, "%"), "no disputed enrage threshold shipped")
check(dalaran ~= nil and #dalaran.bosses == 8, "Dalaran includes the observed Mana Elemental")
for i, id in ipairs({3311,3310,3298,3299,3300,3301,3302,3303}) do
    check(dalaran.bosses[i].encounterID == id, "Dalaran exact DB2 identity")
end
check(addon.BOSS_BY_ENCOUNTERID[3301] ~= nil and addon.BOSS_BY_ENCOUNTERID[3312] == nil, "no invented Dalaran aliases")
check(addon.DUNGEON_BY_INSTANCEID[2980] == nil, "non-dungeon Dalaran map excluded")
for _, id in ipairs({2694,2697,2699,2704,2710,2761,2762,2763,2764,2765,2766,2767,2825,2891,2899,2925,2927,2928,2935,2940}) do
    check(addon.BOSS_BY_ENCOUNTERID[id] == nil, "alternate-mode identity never used for Normal")
end
-- Readable Normal rows that were held back until a source identified the event or its trigger.
for id, marker in pairs({[2810] = "Chill Nova", [2796] = "Bone Smelt", [2795] = "Blacksmithing Plans", [2797] = "Premium Grimm Tobacco"}) do
    local entry = addon.BOSS_BY_ENCOUNTERID[id]
    check(entry and contains(entry.boss.tip, marker), "optional encounter has sourced advice: " .. id)
    check(entry and (id == 2797 or contains(entry.boss.tip, "Provisional Classic advice")), "Classic-derived advice is labelled: " .. id)
end
check(addon.DUNGEON_BY_INSTANCEID[289].bosses[14].encounterID == 2810
    and addon.DUNGEON_BY_INSTANCEID[289].bosses[13].encounterID == 3055, "Ras is listed last so Scholomance boss numbers do not move")
check(addon.DUNGEON_BY_INSTANCEID[329].bosses[17].encounterID == 2800
    and addon.DUNGEON_BY_INSTANCEID[329].bosses[18].encounterID == 2796, "new Stratholme encounters are listed after the existing ones")
for _, id in ipairs({449,450}) do
    check(contains(addon.BOSS_BY_ENCOUNTERID[id].boss.tip, id == 449 and "Curse of Blood" or "Mograine"), "Cathedral tips contain encounter-specific counterplay")
end

local encounterCount, declaredBossCount = 0, 0
for _ in pairs(addon.BOSS_BY_ENCOUNTERID) do encounterCount = encounterCount + 1 end
for _, dungeon in ipairs(addon.DUNGEONS) do declaredBossCount = declaredBossCount + #dungeon.bosses end
check(contains(addon.BOSS_BY_ENCOUNTERID[2780].boss.tip, "Web Spray"), "RFD gives specific counterplay for Tuten'kash")
check(encounterCount == declaredBossCount, "runtime index contains every declared boss record")
for id, marker in pairs({[2914] = "Net", [3301] = "Manamorph", [3355] = "Knockout", [3478] = "Shield Slam", [230] = "arena", [243] = "mana", [2791] = "vault", [3409] = "dragon", [3323] = "Clawbert"}) do
    local entry = addon.BOSS_BY_ENCOUNTERID[id]
    check(entry and contains(entry.boss.tip, marker), "current-build encounter has situation-specific advice: " .. id)
end
check(contains(addon.DUNGEON_BY_INSTANCEID[36].overview, "Flamestrike"), "Deadmines overview includes Evoker counterplay")
check(contains(addon.DUNGEON_BY_INSTANCEID[43].overview, "Slumber"), "Wailing Caverns overview includes druid counterplay")
check(contains(addon.DUNGEON_BY_INSTANCEID[47].overview, "Groundshakers"), "Kraul overview includes Groundshaker priority")
check(contains(addon.DUNGEON_BY_INSTANCEID[33].overview, "Lupine Horrors"), "Shadowfang overview includes summoner priority")
check(contains(addon.DUNGEON_BY_INSTANCEID[48].overview, "Mana Burn"), "Blackfathom overview includes mana-burn counterplay")
check(contains(addon.DUNGEON_BY_INSTANCEID[90].overview, "Reflection Field"), "Gnomeregan overview includes reflect counterplay")
check(contains(addon.DUNGEON_BY_INSTANCEID[129].overview, "Belnistrasz"), "Razorfen Downs overview explains escort protection")
check(contains(addon.DUNGEON_BY_INSTANCEID[209].overview, "Mallet"), "Zul'Farrak overview mentions Classic summon preparation")
check(contains(addon.DUNGEON_BY_INSTANCEID[70].overview, "Healing Wave"), "Uldaman prepares players for Oracle healing")
check(contains(addon.DUNGEON_BY_INSTANCEID[189].overview, "Library:"), "Scarlet preparation distinguishes named wings without inferring position")
check(addon.BOSS_BY_ENCOUNTERID[598].boss.tip == addon.BOSS_BY_ENCOUNTERID[599].boss.tip
    and contains(addon.BOSS_BY_ENCOUNTERID[598].boss.tip, "fear"), "either Zul'Farrak paired start shows complete counterplay")
check(contains(addon.DUNGEON_BY_INSTANCEID[209].overview, "Shadowhunter"), "Zul'Farrak overview provides specific trash counterplay")
check(contains(addon.DUNGEON_BY_INSTANCEID[3039].overview, "Shaman"), "Krol'dok overview provides specific trash counterplay")
for _, dungeon in ipairs(addon.DUNGEONS) do
    check(type(dungeon.difficultyIDs) == "table" and #dungeon.difficultyIDs == 1,
        "shipped entry restricts sourced advice to one difficulty")
    if dungeon.type == "raid" then
        check(dungeon.difficultyIDs[1] ~= 1, "shipped raid names the difficulty its events were observed on")
    else
        check(dungeon.type == "dungeon" and dungeon.difficultyIDs[1] == 1,
            "shipped dungeon explicitly restricts sourced advice to Normal difficulty")
    end
end
check(hall.uiMapID == nil and hall.areas == nil and next(addon.DUNGEON_BY_UIMAPID) == nil,
    "no guessed Hall city-map or subzone fallback is shipped")
check(ragefire.uiMapID == nil and ragefire.areas == nil,
    "no guessed Ragefire city-map or subzone fallback is shipped")
check(stockade.uiMapID == nil and stockade.areas == nil,
    "no guessed Stockade city-map or subzone fallback is shipped")
check(contains(hall.bosses[2].tip, "Provisional"), "unverified guide-name association stays visible")
check(next(addon.SUBZONE_LOCALE_BY_AREA_ID or {}) == nil,
    "scaffold does not import Retail subzone aliases")

local function emit(event, ...)
    -- Snapshot because production event handlers may allocate frames.
    local count = #frames
    for i = 1, count do
        local frame = frames[i]
        if frame.events[event] and frame.scripts.OnEvent then
            frame.scripts.OnEvent(frame, event, ...)
        end
    end
end
emit("ADDON_LOADED", "OtherAddon")
check(KwikTipDB == nil, "unrelated addon event does not initialize SavedVariables")
emit("ADDON_LOADED", ADDON_NAME)
check(type(KwikTipDB) == "table" and type(KwikTipDB.encounterLog) == "table",
    "actual ADDON_LOADED initializes settings and logs")
KwikTipDB.width, KwikTipDB.alpha, KwikTipDB.fontSize = 337, 0.66, nil
emit("ADDON_LOADED", ADDON_NAME)
check(KwikTipDB.width == 337 and KwikTipDB.alpha == 0.66 and KwikTipDB.fontSize == 11,
    "production settings initialization preserves preferences and seeds missing defaults")
emit("PLAYER_LOGIN")
check(addon.HUD ~= nil, "actual PLAYER_LOGIN initializes HUD")
check(not addon.HUD:IsShown(), "HUD hidden outside an instance after login")
check(not addon.HUD:IsMouseEnabled(), "normal HUD leaves mouse input to the game")
check(addon.MinimapBtn ~= nil, "actual PLAYER_LOGIN creates minimap button")
addon:ToggleConfig()
check(addon.Config and addon.Config:IsShown(), "actual lazy settings window opens")
addon:ToggleConfig()
check(not addon.Config:IsShown(), "settings window closes")

local assetTextures = 0
for _, path in ipairs(textures) do
    if path:find("Interface\\AddOns\\", 1, true) then
        check(path:find("Interface\\AddOns\\KwikTip_Forever\\", 1, true) == 1,
            "addon texture points into Forever package: " .. path)
        local relative = path:sub(#("Interface\\AddOns\\KwikTip_Forever\\") + 1):gsub("\\", "/")
        local asset = io.open(packageDir .. "/" .. relative, "rb")
        check(asset ~= nil, "referenced texture is packaged: " .. relative)
        if asset then asset:close() end
        assetTextures = assetTextures + 1
    end
end
check(assetTextures >= 3, "minimap/settings create all three packaged asset references")

-- Exercise every shipped encounter through the actual event path. This verifies
-- data-to-runtime wiring with simulated client events, never an in-game pass.
for _, shippedDungeon in ipairs(addon.DUNGEONS) do
    check(addon.DUNGEON_BY_INSTANCEID[shippedDungeon.instanceID] == shippedDungeon,
        "shipped dungeon has a working instance index")
    -- Each entry is exercised in its own instance type and on its own difficulty:
    -- party and Normal for a dungeon, raid and the observed difficulty for a raid.
    local ownType = shippedDungeon.type == "raid" and "raid" or "party"
    local ownMode = shippedDungeon.difficultyIDs[1]
    state.inInstance, state.instanceType, state.difficultyID = true, ownType, ownMode
    state.instanceID, state.mapID = shippedDungeon.instanceID, shippedDungeon.uiMapID
    state.instanceName, state.subzone = "Localized shipped dungeon", ""
    emit("PLAYER_ENTERING_WORLD")
    for _, shippedBoss in ipairs(shippedDungeon.bosses or {}) do
        emit("ENCOUNTER_START", shippedBoss.encounterID, "Localized shipped boss", ownMode, 5)
        check(addon.bossActive and addon._activeBossEntry.boss == shippedBoss,
            "shipped encounter resolves through its production index")
        check(contains(addon._lastContent, shippedBoss.tip),
            "shipped encounter renders its authored tip")
        emit("ENCOUNTER_END", shippedBoss.encounterID, "Localized shipped boss", ownMode, 5, 0)
    end

    for _, shippedBoss in ipairs(shippedDungeon.bosses or {}) do
        state.instanceID, state.mapID = 990001, nil
        state.instanceName = "Unrelated synthetic party instance"
        emit("PLAYER_ENTERING_WORLD")
        emit("ENCOUNTER_START", shippedBoss.encounterID, "Wrong-instance shipped boss", ownMode, 5)
        check(not addon.bossActive and addon._activeBossEntry == nil
            and addon._lastContent == "" and not addon.HUD:IsShown(),
            "each shipped encounter fails closed in an unrelated instance")

        for _, otherDungeon in ipairs(addon.DUNGEONS) do
            if otherDungeon ~= shippedDungeon then
                state.instanceID, state.mapID = otherDungeon.instanceID, otherDungeon.uiMapID
                state.instanceType = otherDungeon.type == "raid" and "raid" or "party"
                state.difficultyID = otherDungeon.difficultyIDs[1]
                state.instanceName = "Localized other shipped dungeon"
                emit("PLAYER_ENTERING_WORLD")
                emit("ENCOUNTER_START", shippedBoss.encounterID, "Cross-dungeon shipped boss", state.difficultyID, 5)
                check(not addon.bossActive and addon._activeBossEntry == nil
                    and addon._lastContent == "" and not addon.HUD:IsShown(),
                    "each shipped encounter is rejected in every other shipped dungeon")
            end
        end
    end

    state.instanceID, state.mapID = shippedDungeon.instanceID, shippedDungeon.uiMapID
    state.instanceType, state.difficultyID = ownType, ownMode
    state.instanceName = "Localized current shipped dungeon"
    emit("PLAYER_ENTERING_WORLD")
    local ownBoss = shippedDungeon.bosses[1]
    for _, foreignDungeon in ipairs(addon.DUNGEONS) do
        if foreignDungeon ~= shippedDungeon then
            emit("ENCOUNTER_START", ownBoss.encounterID, "Legitimate current encounter", ownMode, 5)
            emit("ENCOUNTER_START", foreignDungeon.bosses[1].encounterID, "Rejected foreign encounter", ownMode, 5)
            check(addon.bossActive and addon._activeBossEntry.boss == ownBoss
                and contains(addon._lastContent, "Legitimate current encounter")
                and not contains(addon._lastContent, "Rejected foreign encounter"),
                "a foreign dungeon event cannot replace the current dungeon's active boss tip")
            emit("ENCOUNTER_END", ownBoss.encounterID, "Legitimate current encounter", ownMode, 5, 0)
        end
    end

    -- Normal-only guide text stays hidden in alternate/unknown modes rather
    -- than silently promising identical mechanics outside its sourced mode.
    KwikTipDB.showInDungeon = true
    for _, unsupportedDifficulty in ipairs({ 201, 214 }) do
        state.instanceID, state.mapID, state.difficultyID = shippedDungeon.instanceID, nil, unsupportedDifficulty
        emit("PLAYER_ENTERING_WORLD")
        check(addon._lastContent == "" and not addon.HUD:IsShown(),
            "alternate difficulty " .. unsupportedDifficulty .. " cannot activate shipped dungeon content")
        for _, shippedBoss in ipairs(shippedDungeon.bosses) do
            emit("ENCOUNTER_START", shippedBoss.encounterID, "Unsupported alternate-mode boss", unsupportedDifficulty, 5)
            check(not addon.bossActive and addon._activeBossEntry == nil
                and addon._lastContent == "" and not addon.HUD:IsShown(),
                "each shipped boss fails closed in unsupported alternate difficulty " .. unsupportedDifficulty)
        end
    end
    for _, unknownDifficulty in ipairs({ "nil", "zero" }) do
        state.difficultyID = unknownDifficulty == "zero" and 0 or nil
        emit("PLAYER_ENTERING_WORLD")
        check(addon._lastContent == "" and not addon.HUD:IsShown(),
            "unknown or zero difficulty cannot activate shipped dungeon content")
        emit("ENCOUNTER_START", ownBoss.encounterID, "Unknown-difficulty boss", state.difficultyID, 5)
        check(not addon.bossActive and addon._activeBossEntry == nil
            and addon._lastContent == "" and not addon.HUD:IsShown(),
            "known encounter with unknown or zero difficulty fails closed")
    end
    KwikTipDB.showInDungeon = false
    state.difficultyID = ownMode
    emit("PLAYER_ENTERING_WORLD")
    emit("ENCOUNTER_START", ownBoss.encounterID, "Normal-mode recovery boss", ownMode, 5)
    check(addon.bossActive and contains(addon._lastContent, ownBoss.tip),
        "returning to Normal difficulty restores the sourced encounter tip")
    emit("ENCOUNTER_END", ownBoss.encounterID, "Normal-mode recovery boss", ownMode, 5, 0)

    -- The event mode is a separate client signal. A Normal instance cannot
    -- make an alternate/unknown encounter mode safe by implication, and a
    -- rejected event must not retain the previous fight's lock or text.
    for _, eventModeCase in ipairs({ "alternate", "alternate214", "nil", "zero" }) do
        local eventMode = eventModeCase == "alternate" and 201
            or eventModeCase == "alternate214" and 214
            or eventModeCase == "zero" and 0 or nil
        for _, showOverview in ipairs({ false, true }) do
            KwikTipDB.showInDungeon = showOverview
            state.difficultyID = ownMode
            emit("PLAYER_ENTERING_WORLD")
            emit("ENCOUNTER_START", ownBoss.encounterID, "Valid Normal fight before contradictory event", ownMode, 5)
            check(addon.bossActive and addon._activeBossEntry.boss == ownBoss,
                "Normal instance and matching Normal event establish a valid fight")
            emit("ENCOUNTER_START", ownBoss.encounterID, "Contradictory event mode", eventMode, 5)
            check(not addon.bossActive and addon._activeBossEntry == nil
                and addon._activeEncounterID == nil,
                "alternate or unknown event mode clears the old Normal fight lock")
            if showOverview then
                check(contains(addon._lastContent, shippedDungeon.overview)
                    and not contains(addon._lastContent, "Valid Normal fight before contradictory event"),
                    "rejected event mode restores the opted-in overview instead of stale fight text")
            else
                check(addon._lastContent == "" and not addon.HUD:IsShown(),
                    "rejected event mode clears fight text and hides HUD when overview is off")
            end
            emit("ENCOUNTER_START", ownBoss.encounterID, "Recovered matching Normal event", ownMode, 5)
            check(addon.bossActive and addon._activeBossEntry.boss == ownBoss
                and contains(addon._lastContent, "Recovered matching Normal event"),
                "a matching Normal event recovers after the rejected event mode")
            emit("ENCOUNTER_END", ownBoss.encounterID, "Recovered matching Normal event", ownMode, 5, 0)
        end
    end
    KwikTipDB.showInDungeon = false
end
-- Later sections assume a party instance on Normal unless they say otherwise.
state.instanceType, state.difficultyID = "party", 1

-- The Hall overview is an explicit instance-wide option, not inferred area or
-- target coverage. These are simulated client routes, not observed game IDs.
check(type(hall.overview) == "string" and hall.overview ~= "",
    "Hall ships a nonempty optional instance overview")
state.inInstance, state.instanceType = true, "party"
state.instanceID, state.mapID = 3065, nil
state.instanceName, state.subzone = "Localized Hall overview test", ""
check(KwikTipDB.showInDungeon == false, "instance-wide overview remains off by default")
emit("PLAYER_ENTERING_WORLD")
check(addon._lastContent == "" and not addon.HUD:IsShown(),
    "Hall entry is quiet with the default overview setting")
KwikTipDB.showInDungeon = true
emit("ZONE_CHANGED")
check(contains(addon._lastContent, hall.overview) and addon.HUD:IsShown(),
    "opted-in overview renders for Hall instance even without a UI map")
check(contains(addon._lastContent, state.instanceName),
    "overview header uses localized client instance name")
KwikTipDB.notes["3065"] = "HALL_OVERVIEW_PERSONAL_NOTE"
emit("ZONE_CHANGED")
check(contains(addon._lastContent, hall.overview)
    and contains(addon._lastContent, "HALL_OVERVIEW_PERSONAL_NOTE"),
    "overview includes the player's saved instance note")
emit("ZONE_CHANGED")
local _, personalNoteCount = addon._lastContent:gsub("HALL_OVERVIEW_PERSONAL_NOTE", "")
check(personalNoteCount == 1 and KwikTipDB.notes["3065"] == "HALL_OVERVIEW_PERSONAL_NOTE",
    "overview refresh preserves the saved note and displays it once")
KwikTipDB.persistentHide = true
addon:UpdateVisibility()
check(not addon.HUD:IsShown(), "Disable Tips hides the opted-in Hall overview")
KwikTipDB.persistentHide = false
addon:UpdateVisibility()
check(addon.HUD:IsShown(), "reenabling tips restores an eligible Hall overview")

addon:ShowPreview()
check(addon.previewActive and contains(addon._lastContent, addon.L.DEMO_DUNGEON)
    and not contains(addon._lastContent, hall.overview),
    "settings preview takes priority over the Hall overview")
emit("ZONE_CHANGED")
check(contains(addon._lastContent, addon.L.DEMO_DUNGEON),
    "overview updates do not overwrite an active settings preview")
addon:ClearPreview()
check(not addon.previewActive and contains(addon._lastContent, hall.overview),
    "clearing the settings preview restores the opted-in overview")

local hallFirstBoss, hallSecondBoss = hall.bosses[1], hall.bosses[2]
emit("ENCOUNTER_START", hallFirstBoss.encounterID, "Known Hall boss priority test", 1, 5)
check(addon.bossActive and contains(addon._lastContent, hallFirstBoss.tip)
    and not contains(addon._lastContent, hall.overview),
    "actual known Hall boss tip takes priority over the overview")
emit("ZONE_CHANGED")
check(contains(addon._lastContent, hallFirstBoss.tip)
    and not contains(addon._lastContent, hall.overview),
    "overview updates preserve the active Hall fight tip")
emit("ENCOUNTER_END", hallFirstBoss.encounterID, "Known Hall boss priority test", 1, 5, 1)
check(not addon.bossActive and contains(addon._lastContent, hall.overview)
    and not contains(addon._lastContent, hallSecondBoss.tip),
    "successful Hall boss completion restores overview without guessing the next boss")
KwikTipDB.showInDungeon = false
emit("ENCOUNTER_START", hallFirstBoss.encounterID, "Hall quiet success", 1, 5)
emit("ENCOUNTER_END", hallFirstBoss.encounterID, "Hall quiet success", 1, 5, 1)
check(not addon.bossActive and addon._lastContent == "" and not addon.HUD:IsShown(),
    "successful Hall boss completion is quiet with overview disabled")
KwikTipDB.showInDungeon = true

emit("ENCOUNTER_START", hallFirstBoss.encounterID, "Hall before mode transition", 1, 5)
state.difficultyID = 201
emit("ENCOUNTER_END", hallFirstBoss.encounterID, "Hall before mode transition", 1, 5, 1)
check(not addon.bossActive and addon._lastContent == "" and not addon.HUD:IsShown(),
    "encounter end after an unsupported mode transition cannot leak a next-boss preview")
state.difficultyID = 1
emit("PLAYER_ENTERING_WORLD")

emit("ENCOUNTER_START", hallFirstBoss.encounterID, "Known Hall boss before unrelated event", 1, 5)
emit("ENCOUNTER_START", 993001, "Unrelated synthetic encounter", 1, 5)
check(not addon.bossActive and addon._activeBossEntry == nil,
    "an unrelated encounter arriving during a known Hall fight clears the stale boss lock")
check(not contains(addon._lastContent, "Known Hall boss before unrelated event")
    and contains(addon._lastContent, hall.overview),
    "an unrelated encounter replaces the stale Hall boss content with the opted-in overview")
KwikTipDB.showInDungeon = false
emit("ENCOUNTER_START", hallFirstBoss.encounterID, "Known Hall boss before unknown event", 1, 5)
check(addon.bossActive and contains(addon._lastContent, hallFirstBoss.tip),
    "disabling the overview preserves normal known encounter tips")
emit("ENCOUNTER_START", 993002, "Another unrelated synthetic encounter", 1, 5)
check(not addon.bossActive and addon._activeBossEntry == nil
    and addon._lastContent == "" and not addon.HUD:IsShown(),
    "unknown encounter clears stale boss content and hides HUD when overview is off")
KwikTipDB.showInDungeon = true
emit("PLAYER_ENTERING_WORLD")

-- A city/map/subzone/target name cannot replace the verified instance identity.
-- Target API traps make accidental name/GUID-based fallback fail loudly.
local previousUnitName, previousUnitGUID = UnitName, UnitGUID
UnitName = function() error("Hall overview must not inspect a target name") end
UnitGUID = function() error("Hall overview must not inspect a target GUID") end
state.inInstance, state.instanceType, state.instanceID = false, "none", 0
state.instanceName, state.subzone, state.mapID = "The Hall of Thanes", "The Hall of Thanes", 3065
emit("PLAYER_ENTERING_WORLD")
check(addon._lastContent == "" and not addon.HUD:IsShown(),
    "Hall-like city map and names do not activate the overview outside an instance")
state.inInstance, state.instanceType, state.instanceID = true, "party", 993003
emit("PLAYER_ENTERING_WORLD")
check(addon._lastContent == "" and not addon.HUD:IsShown(),
    "Hall-like map/subzone names do not activate overview in an unrelated party instance")
state.instanceID, state.mapID = nil, 3065
emit("PLAYER_ENTERING_WORLD")
check(addon._lastContent == "" and not addon.HUD:IsShown(),
    "missing instance identity fails closed even when map/name resembles Hall")
emit("ENCOUNTER_START", hallFirstBoss.encounterID, "Hall boss without instance identity", 1, 5)
check(not addon.bossActive and not addon.HUD:IsShown(),
    "known Hall encounter without its verified instance identity fails closed")
state.instanceID, state.mapID, state.instanceType = 3065, nil, "raid"
emit("PLAYER_ENTERING_WORLD")
check(addon._lastContent == "" and not addon.HUD:IsShown(),
    "raid mode cannot activate the Hall overview")
emit("ENCOUNTER_START", hallFirstBoss.encounterID, "Hall boss in unsupported raid", 1, 5)
check(not addon.bossActive and not addon.HUD:IsShown(),
    "known Hall encounter in unsupported raid mode fails closed")
state.instanceType = "party"
emit("PLAYER_ENTERING_WORLD")
check(contains(addon._lastContent, hall.overview),
    "verified Hall party instance restores overview without a UI map or target fallback")
UnitName, UnitGUID = previousUnitName, previousUnitGUID
KwikTipDB.notes["3065"] = nil
KwikTipDB.showInDungeon = false
state.inInstance, state.instanceType, state.instanceID, state.mapID = false, "none", 0, nil
emit("PLAYER_ENTERING_WORLD")

local function checkUnorderedClassicDungeon(dungeon, label, noteText)
    state.difficultyID = 1 -- helper is independent of previous negative-mode fixture
    local noteKey = tostring(dungeon.instanceID)
    -- A Classic encounter roster is not an asserted player route. After a kill, the
    -- alpha returns to the user's overview choice instead of predicting a boss.
    check(dungeon.previewNextBoss == false, label .. " explicitly disables route-order boss previews")
    check(type(dungeon.overview) == "string" and dungeon.overview ~= "",
        label .. " ships a nonempty optional instance overview")
    state.inInstance, state.instanceType = true, "party"
    state.instanceID, state.mapID = dungeon.instanceID, nil
    state.instanceName, state.subzone = "Localized " .. label .. " alpha test", ""
    check(KwikTipDB.showInDungeon == false, label .. " overview is quiet by default")
    emit("PLAYER_ENTERING_WORLD")
    check(addon._lastContent == "" and not addon.HUD:IsShown(),
        label .. " entry remains hidden without an opted-in overview")
    for _, boss in ipairs(dungeon.bosses) do
        emit("ENCOUNTER_START", boss.encounterID, "Localized " .. label .. " boss", 1, 5)
        check(addon.bossActive and contains(addon._lastContent, boss.tip),
            label .. " encounter tips still activate with overview disabled")
        emit("ENCOUNTER_END", boss.encounterID, "Localized " .. label .. " boss", 1, 5, 1)
        check(not addon.bossActive and addon._activeBossEntry == nil
            and addon._lastContent == "" and not addon.HUD:IsShown(),
            "each " .. label .. " kill clears the fight without guessing a next boss")
    end
    KwikTipDB.showInDungeon = true
    emit("ZONE_CHANGED")
    check(contains(addon._lastContent, dungeon.overview) and addon.HUD:IsShown(),
        label .. " overview renders only after the existing setting is enabled")
    check(contains(addon._lastContent, state.instanceName),
        label .. " overview uses the localized instance header")
    KwikTipDB.notes[noteKey] = noteText
    emit("ZONE_CHANGED")
    check(contains(addon._lastContent, noteText)
        and KwikTipDB.notes[noteKey] == noteText,
        label .. " overview preserves and displays the player's own note")
    emit("ENCOUNTER_START", dungeon.bosses[1].encounterID, label .. " fight overrides overview", 1, 5)
    check(addon.bossActive and contains(addon._lastContent, dungeon.bosses[1].tip)
        and not contains(addon._lastContent, dungeon.overview),
        label .. " boss tip takes priority over the opted-in overview")
    emit("ENCOUNTER_END", dungeon.bosses[1].encounterID, label .. " fight overrides overview", 1, 5, 1)
    check(not addon.bossActive and addon._activeBossEntry == nil
        and contains(addon._lastContent, dungeon.overview)
        and contains(addon._lastContent, noteText),
        label .. " kill returns to overview and personal note instead of a route prediction")
    state.instanceType = "raid"
    emit("PLAYER_ENTERING_WORLD")
    check(addon._lastContent == "" and not addon.HUD:IsShown(),
        label .. " overview fails closed in unsupported raid mode")
    state.instanceType, state.instanceID, state.mapID = "party", nil, dungeon.instanceID
    state.instanceName, state.subzone = dungeon.name, dungeon.name
    emit("PLAYER_ENTERING_WORLD")
    check(addon._lastContent == "" and not addon.HUD:IsShown(),
        label .. " map and names cannot substitute for its verified instance identity")
    KwikTipDB.notes[noteKey] = nil
    KwikTipDB.showInDungeon = false
    state.inInstance, state.instanceType, state.instanceID, state.mapID = false, "none", 0, nil
    emit("PLAYER_ENTERING_WORLD")
end
checkUnorderedClassicDungeon(ragefire, "Ragefire", "RAGEFIRE_ALPHA_PERSONAL_NOTE")
checkUnorderedClassicDungeon(stockade, "Stockade", "STOCKADE_ALPHA_PERSONAL_NOTE")
checkUnorderedClassicDungeon(ruins, "Ruins", "RUINS_ALPHA_PERSONAL_NOTE")

checkUnorderedClassicDungeon(excavation, "Excavation", "EXCAVATION_ALPHA_PERSONAL_NOTE")
state.inInstance, state.instanceType, state.instanceID = true, "party", 2998
state.difficultyID = 201
emit("PLAYER_ENTERING_WORLD")
emit("ENCOUNTER_START", 3480, "Saltspine", 201, 5)
check(not addon.bossActive and not addon.HUD:IsShown(), "Excavation alternate mode is unsupported")

checkUnorderedClassicDungeon(dalaran, "Dalaran", "DALARAN_ALPHA_PERSONAL_NOTE")
state.inInstance, state.instanceType, state.instanceID = true, "party", 2959
state.difficultyID = 1
emit("PLAYER_ENTERING_WORLD")
for _, id in ipairs({3312}) do
    emit("ENCOUNTER_START", id, "Arcanic Enigma", 1, 5)
    check(not addon.bossActive and not addon.HUD:IsShown(), "unmatched Dalaran ID stays quiet")
end
state.difficultyID = 201
emit("PLAYER_ENTERING_WORLD")
emit("ENCOUNTER_START", 3298, "Arcane Anomaly", 201, 5)
check(not addon.bossActive and not addon.HUD:IsShown(), "Dalaran alternate mode excluded")
state.instanceID, state.difficultyID = 2980, 1
emit("PLAYER_ENTERING_WORLD")
emit("ENCOUNTER_START", 3298, "Arcane Anomaly", 1, 5)
check(not addon.bossActive and not addon.HUD:IsShown(), "city map cannot activate dungeon advice")

checkUnorderedClassicDungeon(deadmines, "Deadmines", "DEADMINES_NOTE")
checkUnorderedClassicDungeon(caverns, "Caverns", "CAVERNS_NOTE")
for _, dungeon in ipairs({deadmines,caverns}) do
    state.inInstance, state.instanceType, state.instanceID = true, "party", dungeon.instanceID
    for _, mode in ipairs({201,213}) do
        state.difficultyID = mode
        emit("PLAYER_ENTERING_WORLD")
        emit("ENCOUNTER_START", dungeon.bosses[1].encounterID, "Known boss", mode, 5)
        check(not addon.bossActive and not addon.HUD:IsShown(), "Classic alternate mode excluded")
    end
end
state.instanceID, state.difficultyID = 43,1
emit("PLAYER_ENTERING_WORLD")
emit("ENCOUNTER_START", 999876, "Deviate Faerie Dragon", 1, 5)
check(not addon.bossActive and not addon.HUD:IsShown(), "unmatched rare name cannot activate tip")

for _, id in ipairs({33,48,90,47,70,230,289,209,349,189,429,329,109,129}) do
    checkUnorderedClassicDungeon(addon.DUNGEON_BY_INSTANCEID[id], "Batch2_" .. id, "BATCH2_NOTE_" .. id)
    state.inInstance, state.instanceType, state.instanceID = true, "party", id
    for _, mode in ipairs({184,198,201,207,215}) do
        state.difficultyID = mode
        emit("PLAYER_ENTERING_WORLD")
        emit("ENCOUNTER_START", addon.DUNGEON_BY_INSTANCEID[id].bosses[1].encounterID, "Known boss", mode, 5)
        check(not addon.bossActive and not addon.HUD:IsShown(), "Batch2 alternate modes excluded")
    end
end
state.instanceID, state.difficultyID = 189,1
emit("PLAYER_ENTERING_WORLD")
for _, name in ipairs({"Scarlet Commander Mograine", "Azshir the Sleepless"}) do
    emit("ENCOUNTER_START", 999876, name, 1, 5)
    check(not addon.bossActive and not addon.HUD:IsShown(), "Scarlet unmatched names cannot activate tips")
end
state.instanceID, state.difficultyID = 109,1
emit("PLAYER_ENTERING_WORLD")
for _, id in ipairs({486,487,488,489,490,491,492,493,2814,2952,2953,2954,2955,2956,2957,2958,2959}) do
    emit("ENCOUNTER_START", id, "Known Temple boss", 1, 5)
    check(not addon.bossActive and not addon.HUD:IsShown(), "Temple alternate and raid identities cannot activate normal tips")
end
state.instanceID, state.difficultyID = 48,1
emit("PLAYER_ENTERING_WORLD")
emit("ENCOUNTER_START", 2914, "Gelihast", 1, 5)
check(addon.bossActive and contains(addon._lastContent, "Net"), "Geilhast event displays the sourced Net tip")
emit("ENCOUNTER_END", 2914, "Geilhast", 1, 5, 1)

-- Paired Zul'Farrak events can overlap; either can end first.
state.inInstance, state.instanceType, state.instanceID = true, "party", 209
state.difficultyID, state.mapID, state.subzone = 1, nil, ""
KwikTipDB.showInDungeon = false
for _, ends in ipairs({ {598, 599}, {599, 598} }) do
    emit("PLAYER_ENTERING_WORLD")
    emit("ENCOUNTER_START", 598, "Pyramid pair A", 1, 5)
    emit("ENCOUNTER_START", 599, "Pyramid pair B", 1, 5)
    emit("ENCOUNTER_END", ends[1], "First pair end", 1, 5, 1)
    check(addon.bossActive and addon.HUD:IsShown(),
        "ending either overlapping paired encounter preserves the other tip")
    emit("ENCOUNTER_END", ends[2], "Second pair end", 1, 5, 1)
    check(not addon.bossActive and not addon.HUD:IsShown(),
        "ending the final paired encounter clears the HUD")
end

-- Reverse start order, duplicate starts, mismatched ends and wipe cleanup.
for _, starts in ipairs({ {598, 599}, {599, 598} }) do
    emit("PLAYER_ENTERING_WORLD")
    emit("ENCOUNTER_START", starts[1], "Pair first", 1, 5)
    emit("ENCOUNTER_START", starts[2], "Pair second", 1, 5)
    emit("ENCOUNTER_START", starts[2], "Pair duplicate", 1, 5)
    emit("ENCOUNTER_END", 987654, "Unrelated end", 1, 5, 0)
    check(addon.bossActive and addon.HUD:IsShown(), "unrelated end cannot clear pair")
    emit("ENCOUNTER_END", starts[2], "Pair wipe first", 1, 5, 0)
    check(addon.bossActive and addon._activeEncounterID == starts[1]
        and contains(addon._lastContent, "fear"), "wipe of displayed pair member restores remaining member")
    emit("ENCOUNTER_END", starts[2], "Duplicate end", 1, 5, 0)
    check(addon.bossActive, "duplicate end cannot clear remaining pair member")
    emit("ENCOUNTER_END", starts[1], "Pair wipe last", 1, 5, 0)
    check(not addon.bossActive and not addon.HUD:IsShown(), "final pair wipe clears HUD")
end

emit("PLAYER_ENTERING_WORLD")
emit("ENCOUNTER_START", 598, "Pair before unknown", 1, 5)
emit("ENCOUNTER_START", 599, "Pair before unknown", 1, 5)
emit("ENCOUNTER_START", 987655, "Unknown encounter", 1, 5)
check(not addon.bossActive, "unknown start invalidates pair")
emit("ENCOUNTER_END", 598, "Stale pair end", 1, 5, 1)
check(not addon.bossActive, "stale pair end does not revive pair after unknown")
emit("ENCOUNTER_END", 987655, "Unknown encounter", 1, 5, 0)

emit("PLAYER_ENTERING_WORLD")
emit("ENCOUNTER_START", 598, "Pair before mode change", 1, 5)
emit("ENCOUNTER_START", 599, "Pair before mode change", 1, 5)
state.difficultyID = 201
emit("ENCOUNTER_END", 598, "End after mode changed", 1, 5, 0)
check(not addon.bossActive and not addon.HUD:IsShown(), "end after mode change clears pair immediately")
state.difficultyID = 1
emit("PLAYER_ENTERING_WORLD")
emit("ENCOUNTER_START", 598, "Pair before zone exit", 1, 5)
emit("ENCOUNTER_START", 599, "Pair before zone exit", 1, 5)
state.instanceID = 389
emit("ZONE_CHANGED_NEW_AREA")
check(not addon.bossActive, "zone exit clears pair")
state.instanceID = 209
emit("PLAYER_ENTERING_WORLD")
emit("ENCOUNTER_START", 598, "New solo pull", 1, 5)
emit("ENCOUNTER_END", 598, "Solo pull end", 1, 5, 1)
check(not addon.bossActive, "zone exit removed old pair members before solo pull")

-- Real excluded Ruins IDs must never borrow a similar guide/name entry.
state.inInstance, state.instanceType, state.instanceID = true, "party", 2999
state.difficultyID, state.mapID, state.subzone = 1, nil, ""
for _, showOverview in ipairs({ false, true }) do
    KwikTipDB.showInDungeon = showOverview
    emit("PLAYER_ENTERING_WORLD")
    for _, excludedID in ipairs({ 3408 }) do
        emit("ENCOUNTER_START", excludedID, "The Baron", 1, 5)
        check(not addon.bossActive and addon._activeBossEntry == nil,
            "excluded Ruins IDs cannot activate guide-name fallback")
        if showOverview then
            check(contains(addon._lastContent, ruins.overview), "excluded Ruins fight leaves overview only")
        else
            check(addon._lastContent == "" and not addon.HUD:IsShown(), "excluded Ruins fight stays quiet")
        end
    end
end
KwikTipDB.showInDungeon = false
state.difficultyID = 201
emit("PLAYER_ENTERING_WORLD")
emit("ENCOUNTER_START", 3353, "Witherfang", 201, 5)
check(not addon.bossActive and not addon.HUD:IsShown(), "Ruins alternate mode is unsupported")
state.difficultyID = 1
emit("PLAYER_ENTERING_WORLD")
emit("ENCOUNTER_START", 3353, "Witherfang", 1, 5)
emit("ENCOUNTER_END", 3353, "Witherfang", 1, 5, 0)
check(not addon.bossActive and not addon.HUD:IsShown(), "Ruins wipe clears active tip without route guess")

-- This high encounter ID is a synthetic negative fixture, not a guessed rare
-- ID. A familiar rare name cannot create automatic coverage absent raw IDs.
state.inInstance, state.instanceType, state.instanceID = true, "party", 34
state.difficultyID, state.mapID, state.subzone = 1, nil, ""
state.instanceName = "Localized Stockade rare exclusion test"
for _, showOverview in ipairs({ false, true }) do
    KwikTipDB.showInDungeon = showOverview
    emit("PLAYER_ENTERING_WORLD")
    emit("ENCOUNTER_START", 994001, "Bruegal Ironknuckle", 1, 5)
    check(not addon.bossActive and addon._activeBossEntry == nil,
        "unregistered synthetic encounter named Bruegal does not activate a Stockade boss tip")
    if showOverview then
        check(contains(addon._lastContent, stockade.overview),
            "an unregistered rare name preserves only the opted-in Stockade overview")
    else
        check(addon._lastContent == "" and not addon.HUD:IsShown(),
            "an unregistered rare name leaves the default Stockade HUD hidden")
    end
end
KwikTipDB.showInDungeon = false
state.inInstance, state.instanceType, state.instanceID, state.mapID = false, "none", 0, nil
emit("PLAYER_ENTERING_WORLD")

-- Lower Blackrock Spire shares map 229 with Upper; never infer a current wing.
local lower = addon.DUNGEON_BY_INSTANCEID[229]
check(lower ~= nil and #lower.bosses == 15, "Blackrock Spire includes fifteen positive event identities")
check(lower.bosses[15].encounterID == 3761, "Mor Grayhoof is appended so existing numbering holds")
for i, id in ipairs({267,268,269,270,271,272,274,273,275}) do
    check(lower.bosses[i].encounterID == id, "Lower encounter matches positive 70888 row")
    check(#lower.bosses[i].tip > 20, "Lower Spire provides an actionable tip")
end
check(lower.bosses[7].name == "Halycon", "preserve exact client spelling rather than guessing an alias")
check(lower.uiMapID == nil and lower.areas == nil, "Lower has no guessed wing or NPC routing")
checkUnorderedClassicDungeon(lower, "Lower Blackrock Spire", "LOWER_SPIRE_NOTE")
state.inInstance, state.instanceType, state.instanceID = true, "party", 229
state.difficultyID, state.mapID, state.subzone = 1, nil, ""
for _, showOverview in ipairs({ false, true }) do
    KwikTipDB.showInDungeon = showOverview
    emit("PLAYER_ENTERING_WORLD")
    for _, excluded in ipairs({994201}) do
        check(addon.BOSS_BY_ENCOUNTERID[excluded] == nil, "Synthetic rare ID is not admitted")
        emit("ENCOUNTER_START", 267, "Omokk before unsupported fight", 1, 10)
        emit("ENCOUNTER_START", excluded, "Highlord Omokk", 1, 10)
        check(not addon.bossActive and addon._activeBossEntry == nil, "Upper/rare event clears stale Lower tip despite familiar name")
        check(showOverview and contains(addon._lastContent, lower.overview)
            or not showOverview and addon._lastContent == "" and not addon.HUD:IsShown(),
            "unsupported shared-map event preserves only the shared overview")
    end
end
KwikTipDB.showInDungeon = false
for _, boss in ipairs(lower.bosses) do
    for _, mode in ipairs({201,207}) do
        state.instanceID, state.difficultyID = 229, mode
        emit("PLAYER_ENTERING_WORLD")
        emit("ENCOUNTER_START", boss.encounterID, boss.name, mode, 10)
        check(not addon.bossActive and not addon.HUD:IsShown(), "Lower alternate modes stay disabled")
    end
    state.instanceID, state.difficultyID = 230, 1
    emit("PLAYER_ENTERING_WORLD")
    emit("ENCOUNTER_START", boss.encounterID, boss.name, 1, 10)
    check(not addon.bossActive and not addon.HUD:IsShown(), "Lower events cannot leak into Blackrock Depths")
    state.instanceID = 229
    emit("PLAYER_ENTERING_WORLD")
    emit("ENCOUNTER_START", boss.encounterID, "Localized Lower encounter", 1, 10)
    check(addon.bossActive and contains(addon._lastContent, boss.tip), "normal ten-player event keeps provisional tip")
    check(contains(addon._lastContent, "Localized Lower encounter"), "Lower header uses localized event name")
    emit("ENCOUNTER_END", boss.encounterID, boss.name, 1, 10, 0)
    check(not addon.bossActive and not addon.HUD:IsShown(), "Lower wipe clears tip without predicting route")
end
state.inInstance, state.instanceType, state.instanceID = false, "none", 0
emit("PLAYER_ENTERING_WORLD")

-- New tips take the normal event path; preparation does not invent triggers.
do
    for _, row in ipairs({{3001, 3499, "Ravasaur Hunters", "crowd control"},
        {289, 3055, "Kormok", "Bone Shield"}, {289, 2805, "Kirtonos", "knockback"}}) do
        state.inInstance, state.instanceType = true, "party"
        state.instanceID, state.difficultyID = row[1], 1
        KwikTipDB.showInDungeon = false
        emit("PLAYER_ENTERING_WORLD")
        emit("ENCOUNTER_START", row[2], row[3], 1, 5)
        check(addon.bossActive and contains(addon._lastContent, row[4]), row[3] .. " has encounter-specific advice")
        emit("ENCOUNTER_END", row[2], row[3], 1, 5, 1)
        check(not addon.bossActive and not addon.HUD:IsShown(), row[3] .. " returns to quiet HUD")
    end
    KwikTipDB.showInDungeon = true
    for _, row in ipairs({{289, "Brazier of Beckoning"}, {289, "Blood of Innocents"},
        {2970, "At Marrow"}, {3039, "bridge Centurions"}}) do
        state.instanceID = row[1]
        emit("PLAYER_ENTERING_WORLD")
        check(contains(addon._lastContent, row[2]), "pre-pull preparation shows " .. row[2])
    end
    KwikTipDB.showInDungeon = false
    state.inInstance, state.instanceType, state.instanceID = false, "none", 0
    emit("PLAYER_ENTERING_WORLD")
end

-- Vitrix has a real Normal-compatible row; don't borrow the tip in another mode/map.
do
    KwikTipDB.showInDungeon = false
    for _, fixture in ipairs({{3001, 1, 1, true}, {3001, 201, 201, false}, {3001, 1, 201, false}, {230, 1, 1, false}}) do
        state.inInstance, state.instanceType = true, "party"
        state.instanceID, state.difficultyID = fixture[1], fixture[2]
        local eventDifficulty, expectTip = fixture[3], fixture[4]
        emit("PLAYER_ENTERING_WORLD")
        emit("ENCOUNTER_START", 3600, "Vitrix", eventDifficulty, 5)
        if expectTip then
            check(addon.bossActive and contains(addon._lastContent, "Poison Shock")
                and contains(addon._lastContent, "stuns"), "Vitrix event shows actionable Poison Shock advice")
        else
            check(not addon.bossActive and not addon.HUD:IsShown(), "Vitrix tip rejects unsupported map or mode")
        end
        emit("ENCOUNTER_END", 3600, "Vitrix", eventDifficulty, 5, 1)
        check(not addon.bossActive and not addon.HUD:IsShown(), "Vitrix end leaves no stale tip")
    end
end

-- Dungeon Set 2 summons and Ribbly: rows read at 1.60.1.71427. Each tip belongs to
-- its own map on Normal only; pre-summon steps live in the overview, not the event tip.
do
    KwikTipDB.showInDungeon = false
    local added = {
        { 230, 240, "Ribbly Screwspigot", "Gouge" },
        { 230, 3758, "Theldren", "Va'jashni" },
        { 429, 3759, "Isalien", "Empyrean" },
        { 329, 3760, "Jarien and Sothos", "Sothos first" },
        { 229, 3761, "Mor Grayhoof", "Healing Touch" },
    }
    for _, row in ipairs(added) do
        local map, id, name, marker = row[1], row[2], row[3], row[4]
        local entry = addon.BOSS_BY_ENCOUNTERID[id]
        check(entry and entry.dungeon.instanceID == map and entry.boss.name == name,
            "added event is registered on its own map under the client name: " .. id)
        check(contains(entry.boss.tip, "Provisional Classic advice") and contains(entry.boss.tip, marker),
            "added event carries labelled, specific counterplay: " .. id)
        for _, fixture in ipairs({ { map, 1, 1, true }, { map, 201, 201, false }, { map, 1, 201, false }, { 389, 1, 1, false } }) do
            state.inInstance, state.instanceType = true, "party"
            state.instanceID, state.difficultyID = fixture[1], fixture[2]
            emit("PLAYER_ENTERING_WORLD")
            emit("ENCOUNTER_START", id, name, fixture[3], 5)
            if fixture[4] then
                check(addon.bossActive and addon.HUD:IsShown() and contains(addon._lastContent, marker),
                    "added event shows its tip on Normal in its own dungeon: " .. id)
            else
                check(not addon.bossActive and not addon.HUD:IsShown(),
                    "added event stays quiet in another map or mode: " .. id)
            end
            emit("ENCOUNTER_END", id, name, fixture[3], 5, 1)
            check(not addon.bossActive and not addon.HUD:IsShown(), "added event end leaves no stale tip: " .. id)
        end
    end
    for map, marker in pairs({ [230] = "Banner of Provocation", [429] = "Isalien", [329] = "Jarien and Sothos", [229] = "Mor Grayhoof" }) do
        check(contains(addon.DUNGEON_BY_INSTANCEID[map].overview, "Dungeon Set 2")
            and contains(addon.DUNGEON_BY_INSTANCEID[map].overview, marker),
            "summon preparation is available before the pull: " .. map)
    end
    check(contains(addon.BOSS_BY_ENCOUNTERID[478].boss.tip, "40% health"), "Balnazzar tip states the transform threshold")
    state.inInstance, state.instanceType, state.instanceID, state.difficultyID = false, "none", 0, 1
    emit("PLAYER_ENTERING_WORLD")
end

-- Raids. An entry is served only in its own raid instance on the one difficulty it lists:
-- 243 for The Barrow Deeps, where five starts were observed, and 242 for Hyjal Summit, whose
-- events are admitted from published records. Onyxia's Lair has no sourced difficulty and
-- is not registered.
do
    local function enter(instanceType, instanceID, difficultyID)
        state.inInstance, state.instanceType = true, instanceType
        state.instanceID, state.difficultyID = instanceID, difficultyID
        emit("PLAYER_ENTERING_WORLD")
    end
    local raids = {
        { instanceID = 3052, name = "The Barrow Deeps", difficulty = 243, other = 242, size = 10, preview = { 5, "Power Overwhelming" },
          bosses = {
            { 3491, "Chillhowl", "Furious Smash" },
            { 3486, "Elder Tangleclaw", "Totemic Resurgence" },
            { 3484, "Amethrax", "Crystal Breaker" },
            { 3489, "Khalith the Dreadspinner", "Coiled Gallows" },
            { 3483, "Well of Sorrow", "Power Overwhelming" },
            { 3485, "Ravus and Darlissa", "Primal Attraction" },
            { 3487, "Del'lynar Songwood", "Arcane Orb" },
            { 3490, "Sonya Darkhallow", "Avatar of Vengeance" },
            { 3488, "Umbrinoth", "Infernal Slash" },
          } },
        { instanceID = 2981, name = "Hyjal Summit", difficulty = 242, other = 243, size = 20, preview = { 13, "Assimilation" },
          bosses = {
            { 3337, "Bandalar, Summit Guardian", "Heaven's Wrath" },
            { 3344, "Ancient of Decay", "Mycosis" },
            { 3339, "Time-Lost Battalion", "Prismatic Aegis" },
            { 3340, "Sylvestris and Stormwraith", "Charged Shot" },
            { 3338, "Old Gloomlurker", "Mist-Forgotten Horror" },
            { 3345, "Gharalis the Abyssal", "Reeking Miasma" },
            { 3346, "Kathris the Haunted", "Soul Tether" },
            { 3341, "Priestess of the Eclipse", "Anara Chillwind" },
            { 3342, "The Restoration of Ala'ro", "Elder Minderel" },
            { 3343, "Tracker Stillwind", "Howling Wind" },
            { 3347, "Council of Thorns", "Tranquility" },
            { 3348, "Nythus the Dreambound", "Crushing Brambles" },
            { 3349, "The Wild King", "Wild Spirits" },
          } },
    }
    check(addon.DUNGEON_BY_INSTANCEID[249] == nil and addon.BOSS_BY_ENCOUNTERID[1084] == nil,
        "Onyxia's Lair stays unregistered without a sourced difficulty")
    check(not contains(addon.BOSS_BY_ENCOUNTERID[3483].boss.tip, "minutes"),
        "Well of Sorrow names no enrage duration after the timer was changed")
    check(contains(addon.BOSS_BY_ENCOUNTERID[3488].boss.tip, "Provisional"), "Umbrinoth's single-source strategy is labelled provisional")
    for _, expected in ipairs(raids) do
        local raid = addon.DUNGEON_BY_INSTANCEID[expected.instanceID]
        check(raid ~= nil and raid.type == "raid" and raid.name == expected.name and raid.previewNextBoss == false,
            expected.name .. " is registered as a raid without a guessed order")
        check(raid.difficultyIDs[1] == expected.difficulty, expected.name .. " lists its one sourced difficulty")
        check(#raid.bosses == #expected.bosses, expected.name .. " registers exactly its sourced events")
        for index, row in ipairs(expected.bosses) do
            local id, name, marker = row[1], row[2], row[3]
            local entry = addon.BOSS_BY_ENCOUNTERID[id]
            check(raid.bosses[index].encounterID == id, "raid boss order is stable for /kwik boss numbers: " .. id)
            check(entry and entry.dungeon == raid and entry.boss.name == name and contains(entry.boss.tip, marker),
                "raid event is registered under the client name with specific counterplay: " .. id)
            -- { instanceType, instanceID, instance difficulty, event difficulty, expected }
            for _, fixture in ipairs({
                { "raid", expected.instanceID, expected.difficulty, expected.difficulty, true },
                { "raid", expected.instanceID, 1, 1, false },        -- another raid difficulty
                { "raid", expected.instanceID, 244, 244, false },
                { "raid", expected.instanceID, expected.other, expected.other, false }, -- the other raid's difficulty
                { "raid", expected.instanceID, expected.difficulty, 244, false },       -- event contradicts the instance
                { "party", expected.instanceID, expected.difficulty, expected.difficulty, false }, -- not a raid instance
                { "party", expected.instanceID, 1, 1, false },
                { "raid", 389, expected.difficulty, expected.difficulty, false },       -- a dungeon map reported as a raid
                { "party", 389, 1, 1, false },        -- another instance
            }) do
                KwikTipDB.showInDungeon = false
                enter(fixture[1], fixture[2], fixture[3])
                emit("ENCOUNTER_START", id, name, fixture[4], expected.size)
                if fixture[5] then
                    check(addon.bossActive and addon.HUD:IsShown() and contains(addon._lastContent, marker),
                        "raid event shows its tip in the raid on its listed difficulty: " .. id)
                else
                    check(not addon.bossActive and not addon.HUD:IsShown(),
                        "raid event stays quiet elsewhere: " .. id .. " " .. fixture[1] .. " " .. fixture[2] .. " " .. fixture[3] .. "/" .. fixture[4])
                end
                emit("ENCOUNTER_END", id, name, fixture[4], expected.size, 1)
                check(not addon.bossActive and not addon.HUD:IsShown(), "raid event end leaves no stale tip: " .. id)
            end
        end
        -- A boss of one raid never shows inside the other.
        local otherRaid = expected.instanceID == 3052 and raids[2] or raids[1]
        enter("raid", otherRaid.instanceID, otherRaid.difficulty)
        emit("ENCOUNTER_START", expected.bosses[1][1], expected.bosses[1][2], otherRaid.difficulty, otherRaid.size)
        check(not addon.bossActive, "a raid event does not show inside another raid: " .. expected.bosses[1][1])
        emit("ENCOUNTER_END", expected.bosses[1][1], expected.bosses[1][2], otherRaid.difficulty, otherRaid.size, 1)
        -- Opt-in overview and the manual picker work in the raid, and only there.
        KwikTipDB.showInDungeon = true
        enter("raid", expected.instanceID, expected.difficulty)
        check(contains(addon._lastContent, raid.overview), "raid overview is shown with the Persistent Tip Window on")
        check(contains(addon._lastContent, "Raid overview") and not contains(addon._lastContent, "Dungeon overview"),
            "the raid overview is labelled as a raid")
        local picked, reason = addon:GetBossPreviewDungeon()
        check(picked == raid and reason == nil, "boss preview is available in the raid")
        check(addon:PreviewBoss(expected.preview[1]) and contains(addon._lastContent, expected.preview[2]),
            "a raid boss can be previewed before the pull")
        local setups = { [3485] = "charm", [3490] = "outer ring", [3343] = "trap",
            [3347] = "Baelin", [3348] = "two ranged" }
        for index, boss in ipairs(raid.bosses) do
            local cue = setups[boss.encounterID]
            if cue then
                check(addon:PreviewBoss(index) and contains(addon._lastContent, "Before pull:")
                    and contains(addon._lastContent, cue) and contains(addon._lastContent, boss.tip),
                    "preview shows setup and tactics for " .. boss.name)
                emit("ENCOUNTER_START", boss.encounterID, boss.name, expected.difficulty, expected.size)
                check(contains(addon._lastContent, boss.tip) and not contains(addon._lastContent, "Before pull:"),
                    "live encounter drops setup for " .. boss.name)
                emit("ENCOUNTER_END", boss.encounterID, boss.name, expected.difficulty, expected.size, 1)
            end
        end
        addon:ClearBossPreview()
        enter("raid", expected.instanceID, 244)
        picked, reason = addon:GetBossPreviewDungeon()
        check(picked == nil and contains(reason, "raid size or difficulty"), "boss preview explains an unsupported raid difficulty")
        check(not contains(addon._lastContent or "", raid.overview), "raid overview is not shown on another difficulty")
        -- A dungeon's event is still refused inside the raid.
        enter("raid", expected.instanceID, expected.difficulty)
        KwikTipDB.showInDungeon = false
        emit("ENCOUNTER_START", 2732, "Oggleflint", expected.difficulty, expected.size)
        check(not addon.bossActive, "a dungeon event does not show inside the raid")
        emit("ENCOUNTER_END", 2732, "Oggleflint", expected.difficulty, expected.size, 1)
    end
    enter("raid", 389, 1)
    local picked, reason = addon:GetBossPreviewDungeon()
    check(picked == nil and contains(reason, "Normal only"), "a dungeon reported as a raid instance stays unsupported")
    state.inInstance, state.instanceType, state.instanceID, state.difficultyID = false, "none", 0, 1
    emit("PLAYER_ENTERING_WORLD")
end

-- Synthetic packaged-path events do not establish target-client event semantics.
for _, slice in ipairs({
    {229, {3062,3063,3068,3069,3070}, {{994210,"Solakar Flamewreath"},{994211,"Goraluk Anvilcrack"},{994212,"Jed Runewatcher"}}},
    {2994, {3410,3403,3418,3409,3415}, {}},
    {2974, {3315,3322,3316,3323,3336,3327,3334}, {{994213,"Moontouched Wanderer"}}},
    {3001, {3503,3498,3597,3507,3500,3501,3505,3600,3502,3499}, {{3504,"King Op"}}},
}) do
    local map, ids, excluded = slice[1], slice[2], slice[3]
    local dungeon = addon.DUNGEON_BY_INSTANCEID[map]
    check(dungeon ~= nil and dungeon.previewNextBoss == false, "candidate map suppresses guessed boss order")
    for _, showOverview in ipairs({false, true}) do
        KwikTipDB.showInDungeon = showOverview
        state.inInstance, state.instanceType, state.instanceID, state.difficultyID = true, "party", map, 1
        emit("PLAYER_ENTERING_WORLD")
        check(showOverview and contains(addon._lastContent, dungeon.overview)
            or not showOverview and addon._lastContent == "" and not addon.HUD:IsShown(),
            "candidate entry shows only opt-in overview")
        for _, id in ipairs(ids) do
            local boss = addon.BOSS_BY_ENCOUNTERID[id].boss
            for _, size in ipairs({5,10}) do
                emit("ENCOUNTER_START", id, "Localized event", 1, size)
                check(addon.bossActive and contains(addon._lastContent, boss.tip), "admitted event shows its tip")
                emit("ENCOUNTER_END", id, boss.name, 1, size, 0)
                check(not addon.bossActive, "wipe clears event")
            end
            emit("ENCOUNTER_START", id, boss.name, 1, 5)
            emit("ENCOUNTER_END", id, boss.name, 1, 5, 1)
            check(not addon.bossActive, "success clears event without guessed next boss")
            check(showOverview and contains(addon._lastContent, dungeon.overview)
                or not showOverview and addon._lastContent == "" and not addon.HUD:IsShown(),
                "success returns to overview or quiet state")
        end
        for _, unknown in ipairs(excluded) do
            emit("ENCOUNTER_START", ids[1], "prior fight", 1, 5)
            emit("ENCOUNTER_START", unknown[1], unknown[2], 1, 5)
            check(not addon.bossActive and addon._activeBossEntry == nil, "excluded name cannot inherit prior tip")
            check(showOverview and contains(addon._lastContent, dungeon.overview)
                or not showOverview and addon._lastContent == "" and not addon.HUD:IsShown(),
                "excluded event returns to overview or quiet state")
        end
        emit("ENCOUNTER_START", ids[1], "prior fight", 1, 5)
        emit("ENCOUNTER_START", 999999, "Unknown encounter", 1, 5)
        check(not addon.bossActive and addon._activeBossEntry == nil, "unknown event clears prior fight")
        for _, mode in ipairs({201,207}) do
            state.difficultyID = mode
            emit("PLAYER_ENTERING_WORLD")
            emit("ENCOUNTER_START", ids[1], "unsupported mode", mode, 5)
            check(not addon.bossActive and not addon.HUD:IsShown(), "unsupported difficulty stays quiet")
        end
        state.difficultyID, state.instanceID = 1, 230
        emit("PLAYER_ENTERING_WORLD")
        emit("ENCOUNTER_START", ids[1], "foreign event", 1, 5)
        check(not addon.bossActive, "foreign instance cannot display tip")
        state.instanceID = map
        emit("PLAYER_ENTERING_WORLD")
        emit("ENCOUNTER_START", ids[1], "prior fight", 1, 5)
        state.inInstance, state.instanceType, state.instanceID = false, "none", 0
        emit("PLAYER_ENTERING_WORLD")
        check(not addon.bossActive and not addon.HUD:IsShown(), "zone exit clears event")
    end
end
KwikTipDB.showInDungeon = false

-- Krol'dok incorporates live-observed event identities and reconciled guide names.
local kroldok = addon.DUNGEON_BY_INSTANCEID[3039]
check(kroldok ~= nil, "Krol'dok candidate is indexed by its 70959 instance ID")
if kroldok then
    check(#kroldok.bosses == 5, "Krol'dok includes five observed encounter identities")
    local ids = { 3450, 3452, 3453, 3449, 3451 }
    for i, id in ipairs(ids) do
        check(kroldok.bosses[i].encounterID == id, "Krol'dok uses a positively identified encounter")
    end
    check(kroldok.uiMapID == nil and kroldok.areas == nil, "Krol'dok does not guess area routing")
    checkUnorderedClassicDungeon(kroldok, "Krol'dok", "KROLDOK_NOTE")
    state.inInstance, state.instanceType, state.instanceID = true, "party", 3039
    state.difficultyID, state.mapID, state.subzone = 1, nil, ""
    for _, showOverview in ipairs({ false, true }) do
        KwikTipDB.showInDungeon = showOverview
        emit("PLAYER_ENTERING_WORLD")
        for _, excluded in ipairs({{994301, "Bossman Toof"}}) do
            emit("ENCOUNTER_START", 3450, "Grox", 1, 5)
            emit("ENCOUNTER_START", excluded[1], excluded[2], 1, 5)
            check(not addon.bossActive and addon._activeBossEntry == nil, "unreconciled or unknown Krol'dok boss clears previous tip")
            check(showOverview and contains(addon._lastContent, kroldok.overview)
                or not showOverview and addon._lastContent == "" and not addon.HUD:IsShown(),
                "excluded Krol'dok encounter preserves only the optional overview")
        end
    end
    KwikTipDB.showInDungeon = false
    state.difficultyID = 1
    emit("PLAYER_ENTERING_WORLD")
    for _, boss in ipairs(kroldok.bosses) do
        emit("ENCOUNTER_START", boss.encounterID, "Localized encounter", 1, 5)
        check(addon.bossActive and contains(addon._lastContent, boss.tip), "Krol'dok simulated five-player event displays the tip")
        emit("ENCOUNTER_END", boss.encounterID, "Localized encounter", 1, 5, 0)
        check(not addon.bossActive and not addon.HUD:IsShown(), "Krol'dok five-player wipe returns to quiet")
    end
    state.difficultyID = 201
    emit("PLAYER_ENTERING_WORLD")
    emit("ENCOUNTER_START", 3450, "Slavecrusher Grox", 201, 5)
    check(not addon.bossActive and not addon.HUD:IsShown(), "Krol'dok alternate difficulty stays unsupported")
    state.inInstance, state.instanceType, state.instanceID = false, "none", 0
    emit("PLAYER_ENTERING_WORLD")
end

-- Drowned City is admitted from exact-build readable DB2 sections only.
local drowned = addon.DUNGEON_BY_INSTANCEID[2970]
check(drowned ~= nil and #drowned.bosses == 6, "Drowned City retains six registered encounter events")
for i, id in ipairs({3474,3475,3476,3511,3478,3479}) do
    check(drowned.bosses[i].encounterID == id, "Drowned City encounter matches verified 70888 row")
end
check(drowned.uiMapID == nil and drowned.areas == nil, "Drowned City has no guessed map or area routing")
checkUnorderedClassicDungeon(drowned, "Drowned City", "DROWNED_CITY_NOTE")
state.inInstance, state.instanceType, state.instanceID = true, "party", 2970
state.difficultyID, state.mapID, state.subzone = 1, nil, ""
emit("PLAYER_ENTERING_WORLD")
emit("ENCOUNTER_START", 3478, "Deathless Guardians", 1, 5)
check(addon.bossActive and addon.HUD:IsShown() and contains(addon._lastContent, "Deathless Guardians")
    and contains(addon._lastContent, "Marrow") and contains(addon._lastContent, "Shield Slam"),
    "the recorded Guardian event shows Marrow and Guardian counterplay under the client name")
emit("ENCOUNTER_END", 3478, "Deathless Guardians", 1, 5, 1)
emit("ENCOUNTER_START", 994104, "Deathless Marrow", 1, 5)
check(not addon.bossActive, "Marrow's name cannot trigger a guessed separate event")
for _, showOverview in ipairs({ false, true }) do
    KwikTipDB.showInDungeon = showOverview
    emit("PLAYER_ENTERING_WORLD")
    for _, excluded in ipairs({{994101,"Umbra"},{994102,"Gill"},{994103,"Zin'aka"}}) do
        emit("ENCOUNTER_START", excluded[1], excluded[2], 1, 5)
        check(not addon.bossActive and addon._activeBossEntry == nil, "Drowned City exclusions cannot create name-based tips")
        check(showOverview and contains(addon._lastContent, drowned.overview)
            or not showOverview and addon._lastContent == "" and not addon.HUD:IsShown(),
            "excluded Drowned City events preserve only the opted-in overview")
    end
end
KwikTipDB.showInDungeon = false
for _, boss in ipairs(drowned.bosses) do
    state.instanceID, state.difficultyID = 2970, 201
    emit("PLAYER_ENTERING_WORLD")
    emit("ENCOUNTER_START", boss.encounterID, boss.name, 201, 5)
    check(not addon.bossActive and not addon.HUD:IsShown(), "Drowned City alternate difficulty stays disabled")
    state.instanceID, state.difficultyID = 3065, 1
    emit("PLAYER_ENTERING_WORLD")
    emit("ENCOUNTER_START", boss.encounterID, boss.name, 1, 5)
    check(not addon.bossActive and not addon.HUD:IsShown(), "Drowned City events cannot leak into another dungeon")
    state.instanceID = 2970
    emit("PLAYER_ENTERING_WORLD")
    emit("ENCOUNTER_START", boss.encounterID, boss.name, 1, 5)
    emit("ENCOUNTER_END", boss.encounterID, boss.name, 1, 5, 0)
    check(not addon.bossActive and not addon.HUD:IsShown(), "Drowned City wipe clears the active tip")
end
state.inInstance, state.instanceType, state.instanceID = false, "none", 0
emit("PLAYER_ENTERING_WORLD")

-- ============================================================
-- Forever-only manual boss tip preview (pre-pull, out of combat)
-- ============================================================
local chatLines = {}
local origPrint = print
local function captureSlash(cmd)
    chatLines = {}
    print = function(...)
        local parts = {}
        for i = 1, select("#", ...) do parts[i] = tostring(select(i, ...)) end
        chatLines[#chatLines + 1] = table.concat(parts, "\t")
    end
    local okCall, errCall = pcall(SlashCmdList.KWIKTIP, cmd)
    print = origPrint
    assert(okCall, errCall)
    return table.concat(chatLines, "\n")
end

local function saveHudNote(value)
    local edit, save
    for _, frame in ipairs(frames) do
        if frame.kind == "EditBox" and frame.parent and frame.parent.parent == KwikTipNotePopup then
            edit = frame
        elseif frame.kind == "Button" and frame.parent == KwikTipNotePopup
            and frame:GetText() == addon.L.BTN_NOTE_SAVE then
            save = frame
        end
    end
    check(edit ~= nil and save ~= nil, "note editor and save button exist")
    addon.NoteBtn:GetScript("OnClick")(addon.NoteBtn)
    edit:SetText(value)
    save:GetScript("OnClick")(save)
end

-- Compact combat is an independent, saved Forever preference.
do
    check(KwikTipDB.compactCombat == false, "compact combat defaults off")
    check(contains(captureSlash("help"), "/kwik compact"), "help documents compact combat")
    addon:ToggleConfig()
    local toggle = addon._bossPreviewUI.compactBtn
    check(contains(toggle:GetText(), "Off"), "settings reflect compact default")
    toggle:GetScript("OnClick")(toggle)
    emit("ADDON_LOADED", ADDON_NAME)
    check(KwikTipDB.compactCombat and contains(toggle:GetText(), "On"),
        "compact settings click persists through saved preference initialization")
    check(contains(captureSlash("compact invalid"), "/kwik compact") and KwikTipDB.compactCombat,
        "invalid compact command prints usage without changing settings")
    check(contains(captureSlash("  ComPAct   OFF "), "Off") and not KwikTipDB.compactCombat
        and contains(toggle:GetText(), "Off"), "slash off synchronizes the open settings window")
    captureSlash("compact on")
    captureSlash("compact on")
    check(KwikTipDB.compactCombat and contains(toggle:GetText(), "On"), "explicit compact on is idempotent")
    captureSlash("compact")
    check(not KwikTipDB.compactCombat and not addon.HUD:IsShown(), "bare compact toggles without opening the HUD")
    addon:ToggleConfig()
end

-- A real encounter, not the combat flag alone, selects short tactics.
do
    local originalRole = UnitGroupRolesAssigned
    local role = "HEALER"
    UnitGroupRolesAssigned = function() return role end
    local boss = addon.BOSS_BY_ENCOUNTERID[3343].boss
    state.inInstance, state.instanceType, state.instanceID, state.difficultyID = true, "raid", 2981, 242
    state.subzone = ""
    KwikTipDB.showInDungeon = false
    KwikTipDB.notes["2981"] = "PERSONAL_CUE"
    emit("PLAYER_ENTERING_WORLD")
    captureSlash("compact on")
    captureSlash("boss Tracker")
    check(contains(addon._lastContent, boss.tip) and contains(addon._lastContent, boss.setup)
        and contains(addon._lastContent, "PERSONAL_CUE"), "compact mode keeps full preview, setup and note")
    emit("ENCOUNTER_START", 3343, "Localized Tracker", 242, 20)
    local function checkCue(expected, excluded)
        local text = addon._lastContent
        local _, copies = text:gsub("PERSONAL_CUE", "")
        check(addon.HUD:IsShown() and contains(text, "Localized Tracker") and contains(text, "Howling Wind")
            and not contains(text, boss.tip) and not contains(text, boss.setup) and copies == 1,
            "compact encounter keeps localized name, shared mechanic and exactly one note: " .. role)
        check(contains(text, expected) and not contains(text, excluded), "only assigned role cue: " .. role)
    end
    checkCue("Serrated Barb", "Pierce Armor")
    emit("PLAYER_REGEN_DISABLED")
    role = "TANK"
    emit("PLAYER_ROLES_ASSIGNED")
    checkCue("Pierce Armor", "Serrated Barb")
    role = "DAMAGER"
    emit("PLAYER_ROLES_ASSIGNED")
    checkCue("Multi-Shot", "Pierce Armor")
    role = "NONE"
    emit("PLAYER_ROLES_ASSIGNED")
    checkCue("Howling Wind", "Multi-Shot")
    check(not contains(addon._lastContent, "Serrated Barb") and not contains(addon._lastContent, "Pierce Armor"),
        "unassigned role gets shared guidance only")
    captureSlash("compact off")
    check(contains(addon._lastContent, boss.tip) and contains(addon._lastContent, "PERSONAL_CUE")
        and not contains(addon._lastContent, boss.setup), "switching off during a fight restores full tip without setup")
    local toggle = addon._bossPreviewUI.compactBtn
    toggle:GetScript("OnClick")(toggle)
    checkCue("Howling Wind", "Multi-Shot")
    saveHudNote("UPDATED_CUE")
    local _, count = addon._lastContent:gsub("UPDATED_CUE", "")
    check(count == 1 and KwikTipDB.notes["2981"] == "UPDATED_CUE" and not contains(addon._lastContent, "PERSONAL_CUE")
        and not contains(addon._lastContent, boss.tip), "editing a note refreshes the compact encounter exactly once")
    emit("ENCOUNTER_END", 3343, "Localized Tracker", 242, 20, 0)
    emit("PLAYER_REGEN_ENABLED")
    check(not addon.HUD:IsShown() and not addon._manualBossPreview, "wipe clears compact encounter and preview")
    KwikTipDB.notes["2981"] = nil
    UnitGroupRolesAssigned = originalRole
    captureSlash("compact off")
end

-- Rebuilding the surviving half of the pyramid pair must not restore long text.
do
    state.inInstance, state.instanceType, state.instanceID, state.difficultyID = true, "party", 209, 1
    KwikTipDB.notes["209"] = "PAIR_NOTE"
    captureSlash("compact on")
    for _, ids in ipairs({ {598, 599}, {599, 598} }) do
        emit("PLAYER_ENTERING_WORLD")
        emit("PLAYER_REGEN_DISABLED")
        emit("ENCOUNTER_START", ids[1], "Survivor", 1, 5)
        emit("ENCOUNTER_START", ids[2], "Other", 1, 5)
        emit("ENCOUNTER_END", ids[2], "Other", 1, 5, 1)
        local text = addon._lastContent
        local _, copies = text:gsub("PAIR_NOTE", "")
        check(addon.bossActive and contains(text, "Survivor") and contains(text, "Nekrum first")
            and contains(text, "Sezz'ziz") and contains(text, "heals") and contains(text, "fear")
            and not contains(text, addon.BOSS_BY_ENCOUNTERID[ids[1]].boss.tip) and copies == 1,
            "surviving event retains compact pair tactics and one note")
        emit("ENCOUNTER_END", ids[1], "Survivor", 1, 5, 0)
        emit("PLAYER_REGEN_ENABLED")
        check(not addon.HUD:IsShown(), "compact pair clears on final end")
    end
    KwikTipDB.notes["209"] = nil
    captureSlash("compact off")
end

-- Each raid boss has a bounded shared cue. Exercise role filtering on the
-- packaged data rather than treating a role field as proof of HUD routing.
do
    local originalRole = UnitGroupRolesAssigned
    local roles = { tank = "TANK", healer = "HEALER", dps = "DAMAGER" }
    captureSlash("compact on")
    for _, dungeon in ipairs(addon.DUNGEONS) do
        local raid = dungeon.type == "raid"
        local difficulty = dungeon.difficultyIDs[1]
        local size = raid and (difficulty == 243 and 10 or 20) or 5
        state.instanceType, state.instanceID, state.difficultyID = raid and "raid" or "party", dungeon.instanceID, difficulty
        emit("PLAYER_ENTERING_WORLD")
        local seen = {}
        for _, boss in ipairs(dungeon.bosses) do
            local card = boss.combat
            if raid then check(card ~= nil, "missing raid combat card: " .. boss.name) end
            if card then
                check(#card.general > 0 and #card.general <= 135, "bounded shared cue: " .. boss.name)
                if contains(boss.tip, "Provisional") then
                    check(contains(card.general, "Provisional"), "retain provisional status: " .. boss.name)
                end
                emit("ENCOUNTER_START", boss.encounterID, boss.name, difficulty, size)
                for role, assignment in pairs(roles) do
                    UnitGroupRolesAssigned = function() return assignment end
                    emit("PLAYER_ROLES_ASSIGNED")
                    local text = addon._lastContent
                    check(contains(text, card.general) and not contains(text, boss.tip), "shared combat cue: " .. boss.name)
                    if card[role] then
                        seen[role] = true
                        check(contains(text, card[role]) and #card[role] > 0 and #card[role] <= 85,
                            "bounded role cue: " .. boss.name .. " " .. role)
                    end
                    check(#card.general + #(card[role] or "") < #boss.tip, "combat prose is shorter: " .. boss.name)
                    for other in pairs(roles) do
                        if other ~= role and card[other] then
                            check(not contains(text, card[other]), "no other role's cue: " .. boss.name .. " " .. other)
                        end
                    end
                end
                emit("ENCOUNTER_END", boss.encounterID, boss.name, difficulty, size, 1)
            end
        end
        if raid or next(seen) then
            check(seen.tank and seen.healer and seen.dps, "all roles covered: " .. dungeon.name)
        end
    end
    UnitGroupRolesAssigned = originalRole
    captureSlash("compact off")
end

-- Representative dungeon assignments use the same group roles as raids.
do
    local originalRole = UnitGroupRolesAssigned
    captureSlash("compact on")
    state.inInstance, state.instanceType, state.difficultyID = true, "party", 1
    for _, row in ipairs({
        {389, 2735, "HEALER", "Sinister Strike"},
        {3065, 3496, "HEALER", "Rend"},
        {209, 600, "DAMAGER", "behind"},
        {229, 3063, "TANK", "dismount"},
        {2970, 3478, "TANK", "wave"},
        {3039, 3451, "HEALER", "weapon"},
    }) do
        state.instanceID = row[1]
        UnitGroupRolesAssigned = function() return row[3] end
        emit("PLAYER_ENTERING_WORLD")
        emit("ENCOUNTER_START", row[2], "Dungeon encounter", 1, 5)
        local boss = addon.BOSS_BY_ENCOUNTERID[row[2]].boss
        check(contains(addon._lastContent, row[4]) and not contains(addon._lastContent, boss.tip),
            "dungeon role guidance: " .. boss.name)
        UnitGroupRolesAssigned = function() return "NONE" end
        emit("PLAYER_ROLES_ASSIGNED")
        check(not contains(addon._lastContent, row[4]), "dungeon assignment is role-specific: " .. boss.name)
        emit("ENCOUNTER_END", row[2], "Dungeon encounter", 1, 5, 1)
    end
    UnitGroupRolesAssigned = originalRole
    captureSlash("compact off")
end

-- 1. Unsupported instances/modes keep picker unavailable with clear message.
check(addon.IS_FOREVER == true, "Forever runtime sets IS_FOREVER flavor flag")
KwikTipDB.showInDungeon = false
KwikTipDB.persistentHide = false
state.inInstance, state.instanceType, state.instanceID, state.difficultyID = false, "none", 0, 1
emit("PLAYER_ENTERING_WORLD")
local dUnsupported, reasonUnsupported = addon:GetBossPreviewDungeon()
check(dUnsupported == nil and contains(reasonUnsupported, "Unavailable:"),
    "boss preview is unavailable outside an instance with clear reason")
check(contains(captureSlash("prep"), "Unavailable:"), "prep rejects unsupported zones")
local okOutside = addon:PreviewBoss(1)
check(not okOutside and addon._manualBossPreview == nil and not addon.HUD:IsShown(),
    "PreviewBoss fails closed outside an instance")
check(contains(captureSlash("boss"), "Unavailable:"), "/kwik boss reports unavailable outside instance")
check(contains(captureSlash("boss 1"), "Unavailable:") and not addon.HUD:IsShown(),
    "/kwik boss 1 fails closed outside instance")

addon:ToggleConfig()
check(addon.Config:IsShown() and addon._bossPreviewUI ~= nil, "config initializes Forever boss preview picker")
check(addon._bossPreviewUI.dropBtn:GetText() == "Unavailable"
    and contains(addon._bossPreviewUI.hintText:GetText(), "Unavailable:"),
    "config picker shows unavailable state outside an instance")
addon._bossPreviewUI.dropBtn:GetScript("OnClick")(addon._bossPreviewUI.dropBtn)
check(not addon._bossPreviewUI.dropList:IsShown(), "unavailable picker does not open dropdown")
addon:ToggleConfig()

for _, unsupportedCase in ipairs({
    { inInst = true, instType = "raid", instID = 389, diff = 1, label = "raid mode" },
    { inInst = true, instType = "party", instID = 990001, diff = 1, label = "unknown party instance" },
    { inInst = true, instType = "party", instID = 389, diff = 201, label = "unsupported difficulty 201" },
    { inInst = true, instType = "party", instID = 389, diff = 0, label = "zero difficulty" },
    { inInst = true, instType = "party", instID = 389, diff = nil, label = "nil difficulty" },
}) do
    state.inInstance, state.instanceType = unsupportedCase.inInst, unsupportedCase.instType
    state.instanceID, state.difficultyID = unsupportedCase.instID, unsupportedCase.diff
    emit("PLAYER_ENTERING_WORLD")
    local dCase, rCase = addon:GetBossPreviewDungeon()
    check(dCase == nil and contains(rCase, "Unavailable:"),
        "boss preview unavailable in " .. unsupportedCase.label)
    check(not addon:PreviewBoss(1) and not addon.HUD:IsShown(),
        "PreviewBoss refuses " .. unsupportedCase.label)
end

-- An absent difficulty allowlist must not admit an unverified mode.
state.inInstance, state.instanceType, state.instanceID, state.difficultyID = true, "party", 389, 201
local savedDifficultyIDs = ragefire.difficultyIDs
ragefire.difficultyIDs = nil
check(not addon:PreviewBoss(1), "missing difficulty allowlist fails closed")
ragefire.difficultyIDs = savedDifficultyIDs

-- 2. Supported instance with Persistent Tip Window (showInDungeon) OFF.
state.inInstance, state.instanceType, state.instanceID, state.difficultyID = true, "party", 389, 1
state.instanceName, state.subzone = "Localized Ragefire Chasm", ""
KwikTipDB.showInDungeon = false
KwikTipDB.persistentHide = false
emit("PLAYER_ENTERING_WORLD")
check(addon._lastContent == "" and not addon.HUD:IsShown(),
    "Ragefire starts hidden with Persistent Tip Window OFF")

addon:ToggleConfig()
local ui = addon._bossPreviewUI
check(contains(ui.hintText:GetText(), "list, not pull order"),
    "config picker explicitly labels bosses as a list, not pull order")
check(contains(ui.listHeader:GetText(), "list, not pull order"),
    "dropdown header explicitly labels bosses as a list, not pull order")
ui.dropBtn:GetScript("OnClick")(ui.dropBtn)
check(ui.dropList:IsShown(), "clicking picker opens boss dropdown in supported instance")
for i, boss in ipairs(ragefire.bosses) do
    check(ui.rows[i]:IsShown() and ui.rows[i]._boss == boss and ui.rows[i]._lbl:GetText() == boss.name,
        "picker lists Ragefire boss " .. i .. " in exact data order")
end
-- A prior unknown encounter must not supply the preview's displayed boss name.
emit("ENCOUNTER_START", 994999, "Unrelated Unknown Encounter", 1, 5)
check(not addon.bossActive, "unknown encounter does not start a supported fight")
-- Pick Taragaman the Hungerer (index 2) from the UI list.
ui.rows[2]:GetScript("OnClick")(ui.rows[2])
check(not ui.dropList:IsShown(), "selecting a boss closes the dropdown")
check(addon._manualBossPreview and addon._manualBossPreview.boss == ragefire.bosses[2],
    "selecting a boss sets manual boss preview state")
check(addon.HUD:IsShown() and contains(addon._lastContent, ragefire.bosses[2].name)
    and contains(addon._lastContent, ragefire.bosses[2].tip),
    "manual boss preview displays existing boss tip even with Persistent Tip Window OFF")
-- Closing Config keeps the manual boss preview up so the player can read it before pulling.
addon:ToggleConfig()
check(not addon.Config:IsShown() and addon.HUD:IsShown()
    and contains(addon._lastContent, ragefire.bosses[2].tip),
    "closing config preserves manual boss preview until pull/combat/zone exit/clear")

-- Walking between subzones inside the same dungeon keeps the preview visible.
state.subzone = "The Burning Vaults"
emit("ZONE_CHANGED")
check(addon.HUD:IsShown() and contains(addon._lastContent, ragefire.bosses[2].tip),
    "subzone change inside the same supported dungeon preserves manual boss preview")

-- Clear button dismisses preview and hides HUD when Persistent Tip Window is OFF.
addon:ToggleConfig()
ui.clearBtn:GetScript("OnClick")(ui.clearBtn)
check(addon._manualBossPreview == nil and addon._lastContent == "" and not addon.HUD:IsShown(),
    "Clear button removes manual boss preview and hides HUD when Persistent Tip Window is OFF")
addon:ToggleConfig()

-- 3. /kwik boss slash command (list, index, partial name, ambiguity, clear, help).
local listOutput = captureSlash("boss")
check(contains(listOutput, "list, not pull order") and contains(listOutput, "[1] Oggleflint")
    and contains(listOutput, "[4] Bazzalan"),
    "/kwik boss prints current dungeon bosses as a list, not pull order")
local pickIdxOut = captureSlash("boss 3")
check(contains(pickIdxOut, "Jergosh the Invoker") and addon.HUD:IsShown()
    and contains(addon._lastContent, ragefire.bosses[3].tip),
    "/kwik boss 3 previews third boss tip with Persistent Tip Window OFF")
local pickNameOut = captureSlash("boss bazz")
check(contains(pickNameOut, "Bazzalan") and addon.HUD:IsShown()
    and contains(addon._lastContent, ragefire.bosses[4].tip),
    "/kwik boss <partial name> previews matching boss tip")
local clearOut = captureSlash("boss clear")
check(contains(clearOut, "cleared") and addon._manualBossPreview == nil
    and addon._lastContent == "" and not addon.HUD:IsShown(),
    "/kwik boss clear dismisses preview and hides HUD")
check(contains(captureSlash("help"), "/kwik boss"), "/kwik help documents /kwik boss")

do
    local help = captureSlash(" HeLP ")
    check(contains(help, "/kwik trash [section]") and not contains(help, "/kwik trash [n]"),
        "Forever help replaces the Retail trash usage")
    check(contains(captureSlash("trash"), "No trash guidance"),
        "supported dungeons without authored sections say so")

    state.instanceID, state.subzone = 3065, "Durgen Dirgehammer"
    emit("PLAYER_ENTERING_WORLD")
    local listing = captureSlash(" TrAsH  ")
    check(contains(listing, "The Hall of Thanes") and contains(listing, "[1] Dark Iron side")
        and contains(listing, "[2] Before Durgen Dirgehammer") and not contains(listing, "Polymorph"),
        "bare trash lists manual sections even in a subzone named after a boss")
    check(not addon.HUD:IsShown() and not contains(addon._lastContent, "Polymorph"),
        "listing leaves the quiet HUD alone")
    local named = captureSlash("  TRASH   dArK  IRON   side  ")
    check(contains(named, "Dark Iron Engineer") and contains(named, "Fireball")
        and not contains(named, "Polymorph"), "named request prints only that area's tactics")
    local numbered = captureSlash("trash 2")
    check(contains(numbered, "Before Durgen Dirgehammer") and contains(numbered, "Polymorph")
        and not contains(numbered, "Dark Iron Engineer"), "section number prints only that boss approach")
    check(captureSlash("trash before Durgen Dirgehammer") == numbered, "full section label matches its number")
    for _, arg in ipairs({"0", "99", "1.5", "1e0", "%", "unlisted room"}) do
        local invalid = captureSlash("trash " .. arg)
        check(contains(invalid, "Unknown trash section") and contains(invalid, "[1] Dark Iron side")
            and not contains(invalid, "Fireball"), "invalid selector lists choices without selecting: " .. arg)
    end
    check(captureSlash("trash") == listing, "requests never remember a selected section")

    KwikTipDB.showInDungeon = true
    captureSlash("boss 1")
    local noteKey = assert(addon:GetNoteKey())
    local oldNote = KwikTipDB.notes[noteKey]
    KwikTipDB.notes[noteKey] = "Private trash test sentinel"
    captureSlash("boss 1")
    local preview, content, visible = addon._manualBossPreview, addon._lastContent, addon.HUD:IsShown()
    check(contains(content, "Private trash test sentinel"), "fixture renders the private note in the boss preview")
    local originalSend = SendChatMessage
    SendChatMessage = function() error("trash guidance must never send a chat message") end
    local output = captureSlash("trash 1")
    SendChatMessage = originalSend
    check(contains(output, "Fireball") and not contains(output, "Private trash test sentinel"),
        "trash prints authored tactics, not rendered HUD text or player notes")
    check(preview and addon._manualBossPreview == preview and addon._lastContent == content
        and addon.HUD:IsShown() == visible and KwikTipDB.showInDungeon
        and KwikTipDB.notes[noteKey] == "Private trash test sentinel",
        "local trash request leaves the preview, HUD, preference and note unchanged")
    KwikTipDB.notes[noteKey] = oldNote
    KwikTipDB.showInDungeon = false

    state.instanceID = 3039
    emit("PLAYER_ENTERING_WORLD")
    check(contains(captureSlash("trash roads"), "Twilight Outrider")
        and not contains(captureSlash("trash roads"), "Dark Iron Engineer"),
        "switching instances picks only Krol'dok's manual sections")
    state.instanceID = 209
    emit("PLAYER_ENTERING_WORLD")
    check(contains(captureSlash("trash pyramid"), "healer in the middle"), "Zul'Farrak has its own named area")
    state.difficultyID = 201
    check(contains(captureSlash("trash pyramid"), "Unavailable:"), "trash fails closed on unsupported difficulty")
    state.instanceID, state.instanceType, state.difficultyID = 3052, "raid", 243
    check(contains(captureSlash("trash"), "Unavailable:"), "trash rejects a supported raid")
    state.inInstance, state.instanceType, state.instanceID, state.difficultyID = false, "none", 0, 1
    check(contains(captureSlash("trash"), "Unavailable:"), "trash rejects the open world")
    state.inInstance, state.instanceType, state.instanceID = true, "party", 389
    state.instanceName, state.subzone = "Localized Ragefire Chasm", "The Burning Vaults"
    emit("PLAYER_ENTERING_WORLD")
end

do
    local oldLog, oldFaction, oldSecret = C_QuestLog, UnitFactionGroup, issecretvalue
    local active, ready, done = { [7070] = true, [7041] = true, [7028] = true }, {}, {}
    local factionName, reads = "Alliance", 0
    local secret = {}
    issecretvalue = function(value) return value == secret end
    UnitFactionGroup = function(unit) assert(unit == "player"); return factionName end
    C_QuestLog = {
        IsOnQuest = function(id) reads = reads + 1; return active[id] or false end,
        ReadyForTurnIn = function(id) return ready[id] or false end,
        IsQuestFlaggedCompleted = function(id) return done[id] or false end,
        GetQuestObjectives = function(id)
            if id == 7041 then return {{ text = "Vines healed: 3/8", finished = false }} end
            if id == 7028 then return {{ text = secret, finished = false }} end
        end,
    }
    check(contains(captureSlash("help"), "/kwik quests"), "/kwik help documents Maraudon quests")
    local before = reads
    emit("QUEST_LOG_UPDATE") -- Still in Ragefire Chasm.
    check(reads == before and not contains(addon._lastContent, "Maraudon quests"), "other dungeons do not read Maraudon quests")
    state.instanceID = 349
    KwikTipDB.showInDungeon = true
    emit("PLAYER_ENTERING_WORLD")
    check(addon.HUD:IsShown() and contains(addon._lastContent, "Maraudon quests: 3 in your log"), "Maraudon overview shows active quest count")
    check(contains(addon._lastContent, "\nUse /kwik quests"), "Maraudon overview puts the slash command on its own line")
    local guide = captureSlash("quests")
    check(contains(guide, "Shadowshard Rumblers") and contains(guide, "before the purple portal")
        and contains(guide, "Archmage Tervosh") and not contains(guide, "Uthel'nay"), "active Alliance quest uses its giver and outer purple route")
    check(contains(guide, "orange-crystal pool") and contains(guide, "Vylestem Vines") and contains(guide, "Noxxious Scion")
        and contains(guide, "Vines healed: 3/8") and contains(guide, "Talendria"), "active vial quest gives pre-portal and instanced steps and readable progress")
    check(contains(guide, "25 Theradric Crystal Carvings") and not contains(guide, "Legends of Maraudon"), "active guide excludes unaccepted quests and uses Forever carving count")
    active[7070], ready[7041] = false, true
    emit("QUEST_LOG_UPDATE")
    check(contains(addon._lastContent, "Maraudon quests: 2 in your log"), "quest-log event updates the HUD after a quest leaves the log")
    guide = captureSlash("quests")
    check(contains(guide, "Ready to turn in") and contains(guide, "Nijel's Point")
        and not contains(guide, "Noxxious Scion"), "completed objective routes to turn-in instead of back to the vines")
    emit("ENCOUNTER_START", 422, "Noxxion", 1, 5)
    emit("QUEST_LOG_UPDATE")
    check(addon.bossActive and contains(addon._lastContent, "Noxxion") and not contains(addon._lastContent, "Maraudon quests:"), "quest updates do not replace active boss mechanics")
    emit("ENCOUNTER_END", 422, "Noxxion", 1, 5, 1)
    check(contains(addon._lastContent, "Maraudon quests: 2 in your log"), "quest hint returns with overview after the fight")
    KwikTipDB.showInDungeon = false
    emit("ZONE_CHANGED_NEW_AREA")
    check(not addon.HUD:IsShown() and contains(captureSlash("quests"), "Twisted Evils"), "manual quest help works with HUD overview off")
    state.inInstance, state.instanceType, state.instanceID = false, "none", 0
    emit("PLAYER_ENTERING_WORLD")
    factionName, done[7028] = "Horde", true
    guide = captureSlash("Quests PICKUP")
    check(contains(guide, "Uthel'nay") and contains(guide, "Vark Battlescar") and contains(guide, "Selendra")
        and contains(guide, "Olana Brighthoof") and not contains(guide, "Archmage Tervosh") and not contains(guide, "Willow"), "outside pickup guide filters by faction and completed history")
    check(contains(guide, "Cavindra") and contains(guide, "Zaetar's Spirit") and contains(guide, "Celebras the Redeemed"), "pickup guide includes easily missed cave and dungeon starters")
    active = { [7067] = true, [7044] = true, [93404] = true, [96776] = true }
    guide = captureSlash("quests")
    check(contains(guide, "Gelk") and contains(guide, "Magra") and contains(guide, "Kolk") and contains(guide, "Maraudos") and contains(guide, "Veng"), "Pariah guide distinguishes all five khan locations")
    check(contains(guide, "Noxxion") and contains(guide, "Lord Vyletongue") and contains(guide, "Celebras the Cursed"), "Legends guide covers both wings and the merge")
    check(contains(guide, "Rotgrip") and contains(guide, "Landslide"), "Forever-only quests give lower-dungeon landmarks")
    active = { [7046] = true, [7064] = true, [7066] = true }
    ready[7046], ready[7066] = true, true
    guide = captureSlash("quests")
    check(contains(guide, "Celebras the Redeemed after the ritual") and contains(guide, "Keeper Remulos in Moonglade")
        and contains(guide, "Princess Theradras at Zaetar's Grave") and contains(guide, "Selendra"), "scepter, princess and seed lead to the correct next NPC")
    active = {}
    guide = captureSlash("quests")
    check(contains(guide, "No covered") and contains(guide, "in your log"), "a readable empty log is distinguished from unavailable data")
    check(contains(captureSlash("quests nonsense"), "Usage: /kwik quests [pickup]"), "unknown quest subcommands report usage")
    C_QuestLog.IsOnQuest = function() return secret end
    check(contains(captureSlash("quests"), "Quest log unavailable"), "restricted quest reads do not claim an empty log")
    C_QuestLog.IsOnQuest = function() error("unavailable") end
    check(contains(captureSlash("quests"), "Quest log unavailable"), "failed quest reads do not break the slash handler")
    C_QuestLog = nil
    check(contains(captureSlash("quests"), "Quest log unavailable") and contains(captureSlash("quests pickup"), "Cavindra"), "offline pickup guide remains usable without the quest API")
    factionName = nil
    guide = captureSlash("quests pickup")
    check(contains(guide, "Cavindra") and not contains(guide, "Uthel'nay") and not contains(guide, "Archmage Tervosh"), "unknown faction does not suggest opposing-faction quests")
    C_QuestLog, UnitFactionGroup, issecretvalue = oldLog, oldFaction, oldSecret
    state.inInstance, state.instanceType, state.instanceID = true, "party", 389
    emit("PLAYER_ENTERING_WORLD")
end

do
    local oldLog, oldFaction = C_QuestLog, UnitFactionGroup
    local active, ready, complete = { [92753] = true, [168] = true, [155] = true, [7070] = true }, {}, {}
    local faction = "Alliance"
    UnitFactionGroup = function() return faction end
    C_QuestLog = {
        IsOnQuest = function(id) return active[id] or false end,
        IsQuestFlaggedCompleted = function(id) return complete[id] or false end,
        ReadyForTurnIn = function(id) return ready[id] or false end,
        GetQuestObjectives = function(id)
            if id == 168 then return {{ text = "Cards: 1/4", finished = false }} end
        end,
    }
    state.inInstance, state.instanceType, state.instanceID = false, "none", 0
    emit("PLAYER_ENTERING_WORLD")
    local guide = captureSlash("quests")
    check(contains(guide, "Destruction in Deadmines") and contains(guide, "Gilnid") and contains(guide, "Cards: 1/4")
        and contains(guide, "before the portal") and contains(guide, "Shadowshard Fragments")
        and not contains(guide, "The Defias Brotherhood"), "global quest routes use exact active IDs across dungeons, not a same-name prerequisite")
    guide = captureSlash("  QuEsTs  PiCkUp  DeAdMiNeS  ")
    check(contains(guide, "Gryan Stoutmantle") and contains(guide, "Defias Traitor escort")
        and contains(guide, "The Unsent Letter") and not contains(guide, "Destruction in Deadmines")
        and not contains(guide, "Cavindra"), "Deadmines pickup filter lists starters and prerequisites but excludes held and other-dungeon quests")
    active[92753], complete[166] = false, true
    guide = captureSlash("quests pickup deadmines")
    check(contains(guide, "Testing the Wells") and contains(guide, "Explosive Consultation")
        and not contains(guide, "Gryan Stoutmantle"), "pickup names the Forever-specific chain and filters completed quests")
    faction = "Horde"
    guide = captureSlash("quests pickup deadmines")
    check(not contains(guide, "Alba Fairmoon") and contains(guide, "No additional covered pickups"), "Alliance-only Deadmines pickups do not leak to Horde")
    faction = "Alliance"
    active[92753], ready[92753] = true, true
    guide = captureSlash("quests deadmines")
    check(contains(guide, "Ready to turn in: Alba Fairmoon at the Deadmines exit") and not contains(guide, "Gilnid")
        and not contains(guide, "Shadowshard Fragments"), "ready Deadmines quest skips the route and points to the exit instead of its pickup")
    state.inInstance, state.instanceType, state.instanceID = true, "party", 36
    KwikTipDB.showInDungeon = true
    emit("PLAYER_ENTERING_WORLD")
    check(addon.HUD:IsShown() and contains(addon._lastContent, "Deadmines quests: 2 in your log"), "Normal Deadmines overview counts only this dungeon's quests")
    active[168] = false
    emit("QUEST_LOG_UPDATE")
    check(contains(addon._lastContent, "Deadmines quests: 1 in your log"), "Deadmines quest count refreshes on quest-log updates")
    state.difficultyID = 2
    emit("ZONE_CHANGED_NEW_AREA")
    emit("QUEST_LOG_UPDATE")
    check(not contains(addon._lastContent, "Deadmines quests"), "unsupported difficulty has no quest hint")
    C_QuestLog, UnitFactionGroup = oldLog, oldFaction
    KwikTipDB.showInDungeon = false
    state.instanceID, state.difficultyID = 389, 1
    emit("PLAYER_ENTERING_WORLD")
end

do
    local oldLog, oldFaction = C_QuestLog, UnitFactionGroup
    local active, ready = { [1486] = true, [959] = true, [914] = true }, {}
    local faction = "Horde"
    UnitFactionGroup = function() return faction end
    C_QuestLog = {
        IsOnQuest = function(id) return active[id] or false end,
        IsQuestFlaggedCompleted = function() return false end,
        ReadyForTurnIn = function(id) return ready[id] or false end,
    }
    state.inInstance, state.instanceType, state.instanceID = false, "none", 0
    emit("PLAYER_ENTERING_WORLD")
    local guide = captureSlash("quests wailing   caverns")
    check(contains(guide, "20 Deviate Hides") and contains(guide, "Mad Magglish") and contains(guide, "before the portal")
        and contains(guide, "Anacondra") and contains(guide, "Nara Wildmane"), "Wailing Caverns routes show verified counts, pre-portal pickups and boss loot")
    guide = captureSlash("quests pickup wailing caverns")
    check(contains(guide, "Smart Drinks") and contains(guide, "Raptor Horns") and contains(guide, "Mutanus")
        and contains(guide, "Serpentbloom") and not contains(guide, "Deviate Hides"), "Wailing Caverns pickup shows prerequisite and item starter, but not held quests")
    faction = "Alliance"
    guide = captureSlash("quests pickup")
    check(contains(guide, "Wailing Caverns:") and contains(guide, "Ebru") and contains(guide, "Deadmines:")
        and contains(guide, "Maraudon:") and not contains(guide, "Serpentbloom"), "legacy pickup command includes all guides but excludes incompatible faction rows")
    active = { [6981] = true, [1491] = true, [1487] = true }
    guide = captureSlash("quests wailing caverns")
    check(contains(guide, "Sputtervalve in Ratchet") and contains(guide, "Falla Sagewind") and contains(guide, "6 Wailing Essence")
        and contains(guide, "7 each"), "active Wailing Caverns objectives distinguish the shard's intermediate and final stops")
    state.inInstance, state.instanceType, state.instanceID = true, "party", 43
    KwikTipDB.showInDungeon = true
    emit("PLAYER_ENTERING_WORLD")
    check(contains(addon._lastContent, "Wailing Caverns quests: 3 in your log\nUse /kwik quests"), "Wailing Caverns gets a compact Normal-mode quest hint")
    ready[6981] = true
    guide = captureSlash("quests wailing caverns")
    check(contains(guide, "Ready to turn in: Falla Sagewind") and not contains(guide, "Sputtervalve"), "ready shard skips the intermediate step")
    emit("ENCOUNTER_START", 585, "Lady Anacondra", 1, 5)
    active = {}
    emit("QUEST_LOG_UPDATE")
    check(addon.bossActive and not contains(addon._lastContent, "Wailing Caverns quests"), "Wailing Caverns encounter keeps priority on quest refresh")
    emit("ENCOUNTER_END", 585, "Lady Anacondra", 1, 5, 1)
    check(contains(addon._lastContent, "Wailing Caverns quest pickups"), "Wailing Caverns overview resumes with the updated empty log")
    C_QuestLog = nil
    guide = captureSlash("quests pickup wailing caverns")
    check(contains(guide, "Quest status unavailable") and contains(guide, "Nalpak"), "unreadable pickup state is advisory, not an eligibility claim")
    C_QuestLog, UnitFactionGroup = oldLog, oldFaction
    KwikTipDB.showInDungeon = false
    state.instanceID = 389
    emit("PLAYER_ENTERING_WORLD")
end

-- The HUD keeps the reader's scroll offset while the same tip stays up.
do
    local scroll
    for _, object in ipairs(frames) do
        if object.kind == "ScrollFrame" and object.scrollChild == addon.HUDText:GetParent() then scroll = object end
    end
    check(scroll ~= nil, "HUD text sits in a scroll frame")
    local oldAuto, noteKey = KwikTipDB.autoExpand, addon:GetNoteKey()
    local longNote = "SCROLL_NOTE" .. ("\nline"):rep(30)
    KwikTipDB.autoExpand, KwikTipDB.showInDungeon = false, true
    KwikTipDB.notes[noteKey] = longNote
    emit("PLAYER_ENTERING_WORLD")
    local overview = addon._lastContent
    check(contains(overview, "Dungeon overview") and contains(overview, "SCROLL_NOTE")
        and scroll:GetVerticalScrollRange() > 120, "long overview scrolls inside a fixed-height HUD")
    check(scroll:GetVerticalScroll() == 0, "a new tip starts at the top")

    scroll:SetVerticalScroll(120)
    emit("ZONE_CHANGED")
    check(addon._lastContent == overview and scroll:GetVerticalScroll() == 120,
        "zone refresh of the same overview keeps the scroll offset")
    addon:UpdateContent()
    emit("PLAYER_ROLES_ASSIGNED")
    check(addon._lastContent == overview and scroll:GetVerticalScroll() == 120,
        "repeated refreshes of the same overview keep the scroll offset")

    KwikTipDB.notes[noteKey] = "SCROLL_NOTE" .. ("\nline"):rep(6)
    addon:UpdateContent()
    local shorter = scroll:GetVerticalScrollRange()
    check(shorter > 0 and shorter < 120 and scroll:GetVerticalScroll() == shorter,
        "kept scroll offset is clamped when the same tip gets shorter")
    KwikTipDB.notes[noteKey] = nil
    addon:UpdateContent()
    check(scroll:GetVerticalScrollRange() == 0 and scroll:GetVerticalScroll() == 0,
        "scroll offset returns to the top when the tip no longer overflows")

    KwikTipDB.notes[noteKey] = longNote
    addon:UpdateContent()
    scroll:SetVerticalScroll(120)
    captureSlash("boss 1")
    check(contains(addon._lastContent, "Oggleflint") and scroll:GetVerticalScrollRange() > 60
        and scroll:GetVerticalScroll() == 0, "switching from the overview to a boss preview starts at the top")
    scroll:SetVerticalScroll(60)
    local preview = addon._lastContent
    emit("ZONE_CHANGED")
    check(addon._lastContent == preview and scroll:GetVerticalScroll() == 60,
        "refresh of the same boss preview keeps the scroll offset")
    captureSlash("boss 2")
    check(addon._lastContent ~= preview and scroll:GetVerticalScroll() == 0,
        "previewing a different boss starts at the top")
    scroll:SetVerticalScroll(60)
    captureSlash("boss clear")
    check(addon._lastContent == overview and scroll:GetVerticalScroll() == 0,
        "returning from a boss preview to the overview starts at the top")

    scroll:SetVerticalScroll(120)
    emit("ENCOUNTER_START", 2732, "Oggleflint", 1, 5)
    check(addon.bossActive and scroll:GetVerticalScroll() == 0, "an encounter tip replacing the overview starts at the top")
    scroll:SetVerticalScroll(60)
    emit("PLAYER_ROLES_ASSIGNED")
    check(addon.bossActive and scroll:GetVerticalScroll() == 60, "refresh during an encounter keeps the scroll offset")
    emit("ENCOUNTER_END", 2732, "Oggleflint", 1, 5, 0)
    check(addon._lastContent == overview and scroll:GetVerticalScroll() == 0,
        "the overview returning after a wipe starts at the top")

    KwikTipDB.notes[noteKey] = nil
    KwikTipDB.autoExpand, KwikTipDB.showInDungeon = oldAuto, false
    emit("PLAYER_ENTERING_WORLD")
end

-- Ambiguous match in Lower Blackrock Spire ("lord" matches Highlord Wyrmthalak and Overlord Wyrmthalak).
state.instanceID = 229
emit("PLAYER_ENTERING_WORLD")
local ambigOut = captureSlash("boss lord")
check(contains(ambigOut, "Multiple bosses match") and addon._manualBossPreview == nil
    and not addon.HUD:IsShown(),
    "/kwik boss refuses to guess on ambiguous boss names")

do
    local function click(button)
        button:GetScript("OnClick")(button)
    end
    local function checkWing(expected, label)
        local actual = {}
        for _, row in ipairs(ui.rows) do
            if row:IsShown() and row._boss then
                actual[#actual + 1] = row._boss.encounterID
            end
        end
        check(table.concat(actual, ",") == expected, label)
    end

    addon:ToggleConfig()
    click(ui.dropBtn)
    check(ui.dropList:IsShown() and ui.wingButtons and ui.wingButtons.lower:IsShown(),
        "Blackrock Spire offers manual wing filters in the picker")
    checkWing("267,268,269,270,271,272,274,273,275,3062,3063,3068,3069,3070,3761", "Spire starts with all bosses")
    click(ui.wingButtons.upper)
    checkWing("3062,3063,3068,3069,3070", "Upper filter shows only Upper Spire in data order")
    click(ui.rows[1])
    check(addon.HUD:IsShown() and contains(addon._lastContent, "Pyroguard Emberseer"),
        "choosing an Upper row previews its actual encounter")
    click(ui.dropBtn)
    click(ui.wingButtons.lower)
    checkWing("267,268,269,270,271,272,274,273,275,3761", "Lower filter has no stale Upper rows and lists the Lower summon")
    check(contains(addon._lastContent, "Pyroguard Emberseer"), "filtering the list does not replace a selected preview")
    captureSlash("boss clear")
    check(contains(captureSlash("boss 10"), "Pyroguard Emberseer") and contains(addon._lastContent, "Pyroguard Emberseer"),
        "slash numbering is independent of manual wing filter")
    emit("ENCOUNTER_START", 3062, "Real Upper event", 1, 10)
    check(addon.bossActive and addon._manualBossPreview == nil and contains(addon._lastContent, "Real Upper event"),
        "Upper events take over even with Lower selected")
    emit("PLAYER_REGEN_DISABLED")
    check(not ui.dropList:IsShown(), "combat closes the filtered picker")
    emit("ENCOUNTER_END", 3062, "Real Upper event", 1, 10, 1)
    emit("PLAYER_REGEN_ENABLED")
    click(ui.dropBtn)
    check(ui.dropList:IsShown(), "filtered picker reopens after combat")
    click(ui.wingButtons.all)
    checkWing("267,268,269,270,271,272,274,273,275,3062,3063,3068,3069,3070,3761", "All restores both wings")
    click(ui.wingButtons.upper)
    state.instanceID = 389
    emit("PLAYER_ENTERING_WORLD")
    check(not ui.wingButtons.lower:IsShown(), "no wing filter in Ragefire Chasm")
    state.instanceID = 229
    emit("PLAYER_ENTERING_WORLD")
    checkWing("267,268,269,270,271,272,274,273,275,3062,3063,3068,3069,3070,3761", "re-entry resets the manual filter")

    local function clickWing(label)
        local found
        for _, button in ipairs(frames) do
            if button.kind == "Button" and button.parent == ui.dropList
                and button:IsShown() and button:GetText() == label then
                found = button
                break
            end
        end
        check(found ~= nil, "Hyjal shows the " .. label .. " filter control")
        local _, _, _, x, y = found:GetPoint()
        local _, _, _, _, scrollY = ui.scroll:GetPoint()
        check(x >= 0 and x + found:GetWidth() <= ui.dropList:GetWidth()
            and y < 0 and y - found:GetHeight() >= scrollY, label .. " stays in the filter lane above boss rows")
        check(found:IsEnabled(), label .. " is clickable when not selected")
        click(found)
        check(not found:IsEnabled(), label .. " shows its selected state")
    end

    -- Change directly from one grouped instance to the next, with the picker open.
    click(ui.wingButtons.lower)
    state.instanceID, state.instanceType, state.difficultyID = 2981, "raid", 242
    emit("PLAYER_ENTERING_WORLD")
    if not ui.dropList:IsShown() then click(ui.dropBtn) end
    local allHyjal = "3337,3344,3339,3340,3338,3345,3346,3341,3342,3343,3347,3348,3349"
    checkWing(allHyjal, "Hyjal starts with all thirteen bosses after leaving a filtered Spire")
    check(not ui.wingButtons.lower:IsShown() and not ui.wingButtons.upper:IsShown(), "Spire filters are hidden in Hyjal")
    ui.scroll:SetVerticalScroll(40)
    clickWing("Verdant Labyrinth")
    checkWing("3344,3339,3340", "Verdant Labyrinth shows its three encounters in data order")
    check(ui.scroll:GetVerticalScroll() == 0, "changing filters resets the list's scroll position")
    click(ui.rows[3])
    check(addon.HUD:IsShown() and contains(addon._lastContent, "Sylvestris and Stormwraith"),
        "clicking the third Verdant row previews its actual encounter")
    click(ui.dropBtn)
    clickWing("Undergrove")
    checkWing("3338,3345,3346", "Undergrove shows its three encounters in data order")
    check(contains(addon._lastContent, "Sylvestris and Stormwraith"), "changing Hyjal filters keeps an existing preview")
    clickWing("Southern Peaks")
    checkWing("3341,3342,3343", "Southern Peaks shows its three encounters under their client identities")
    clickWing("Rootspire")
    checkWing("3337,3347,3348,3349", "Rootspire includes the opening guardian and the three final encounters")
    clickWing("All")
    checkWing(allHyjal, "All restores every Hyjal row in the same order")
    clickWing("Southern Peaks")

    check(contains(captureSlash("boss 13"), "The Wild King") and contains(addon._lastContent, "Assimilation"),
        "Hyjal slash numbering still spans all bosses under a filtered picker")
    emit("ENCOUNTER_START", 3345, "Real Gharalis event", 242, 20)
    check(addon.bossActive and addon._manualBossPreview == nil and contains(addon._lastContent, "Real Gharalis event")
        and contains(addon._lastContent, "Reeking Miasma"), "a real encounter outside the selected wing takes over")
    emit("PLAYER_REGEN_DISABLED")
    check(not ui.dropList:IsShown(), "combat closes the Hyjal picker")
    emit("ENCOUNTER_END", 3345, "Real Gharalis event", 242, 20, 1)
    emit("PLAYER_REGEN_ENABLED")
    check(not addon.HUD:IsShown() and addon._manualBossPreview == nil, "Hyjal does not advance or restore a preview after combat")
    click(ui.dropBtn)
    checkWing("3341,3342,3343", "combat does not change the selected list filter")

    state.inInstance, state.instanceType, state.instanceID = false, "none", 0
    emit("ZONE_CHANGED_NEW_AREA")
    check(not ui.dropList:IsShown(), "leaving Hyjal closes the picker")
    checkWing("", "leaving Hyjal clears playable rows")
    state.inInstance, state.instanceType, state.instanceID = true, "raid", 2981
    emit("PLAYER_ENTERING_WORLD")
    click(ui.dropBtn)
    checkWing(allHyjal, "re-entering Hyjal resets to All")
    clickWing("Rootspire")
    state.difficultyID = 243
    emit("ZONE_CHANGED_NEW_AREA")
    check(not ui.dropList:IsShown() and not ui.dropBtn:IsEnabled(), "Hyjal filters are unavailable on unsupported difficulty")
    state.difficultyID = 242
    emit("ZONE_CHANGED_NEW_AREA")
    click(ui.dropBtn)
    checkWing(allHyjal, "returning from unsupported difficulty resets to All")

    state.instanceType, state.difficultyID = "party", 1
    addon:ToggleConfig()
end

-- 4. Persistent Tip Window ON restores overview + personal note when cleared.
state.instanceID, state.subzone = 389, ""
KwikTipDB.showInDungeon = true
KwikTipDB.notes["389"] = "RAGEFIRE_PREVIEW_NOTE"
emit("PLAYER_ENTERING_WORLD")
check(contains(addon._lastContent, ragefire.overview), "overview renders with Persistent Tip Window ON")
captureSlash("boss 1")
check(contains(addon._lastContent, ragefire.bosses[1].tip)
    and not contains(addon._lastContent, ragefire.overview),
    "manual boss preview replaces overview while active")
check(contains(addon._lastContent, "RAGEFIRE_PREVIEW_NOTE"),
    "manual boss preview includes the existing personal note")
do
    local before = addon._lastContent
    local prep = captureSlash(" PREP ")
    check(contains(prep, ragefire.overview) and not contains(prep, "RAGEFIRE_PREVIEW_NOTE")
        and addon._lastContent == before, "local prep leaves preview and notes alone")
end
do
    saveHudNote("EDITED_PREVIEW_NOTE")
    check(KwikTipDB.notes["389"] == "EDITED_PREVIEW_NOTE"
        and contains(addon._lastContent, "EDITED_PREVIEW_NOTE")
        and not contains(addon._lastContent, "RAGEFIRE_PREVIEW_NOTE"),
        "saving a note through the UI refreshes the active boss preview")
end
captureSlash("boss clear")
check(contains(addon._lastContent, ragefire.overview)
    and contains(addon._lastContent, "EDITED_PREVIEW_NOTE"),
    "clearing manual preview restores overview and saved personal note")
KwikTipDB.notes["389"] = nil
KwikTipDB.showInDungeon = false
emit("PLAYER_ENTERING_WORLD")

-- 5. Disable Tips (persistentHide) hides HUD even when preview is selected.
KwikTipDB.persistentHide = true
captureSlash("boss 1")
check(addon._manualBossPreview ~= nil and not addon.HUD:IsShown(),
    "Disable Tips keeps HUD hidden while manual preview is selected")
KwikTipDB.persistentHide = false
addon:UpdateVisibility()
check(addon.HUD:IsShown() and contains(addon._lastContent, ragefire.bosses[1].tip),
    "unchecking Disable Tips reveals the active manual boss preview")
addon:ClearBossPreview()

-- 6. Combat lockdown / combat state blocks picking; leaving combat clears preview.
local prevInCombatLockdown = InCombatLockdown
InCombatLockdown = function() return true end
local okCombat, errCombat = addon:PreviewBoss(1)
check(not okCombat and contains(errCombat, "combat") and addon._manualBossPreview == nil
    and not addon.HUD:IsShown(),
    "InCombatLockdown blocks PreviewBoss")
check(contains(captureSlash("prep"), "combat"), "prep stays quiet about tactics in combat")
check(contains(captureSlash("boss 1"), "combat") and addon._manualBossPreview == nil,
    "InCombatLockdown blocks /kwik boss pick")
addon:ToggleConfig()
check(ui.dropBtn:GetText() == "In combat" and contains(ui.statusText:GetText(), "combat"),
    "config picker reflects combat lockdown state")
ui.dropBtn:GetScript("OnClick")(ui.dropBtn)
check(not ui.dropList:IsShown(), "dropdown cannot open during combat lockdown")
addon:ToggleConfig()
InCombatLockdown = prevInCombatLockdown

-- Start preview out of combat, open dropdown, then enter and leave combat without encounter.
addon:ToggleConfig()
ui.dropBtn:GetScript("OnClick")(ui.dropBtn)
check(ui.dropList:IsShown(), "dropdown opens out of combat")
emit("PLAYER_REGEN_DISABLED")
check(not ui.dropList:IsShown() and ui.dropBtn:GetText() == "In combat",
    "entering combat closes boss dropdown and disables picking")
addon:ToggleConfig()
check(not addon:PreviewBoss(2), "PLAYER_REGEN_DISABLED blocks picking even if InCombatLockdown stub is false")
emit("PLAYER_REGEN_ENABLED")
check(addon:PreviewBoss(2) and addon.HUD:IsShown(), "out-of-combat picking succeeds after PLAYER_REGEN_ENABLED")
emit("PLAYER_REGEN_DISABLED")
check(addon._manualBossPreview == nil and addon._lastContent == "" and not addon.HUD:IsShown(),
    "entering combat clears manual preview immediately without a stale tip")
emit("PLAYER_REGEN_ENABLED")
check(addon._manualBossPreview == nil and addon._lastContent == "" and not addon.HUD:IsShown(),
    "leaving combat clears manual boss preview and leaves no stale tip")

-- 7. Real ENCOUNTER_START overrides manual preview; ENCOUNTER_END clears without stale tip.
for _, showOverview in ipairs({ false, true }) do
    KwikTipDB.showInDungeon = showOverview
    emit("PLAYER_ENTERING_WORLD")
    addon:PreviewBoss(2) -- Taragaman
    check(contains(addon._lastContent, ragefire.bosses[2].tip), "pre-pull preview active before pull")
    emit("PLAYER_REGEN_DISABLED")
    check(addon._manualBossPreview == nil and not contains(addon._lastContent, ragefire.bosses[2].tip),
        "combat start clears the pre-pull tip before encounter start")
    emit("ENCOUNTER_START", ragefire.bosses[1].encounterID, "Oggleflint Live", 1, 5)
    check(addon._manualBossPreview == nil and addon.bossActive
        and contains(addon._lastContent, ragefire.bosses[1].tip)
        and not contains(addon._lastContent, ragefire.bosses[2].tip),
        "real ENCOUNTER_START overrides and clears manual boss preview")
    emit("ENCOUNTER_END", ragefire.bosses[1].encounterID, "Oggleflint Live", 1, 5, 1)
    emit("PLAYER_REGEN_ENABLED")
    check(addon._manualBossPreview == nil and not addon.bossActive
        and not contains(addon._lastContent, ragefire.bosses[2].tip),
        "ENCOUNTER_END does not fall back to stale manual preview")
    if showOverview then
        check(contains(addon._lastContent, ragefire.overview), "ENCOUNTER_END returns to overview when enabled")
    else
        check(addon._lastContent == "" and not addon.HUD:IsShown(), "ENCOUNTER_END hides HUD when overview is off")
    end
end

-- Also cover ENCOUNTER_START arriving before the combat event.
KwikTipDB.showInDungeon = false
emit("PLAYER_ENTERING_WORLD")
check(addon:PreviewBoss(2), "preview can be selected before direct encounter start")
emit("ENCOUNTER_START", ragefire.bosses[1].encounterID, "Oggleflint Live", 1, 5)
check(addon._manualBossPreview == nil and addon.bossActive
    and contains(addon._lastContent, ragefire.bosses[1].tip)
    and not contains(addon._lastContent, ragefire.bosses[2].tip),
    "direct encounter start overrides a still-active manual preview")
emit("ENCOUNTER_END", ragefire.bosses[1].encounterID, "Oggleflint Live", 1, 5, 1)

-- Unrecognized ENCOUNTER_START also clears an active manual preview instead of leaving stale tip.
KwikTipDB.showInDungeon = false
emit("PLAYER_ENTERING_WORLD")
addon:PreviewBoss(2)
emit("ENCOUNTER_START", 994999, "Unknown Rare", 1, 5)
check(addon._manualBossPreview == nil and not addon.bossActive
    and addon._lastContent == "" and not addon.HUD:IsShown(),
    "unrecognized ENCOUNTER_START clears manual preview instead of leaving stale tip")
emit("ENCOUNTER_END", 994999, "Unknown Rare", 1, 5, 0)
check(addon._manualBossPreview == nil and addon._lastContent == "" and not addon.HUD:IsShown(),
    "ENCOUNTER_END after unrecognized encounter leaves no stale tip")

-- 8. Leaving instance/zone clears manual preview (PLAYER_ENTERING_WORLD, ZONE_CHANGED_NEW_AREA, ZONE_CHANGED).
addon:PreviewBoss(2)
state.inInstance, state.instanceType, state.instanceID = false, "none", 0
emit("PLAYER_ENTERING_WORLD")
check(addon._manualBossPreview == nil and addon._lastContent == "" and not addon.HUD:IsShown(),
    "leaving instance via PLAYER_ENTERING_WORLD clears manual preview")

state.inInstance, state.instanceType, state.instanceID = true, "party", 389
emit("PLAYER_ENTERING_WORLD")
addon:PreviewBoss(2)
state.inInstance, state.instanceType, state.instanceID = false, "none", 0
emit("ZONE_CHANGED_NEW_AREA")
check(addon._manualBossPreview == nil and addon._lastContent == "" and not addon.HUD:IsShown(),
    "leaving instance via ZONE_CHANGED_NEW_AREA clears manual preview")

state.inInstance, state.instanceType, state.instanceID = true, "party", 389
emit("PLAYER_ENTERING_WORLD")
addon:PreviewBoss(2)
state.instanceID = 34 -- changed instance without loading screen
emit("ZONE_CHANGED")
check(addon._manualBossPreview == nil and addon._lastContent == "" and not addon.HUD:IsShown(),
    "instance change via ZONE_CHANGED clears manual preview without stale tip")

KwikTipDB.showInDungeon = false
state.inInstance, state.instanceType, state.instanceID, state.difficultyID = false, "none", 0, 1
emit("PLAYER_ENTERING_WORLD")

-- Empty/unsupported routes must work before tests add any fixture data.
state.inInstance, state.instanceType, state.instanceID = true, "party", 990001
state.instanceName, state.subzone, state.mapID = "Unknown fixture instance", "Unknown area", 990002
emit("PLAYER_ENTERING_WORLD")
check(addon._lastContent == "" and not addon.HUD:IsShown(),
    "unsupported instance has no content and remains hidden")
emit("ENCOUNTER_START", 990003, "Unknown fixture boss", 1, 5)
check(not addon.bossActive and not addon.HUD:IsShown(), "unknown encounter does not activate HUD")
emit("ENCOUNTER_END", 990003, "Unknown fixture boss", 1, 5, 0)

-- Fixtures are intentionally synthetic high IDs, unrelated to Hall of Thanes.
local boss1 = { encounterID = 991003, name = "Synthetic first boss", tip = "SYNTHETIC_FIRST_TIP" }
local boss2 = { encounterID = 991004, name = "Synthetic second boss", tip = "SYNTHETIC_SECOND_TIP" }
local dungeon = {
    instanceID = 991001, uiMapID = 991002, name = "Synthetic dungeon", mythicPlus = false,
    difficultyIDs = { 1 },
    bosses = { boss1, boss2 },
    areas = {
        { id = "991001:1", subzone = "Synthetic corridor", tip = "SYNTHETIC_CORRIDOR_TIP" },
        { id = "991001:2", subzone = "Synthetic boss room", bossIndex = 1 },
    },
}
-- Production indexes must already exist. Build new fixture indexes through the
-- shipped initializer rather than implementing or preseeding its tables here.
check(type(addon.BuildRuntimeIndexes) == "function", "package exposes runtime index initialization")
addon.DUNGEONS = { dungeon }
addon:BuildRuntimeIndexes()
check(addon.DUNGEON_BY_INSTANCEID[dungeon.instanceID] == dungeon,
    "production initializer indexes synthetic instance")
check(addon.DUNGEON_BY_UIMAPID[dungeon.uiMapID] == dungeon,
    "production initializer indexes synthetic UI map")
check(addon.BOSS_BY_ENCOUNTERID[boss1.encounterID].boss == boss1,
    "production initializer indexes synthetic encounter")
local savedID = dungeon.instanceID
dungeon.instanceID = 0
check(not pcall(addon.BuildRuntimeIndexes, addon), "initializer rejects placeholder zero IDs")
dungeon.instanceID = savedID
addon.DUNGEONS = { dungeon, { instanceID = savedID, bosses = {} } }
check(not pcall(addon.BuildRuntimeIndexes, addon), "initializer rejects duplicate instance identities")
addon.DUNGEONS = { dungeon }
addon:BuildRuntimeIndexes()
state.instanceID, state.mapID = dungeon.instanceID, dungeon.uiMapID
state.instanceName, state.subzone = "Localized synthetic dungeon", "Synthetic corridor"
emit("ZONE_CHANGED_NEW_AREA")
check(contains(addon._lastContent, "SYNTHETIC_CORRIDOR_TIP"), "production detection routes by instance ID")
check(contains(addon._lastContent, state.instanceName), "area header uses localized client instance name")
check(addon.HUD:IsShown(), "matched area shows actual HUD")
state.instanceID = 992001
emit("ZONE_CHANGED_NEW_AREA")
check(contains(addon._lastContent, "SYNTHETIC_CORRIDOR_TIP"), "production detection routes by UI map fallback")
state.mapID = 992002
emit("ZONE_CHANGED_NEW_AREA")
check(addon._lastContent == "" and not addon.HUD:IsShown(),
    "same subzone text in another instance/map does not leak a tip")
emit("ENCOUNTER_START", boss1.encounterID, "Wrong-instance synthetic boss", 1, 5)
check(not addon.bossActive and not addon.HUD:IsShown(),
    "known encounter from another instance does not activate HUD")
emit("ENCOUNTER_END", boss1.encounterID, "Wrong-instance synthetic boss", 1, 5, 0)
state.instanceID, state.mapID = dungeon.instanceID, dungeon.uiMapID
state.subzone = "Synthetic boss room"
emit("ZONE_CHANGED")
check(contains(addon._lastContent, "SYNTHETIC_FIRST_TIP"), "production subzone event previews the associated boss")
state.subzone = "Synthetic corridor"
emit("ENCOUNTER_START", boss1.encounterID, "Localized synthetic boss", 1, 5)
check(addon.bossActive and contains(addon._lastContent, "SYNTHETIC_FIRST_TIP"),
    "production encounter event locks the first boss tip")
check(contains(addon._lastContent, "Localized synthetic boss"), "boss header uses localized encounter event name")
check(KwikTipDB.encounterLog[#KwikTipDB.encounterLog].encounterID == boss1.encounterID,
    "production encounter logger records the event")
captureSlash("compact on")
emit("ZONE_CHANGED")
check(contains(addon._lastContent, "SYNTHETIC_FIRST_TIP"), "area changes preserve a boss tip without a compact card")
captureSlash("compact off")
emit("ENCOUNTER_END", boss1.encounterID, "Localized synthetic boss", 1, 5, 1)
check(not addon.bossActive and contains(addon._lastContent, "SYNTHETIC_SECOND_TIP"),
    "successful encounter advances to the next authored boss")
emit("ENCOUNTER_START", boss1.encounterID, "Localized synthetic boss", 1, 5)
emit("ENCOUNTER_END", boss1.encounterID, "Localized synthetic boss", 1, 5, 0)
check(contains(addon._lastContent, "SYNTHETIC_CORRIDOR_TIP"), "wipe restores production area routing")
emit("ENCOUNTER_START", boss1.encounterID, "Localized synthetic boss", 1, 5)
state.inInstance, state.instanceType, state.instanceID, state.mapID = false, "none", 0, nil
emit("PLAYER_ENTERING_WORLD")
check(not addon.bossActive and addon._lastContent == "" and not addon.HUD:IsShown(),
    "teleport out without encounter end clears stale boss state and HUD")
state.inInstance, state.instanceType = true, "party"
state.instanceID, state.mapID = dungeon.instanceID, dungeon.uiMapID
emit("PLAYER_ENTERING_WORLD")
check(contains(addon._lastContent, "SYNTHETIC_CORRIDOR_TIP"),
    "reentering after an interrupted fight restores normal routing")
KwikTipDB.persistentHide = true
addon:UpdateVisibility()
check(not addon.HUD:IsShown(), "Disable Tips hides the HUD")
KwikTipDB.persistentHide = false
state.inInstance, state.instanceType = false, "none"
emit("PLAYER_ENTERING_WORLD")
check(addon._lastContent == "" and not addon.HUD:IsShown(), "leaving the instance clears content and HUD")
check(_G.KwikTip == nil, "runtime never publishes a global addon namespace")

io.write(string.format("Forever offline runtime (%s): %d assertions passed\n", locale, checks))
