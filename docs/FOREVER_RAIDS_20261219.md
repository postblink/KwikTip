# Forever alpha.10: Hyjal Summit, the rest of The Barrow Deeps and four dungeon bosses

## What changed

Alpha.10 registers 22 raid events, up from 5, and 242 Normal-mode dungeon events on the same 28 maps, up from 238.

| Area | Before | Now |
|---|---|---|
| The Barrow Deeps (10 players) | 5 of 9 bosses | all 9, including the hidden Umbrinoth |
| Hyjal Summit (20 players) | none | all 13 |
| Onyxia's Lair (40 players) | none | none: tip drafted below, not registered |
| Scholomance | 13 events | 14: adds Ras Frostwhisperer |
| Stratholme | 17 events | 20: adds Crimson Hammersmith, Black Guard Swordsmith, Ezra Grimm |

The Well of Sorrow tip no longer says the boss enrages at four minutes. Blizzard lengthened the timer by 60 seconds on 16 December, so the tip now names no duration.[30]

Nothing here has been tested in the client.

## A second evidence class for raids

Alpha.9 admitted a raid encounter only when the owner's saved log showed its `ENCOUNTER_START`. That log holds five Barrow Deeps events and nothing from Hyjal Summit.[2] The offline reader still cannot decode the `DungeonEncounter` rows for raid maps.

Alpha.10 adds a second class, **published encounter records**, recorded in [the ID evidence file](FOREVER_RAID_PUBLISHED_IDS_20261219.json).[1] An encounter is admitted this way when:

- a pinned published source gives its encounter ID, instance and client name, and the data file uses that client name;
- the raid's difficulty ID was either observed in the saved log or is given by two published sources;
- the ledger lists it under `published_encounterIDs`, and under `single_source_encounterIDs` if only one source gives the ID.

The sources are the BigWigs Forever boss modules, the All The Things database and the hotfix-cache list this repository already kept. The boss modules listen for the same event with the same IDs, so a wrong ID there would break them for every raid group using them. Every identity the saved log can test agrees with them: all five observed Barrow Deeps encounter IDs, and difficulty 243.

| Raid | Difficulty | Encounter IDs | Sources that agree |
|---|---|---|---|
| Hyjal Summit (2981) | 242, from BigWigs and Deadly Boss Mods | 3337 to 3349 | hotfix-cache list, All The Things, BigWigs Forever: all three for all 13 |
| The Barrow Deeps (3052) | 243, observed | 3488 Umbrinoth, 3490 Sonya Darkhallow | hotfix-cache list and BigWigs Forever |
| The Barrow Deeps (3052) | 243, observed | 3485 Ravus and Darlissa, 3487 Del'lynar Songwood | BigWigs Forever only |

Limits:

- None of the 17 published events has been seen by KwikTip in play.
- Difficulty 242 for Hyjal Summit is unobserved. If it is wrong, every Hyjal Summit tip stays hidden and the picker says the raid size is unsupported.
- 3485 and 3487 rest on one source. If the two were swapped, each boss would show the other's tip. Nothing read suggests that, but only an observed start can rule it out.

The runtime is unchanged. A raid entry is still served only in a raid instance, in its own instance, on the single difficulty it lists.

## Names

The data file uses the client's event names, as the identity rule requires. Three Hyjal Summit events are named differently in guides, so their tips open with the guide name or the pairing is plain from the name:

| Event | Client name | Boss in guides |
|---|---|---|
| 3341 | Priestess of the Eclipse | Anara Chillwind |
| 3342 | The Restoration of Ala'ro | Elder Minderel |
| 3340 | Sylvestris and Stormwraith | Sylvestris Dusksong |

All The Things ties each of the three events to that boss's creature, and BigWigs enables each module on the same creature.[1]

## Sources by encounter

Every tip is written from the sources in its row, in new words. "Abilities" means the ability names the BigWigs module tracks, used as a cross-check that the abilities a guide names exist in the fight.[3] Blizzard's hotfixes from 9 to 18 December changed many health, damage and target-count numbers, so the tips avoid tuned numbers and counts.[30]

### The Barrow Deeps

