# Forever coverage follow-up

## What changed

This is an unpublished source follow-up to `forever-v0.1.0-alpha.7`. The release tracks 35 dungeon units on 28 maps and registers 229 encounter events; this follow-up registers 233 on the same maps. The comparison uses the readable Normal-compatible rows in the preserved 1.60.1.71037 snapshot, not a complete live roster.[1][2] Blizzard names nine new dungeons, and the returning-dungeon guide lists both Lower and Upper Blackrock Spire. Shared-map wings are tracked separately in the roster, not inferred by the runtime.[2][10][13]

| Change | Evidence and boundary |
|---|---|
| Shaper’s Terrace: Vitrix (`3001 / 3600`) | Static encounter match and guide-based Poison Shock/stun advice. Blizzard reduced Poison Shock damage on November 19; no one-shot warning, exact range, or console-color claim. [2][3][4] |
| Shaper’s Terrace: Ravasaur Hunters (`3001 / 3499`) | Two guides identify Izha’Rel and Tor’Rel as the Ravasaur Hunters. Control one and focus the other; avoid cleaving the controlled target. [2][6][7] |
| Scholomance: Kirtonos (`289 / 2805`) | The encounter-specific loot record identifies creature `10506`. Use knockback positioning and form-change threat advice; the Blood of Innocents reminder belongs before the pull. [2][8][14] |
| Scholomance: Kormok (`289 / 3055`) | Static exact-name match; summon preparation and skeleton/Bone Shield advice. The spell record includes melee, ranged, and spell attackers, so the warning is not melee-only. [2][8][9] |
| Krol’dok: Bossman Toof; Drowned City: Deathless Marrow | Preparation only. Warn before pulling the bridge Centurions and advise picking up Marrow’s adds. Do not use creature IDs as encounter IDs or treat Deathless Guardians (`3478`) as Marrow. [1][11][12] |

## What to do next

1. **Refresh the identity baseline.** The locally installed Forever build was 1.60.1.71139 at inspection. The checked readable rows and hotfix overlay in the repository are from 1.60.1.71037, including these additions.[2] Compare the exact installed build’s readable `Map`, `MapDifficulty`, and `DungeonEncounter` rows and local hotfixes; retain any unreadable sections as unknown. Do not bump the evidence date or call a static row proof of a live HUD event.
2. **Resolve regular fights before chasing rares.** Look for positively identified encounter starts or independently corroborated event-to-creature matches for **Bossman Toof**, **Deathless Marrow**, and **Ras Frostwhisper**. The ID-specific Ras record names `Ras Frostwhisperer` but does not identify the creature; check before attaching the lich’s strategy to `2810`.[11][12][15] Prefer existing recorded observations or the next normal playthrough; don't request a dedicated replay just to repeat an observed ID.
3. **Disposition the remaining readable omissions.** The candidate leaves eight Normal-compatible rows unregistered in the 71037 snapshot: **Ribbly Screwspigot (240)**, **Ras Frostwhisperer (2810)**, **Black Guard Swordsmith (2795)**, **Crimson Hammersmith (2796)**, **Ezra Grimm (2797)**, **Mana Wraith (3312)**, **Lordaeron Captain (3408)**, and **King Op (3504)**.[1][2] Keep King Op out until there is reliable counterplay, and avoid duplicating existing aliases (e.g. Dalaran’s supported Mana Elemental/Arcanic Enigma is a different checked event). The eight do not include named omissions without readable IDs, unexamined rows, or optional rare groups.[1][2][6]
4. **Improve pre-pull access before automating rooms.** The current picker works by shared instance, not detected wing. A manual wing filter for **Blackrock Spire** is a useful, small follow-up; only generalize to Scarlet, Dire Maul and Stratholme after checking the workflow. Automatic wing/room routing needs a reliable live location signal and should fall back to shared preparation when ambiguous.[1][2] Keep raids and any future difficulty modes separate from this Normal-dungeon work. Demon Fall Canyon and Karazhan Crypts have readable client rows but no confirmed playability here.[2][10][13]

This work was checked with a packaged Lua fixture. No in-game result, install, tag, or publication is implied.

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
