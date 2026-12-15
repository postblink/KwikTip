-- KwikTip: Timewalking dungeon data
--
-- Appended to KwikTip.DUNGEONS after DungeonData.lua loads.
-- Runtime lookup tables are also built here so that both Midnight and
-- Timewalking entries are included in a single pass.
--
-- Schema is identical to DungeonData.lua. Additional fields:
--   timewalking : true for all entries in this file
--   twPool      : "bc" | "wrath" | "cata" | "mop" | "wod" | "legion"
--
-- instanceIDs sourced from LittleWigs (same GetInstanceInfo() space). Unverified in-game.
-- encounterIDs are 0 — source from LittleWigs TW modules or Wowhead and fill in.
-- uiMapIDs are 0 — verify in-game with: /run print(C_Map.GetBestMapForUnit("player"))
-- Tips outside the Cataclysm pool are short reminders drawn from each boss's warcraft.wiki.gg page
-- (December 2026); sources are listed in docs/TIMEWALKING_TIP_SOURCES.md. Those pages mix current
-- journal text with older strategy notes, and the tips have not been checked in a Timewalking run.
--
-- NOTE: Skyreach (WoD TW pool) is already defined in DungeonData.lua as a Midnight M+
-- dungeon (instanceID 1209). It covers both contexts — no duplicate entry needed here.
--
-- NOTE: Pit of Saron (Wrath TW) was removed from the Wrath TW pool in patch 9.1.5.
-- It is defined in DungeonData.lua as a Midnight M+ dungeon. No TW entry needed.

local ADDON_NAME, KwikTip = ...

