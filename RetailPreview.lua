-- Retail-only, transient boss preview and local instance preparation.
local ADDON_NAME, KwikTip = ...
local L = KwikTip.L
local prefix = "|cff00ff00KwikTip|r "
local preview

-- Match Retail Core's supported instance types and ID-first map fallback.
local function CurrentInstance()
    if not KwikTipDB then return end
    local inside, kind = IsInInstance()
    if not inside or (kind ~= "party" and kind ~= "raid"
        and not (kind == "scenario" and KwikTipDB.delves)) then return end

    local title, _, difficultyID, _, _, _, _, instanceID = GetInstanceInfo()
    local dungeon = KwikTip.DUNGEON_BY_INSTANCEID[instanceID]
    if not dungeon then
        dungeon = KwikTip.DUNGEON_BY_UIMAPID[C_Map.GetBestMapForUnit("player")]
    end
    if dungeon then
        return dungeon, title and title ~= "" and title or dungeon.name, difficultyID, instanceID
    end
end

local function InFight()
    -- The encounter can start before the combat lockdown arrives.
    return KwikTip._activeEncounterID ~= nil or KwikTip.bossActive or InCombatLockdown()
end

local function CanPreview()
    local dungeon, _, difficultyID, instanceID = CurrentInstance()
    return dungeon and preview.dungeon == dungeon and preview.difficultyID == difficultyID
        and preview.instanceID == instanceID and not KwikTipDB.persistentHide and not InFight()
end

local UpdateContent = KwikTip.UpdateContent
local UpdateVisibility = KwikTip.UpdateVisibility

local function DropPreview()
    if not preview then return false end
    preview = nil
    KwikTip:SetContent("")
    UpdateContent(KwikTip)
    return true
end

local function RenderPreview()
    local content = KwikTip._FormatBossContent(preview.dungeon, preview.boss, preview.difficultyID)
    KwikTip:SetContent(KwikTip._AppendUserNote(content))
end

function KwikTip:UpdateContent()
    if not preview then return UpdateContent(self) end
    if not CanPreview() then
        DropPreview()
        self:UpdateVisibility()
    else
        -- The normal refresh path also handles edits from the HUD's note editor.
        RenderPreview()
    end
end

function KwikTip:UpdateVisibility()
    if preview then
        if self.previewActive then
            -- The existing settings demo has taken ownership of the HUD.
            preview = nil
        elseif not CanPreview() then
            DropPreview()
        else
            -- Reuse the HUD's visibility rules without owning the demo toggle.
            local previous = self.previewActive
            self.previewActive = true
            UpdateVisibility(self)
            self.previewActive = previous
            return
        end
    end
    UpdateVisibility(self)
end

local OnEncounterStart = KwikTip.OnEncounterStart
function KwikTip:OnEncounterStart(...)
    -- Drop even for unrecognized encounters, which may not paint their own tip.
    if DropPreview() then self:UpdateVisibility() end
    return OnEncounterStart(self, ...)
end

local lifecycle = CreateFrame("Frame")
lifecycle:RegisterEvent("PLAYER_REGEN_DISABLED")
lifecycle:RegisterEvent("PLAYER_ENTERING_WORLD")
lifecycle:SetScript("OnEvent", function()
    if DropPreview() then KwikTip:UpdateVisibility() end
end)

local function MatchBoss(bosses, query)
    if query:match("^%d+$") then return bosses[tonumber(query)] end
    local exact, partial, partialCount
    for _, boss in ipairs(bosses) do
        local name = boss.name:lower()
        if name == query then
            if exact then return end
            exact = boss
        elseif name:find(query, 1, true) then
            partial = boss
            partialCount = (partialCount or 0) + 1
        end
    end
    return exact or (partialCount == 1 and partial or nil)
end

local function BossCommand(query, dungeon, title, difficultyID, instanceID)
    if not dungeon.bosses or #dungeon.bosses == 0 then
        print(prefix .. L.RETAIL_BOSS_NONE)
    elseif query == "" then
        print(prefix .. string.format(L.RETAIL_BOSS_LIST, title))
        for index, boss in ipairs(dungeon.bosses) do
            print(string.format("  [%d] %s", index, boss.name))
        end
        print(L.RETAIL_CMD_BOSS)
    else
        local boss = MatchBoss(dungeon.bosses, query)
        if not boss then
            print(prefix .. L.RETAIL_BOSS_NO_MATCH)
            return
        end
        if KwikTip.previewActive then KwikTip:ClearPreview() end
        preview = { dungeon = dungeon, boss = boss, difficultyID = difficultyID, instanceID = instanceID }
        RenderPreview()
        KwikTip:UpdateVisibility()
    end
end

local function PrintPreparation(dungeon, title)
    print(prefix .. title)
    if dungeon.overview and dungeon.overview ~= "" then
        print(dungeon.overview)
        return
    end

    -- The current Retail data mostly has location, boss and trash records,
    -- not a dedicated overview. Point to the exact authored guidance available.
    if dungeon.location and dungeon.location ~= "" then
        print(string.format(L.RETAIL_PREP_LOCATION, dungeon.location))
    end
    if dungeon.bosses and #dungeon.bosses > 0 then print(L.RETAIL_PREP_BOSS) end
    for _, mob in ipairs(dungeon.trash or {}) do
        if mob.section then
            print(L.RETAIL_PREP_TRASH)
            break
        end
    end
end

local previousSlash = SlashCmdList.KWIKTIP
SlashCmdList.KWIKTIP = function(message)
    local command, query = (message or ""):lower():match("^%s*(%S*)%s*(.-)%s*$")
    if command ~= "boss" and command ~= "prep" then
        previousSlash(message)
        if command == "help" and query == "" then
            print(L.RETAIL_CMD_BOSS)
            print(L.RETAIL_CMD_PREP)
        end
        return
    end
    if command == "boss" and query == "clear" then
        if DropPreview() then KwikTip:UpdateVisibility() end
        return
    end
    if command == "prep" and query ~= "" then
        print(L.RETAIL_CMD_PREP)
        return
    end
    if InFight() then
        print(prefix .. L.RETAIL_PREVIEW_COMBAT)
        return
    end
    if KwikTipDB and KwikTipDB.persistentHide then
        print(prefix .. L.RETAIL_PREVIEW_DISABLED)
        return
    end
    local dungeon, title, difficultyID, instanceID = CurrentInstance()
    if not dungeon then
        print(prefix .. L.RETAIL_PREVIEW_UNAVAILABLE)
    elseif command == "prep" then
        PrintPreparation(dungeon, title)
    else
        BossCommand(query, dungeon, title, difficultyID, instanceID)
    end
end
