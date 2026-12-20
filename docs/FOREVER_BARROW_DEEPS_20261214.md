# Forever alpha.9: The Barrow Deeps

> Alpha.10 registers the other four Barrow Deeps bosses and Hyjal Summit from published encounter records, and removes the fixed enrage time from the Well of Sorrow tip. See [the alpha.10 note](FOREVER_RAIDS_20261219.md). The text below describes alpha.9.

## What changed

Alpha.9 adds boss tips for five encounters in The Barrow Deeps raid. Dungeon coverage is unchanged from alpha.8.

| Event | Starts in the saved log | Strategy source |
|---|---:|---|
| Chillhowl (`3052 / 3491`) | 4 | Method's Chillhowl guide, updated 10 December 2026.[2] |
| Elder Tangleclaw (`3052 / 3486`) | 1 | Method's Elder Tangleclaw guide, updated 10 December 2026.[3] |
| Amethrax (`3052 / 3484`) | 7 | Method's Amethrax guide, updated 11 December 2026.[4] |
| Khalith the Dreadspinner (`3052 / 3489`) | 1 | Method's Khalith the Dreadspinner guide, updated 11 December 2026.[5] |
| Well of Sorrow (`3052 / 3483`) | 12 | Method's Well of Sorrow guide, updated 11 December 2026.[6] |

Blizzard's raid hotfixes of 10 and 14 December 2026 reduced health and damage and fixed a Well of Sorrow spell interaction.[7] None of them changes what a player should do, so no tip depends on a tuned number.

## Why the raid has its own evidence class

Dungeon encounters are admitted from readable `DungeonEncounter` rows. That does not work here. Build 71427's readable `Map` table says instance 3052 is a raid, but the encounter rows for it are in a table section the offline reader cannot decode.[8]

The five IDs instead come from the owner's saved encounter log, where the installed addon recorded the client sending `ENCOUNTER_START` for each of them in instance 3052 on difficulty 243 with a group size of 10.[1] That is direct evidence of the event the addon listens for. It has limits:

- The log does not record the client build for each event.
- It shows the event arrived. It does not show a tip, because the installed addon had none for these events.
- It covers one difficulty. The runtime serves the raid entry only in a raid instance with instance ID 3052 on difficulty 243, and stays quiet on any other.

Two more Barrow Deeps encounters, Umbrinoth (3488) and Sonya Darkhallow (3490), appear only in a hotfix cache written by build 71346. No start event was observed for either and no boss guide was found, so neither is registered. The coverage test fails if a cache-only encounter for a registered raid is left without a recorded reason.

Hyjal Summit and Onyxia's Lair have no observed events and are not registered.

## Runtime change

The Forever flavor previously served entries only in party instances on Normal. An entry of type `raid` is now served only in a raid instance, on the single difficulty it lists. Dungeon entries are unchanged: party instances, Normal only. A missing difficulty list still fails closed. The manual boss picker and `/kwik boss` work in the raid under the same rule.

The raid entry has no verified boss order, so a kill does not preview another boss.

## Remaining work

1. In-client acceptance: enter the raid, check the overview with the Persistent Tip Window on, preview a boss, pull one and confirm the tip takes over and clears afterwards.
2. The other Barrow Deeps encounters, once a start event is observed.
3. Raid trash advice. No source was found.
4. Other raid sizes or difficulties, once their difficulty IDs are observed.

## Sources

[1] [FOREVER_LIVE_EVENTS_20261214.json](FOREVER_LIVE_EVENTS_20261214.json) — aggregate of the owner's saved encounter-start log; the five raid events are listed under `observed_unregistered`, as they stood before this release
[2] https://www.method.gg/wow-forever/raids/the-barrow-deeps/chillhowl — Method, Chillhowl boss guide
[3] https://www.method.gg/wow-forever/raids/the-barrow-deeps/elder-tangleclaw — Method, Elder Tangleclaw boss guide
[4] https://www.method.gg/wow-forever/raids/the-barrow-deeps/amethrax — Method, Amethrax boss guide
[5] https://www.method.gg/wow-forever/raids/the-barrow-deeps/khalith-the-dreadspinner — Method, Khalith the Dreadspinner boss guide
[6] https://www.method.gg/wow-forever/raids/the-barrow-deeps/well-of-sorrow — Method, Well of Sorrow boss guide
[7] https://worldofwarcraft.blizzard.com/en-us/news/24315281 — Blizzard, WoW: Forever hotfixes through December 14, 2026
[8] [FOREVER_CURRENT_IDS_71427.json](FOREVER_CURRENT_IDS_71427.json) — readable Forever 71427 rows, including the added raid maps and the cache-only encounter list
