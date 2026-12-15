# Forever alpha.8

## What changed

Alpha.8 registers 238 Normal-mode dungeon events on the same 28 maps, up from 229 in alpha.7. It carries the [coverage follow-up](FOREVER_COVERAGE_FOLLOWUP.md) (Vitrix, Ravasaur Hunters, Kirtonos, Kormok, the Blackrock Spire picker filter and [Maraudon quest guidance](FOREVER_MARAUDON_QUESTS.md)) and adds five events.

| Event | Identity | Strategy basis and boundary |
|---|---|---|
| Ribbly Screwspigot (`230 / 240`) | Readable row at every checked build; the event started six times in the saved log.[1][2] | Classic abilities (Gouge, Hamstring, flees near 30%).[7] The Forever dungeon guide says he is friendly until threatened and fights with his cronies.[8] |
| Jarien and Sothos (`329 / 3760`) | Row first readable at 71427; the event started once in the saved log, two minutes after Balnazzar.[1][2] Blizzard's December 1 hotfix names the encounter.[3] | Classic strategy, which the Forever roundup repeats: kill Sothos first, hold Jarien apart.[4][5] The sources disagree on how many players Jarien's Cleave hits, so the tip leaves it out. |
| Mor Grayhoof (`229 / 3761`) | Row first readable at 71427; the event started once in the saved log.[1][2] | Classic strategy: stop Healing Touch and Rejuvenation, dispel the area Moonfire, leave Hurricane, respect Reflection in sprite form.[4][6] |
| Theldren (`230 / 3758`) | Row first readable at 71427.[1] Not in the saved log. | Classic strategy: four random gladiators, healer and casters first.[4][9] |
| Isalien (`429 / 3759`) | Row first readable at 71427.[1] Not in the saved log. | Classic strategy: kill Empyrean first, interrupt Regrowth.[4][10] |

All five tips carry the "Provisional Classic advice" label already used in Blackrock Spire. The roundup that describes these bosses in Forever says its details follow the Classic versions and may change.[4] Where each ghost is summoned is in the dungeon's preparation advice, because an encounter tip appears only after the summon.

Balnazzar's tip now gives the 40% transform threshold from Blizzard's December 9 hotfix.[3] The other Forever dungeon hotfixes from November 25 to December 14 were tuning or bug fixes that do not change what a player should do.

Mor Grayhoof is listed after the Upper Spire bosses so that existing `/kwik boss` numbers do not move. The picker groups him with Lower.

## Build 71427

The installed wowf manifest and executable reported 1.60.1.71427. The same network-isolated, read-only reader used for earlier builds was rebuilt with that build pinned, and decoded `Map`, `MapDifficulty` and `DungeonEncounter` with exact-build WoWDBDefs definitions.[1][11] The layout hashes match the previous ledger. Against the last decoded snapshot:

- every previously readable row is still present, and no `Map` or `DungeonEncounter` row changed;
- `DungeonEncounter` gained 3758, 3759, 3760 and 3761;
- `Map` gained Hyjal Summit (2981) and The Barrow Deeps (3052), both raid maps;
- one `MapDifficulty` row changed, for Onyxia's Lair, which KwikTip does not cover.

Sections holding 1, 4 and 23 declared records remain unreadable. A derivation self-check rebuilt the previous ledger's per-map rows from the preserved 71037 decode before the new ledger was written.

The 71427 client had not been launched when the ledger was built, so there is no hotfix cache from that build. The only local cache was written by 71346. It is reported in the ledger for context: every `DungeonEncounter` record in it that has a readable 71427 row equals that row. It does not qualify 71427 server hotfixes.

## What the saved log shows

The installed addon records each `ENCOUNTER_START` it receives. The [aggregate ledger](FOREVER_LIVE_EVENTS_20261214.json) holds 352 starts for 182 distinct events from 2026-11-05 to 2026-12-13.[2] Of the 238 registered events, 177 were received at least once on Normal in the expected instance. The other 61 were not run; the log does not show them to be missing.

This is evidence that the client sends those events with those IDs. The log does not record the client build for each event, and it does not show that a tip was displayed. In-client acceptance of the HUD is still open.

## Remaining work

1. **Readable rows without a tip.** Seven Normal-compatible rows stay excluded with a reason in the ledger: Ras Frostwhisperer (2810), Black Guard Swordsmith (2795), Crimson Hammersmith (2796), Ezra Grimm (2797), Mana Wraith (3312), Lordaeron Captain (3408) and King Op (3504).
2. **Bossman Toof.** Still preparation only. The saved Krol'dok run contains the five supported events and no sixth.
3. **Unobserved dungeons.** Hall of Thanes, Stormwind Stockade, Scholomance and Dire Maul have no events in the saved log.
4. **Raids.** The saved log also contains five Barrow Deeps events at difficulty 243. Their `DungeonEncounter` rows are in an unreadable section, so raid coverage needs its own evidence class and is not part of this dungeon ledger.

## Sources

[1] [FOREVER_CURRENT_IDS_71427.json](FOREVER_CURRENT_IDS_71427.json) — readable Forever 71427 instance and encounter rows, with comparison and cache notes
[2] [FOREVER_LIVE_EVENTS_20261214.json](FOREVER_LIVE_EVENTS_20261214.json) — aggregate of the owner's saved encounter-start log
[3] https://worldofwarcraft.blizzard.com/en-us/news/24315281 — Blizzard, WoW: Forever hotfixes through December 14, 2026
[4] https://wowforeverprogress.com/en/news/t05-summon-bosslari-theldren-isalien-jarien-sothos-mor-grayhoof — Forever roundup of the four Dungeon Set 2 summon encounters added in 71346
[5] https://warcraft.wiki.gg/wiki/Jarien — Jarien and Sothos abilities and Classic strategy
[6] https://warcraft.wiki.gg/wiki/Mor_Grayhoof — Mor Grayhoof abilities, forms and Classic strategy
[7] https://warcraft.wiki.gg/wiki/Ribbly_Screwspigot — Ribbly Screwspigot abilities
[8] https://www.warcrafttavern.com/forever/guides/blackrock-depths — Forever Blackrock Depths guide, Grim Guzzler activation steps
[9] https://warcraft.wiki.gg/wiki/Theldren — Theldren abilities and gladiator roster
[10] https://warcraft.wiki.gg/wiki/Isalien — Isalien abilities and Classic strategy
[11] https://github.com/wowdev/WoWDBDefs/tree/3408a807c8e0f7256f3cfbdd5de6b4826efe2369 — WoWDBDefs definitions pinned for the 71427 decode