local twDungeons = {

    -- ============================================================
    -- BURNING CRUSADE TIMEWALKING — 6 dungeons
    -- NOTE: The Black Morass and Old Hillsbrad Foothills (Caverns of Time) have
    --       historically been part of the BC TW pool — verify current pool composition
    --       and add if still active.
    -- ============================================================

    {
        instanceID  = 542,  -- Blood Furnace; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "The Blood Furnace",
        location    = "Hellfire Peninsula",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "bc",
        bosses = {
            {
                encounterID = 1922,
                name        = "The Maker",
                tip         = "Spread for Exploding Beaker; crowd-control the player affected by Domination.",
            },
            {
                encounterID = 1924,
                name        = "Broggok",
                tip         = "Tank faces Slime Spray away from the group; move out of Poison Cloud and dispel Poison Bolt.",
            },
            {
                encounterID = 1923,
                name        = "Keli'dan the Breaker",
                tip         = "After the pull-in, run away immediately to escape Burning Nova; dispel Corruption.",
            },
        },
    },

    {
        instanceID  = 553,  -- The Botanica; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "The Botanica",
        location    = "Netherstorm",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "bc",
        bosses = {
            {
                encounterID = 1925,
                name        = "Commander Sarannis",
                tip         = "Dispel Arcane Resonance from the tank at once; kill or control the Bloodwarder Mender she summons, which heals her allies.",
            },
            {
                encounterID = 1926,
                name        = "High Botanist Freywinn",
                tip         = "Kill Frayer Protectors quickly to end Tree Form and its healing; clear seedlings.",
            },
            {
                encounterID = 1928,
                name        = "Thorngrin the Tender",
                tip         = "Move away from Hellfire; heal players caught by Sacrifice.",
            },
            {
                encounterID = 1927,
                name        = "Laj",
                tip         = "Dispel Allergic Reaction and kill the adds when Laj teleports.",
            },
            {
                encounterID = 1929,
                name        = "Warp Splinter",
                tip         = "Kill or control the Saplings before they reach the boss and heal him; ranged players stay back from Stomp.",
            },
        },
    },

    {
        -- The ORIGINAL TBC version of Magisters' Terrace (instanceID 585).
        -- Completely separate instance from the Midnight rework (instanceID 2811 in DungeonData.lua).
        instanceID  = 585,  -- Magisters' Terrace (TBC); LittleWigs source, unverified
        uiMapID     = 0,
        name        = "Magisters' Terrace",
        location    = "Isle of Quel'Danas",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "bc",
        bosses = {
            {
                encounterID = 1897,
                name        = "Selin Fireheart",
                tip         = "Destroy the Fel Crystal he drains to limit his mana and Fel Explosion damage.",
            },
            {
                encounterID = 1898,
                name        = "Vexallus",
                tip         = "Kill Pure Energy promptly and spread the killing blows to avoid stacking Energy Feedback on one player.",
            },
            {
                encounterID = 1895,
                name        = "Priestess Delrissa",
                tip         = "Crowd-control her companions and kill one enemy at a time; Delrissa heals, shields and dispels her allies.",
            },
            {
                encounterID = 1894,
                name        = "Kael'thas Sunstrider",
                tip         = "Break Shock Barrier, then interrupt Pyroblast; during Gravity Lapse, avoid Arcane Spheres.",
            },
        },
    },

    {
        instanceID  = 557,  -- Mana-Tombs; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "Mana-Tombs",
        location    = "Terokkar Forest",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "bc",
        bosses = {
            {
                encounterID = 1900,
                name        = "Pandemonius",
                tip         = "Stop attacking during Dark Shell to avoid reflected spells and melee damage; brace against a wall for Void Blast.",
            },
            {
                encounterID = 1901,
                name        = "Tavarok",
                tip         = "Stay behind the boss to avoid Arcing Smash; heal the player caught in Crystal Prison.",
            },
            {
                encounterID = 1899,
                name        = "Nexus-Prince Shaffar",
                tip         = "Kill each Ethereal Beacon quickly before it becomes an Ethereal Apprentice.",
            },
        },
    },

    {
        instanceID  = 540,  -- The Shattered Halls; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "The Shattered Halls",
        location    = "Hellfire Peninsula",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "bc",
        bosses = {
            {
                encounterID = 1936,
                name        = "Grand Warlock Nethekurse",
                tip         = "Move out of Lesser Shadow Fissure; melee back away during Dark Spin while ranged finish the boss.",
            },
            {
                encounterID = 1937,
                name        = "Warbringer O'mrogg",
                tip         = "Expect threat resets from Beatdown; protect its target and let the tank regain threat. Move away from Blast Wave.",
            },
            {
                encounterID = 1938,
                name        = "Warchief Kargath Bladefist",
                tip         = "Spread for Blade Dance and kill the incoming guards before they overwhelm the group.",
            },
        },
    },

    {
        instanceID  = 546,  -- The Underbog; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "The Underbog",
        location    = "Zangarmarsh",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "bc",
        bosses = {
            {
                encounterID = 1946,
                name        = "Hungarfen",
                tip         = "Move away from Underbog Mushrooms; everyone, including the tank, backs away during Foul Spores.",
            },
            {
                encounterID = 1945,
                name        = "Ghaz'an",
                tip         = "Tank faces the boss away; everyone else attacks from the side to avoid Acid Breath and Tail Sweep.",
            },
            {
                encounterID = 1947,
                name        = "Swamplord Musel'ek",
                tip         = "Tank controls Claw while the group defeats the boss; return to melee range after the freeze.",
            },
            {
                encounterID = 1948,
                name        = "The Black Stalker",
                tip         = "Spread for Chain Lightning; kill Spore Striders if their damage overwhelms the healer.",
            },
        },
    },

    -- ============================================================
    -- WRATH OF THE LICH KING TIMEWALKING — 6 dungeons
    -- NOTE: Pit of Saron, Utgarde Pinnacle, and Halls of Stone all removed from
    --       the Wrath TW pool in patch 9.1.5. Pit of Saron is in DungeonData.lua
    --       as a Midnight M+ dungeon. The other two are not needed anywhere.
    -- ============================================================

    {
        instanceID  = 601,  -- Azjol-Nerub (instanceID); LittleWigs source, unverified
                            -- NOTE: 601 is also Skyreach's uiMapID — different ID space, no collision
        uiMapID     = 0,
        name        = "Azjol-Nerub",
        location    = "Dragonblight",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "wrath",
        bosses = {
            {
                encounterID = 1971,
                name        = "Krik'thir the Gatewatcher",
                tip         = "Destroy Web Wrap to free trapped players; dispel Curse of Fatigue.",
            },
            {
                encounterID = 1972,
                name        = "Hadronox",
                tip         = "Dispel Leech Poison and move out of Acid Cloud.",
            },
            {
                encounterID = 1973,
                name        = "Anub'arak",
                tip         = "Dodge Pound and move away from Impale spikes; kill adds while the boss is submerged.",
            },
        },
    },

    {
        instanceID  = 632,  -- The Forge of Souls; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "The Forge of Souls",
        location    = "Icecrown",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "wrath",
        bosses = {
            {
                encounterID = 2006,
                name        = "Bronjahm",
                tip         = "Dispel Corrupt Soul and kill any Corrupted Soul Fragment before it reaches the boss; move to the center for Soulstorm.",
            },
            {
                encounterID = 2007,
                name        = "The Devourer of Souls",
                tip         = "Interrupt Phantom Blast; stop damage during Mirrored Soul and move out of Wailing Souls.",
            },
        },
    },

    {
        instanceID  = 604,  -- Gundrak; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "Gundrak",
        location    = "Zul'Drak",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "wrath",
        bosses = {
            {
                encounterID = 1978,
                name        = "Slad'ran",
                tip         = "Run out of Poison Nova; kill the snakes before they trap players.",
            },
            {
                encounterID = 1980,
                name        = "Moorabi",
                tip         = "Interrupt Transformation when possible; prepare for heavier tank damage if he transforms.",
            },
            {
                encounterID = 1983,
                name        = "Drakkari Colossus",
                tip         = "Sidestep the elemental's Surge, which can be avoided. Mortal Strikes halves healing on the colossus's target.",
            },
            {
                encounterID = 1981,
                name        = "Gal'darah",
                tip         = "Everyone but the tank moves away during Whirling Slash. In rhino form, Impaling Charge knocks a player back: heal them quickly.",
            },
        },
    },

    {
        instanceID  = 602,  -- Halls of Lightning; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "Halls of Lightning",
        location    = "The Storm Peaks",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "wrath",
        bosses = {
            {
                encounterID = 1987,
                name        = "General Bjarngrim",
                tip         = "Move away from Whirlwind; kill the Stormforged Lieutenants, whose Renew Steel heals him.",
            },
            {
                encounterID = 1985,
                name        = "Volkhan",
                tip         = "Move away from frozen golems before Shattering Stomp.",
            },
            {
                encounterID = 1984,
                name        = "Ionar",
                tip         = "Spread for Static Overload; run away from the sparks during Disperse.",
            },
            {
                encounterID = 1986,
                name        = "Loken",
                tip         = "Stay close to reduce Pulsing Shockwave damage; run out for Lightning Nova, then return.",
            },
        },
    },

    {
        instanceID  = 576,  -- The Nexus; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "The Nexus",
        location    = "Borean Tundra",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "wrath",
        bosses = {
            {
                encounterID = 521,
                altEncounterIDs = { 2010 },  -- JournalEncounter.DungeonEncounterID in current wago.tools DB2
                name        = "Grand Magus Telestra",
                tip         = "Crowd-control or kill her split images; killing the arcane image limits the Time Stop stuns.",
            },
            {
                encounterID = 522,
                altEncounterIDs = { 2009 },  -- JournalEncounter.DungeonEncounterID in current wago.tools DB2
                name        = "Anomalus",
                tip         = "Destroy the Chaotic Rift when Rift Shield makes the boss immune; kill its adds.",
            },
            {
                encounterID = 524,
                altEncounterIDs = { 2012 },  -- JournalEncounter.DungeonEncounterID in current wago.tools DB2
                name        = "Ormorok the Tree-Shaper",
                tip         = "Dodge Crystal Spikes and stop casting into Spell Reflection.",
            },
            {
                encounterID = 527,
                altEncounterIDs = { 2011 },  -- JournalEncounter.DungeonEncounterID in current wago.tools DB2
                name        = "Keristrasza",
                tip         = "Keep moving or jumping to clear Intense Cold; dispel Crystallize so players can move.",
            },
        },
    },

    {
        instanceID  = 574,  -- Utgarde Keep; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "Utgarde Keep",
        location    = "Howling Fjord",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "wrath",
        bosses = {
            {
                encounterID = 2026,
                name        = "Prince Keleseth",
                tip         = "Break Frost Tomb to free players; control the skeletons while focusing the boss.",
            },
            {
                encounterID = 2024,
                name        = "Skarvald & Dalronn",
                tip         = "Bring both bosses low and kill them close together: a dead boss fights on as an untargetable ghost until the other dies.",
            },
            {
                encounterID = 2025,
                name        = "Ingvar the Plunderer",
                tip         = "Face the boss away and dodge Smash and Dark Smash; stop casting for his roars.",
            },
        },
    },

    -- ============================================================
    -- CATACLYSM TIMEWALKING — 6 dungeons
    -- NOTE: Grim Batol removed from Cata TW pool in patch 9.1.5.
    -- ============================================================

    {
        instanceID  = 645,  -- Blackrock Caverns; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "Blackrock Caverns",
        location    = "Blackrock Mountain",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "cata",
        bosses = {
            {
                encounterID = 1040,
                name        = "Rom'ogg Bonecrusher",
                tip         = "Break Chains of Woe immediately — Skullcracker kills everyone within 12 yards; run 15+ yards as soon as chains shatter.",
                notes = {
                    { role = "general", text = "Break Chains of Woe immediately — Skullcracker follows within seconds and kills anyone within 12 yards." },
                    { role = "general", text = "Run 15+ yards from the boss the moment chains break." },
                    { role = "tank",    text = "Defensives during Wounding Strike — healing on you is reduced 25% for 6s." },
                },
            },
            {
                encounterID = 1038,
                name        = "Corla, Herald of Twilight",
                tip         = "Rotate in/out of Evolution beams at ~70 stacks to stop Zealot transformation; interrupt Dark Command — fears the tank.",
                notes = {
                    { role = "general",   text = "Rotate in/out of Evolution beams — exit at ~70 stacks, re-enter after the debuff drops, to stop Zealots transforming." },
                    { role = "general",   text = "Kill any Evolved Twilight Drakonid that slip through — their bleeds are severe." },
                    { role = "interrupt", text = "Dark Command — fears the tank; interrupt every cast." },
                },
            },
            {
                encounterID = 1039,
                name        = "Karsh Steelbender",
                tip         = "Tank kites boss briefly through central lava to build 1–3 armor stacks, group burns during the window; 6+ stacks = severe group fire damage.",
                notes = {
                    { role = "general", text = "Tank drags boss through the central lava pillar briefly (1–3 stacks) — burn hard during each window, then retreat." },
                    { role = "tank",    text = "Don't over-stack — 6+ stacks deal severe AoE fire damage to the whole group." },
                    { role = "healer",  text = "CDs at 5+ stacks as fire AoE ramps with each pass." },
                },
            },
            {
                encounterID = 1037,
                name        = "Beauty",
                tip         = "Kill 3 pups first — never kill Runty (the small one) or she permanently berserk-enrages. Face boss away; top everyone before AoE Fear.",
                notes = {
                    { role = "general", text = "Kill 3 of the 4 pups first — never kill Runty (the small one) or Beauty permanently berserk-enrages." },
                    { role = "tank",    text = "Face boss away from the group; don't stand near lava edges (Charge knockback)." },
                    { role = "healer",  text = "Top everyone before the group-wide AoE Fear lands." },
                },
            },
            {
                encounterID = 1036,
                name        = "Ascendant Lord Obsidius",
                tip         = "Designate a kiter for the unkillable Shadow adds (stacking healing reduction); taunt the new body immediately when Obsidius transforms at ~66%/33%.",
                notes = {
                    { role = "general", text = "Designate one player to kite the unkillable Shadow adds — they apply stacking healing reduction to whoever they hit." },
                    { role = "tank",    text = "Taunt the correct body immediately when Obsidius transforms at ~66% and ~33%." },
                    { role = "healer",  text = "Dispel Twilight Corruption; watch Shadow add stacks reducing healing on the tank." },
                },
            },
        },
    },

    {
        -- End Time has a randomised boss order: two of four possible Echoes appear each run,
        -- followed by Murozond. All four Echoes are listed so tips surface regardless of which
        -- two the instance selects. EncounterIDs will differ per Echo — fill in individually.
        instanceID  = 938,  -- End Time; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "End Time",
        location    = "Tanaris",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "cata",
        bosses = {
            {
                encounterID = 1881,
                name        = "Echo of Baine",
                tip         = "Click and throw Baine's totem back at him — stuns + deals 5% HP. Spread across platforms; Pulverize sinks the target's platform. Healer dispels Molten Blast.",
                notes = {
                    { role = "general", text = "Click the thrown totem and hurl it back — stuns Baine and deals 5% of his max HP." },
                    { role = "general", text = "Spread across separate platforms — Pulverize targets a ranged player and sinks that platform." },
                    { role = "healer",  text = "Dispel Molten Blast from the tank regularly." },
                },
            },
            {
                encounterID = 1883,
                name        = "Echo of Jaina",
                tip         = "Run into Flarecore orbs to detonate them safely — undetonated ones wipe the group. Assign 3-person interrupt chain for Frostbolt Volley. Dodge Frost Blades.",
                notes = {
                    { role = "general",   text = "Run into Flarecore orbs to safely detonate them — undetonated ones explode and wipe the group." },
                    { role = "general",   text = "Dodge Frost Blades by strafing — direct hit encases you for 5s." },
                    { role = "interrupt", text = "Frostbolt Volley — assign 3 rotational interrupters before the fight." },
                },
            },
            {
                encounterID = 1882,
                name        = "Echo of Sylvanas",
                tip         = "Calling of the Highborne: instantly burst one ghoul to open a gap in the chain ring, escape through it, kill the rest before they reach Sylvanas (Sacrifice = wipe).",
                notes = {
                    { role = "general", text = "Calling of the Highborne: instantly burst one ghoul to open a gap in the chain ring, then escape and kill the rest." },
                    { role = "general", text = "Ghouls reaching Sylvanas triggers Sacrifice — ~300k shadow AoE wipe." },
                    { role = "general", text = "Spread 10+ yards for Black Arrow; avoid blight zones on the ground." },
                },
            },
            {
                encounterID = 1884,
                name        = "Echo of Tyrande",
                tip         = "Keep moving — dodge Moonlance splits and Eye of the Goddess orbs (50k + 5s silence). Stay 15+ yards away. Interrupt Stardust. Healer CD at 30% for Tears of Elune.",
                notes = {
                    { role = "general",   text = "Keep moving — dodge Moonlance splits and orbiting Eye of the Goddess (contact = 50k + 5s silence)." },
                    { role = "general",   text = "Stay 15+ yards from the boss — Dark Moonlight halves your cast speed." },
                    { role = "healer",    text = "Save a major CD for Tears of Elune at 30% — raining damage persists for the rest of the fight." },
                    { role = "interrupt", text = "Stardust — top priority; channeled AoE hitting all players." },
                },
            },
            {
                encounterID = 1271,
                name        = "Murozond",
                tip         = "Hourglass of Time (5 charges) fully restores HP/mana, resets all CDs, and clears bomb zones — use before wiping, or deliberately to re-use major DPS cooldowns.",
                notes = {
                    { role = "general", text = "Hourglass of Time (5 charges) fully restores HP/mana, resets all CDs, and clears bomb zones — use before wiping." },
                    { role = "general", text = "Spread to slow Distortion Bomb zone accumulation — the arena becomes unlivable quickly." },
                    { role = "tank",    text = "Face boss away — Infinite Breath is a lethal frontal cone." },
                    { role = "dps",     text = "Trigger Hourglass deliberately to reset major CDs — treat it as a DPS cooldown, not just a recovery tool." },
                },
            },
        },
    },

    {
        instanceID  = 755,  -- Lost City of the Tol'vir; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "Lost City of the Tol'vir",
        location    = "Uldum",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "cata",
        bosses = {
            {
                encounterID = 1052,
                name        = "General Husam",
                tip         = "Move away from Mystic Trap placements before they detonate (7-yard radius). Move perpendicular to Shockwave lines. Tank kites on Heroic to spread traps.",
                notes = {
                    { role = "general", text = "Move away from Mystic Trap placements before they detonate — 7-yard radius knockback after 2s." },
                    { role = "general", text = "Move perpendicular to dodge Shockwave ground lines." },
                    { role = "tank",    text = "Kite the boss around the arena on Heroic to spread trap placements and avoid saturation." },
                },
            },
            {
                encounterID = 1054,
                name        = "Lockmaw & Augh",
                tip         = "Spread to avoid stacking poison puddles. Burst crocolisk adds immediately on Scent of Blood — they fixate hard. Dispel/Soothe Venomous Rage at 30%.",
                notes = {
                    { role = "general", text = "Spread out — Viscous Poison creates lingering ground puddles; cleanse the DoT." },
                    { role = "dps",     text = "Burst crocolisk adds immediately on Scent of Blood — they fixate hard on one player." },
                    { role = "healer",  text = "Dispel Paralytic Blow Dart (Heroic); Soothe/Tranquilize Venomous Rage at 30% if available." },
                },
            },
            {
                encounterID = 1053,
                name        = "High Prophet Barim",
                tip         = "At 50%, immediately kill every Soul Fragment before it reaches the Harbinger — each one heals it massively. Tank kites Harbinger in large circles. Dispel Plague of Ages.",
                notes = {
                    { role = "general", text = "At 50%, kill every Soul Fragment before it reaches the Harbinger — each one heals it massively and amps its damage." },
                    { role = "tank",    text = "Taunt the Harbinger instantly and kite it in large circles, away from Soul Fragment paths." },
                    { role = "healer",  text = "Dispel Plague of Ages (bouncing Nature DoT); stay outside the 13-yard Hallowed Ground zone in Phase 2." },
                },
            },
            {
                encounterID = 1055,
                name        = "Siamat",
                tip         = "Kill 3 Servants to land Siamat; kite Minions away separately (dangerous at 5%). Phase 2: burn Siamat hard — ignore new adds. Healer CD for Wailing Winds on landing.",
                notes = {
                    { role = "general", text = "Kill 3 Servants to land Siamat — kite Minions away separately (Chain Lightning + storms at 5% HP)." },
                    { role = "general", text = "Phase 2: burn Siamat hard — ignore all new adds." },
                    { role = "healer",  text = "CD for Wailing Winds on landing — heavy AoE with knockbacks for 6s." },
                },
            },
        },
    },

    {
        instanceID  = 725,  -- confirmed in-game
        uiMapID     = 324,  -- confirmed in-game
        name        = "The Stonecore",
        location    = "Deepholm",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "cata",
        bosses = {
            {
                encounterID = 1056,  -- confirmed in-game
                name        = "Corborus",
                tip         = "During burrow, watch dust clouds and dodge thrashing charges — lethal on Heroic. Kill Rock Borers. Heroic: destroy crystal shards immediately (25% damage-taken debuff on contact).",
                notes = {
                    { role = "general", text = "During burrow, watch dust clouds and dodge thrashing charges — direct hit is lethal on Heroic." },
                    { role = "general", text = "Kill Rock Borer adds during the burrow phase." },
                    { role = "dps",     text = "Heroic: destroy crystal shards immediately — contact stacks a 25% damage-taken debuff." },
                },
            },
            {
                encounterID = 1059,  -- confirmed in-game
                name        = "Slabhide",
                tip         = "Move away from Lava Fissure marks (erupts after 5s). During air phase dodge stalactites; Heroic: hide behind them for Crystal Storm LoS on landing. Face boss away.",
                notes = {
                    { role = "general", text = "Move away from Lava Fissure ground marks — erupts after 5s and leaves a persistent pool." },
                    { role = "general", text = "During air phase dodge falling stalactites; Heroic: hide behind them to LoS Crystal Storm on landing." },
                    { role = "tank",    text = "Face boss away at all times — Sand Blast is a wide 60-degree frontal cone." },
                },
            },
            {
                encounterID = 1058,  -- confirmed in-game
                name        = "Ozruk",
                tip         = "Attack normally during Spike Shield — reflected damage onto yourself breaks Paralyze before Shatter. Step back when shield ends. Heroic tank: run through the boss on Ground Slam.",
                notes = {
                    { role = "general", text = "Attack during Spike Shield — reflected self-damage is what breaks Paralyze before Shatter fires." },
                    { role = "general", text = "Step back when Spike Shield ends — Shatter erupts spikes in all directions." },
                    { role = "tank",    text = "Heroic: run through the boss during Ground Slam to dodge the one-shot cone." },
                },
            },
            {
                encounterID = 1057,  -- confirmed in-game
                name        = "High Priestess Azil",
                tip         = "Position Gravity Wells between the boss and incoming adds to funnel and kill them. Altar phase: move immediately on Seismic Shard dust clouds — lethal on Heroic. Decurse Curse of Blood.",
                notes = {
                    { role = "general",   text = "Position Gravity Wells between the boss and incoming add spawns to funnel and kill Devout Followers." },
                    { role = "general",   text = "Altar phase: move immediately on Seismic Shard dust clouds — direct hit is lethal on Heroic." },
                    { role = "healer",    text = "Decurse Curse of Blood; save CDs for after Seismic Shards land." },
                    { role = "interrupt", text = "Force Grip — grips and throws a random player; interrupt to prevent." },
                },
            },
        },
    },

    {
        instanceID  = 657,  -- The Vortex Pinnacle; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "The Vortex Pinnacle",
        location    = "Uldum",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "cata",
        bosses = {
            {
                encounterID = 1043,
                name        = "Grand Vizier Ertan",
                tip         = "Stay inside the cyclone ring at all times — outside deals continuous Nature damage. Stack under the boss when cyclones retract; spread as they expand. Heroic: face Lurking Tempests.",
                notes = {
                    { role = "general", text = "Stay inside the cyclone ring at all times — standing outside deals continuous Nature damage." },
                    { role = "general", text = "Stack under the boss when cyclones retract inward; spread as they expand again." },
                    { role = "general", text = "Heroic: face Lurking Tempests when they spawn during retraction — turning away triggers attacks." },
                },
            },
            {
                encounterID = 1041,
                name        = "Altairus",
                tip         = "Reposition when wind changes — upwind grants +100% attack/cast speed, downwind halves it. Chilling Breath target: move away from group. Tank stand downwind; let DPS take upwind buff.",
                notes = {
                    { role = "general", text = "Reposition when wind changes — upwind grants +100% attack/cast speed, downwind halves it." },
                    { role = "general", text = "Chilling Breath target: move away from the group before the breath cone lands." },
                    { role = "tank",    text = "Stand downwind deliberately — lets melee DPS take the upwind speed buff." },
                },
            },
            {
                encounterID = 1042,
                name        = "Asaad",
                tip         = "Move inside the triangular Grounding Field before Supremacy of the Storm fires — anyone outside takes lethal damage. Spread during normal phases. Heroic: jump before Static Cling completes.",
                notes = {
                    { role = "general", text = "Move inside the triangular Grounding Field before Supremacy of the Storm fires — anyone outside takes lethal damage." },
                    { role = "general", text = "Spread during non-Supremacy phases to reduce Chain Lightning bounce damage." },
                    { role = "general", text = "Heroic: jump just before Static Cling completes to avoid an 18s root." },
                },
            },
        },
    },

    {
        instanceID  = 643,  -- Throne of the Tides; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "Throne of the Tides",
        location    = "Shimmering Expanse",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "cata",
        bosses = {
            {
                encounterID = 1045,
                name        = "Lady Naz'jar",
                tip         = "Interrupt Shock Blast every cast — uninterrupted it one-shots the tank. Move out of Geyser ground markers immediately (5s fuse). Add phases at 60%/30%: CC two, kill one, interrupt Chain Lightning.",
                notes = {
                    { role = "general",   text = "Move out of Geyser ground markers immediately — 5s fuse, then ~155k Frost damage and a knockup." },
                    { role = "dps",       text = "Add phases at 60%/30%: CC two adds, kill one; interrupt Chain Lightning from the casters." },
                    { role = "interrupt", text = "Shock Blast — top priority every cast; uninterrupted it one-shots the tank and spawns Shock Orbs." },
                },
            },
            {
                encounterID = 1044,
                name        = "Commander Ulthok",
                tip         = "Move out of Dark Fissure zones — direct hit can one-shot, pools spawn chasing oozes. Tank kites in circles to spread fissures; CD immediately on Crushing Claw (+100% physical damage taken).",
                notes = {
                    { role = "general", text = "Move out of Dark Fissure zones — direct hit can one-shot; pools spawn chasing oozes." },
                    { role = "tank",    text = "Kite boss in circles to spread fissures; CD immediately on Crushing Claw (+100% physical damage taken)." },
                    { role = "healer",  text = "Spike heal tank after Crushing Claw; reposition everyone after Shockwave knockback." },
                },
            },
            {
                encounterID = 1046,
                name        = "Mindbender Ghur'sha",
                tip         = "P1: destroy Stormflurry Totem immediately. P2: DPS the mind-controlled player to 50% HP to break it — full duration kills them on Heroic. Use pillars to LoS Terrifying Vision.",
                notes = {
                    { role = "general",   text = "P1: destroy Stormflurry Totem immediately — it doubles Erunak's attack speed." },
                    { role = "general",   text = "P2: DPS the mind-controlled player to 50% HP to break it — full duration kills them on Heroic." },
                    { role = "general",   text = "P2: use pillars to LoS Terrifying Vision and avoid the group-wide fear." },
                    { role = "interrupt", text = "Flame Shock in Phase 1." },
                },
            },
            {
                encounterID = 1047,
                name        = "Ozumat",
                tip         = "P1: kill small adds near Neptulon first; tank holds Behemoth. P2: Sappers are top priority — if they reach Neptulon the encounter resets. P3: all CDs on Ozumat immediately — hard DPS timer.",
                notes = {
                    { role = "general", text = "P1: kill small adds near Neptulon first; tank holds the Behemoth." },
                    { role = "dps",     text = "P2: Sappers are top priority — if they reach Neptulon the encounter resets." },
                    { role = "dps",     text = "P3: all CDs on Ozumat immediately — Blight of Ozumat is a hard DPS timer." },
                    { role = "healer",  text = "P3: dump full throughput — the stacking dot will outpace healing; Ozumat must die fast." },
                },
            },
        },
    },

    -- ============================================================
    -- MISTS OF PANDARIA TIMEWALKING — 6 dungeons
    -- NOTE: Siege of Niuzao Temple (instanceID 1011) pool membership is disputed
    --       between sources. Flagged for in-game verification — not included yet.
    -- ============================================================

    {
        instanceID  = 962,  -- Gate of the Setting Sun; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "Gate of the Setting Sun",
        location    = "Townlong Steppes",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "mop",
        bosses = {
            {
                encounterID = 1397,
                name        = "Saboteur Kip'tilak",
                tip         = "Move away from others with Sabotage; dodge the bomb explosion waves.",
            },
            {
                encounterID = 1405,
                name        = "Striker Ga'dok",
                tip         = "Dodge the fire during Strafing Run and move out of Acid Bombs.",
            },
            {
                encounterID = 1406,
                name        = "Commander Ri'mok",
                tip         = "Move the boss and yourself out of the fluid he exudes: it raises his damage and cuts yours. Stay behind or away during Frenzied Assault.",
            },
            {
                encounterID = 1419,
                name        = "Raigonn",
                tip         = "Use the cannons to land on Raigonn and destroy his Vulnerability; afterwards, move out of his way when he casts Fixate.",
            },
        },
    },

    {
        instanceID  = 994,  -- Mogu'shan Palace; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "Mogu'shan Palace",
        location    = "Vale of Eternal Blossoms",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "mop",
        bosses = {
            {
                encounterID = 1442,
                name        = "Trial of the King",
                tip         = "Dodge Shockwave, run out of Magnetic Field, and share Meteor damage with the group.",
            },
            {
                encounterID = 2129,
                name        = "Gekkan",
                tip         = "Interrupt the casters, above all the Oracle's Cleansing Flame heal. Iron Protector halves damage to enemies within 5 yards of the Ironhide.",
            },
            {
                encounterID = 1441,
                name        = "Xin the Weaponmaster",
                tip         = "Dodge Ground Slam, leave Circle of Flame before it detonates, and avoid the Blade Trap paths.",
            },
        },
    },

    {
        instanceID  = 1007,  -- Scholomance (MoP revamp); LittleWigs source, unverified
        uiMapID     = 0,
        name        = "Scholomance",
        location    = "Western Plaguelands",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "mop",
        bosses = {
            {
                encounterID = 1426,
                name        = "Instructor Chillheart",
                tip         = "Stay ahead of Ice Wave; after the boss falls, destroy the phylactery and dodge the books.",
            },
            {
                encounterID = 1427,
                name        = "Jandice Barov",
                tip         = "Face the boss away and dodge Wondrous Rapidity; find the correct image rather than killing the wrong ones.",
            },
            {
                encounterID = 1428,
                name        = "Rattlegore",
                tip         = "Click a Bone Pile for Bone Armor, refresh it when consumed, and avoid Soulflame.",
            },
            {
                encounterID = 1429,
                name        = "Lilian Voss",
                tip         = "Spread out, move from Dark Blaze, and kite the fixated soul while the group attacks it.",
            },
            {
                encounterID = 1430,
                name        = "Darkmaster Gandling",
                tip         = "During Harsh Lesson, kill your way out; healers can dispel Explosive Pain on friendly subjects to kill the enemies.",
            },
        },
    },

    {
        instanceID  = 959,  -- Shado-Pan Monastery; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "Shado-Pan Monastery",
        location    = "Kun-Lai Summit",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "mop",
        bosses = {
            {
                encounterID = 1303,
                name        = "Gu Cloudstrike",
                tip         = "Spread and move out of Static Field; attack the serpent and avoid Lightning Breath while the boss is immune.",
            },
            {
                encounterID = 1304,
                name        = "Master Snowdrift",
                tip         = "Dodge Fists of Fury; stop attacking during Parry Stance and run if chased by Tornado Smash.",
            },
            {
                encounterID = 1305,
                name        = "Sha of Violence",
                tip         = "Dodge Sha Spike and dispel Enrage at low health; keep using abilities to clear Smoke Blades.",
            },
            {
                encounterID = 1306,
                name        = "Taran Zhu",
                tip         = "Use Meditate when Haze of Hate appears; avoid Ring of Malice and kill Gripping Hatred.",
            },
        },
    },

    {
        instanceID  = 961,  -- Stormstout Brewery; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "Stormstout Brewery",
        location    = "Valley of the Four Winds",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "mop",
        bosses = {
            {
                encounterID = 1412,
                name        = "Ook-Ook",
                tip         = "Dodge Ground Pound and steer Rolling Barrels into the boss to increase his damage taken.",
            },
            {
                encounterID = 1413,
                name        = "Hoptallus",
                tip         = "Dodge Furlwind and Carrot Breath; pick up Big Ol' Hammer to smash the adds.",
            },
            {
                encounterID = 1414,
                name        = "Yan-Zhu the Uncasked",
                tip         = "Move or jump to clear Blackout Brew; jump Wall of Suds or click a Fizzy Bubble during Carbonation, depending on the brew.",
            },
        },
    },

    {
        instanceID  = 960,  -- Temple of the Jade Serpent; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "Temple of the Jade Serpent",
        location    = "The Jade Forest",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "mop",
        bosses = {
            {
                encounterID = 1418,
                name        = "Wise Mari",
                tip         = "Avoid Corrupted Waters; kill the water adds, then follow the rotating Wash Away spout to stay out of it.",
            },
            {
                encounterID = 1417,
                name        = "Lorewalker Stonestep",
                tip         = "If facing Strife and Peril, switch targets as Intensity stacks rise; otherwise destroy the suns, then defeat Zao Sunseeker.",
            },
            {
                encounterID = 1416,
                name        = "Liu Flameheart",
                tip         = "Dodge Serpent Wave and Jade Serpent Wave; move out of Jade Fire when the serpent appears.",
            },
            {
                encounterID = 1439,
                name        = "Sha of Doubt",
                tip         = "Kill each Figment of Doubt before it finishes Gathering Doubt and heals the boss.",
            },
        },
    },

    -- ============================================================
    -- WARLORDS OF DRAENOR TIMEWALKING — 5 dungeons
    -- NOTE: Skyreach (instanceID 1209) is already defined in DungeonData.lua
    --       as a Midnight M+ Season 1 dungeon. That entry covers TW as well.
    -- NOTE: Iron Docks removed from WoD TW pool in patch 9.1.5.
    -- ============================================================

    {
        instanceID  = 1182,  -- Auchindoun; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "Auchindoun",
        location    = "Talador",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "wod",
        bosses = {
            {
                encounterID = 1686,
                name        = "Vigilant Kaathar",
                tip         = "Hide behind Holy Shield during Consecrated Light; tank keeps the boss far enough from the shield to leave a safe hiding spot.",
            },
            {
                encounterID = 1685,
                name        = "Soulbinder Nyami",
                tip         = "Stand in the safe center of Soul Vessel; interrupt Arbiter's Hammer and Arcane Bolt.",
            },
            {
                encounterID = 1678,
                name        = "Azzakel",
                tip         = "Spread with Curtain of Flame to avoid passing it on; interrupt Felblast and kill the portal adds.",
            },
            {
                encounterID = 1714,
                name        = "Teron'gor",
                tip         = "Interrupt Drain Life and Chaos Bolt; never dispel Unstable Affliction.",
            },
        },
    },

    {
        instanceID  = 1175,  -- Bloodmaul Slag Mines; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "Bloodmaul Slag Mines",
        location    = "Frostfire Ridge",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "wod",
        bosses = {
            {
                encounterID = 1653,
                name        = "Slave Watcher Crushto",
                tip         = "Interrupt Ferocious Yell and kill hostile miners before they overwhelm the group.",
            },
            {
                encounterID = 1655,  -- Magmolatus; Gog'duh is a preceding encounter in the same area
                name        = "Forgemaster Gog'duh & Magmolatus",
                tip         = "Interrupt Firestorm; dispel Dancing Flames and Withering Flames quickly to stop them spreading.",
            },
            {
                encounterID = 1652,
                name        = "Roltall",
                tip         = "Dodge Fiery Boulders; during Heat Wave, avoid being pushed into Burning Slag.",
            },
            {
                encounterID = 1654,
                name        = "Gug'rokk",
                tip         = "Interrupt Molten Blast; kill Unstable Slag Elementals before they reach the kiln.",
            },
        },
    },

    {
        instanceID  = 1279,  -- The Everbloom; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "The Everbloom",
        location    = "Gorgrond",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "wod",
        bosses = {
            {
                encounterID = 1746,
                name        = "Witherbark",
                tip         = "Lead Unchecked Growth away from allies and the water globules; destroy Aqueous Globules before they reach the boss.",
            },
            {
                encounterID = 1757,
                name        = "Ancient Protectors",
                tip         = "Interrupt or remove Briarskin and Rapid Tides; stop the healer from restoring the other bosses.",
            },
            {
                encounterID = 1751,
                name        = "Archmage Sol",
                tip         = "Jump over Firebloom rings; interrupt Parasitic Growth to force a change of magic school.",
            },
            {
                encounterID = 1756,
                name        = "Yalnu",
                tip         = "During Genesis, stomp sprouting lashers before they grow; destroy Entanglement to free your allies.",
            },
        },
    },

    {
        instanceID  = 1208,  -- Grimrail Depot; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "Grimrail Depot",
        location    = "Gorgrond",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "wod",
        bosses = {
            {
                encounterID = 1715,
                name        = "Rocketspark & Borka",
                tip         = "Aim Mad Dash at Rocketspark to interrupt X21-01A Missile Barrage; avoid the charge.",
            },
            {
                encounterID = 1732,
                name        = "Nitrogg Thundertower",
                tip         = "Loot Blackrock Mortar Shells from defeated boomers and use a turret to destroy the cannon; hide behind cover from Suppressive Fire.",
            },
            {
                encounterID = 1736,
                name        = "Skylord Tovra",
                tip         = "Dodge Spinning Spear and Freezing Snare; move out of Diffused Energy pools.",
            },
        },
    },

    {
        instanceID  = 1176,  -- Shadowmoon Burial Grounds; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "Shadowmoon Burial Grounds",
        location    = "Shadowmoon Valley",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "wod",
        bosses = {
            {
                encounterID = 1677,
                name        = "Sadana Bloodfury",
                tip         = "Stand on an uncorrupted blue rune for Dark Eclipse; kill Defiled Souls before Dark Communion consumes them.",
            },
            {
                encounterID = 1688,
                name        = "Nhallish",
                tip         = "During Soul Shred, defeat your spirit to return. Do not run over the crypts in the floor: each one spawns a spirit.",
            },
            {
                encounterID = 1679,
                name        = "Bonemaw",
                tip         = "Stand in Necrotic Pitch as Inhale begins to resist the pull, then leave it; dodge Body Slam.",
            },
            {
                encounterID = 1682,
                name        = "Ner'zhul",
                tip         = "During Ritual of Bones, focus one skeleton to open a gap; move away from Omen of Death.",
            },
        },
    },

    -- ============================================================
    -- LEGION TIMEWALKING — 6 dungeons
    -- NOTE: Return to Karazhan is NOT in the Legion TW pool.
    -- ============================================================

    {
        instanceID  = 1501,  -- Black Rook Hold; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "Black Rook Hold",
        location    = "Val'sharah",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "legion",
        bosses = {
            {
                encounterID = 1832,
                name        = "Amalgam of Souls",
                tip         = "Move away from allies with Soul Echoes; tanks dodge Reap Soul.",
            },
            {
                encounterID = 1833,
                name        = "Illysanna Ravencrest",
                tip         = "Group when targeted by Dark Rush, then spread for Brutal Glaive; interrupt Arcane Blitz.",
            },
            {
                encounterID = 1834,
                name        = "Smashspite the Hateful",
                tip         = "Intercept Hateful Charge for a marked player who already has the charge debuff, if you do not; tanks mitigate Brutal Haymaker.",
            },
            {
                encounterID = 1835,
                name        = "Kur'talos Ravencrest",
                tip         = "Move in a circle to dodge Dark Obliteration during Dreadlord's Guile; dispel Cloud of Hypnosis.",
            },
        },
    },

    {
        instanceID  = 1571,  -- Court of Stars; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "Court of Stars",
        location    = "Suramar",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "legion",
        bosses = {
            {
                encounterID = 1868,
                name        = "Patrol Captain Gerdo",
                tip         = "Jump to clear Arcane Lockdown; dodge Streetsweeper lines.",
            },
            {
                encounterID = 1869,
                name        = "Talixae Flamewreath",
                tip         = "Interrupt and dispel Withering Soul; move out of Infernal Eruption.",
            },
            {
                encounterID = 1870,
                name        = "Advisor Melandrus",
                tip         = "Spread for Blade Surge; dodge Piercing Gale from the boss and his images.",
            },
        },
    },

    {
        instanceID  = 1466,  -- Darkheart Thicket; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "Darkheart Thicket",
        location    = "Val'sharah",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "legion",
        bosses = {
            {
                encounterID = 1836,
                name        = "Archdruid Glaidalis",
                tip         = "Face Primal Rampage away from the group; heal Grievous Tear targets above 90% health.",
            },
            {
                encounterID = 1837,
                name        = "Oakheart",
                tip         = "Face Nightmare Breath away from the group; avoid Strangling Roots.",
            },
            {
                encounterID = 1838,
                name        = "Dresaron",
                tip         = "Run against Down Draft and avoid the eggs; face Breath of Corruption away from allies.",
            },
            {
                encounterID = 1839,
                name        = "Shade of Xavius",
                tip         = "Stay away from allies with Induced Paranoia; stand near an ally to clear Waking Nightmare.",
            },
        },
    },

    {
        instanceID  = 1456,  -- Eye of Azshara; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "Eye of Azshara",
        location    = "Azsuna",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "legion",
        bosses = {
            {
                encounterID = 1810,
                name        = "Warlord Parjesh",
                tip         = "If targeted by Impaling Spear, stand behind a naga reinforcement to intercept it.",
            },
            {
                encounterID = 1811,
                name        = "Lady Hatecoil",
                tip         = "Stand on a sand dune for Static Nova; move off the dunes with Focused Lightning.",
            },
            {
                encounterID = 1812,
                name        = "King Deepbeard",
                tip         = "Take damage to break Gaseous Bubbles before they expire; otherwise dodge Aftershock.",
            },
            {
                encounterID = 1813,
                name        = "Serpentrix",
                tip         = "Kill the Hydra Spawns he summons when he resurfaces; keep moving with Toxic Wound to stay out of the Toxic Puddle.",
            },
            {
                encounterID = 1814,
                name        = "Wrath of Azshara",
                tip         = "Share Crushing Depths with allies; dispel Arcane Bomb and move out of its landing area.",
            },
        },
    },

    {
        instanceID  = 1458,  -- Neltharion's Lair; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "Neltharion's Lair",
        location    = "Highmountain",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "legion",
        bosses = {
            {
                encounterID = 1790,
                name        = "Rokmora",
                tip         = "Kill Blightshard Skitters before Shatter; stand still during Crystalline Ground.",
            },
            {
                encounterID = 1791,
                name        = "Ularogg Cragshaper",
                tip         = "During Stance of the Mountain, follow and destroy the Bellowing Idol hiding the boss.",
            },
            {
                encounterID = 1792,
                name        = "Naraxas",
                tip         = "Kill the drogbar before she devours them; run away from her when she casts Spiked Tongue.",
            },
            {
                encounterID = 1793,
                name        = "Dargrul the Underking",
                tip         = "Hide behind Crystal Spikes for Magma Wave; kite the Molten Charskin into a spike to stun it.",
            },
        },
    },

    {
        instanceID  = 1493,  -- Vault of the Wardens; LittleWigs source, unverified
        uiMapID     = 0,
        name        = "Vault of the Wardens",
        location    = "Azsuna",
        season      = "timewalking",
        type        = "max",
        mythicPlus  = false,
        timewalking = true,
        twPool      = "legion",
        bosses = {
            {
                encounterID = 1815,
                name        = "Tirathon Saltheril",
                tip         = "Tank: use active mitigation for Darkstrikes; interrupt Furious Blast when the boss has no shield.",
            },
            {
                encounterID = 1850,
                name        = "Inquisitor Tormentorum",
                tip         = "Interrupt Sap Soul, kill the freed prisoners, and face the orb during Inquisitive Stare.",
            },
            {
                encounterID = 1816,
                name        = "Ash'Golm",
                tip         = "Activate Countermeasures to freeze the boss and fire; burn the boss while Brittle.",
            },
            {
                encounterID = 1817,
                name        = "Glazer",
                tip         = "Use lenses to redirect Focus into the boss's back; keep the beam off overloaded lenses.",
            },
            {
                encounterID = 1818,
                name        = "Cordana Felsong",
                tip         = "Use Elune's Light to clear Deepening Shadows and reveal Creeping Doom; dodge the approaching spirits.",
            },
        },
    },
}

