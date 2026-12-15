# Forever coverage follow-up

## What changed

This follow-up to `forever-v0.1.0-alpha.7` shipped as part of alpha.8; see [the alpha.8 notes](FOREVER_ALPHA8_20261214.md) for later changes, including Ribbly Screwspigot and the 71427 recheck. The release tracks 35 dungeon units on 28 maps and registers 229 encounter events; this follow-up registers 233 on the same maps. The [71139 evidence](FOREVER_CURRENT_IDS_71139.json) covers readable Normal-compatible rows, not a complete live roster. Blizzard names nine new dungeons, and the returning-dungeon guide lists both Lower and Upper Blackrock Spire. Shared-map wings are tracked separately in the roster, not inferred by the runtime.[2][10][13]

| Change | Evidence and boundary |
|---|---|
| Shaper’s Terrace: Vitrix (`3001 / 3600`) | Static encounter match and guide-based Poison Shock/stun advice. Blizzard reduced Poison Shock damage on November 19; no one-shot warning, exact range, or console-color claim. [2][3][4] |
| Shaper’s Terrace: Ravasaur Hunters (`3001 / 3499`) | Two guides identify Izha’Rel and Tor’Rel as the Ravasaur Hunters. Control one and focus the other; avoid cleaving the controlled target. [2][6][7] |
| Scholomance: Kirtonos (`289 / 2805`) | The encounter-specific loot record identifies creature `10506`. Use knockback positioning and form-change threat advice; the Blood of Innocents reminder belongs before the pull. [2][8][14] |
| Scholomance: Kormok (`289 / 3055`) | Static exact-name match; summon preparation and skeleton/Bone Shield advice. The spell record includes melee, ranged, and spell attackers, so the warning is not melee-only. [2][8][9] |
| Drowned City: Deathless Guardians (`2970 / 3478`) | The event-specific loot card links this event to loot from Marrow (`260202`), and Blizzard confirms Guardians and Shield Slam are part of his fight.[16][17][3] All The Things lists Guardian creatures under `3478` and Marrow separately as an NPC.[19] The existing event now carries advice for the adds and Marrow, but the timing and scope of `3478` relative to Marrow's pull and death are not verified.[12] |
| Krol’dok: Bossman Toof | Preparation only. Be ready before pulling the bridge Centurions. Method covers the fight; the current database roster and saved events do not tie him to a distinct encounter ID.[11][18] |

## Build 71139 and Blackrock Spire

The installed wowf manifest and executable reported 1.60.1.71139. A network-isolated, read-only CASC inspection used exact-build WoWDBDefs definitions pinned in the evidence. `Map`, `MapDifficulty`, and `DungeonEncounter` have byte-identical readable exports to 71037. Two decoders agreed on the local enUS overlay: 113,873 cache records scanned, 15 matching the three tables, no change to any readable row. The same 3/4/23 declared records remain unreadable. Wrong-build source and cache checks failed closed. The manifest and original cache were unchanged; this does not prove all server hotfixes or what the live client emits.

The pre-pull picker now offers **All / Lower / Upper** in Blackrock Spire. This filters the list only. An actual encounter supersedes preview regardless of the selected wing, `/kwik boss` numbering is unchanged, and leaving the instance resets the filter. Automatic wing, room and pack detection is still out of scope.

## Remaining work

1. **Resolve Toof and Ras before chasing rares.** The saved Normal-mode encounter log contained only already-supported IDs in Krol’dok and Drowned City, including `3478`, and no Scholomance events. It did not record a build for each event. **Bossman Toof** remains preparation-only. The ID-specific Ras record names `Ras Frostwhisperer` but does not identify the creature for `2810`.[11][18][15] A normal playthrough can distinguish what starts for Toof's bridge/boss phases and which event fires during the positively identified Ras fight. There is no need to replay already-observed IDs.
2. **Disposition the remaining readable omissions.** The candidate leaves eight Normal-compatible rows unregistered in the 71139 snapshot: **Ribbly Screwspigot (240)**, **Ras Frostwhisperer (2810)**, **Black Guard Swordsmith (2795)**, **Crimson Hammersmith (2796)**, **Ezra Grimm (2797)**, **Mana Wraith (3312)**, **Lordaeron Captain (3408)**, and **King Op (3504)**.[2] Keep King Op out until there is reliable counterplay, and avoid duplicating existing aliases (e.g. Dalaran’s supported Mana Elemental/Arcanic Enigma is a different checked event). The eight do not include named omissions without readable IDs, unexamined rows, or optional rare groups.[1][2][6]
3. **Check the Spire picker on a normal run before generalizing.** Keep the filter manual until a reliable live location signal is established. Keep raids and any future difficulty modes separate from this Normal-dungeon work. Demon Fall Canyon and Karazhan Crypts have readable client rows but no confirmed playability here.[2][10][13]

The exact local archive passed the packaged Lua fixture in enUS, deDE, and frFR. All three picker states were also exercised in the Forever UI simulator with synthetic instance data. No in-game result, install, tag, or publication is implied.

## Sources

[1] https://github.com/postblink/KwikTip/blob/forever-v0.1.0-alpha.7/Forever/Coverage.json — KwikTip Forever alpha.7 coverage ledger
[2] https://github.com/postblink/KwikTip/blob/forever-v0.1.0-alpha.7/docs/FOREVER_CURRENT_IDS_71037.json — KwikTip readable Forever 71037 instance and encounter rows
[3] https://news.blizzard.com/en-us/article/24315281/wow-forever-hotfixes-november-25-2026 — Blizzard Forever hotfixes through November 25
[4] https://conquestcapped.com/guides/wow-forever/wow-forever-shapers-terrace-guide — Shaper’s Terrace: Vitrix encounter guide
[6] https://mobalytics.gg/wow-forever/dungeons/the-shapers-terrace-guide
[7] https://wowf.io/en/dungeons/shapers-terrace/guide
[8] https://www.warcrafttavern.com/forever/guides/scholomance
[9] https://forever.warcraftdb.com/data/spell/27688
[10] https://worldofwarcraft.blizzard.com/en-us/news/24315643
[11] https://www.method.gg/wow-forever/dungeons/kroldok-stronghold
[12] https://www.method.gg/wow-forever/dungeons/the-drowned-city
[13] https://www.warcrafttavern.com/forever/guides/dungeons
[14] https://www.foreverdb.app/en/forever/embed/dungeons/scholomance/2805 — ForeverDB encounter 2805 links Kirtonos to creature 10506
[15] https://www.foreverdb.app/en/forever/embed/dungeons/scholomance/2810 — ForeverDB encounter 2810: creature not identified
[16] https://www.foreverdb.app/en/forever/embed/dungeons/the-drowned-city/3478 — ForeverDB encounter 3478 links Deathless Guardians to creature 260202
[17] https://www.foreverdb.app/en/forever/npcs/260202/deathless-marrow — ForeverDB creature 260202: Deathless Marrow
[18] https://www.foreverdb.app/en/forever/dungeons-raids/krol-dok-stronghold — ForeverDB's five observed loot groups do not include Bossman Toof
[19] https://github.com/ATTWoWAddon/AllTheThings/blob/3b5a8ce4def64a4277b670c3f62c5954f679b325/.contrib/.db/forever/dungeons%20%26%20raids/the%20drowned%20city.lua#L239-L270 — Guardian encounter and separate Marrow NPC entry
