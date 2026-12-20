-- Retail only: short cues for active encounters, never for previews.
local ADDON_NAME, KwikTip = ...
local L = KwikTip.L
KwikTip.DEFAULTS.compactCombat = false

function KwikTip:SetCompactCombat(enabled)
    KwikTipDB.compactCombat = enabled == true
    if self.compactCombatCB then self.compactCombatCB:SetChecked(KwikTipDB.compactCombat) end
    if self.bossActive then self:UpdateContent() end
end

function KwikTip:CompactCommand(arg)
    if arg == "on" or arg == "off" then
        self:SetCompactCombat(arg == "on")
    elseif arg then
        print(L.CMD_COMPACT)
        return
    end
    print("|cff00ff00KwikTip|r " .. L.CHECK_COMPACT .. ": " .. (KwikTipDB.compactCombat and L.ENABLED or L.DISABLED))
end

-- Condensed from the corresponding DungeonData.lua tip and role notes.
-- Keep these separate: attaching structured notes to a boss can hide its full tip.
local cards = {
    -- Murder Row
    [3101] = {
        general = "Dodge Fel Nova and Fel Spray. Dispel Corroding Spittle.",
        interrupt = "CC or kick Mirror Images.",
        tank = "Purge Felshield; face Nibbles away.",
        healer = "Save CDs for Destabilized at 20%.",
        dps = "Focus Nibbles at ~20%; burst during Destabilized.",
    },
    [3102] = {
        general = "Murder in a Row: stand in your own barrel's safe zone. Dodge Same-Day Delivery.",
        tank = "Defensive and poison dispel for Envenom.",
        healer = "Save CDs for Killing Spree, especially with Freight up.",
        dps = "Aim Fire Bomb at Fel-Infused Freight.",
    },
    [3103] = {
        general = "Drop Axe Toss beside the boss. Spread for Infernal Crush.",
        tank = "Face Legion Strike away. Kite Demonic Rage along the edge.",
        healer = "Use CDs when Infernal Crush overlaps Demonic Rage.",
        dps = "Kill the Legion Axe fast. Burst during Demonic Rage.",
    },
    [3105] = {
        general = "Take the gateway after Malefic Wave finishes casting.",
        interrupt = "Rotate Chaos Bolt kicks; stop Felfire Burst.",
        tank = "Move away from the Infernal; pick up Vilefiends.",
        healer = "Cover Searing Fel Flame pulses.",
        dps = "Cleave imps before Malefic Wave hits them.",
    },
    -- Den of Nalorakk
    [3207] = {
        general = "Dodge Bonespike Slam. Soak Rotten Mushrooms within 12s; share soaks.",
        healer = "Pre-heal Hearty Bellow. Dispel Toxic Spores.",
        dps = "Clear extra soaks after the mushroom pile.",
    },
    [3208] = {
        general = "Bait Raging Squall together, then rotate. Soak Rimeshatter on add deaths.",
        interrupt = "Kick Winter's Shroud.",
        tank = "Position near a snow pile for Frozen Tempest.",
        healer = "Dispel Glacial Torment. Save CDs for Frozen Tempest.",
        dps = "Dodge Frostspike circles and kill the adds.",
    },
    [3209] = {
        general = "Hide behind Zul'jarra's shield for 3 hits, then soak Slam. Block charging echoes.",
        healer = "Use CDs for Overwhelming Onslaught.",
        dps = "Form a ring around Zul'jarra during Fury of the War God.",
    },
    -- The Blinding Vale
    [3199] = {
        general = "Beam: tank + 2 soak the 3 Loam circles, then leave. Dodge Dash.",
        interrupt = "Rotate kicks on Light Bolt.",
        tank = "Defensive for Bedrock Slam. Move off scorched ground.",
    },
    [3200] = {
        general = "Gaze: kite Ikuzz over roots. Avoid old roots during Stomp, then group for new roots.",
        healer = "Save CDs for Thorncaller Roar.",
        dps = "Group after Stomp and cleave roots.",
    },
    [3201] = {
        general = "Dodge Lightfall and Lightfire tornadoes. Spread for Pulverizing Strikes.",
        interrupt = "Kick Warden's Wrath.",
        tank = "Watch Mangling Claws in bear form.",
        healer = "Clear Thrash bleeds; save CDs for below 40%.",
    },
    [3202] = {
        general = "Share Essence orbs before they reach the boss. Avoid the beam and puddles.",
        interrupt = "Kick Lightspore Shot.",
        tank = "Defensive or bleed cleanse for Thornspike.",
        healer = "Keep everyone topped through Oozing Xylem.",
        dps = "Cleave lashers; aim the beam over dormant ones.",
    },
    -- Voidscar Arena
    [3285] = {
        general = "Spread near the edge for Nether Dash. Cluster shade puddles, rotate and dodge orbs.",
        tank = "Defensive for Void Blast; avoid knockback into puddles.",
    },
    [3286] = {
        general = "Stay close to sidestep Noxious Breath. Avoid poison pools.",
        tank = "Kite the Toxic Creeper. Defensive for Hulking Claw.",
        healer = "Cover Poison Splash group damage.",
        dps = "Swap to the Toxic Creeper after Monstrous Roar.",
    },
    [3287] = {
        general = "Spread for Cosmic Crash. Avoid Singularities; run out for Void Cascade.",
        tank = "Face Dark Waves away.",
        dps = "Kite Gravitic Orbs through Singularities.",
    },
    -- Kings' Rest
    [2139] = {
        general = "Group Spit Gold puddles together. Use defensives for Serpentine Gust.",
        tank = "Tail Thrash is manageable.",
        healer = "Save CDs for the Gust channel.",
        dps = "Slow, CC and cleave Animated Gold before it reaches the boss.",
    },
    [2142] = {
        general = "Drop fire away from sarcophagi. Entomb: spread to find the shaking one.",
        interrupt = "Kick Wretched Discharge.",
        healer = "Heal Drain Fluids targets above 90%. Top all before Slam.",
        dps = "Cleave both mummies after Awakening Slam.",
    },
    [2140] = {
        general = "Dodge Whirling Axes. Stack to soak Barrel Through.",
        interrupt = "Kick Poison Nova.",
        tank = "Keep Kula central. Kite or use a big defensive for Backhand.",
        healer = "Focus healing on the Severing Axe target.",
        dps = "Totems: Explosive, then Thundering, then Torrent.",
    },
    [2143] = {
        general = "Dodge Hunting Leap and spears. Spread for Aerial Smash.",
        interrupt = "Kick Deathly Roar.",
        tank = "Defensive for Blade Combo. Face away during Gilded Destruction.",
        healer = "Save CDs for Gilded Destruction and Quaking Leap.",
        dps = "Focus Reban first.",
    },
    -- Temple of Sethraliss
    [2124] = {
        general = "Back into a wall for Gale Force, then stack in melee to soak. Drop Winds away.",
        tank = "Use a defensive during Overload.",
        healer = "Top Gust targets.",
        dps = "Hit the non-immune boss. Kill Adderis first.",
    },
    [2125] = {
        general = "Stack in melee for Knot of Snakes. Drop Thunder Spit at the edge.",
        interrupt = "Kick Poison Spit during Burrow.",
        tank = "Defensive for Lightning Bite. Tank Storm Serpents at the edge.",
        healer = "Cover Serpentstorm and Burrow damage. Dispel poisons.",
        dps = "AoE CC the Knot and cleave snakes.",
    },
    [2126] = {
        general = "Non-tanks block all 3 Lightning Spires. Full energy wipes the group.",
        tank = "Move for easy soaks and after Induction puddles.",
        healer = "Stagger healing CDs through spire sets.",
        dps = "Stand between spire and boss; rotate defensives.",
    },
    [2127] = {
        general = "Kill Guardian first. Avoid its 20yd blast, then soak all 3 pools within 6s. CC and AoE Tormentors.",
        interrupt = "Kick Flame Shock.",
        tank = "Defensive for Tainted Strike and Vile Charge on you.",
        healer = "Heal the Avatar after the Essence Defiler dies.",
        dps = "Soak 3 Corrupted Lifeforce pools before Corruption Burst.",
    },
    -- Ruby Life Pools
    [2609] = {
        general = "Bait Hailburst together and rotate. Drop Chillstorm away.",
        interrupt = "Kick Frigid Shard.",
        tank = "Pick up whelps at 66% and 33%.",
        healer = "Use healing CDs during Chillstorm's pull.",
        dps = "Burst Ice Bulwark to end Frost Overload.",
    },
    [2606] = {
        general = "Drop Ritual clear of allies but in reach. Bait Boulder away from your path.",
        interrupt = "Kick Blaze Volley.",
        tank = "Defensive for every Searing Blows.",
        healer = "Heal through the add's Inferno.",
        dps = "Focus the Blazebound Firestorm add.",
    },
    [2623] = {
        general = "Drop Spit away from allies; watch wind. Dodge Flamebreath. Either boss at 50%: triple Spit.",
        interrupt = "Stop casting for Interrupting Cloudburst.",
        tank = "Watch Stormslam's damage debuff.",
        healer = "Dispel tank before the next Stormslam.",
        dps = "Save burst for triple Spit at 50%.",
    },
    -- Altar of Fangs
    [3456] = {
        general = "Soak all Messy Eater pools. Spread for Triple Shot; dodge Regurgitate.",
        tank = "Move to the pile WITHOUT a corpse before Ssscavenging. Defensive for Hydrastrike.",
        healer = "Top all for Ravenous Stomp. Dispel disease after Regurgitate.",
        dps = "Pool damage to break the shield fast.",
    },
    [3457] = {
        general = "Dodge Burrowing Charge. Snap Death Rattle tethers fast; dodge shockwaves.",
        interrupt = "Stop every Toxic Atrophy, including adds.",
        tank = "Face Venom Jet away.",
        healer = "Cover constant Synchronized Venom damage.",
        dps = "CC, stack and burst the 5 Writhes.",
    },
    [3458] = {
        general = "Soak all 4 beams. Clear Ritual Venom in Boneslicer before expiry. Dodge axes.",
        tank = "Defensive for Chop Down. Plan puddles with Venom up.",
        healer = "Use CDs during Ritual Of The Fang soaks.",
    },
}

-- Build once in the format used by the localized role-note renderer.
KwikTip.COMPACT_BY_ENCOUNTERID = {}
for id, card in pairs(cards) do
    local notes = {}
    for _, role in ipairs({ "general", "interrupt", "tank", "healer", "dps" }) do
        if card[role] then notes[#notes + 1] = { role = role, text = card[role] } end
    end
    KwikTip.COMPACT_BY_ENCOUNTERID[id] = { notes = notes }
end