-- Append to the main DUNGEONS table (defined in DungeonData.lua)
for _, dungeon in ipairs(twDungeons) do
    KwikTip.DUNGEONS[#KwikTip.DUNGEONS + 1] = dungeon
end

-- ============================================================
-- Runtime lookups — built here after all dungeon data is loaded
-- (Midnight + Timewalking entries combined in a single pass)
-- ============================================================

-- Primary: instanceID (GetInstanceInfo() 8th return) → dungeon
KwikTip.DUNGEON_BY_INSTANCEID = {}
for _, dungeon in ipairs(KwikTip.DUNGEONS) do
    if dungeon.instanceID ~= 0 then
        KwikTip.DUNGEON_BY_INSTANCEID[dungeon.instanceID] = dungeon
    end
end

-- Fallback: uiMapID (C_Map.GetBestMapForUnit) → dungeon
-- Also used for position queries (C_Map.GetPlayerMapPosition requires a uiMapID).
KwikTip.DUNGEON_BY_UIMAPID = {}
for _, dungeon in ipairs(KwikTip.DUNGEONS) do
    if dungeon.uiMapID ~= 0 then
        KwikTip.DUNGEON_BY_UIMAPID[dungeon.uiMapID] = dungeon
    end
    if dungeon.altMapIDs then
        for _, id in ipairs(dungeon.altMapIDs) do
            KwikTip.DUNGEON_BY_UIMAPID[id] = dungeon
        end
    end
end

-- Trash mob lookup: npcID → { dungeon, mob }
-- NOTE: not queried at runtime in Midnight 12.x — hostile NPC GUIDs are tainted and cannot be
-- resolved via C_CreatureInfo.GetCreatureID. Retained for potential future use.
KwikTip.TRASH_BY_NPCID = {}
for _, dungeon in ipairs(KwikTip.DUNGEONS) do
    if dungeon.trash then
        for _, mob in ipairs(dungeon.trash) do
            if mob.npcID and mob.npcID ~= 0 then
                KwikTip.TRASH_BY_NPCID[mob.npcID] = { dungeon = dungeon, mob = mob }
            end
        end
    end
end

-- Boss lookup: encounterID (ENCOUNTER_START event) → { dungeon, boss }
-- altEncounterIDs handles bosses that fire different encounterIDs per variant (e.g. delve event types).
KwikTip.BOSS_BY_ENCOUNTERID = {}
for _, dungeon in ipairs(KwikTip.DUNGEONS) do
    for _, boss in ipairs(dungeon.bosses) do
        local entry = { dungeon = dungeon, boss = boss }
        if boss.encounterID ~= 0 then
            KwikTip.BOSS_BY_ENCOUNTERID[boss.encounterID] = entry
        end
        if boss.altEncounterIDs then
            for _, id in ipairs(boss.altEncounterIDs) do
                if id ~= 0 then
                    KwikTip.BOSS_BY_ENCOUNTERID[id] = entry
                end
            end
        end
    end
end

-- Boss NPC lookup: npcID → { dungeon, boss }
-- NOTE: not queried at runtime in Midnight 12.x — hostile NPC GUIDs are tainted and cannot be
-- resolved via C_CreatureInfo.GetCreatureID. npcID/altNpcIDs fields on boss entries are
-- reference data only (useful for Wowhead cross-referencing). Retained for potential future use.
KwikTip.BOSS_BY_NPCID = {}
for _, dungeon in ipairs(KwikTip.DUNGEONS) do
    for _, boss in ipairs(dungeon.bosses) do
        local entry = { dungeon = dungeon, boss = boss }
        if boss.npcID and boss.npcID ~= 0 then
            KwikTip.BOSS_BY_NPCID[boss.npcID] = entry
        end
        if boss.altNpcIDs then
            for _, id in ipairs(boss.altNpcIDs) do
                if id ~= 0 then
                    KwikTip.BOSS_BY_NPCID[id] = entry
                end
            end
        end
    end
end