| Event | Strategy | Cross-check | Standing |
|---|---|---|---|
| Ravus and Darlissa (3485) | Method, updated 17 December[4] | Roundup of a kill video and public logs;[7] abilities;[3] hotfix notes name Ravish, Passion Nova and Out With a Bang[30] | Two strategy sources agree. One ID source. |
| Del'lynar Songwood (3487) | Method[5] | Same roundup;[7] abilities;[3] hotfix notes name Arcane Orb, Runic Tempest and Inexorable Advance[30] | Two strategy sources agree. One ID source. Method is inconsistent on where Inexorable Advance stops; the tip only says to run to the opposite wall. |
| Sonya Darkhallow (3490) | Method, updated 18 December[6] | forg.gg kill-log summary;[8] roundup;[7] Icy Veins ability list;[9] abilities[3] | Sources agree on the dark phases at 75%, 50% and 25% and on swapping after Shadow Strike. They disagree on when the Avatar of Vengeance arrives (25% or about 20%), so the tip gives no number. |
| Umbrinoth (3488) | Hotspawn's report of the first kills, 16 December[10] | Icy Veins ability list, strategy "coming soon";[11] abilities[3] | **Unverified.** Three sources agree on the abilities; only one gives a strategy, and no full guide exists. The tip is labelled provisional. Infernal Slash's range differs between sources and is left out. How he is unlocked (resurrecting Sonya's corpse) is in the raid overview as a report. |

The overview's note on the Brooch of the Wardens follows Warcraft Tavern and Wowhead.[12][13]

### Hyjal Summit

| Event | Strategy | Cross-check | Standing |
|---|---|---|---|
| Bandalar, Summit Guardian (3337) | Method, 7 December[14] | Warcraft Tavern;[26] abilities[3] | Two guides agree. |
| Ancient of Decay (3344) | Method, 11 December[15] | Warcraft Tavern;[26] abilities[3] | Two guides agree. |
| Time-Lost Battalion (3339) | Method[16] | Warcraft Tavern;[26] abilities[3] | Two guides agree on the 50% and 40% hand-overs. Method is inconsistent about the second cycle, which the tip leaves out. |
| Sylvestris and Stormwraith (3340) | Method, 13 December[17] | Warcraft Tavern;[26] abilities[3] | Two guides agree; Tavern puts the first change at 75% to 80%, so the tip says "about". |
| Old Gloomlurker (3338) | Method, 7 December[18] | Warcraft Tavern;[26] abilities[3] | Guides agree on the mist and the Horror. Method is inconsistent about whom Renewing Fog heals; either way the boss is kept away from the Horror. Tavern describes a Foglurker add for a second tank, which Method omits; BigWigs lists the creature. The tip does not mention it. |
| Gharalis the Abyssal (3345) | Method, 13 December[19] | Warcraft Tavern;[26] abilities[3] | Two guides agree, including the end at Kathris's 40%. |
| Kathris the Haunted (3346) | Method, 12 December[20] | Warcraft Tavern;[26] abilities[3] | Guides agree on Shriek, the curse and Soul Tether. Method swaps tanks on every Shrouding Bolt; Tavern calls swaps optional. The tip follows Method. Target counts changed on 16 December and are left out. |
| Priestess of the Eclipse (3341) | Method, 7 December[21] | Warcraft Tavern;[26] abilities[3] | Guides agree on the marks, Starfall and Singularity. Method describes one change of phase at about 50%; Tavern and the BigWigs stages describe alternating phases. The tip gives no threshold. Tavern alone says to stop hitting her through Astral Bulwark; left out. |
| The Restoration of Ala'ro (3342) | Method, 15 December[22] | Abilities;[3] hotfix note that healing Ala'ro starts the fight[30] | One guide. No second guide exists yet. |
| Tracker Stillwind (3343) | Method[23] | Abilities;[3] hotfix notes[30] | One guide. Biting Chill, which the guide lists, was removed on 16 December and is not in the tip. BigWigs carries a berserk timer the guide does not mention; left out. |
| Council of Thorns (3347) | Method, 16 December[24] | Abilities;[3] hotfix notes name the same spells[30] | One guide. |
| Nythus the Dreambound (3348) | Method, 16 December[25] | Abilities;[3] hotfix note on Crushing Brambles[30] | One guide, which says some mechanics looked bugged. |
| The Wild King (3349) | Mobalytics, 13 December[27] | ConquestCapped, 16 December;[28] abilities;[3] hotfix notes[30] | Two guides agree. Method has no guide for this boss. |

### Dungeons

| Event | Identity | Strategy | Standing |
|---|---|---|---|
| Ras Frostwhisperer (289 / 2810) | Readable row. It was held back because nothing tied the event to the lich the guides call Ras Frostwhisper. ForeverDB's record for 2810 now links creature 10508 and his loot.[31] | Warcraft Tavern's Scholomance guide, which says it follows Classic;[32] Classic abilities[33] | Provisional Classic advice. Not in the saved log. |
| Crimson Hammersmith (329 / 2796) | Readable row | Classic spawn and Bone Smelt;[34] a Forever guide repeats both[36] | Provisional Classic advice. Not in the saved log. |
| Black Guard Swordsmith (329 / 2795) | Readable row | Classic spawn and "clear the area first";[35] All The Things places the plans by Baroness Anastari's ziggurat;[37] one Forever guide reports a curse[36] | **Unverified** for the curse: one source, and the tip says so. |
| Ezra Grimm (329 / 2797) | Readable row | Blizzard's 9 December hotfix says Premium Grimm Tobacco spawns him;[30] one Forever guide places the box in the smoke shop and reports no special abilities[36] | **Unverified** for the fight: one source. All The Things carries a Classic-era note that a party member must be on the quest; not repeated in the tip. |

## Still missing, and why

1. **Onyxia's Lair.** BigWigs Forever and All The Things give encounter 1084 in instance 249.[1] No source read gives the difficulty ID of the Forever 40-player raid: both boss mods list only the legacy 40-player IDs, 9 and 186, without tying either to Forever. A raid entry without a sourced difficulty fails closed, so Onyxia is not registered. The first `ENCOUNTER_START` the addon logs there settles it. The drafted tip, from Method and Warcraft Tavern:[29][26]

   > Phase 1, to 65%: tank her at the north wall with your back to it. Only the tank stands in front, nobody behind; melee at her sides. Phase 2, she flies: spread for Fireball, tanks gather the whelps and Lair Guards, and move far out of the line when Deep Breath is called. Phase 3, from 40%: let a tank regain threat before damage. Bellowing Roar fears everyone: Fear Ward the tank, drop Tremor Totems and stand between the lava cracks.

2. **Three readable dungeon rows stay excluded**, each with a refreshed reason in the ledger: Mana Wraith (3312), Lordaeron Captain (3408) and King Op (3504). No guide read on 19 December gives counterplay for any of them.[38][39][40][41]
3. **Bossman Toof.** All The Things still lists him as a creature without an encounter, and no other source gives an event ID.[37]
4. **Raid trash.** No source was found.
5. **Other named omissions without readable IDs** in the ledger are unchanged.
6. **In-client acceptance** of the HUD, for dungeons and raids alike.

When the saved log next shows a published raid event, move its ID from `published_encounterIDs` to `observed_encounterIDs`.

## Sources

[1] [FOREVER_RAID_PUBLISHED_IDS_20261219.json](FOREVER_RAID_PUBLISHED_IDS_20261219.json) — encounter IDs, client names and difficulty IDs, with each source pinned to a commit
[2] [FOREVER_LIVE_EVENTS_20261214.json](FOREVER_LIVE_EVENTS_20261214.json) — aggregate of the owner's saved encounter-start log
[3] https://github.com/BigWigsMods/BigWigs_Forever/tree/e2a8e2273f1c58c5866fbed8d8f84d9b8cbe405f — BigWigs Forever boss modules: encounter IDs and tracked abilities
[4] https://www.method.gg/wow-forever/raids/the-barrow-deeps/ravus-and-darlissa — Method, Ravus and Darlissa
[5] https://www.method.gg/wow-forever/raids/the-barrow-deeps/dellynar-songwood — Method, Del'lynar Songwood
[6] https://www.method.gg/wow-forever/raids/the-barrow-deeps/sonya-darkhallow — Method, Sonya Darkhallow
[7] https://kami-labs.fr/en/wow-forever/derniers-boss-des-profondeurs-des-saisons-wow-forever — Kami Labs, roundup of a kill video and public logs for the last three bosses; says it tested nothing in game
[8] https://forg.gg/en/forever/raids/barrow-deeps/sonya-darkhallow — forg.gg, Sonya Darkhallow from kill logs
[9] https://www.icy-veins.com/wow-forever/sonya-darkhallow-boss-guide — Icy Veins, Sonya Darkhallow ability list
[10] https://www.hotspawn.com/world-of-warcraft/news/barrow-deeps-secret-boss-umbrinoth-wow-forever — Hotspawn, how Umbrinoth is unlocked and how the first kills handled him
[11] https://www.icy-veins.com/wow-forever/umbrinoth-boss-guide — Icy Veins, Umbrinoth ability list
[12] https://www.warcrafttavern.com/forever/guides/barrow-deeps/ — Warcraft Tavern, Barrow Deeps raid guide
[13] https://www.wowhead.com/forever/guide/raids/barrow-deeps-overview — Wowhead, Barrow Deeps overview
[14] https://www.method.gg/wow-forever/raids/hyjal-summit/bandalar — Method, Bandalar
[15] https://www.method.gg/wow-forever/raids/hyjal-summit/ancient-of-decay — Method, Ancient of Decay
[16] https://www.method.gg/wow-forever/raids/hyjal-summit/time-lost-battalion — Method, Time-Lost Battalion
[17] https://www.method.gg/wow-forever/raids/hyjal-summit/sylvestris-dusksong — Method, Sylvestris Dusksong
[18] https://www.method.gg/wow-forever/raids/hyjal-summit/old-gloomlurker — Method, Old Gloomlurker
[19] https://www.method.gg/wow-forever/raids/hyjal-summit/gharalis-the-abyssal — Method, Gharalis the Abyssal
[20] https://www.method.gg/wow-forever/raids/hyjal-summit/kathris-the-haunted — Method, Kathris the Haunted
[21] https://www.method.gg/wow-forever/raids/hyjal-summit/anara-chillwind — Method, Anara Chillwind
[22] https://www.method.gg/wow-forever/raids/hyjal-summit/elder-minderel — Method, Elder Minderel
[23] https://www.method.gg/wow-forever/raids/hyjal-summit/tracker-stillwind — Method, Tracker Stillwind
[24] https://www.method.gg/wow-forever/raids/hyjal-summit/council-of-thorns — Method, Council of Thorns
[25] https://www.method.gg/wow-forever/raids/hyjal-summit/nythus-the-dreambound — Method, Nythus the Dreambound
[26] https://www.warcrafttavern.com/forever/guides/raids/ — Warcraft Tavern, raid overview linking its guides for Bandalar, Ancient of Decay, Time-Lost Battalion, Sylvestris Dusksong, Old Gloomlurker, Gharalis the Abyssal, Kathris the Haunted, Anara Chillwind and Onyxia's Lair
[27] https://mobalytics.gg/wow-forever/raids/wild-king-boss-guide — Mobalytics, The Wild King
[28] https://conquestcapped.com/guides/wow-forever/the-wild-king/ — ConquestCapped, The Wild King
[29] https://www.method.gg/wow-forever/raids/onyxias-lair/onyxia — Method, Onyxia
[30] https://worldofwarcraft.blizzard.com/en-us/news/24315281 — Blizzard, WoW: Forever hotfixes, read through 18 December 2026
[31] https://www.foreverdb.app/en/forever/embed/dungeons/scholomance/2810 — ForeverDB encounter 2810, now linking creature 10508
[32] https://www.warcrafttavern.com/forever/guides/scholomance/ — Warcraft Tavern, Scholomance
[33] https://warcraft.wiki.gg/wiki/Ras_Frostwhisper — Ras Frostwhisper abilities
[34] https://warcraft.wiki.gg/wiki/Crimson_Hammersmith — Crimson Hammersmith spawn and Bone Smelt
[35] https://warcraft.wiki.gg/wiki/Black_Guard_Swordsmith — Black Guard Swordsmith spawn
[36] https://talentsforever.com/dungeons/stratholme — Forever Stratholme guide, 15 December 2026
[37] https://github.com/ATTWoWAddon/AllTheThings/tree/39922d92817bc621b9a4b687570664c3e69ff668/.contrib/.db/forever/dungeons%20%26%20raids — All The Things, Forever dungeons and raids
[38] https://mobalytics.gg/wow-forever/dungeons/the-shapers-terrace-guide — Mobalytics, The Shaper's Terrace: King Op's abilities not recorded
[39] https://forg.gg/en/forever/dungeons/shapers-terrace — forg.gg, Shaper's Terrace: one King Op ability, no tactics
[40] https://wowforeverguides.com/dungeons/city-of-dalaran — City of Dalaran guide: Mana Wraith not described
[41] https://wowforeverguides.com/dungeons/ruins-of-lordaeron — Ruins of Lordaeron guide: Lordaeron Captain details marked as reported, no abilities
