# Forever dungeon quest guidance

- `/kwik quests` shows routes and turn-ins for covered quests in your log. `/kwik quests pickup` shows potential starters by faction, including items picked up inside a dungeon. Both commands work outside the instance and accept an optional dungeon name: `maraudon`, `deadmines`, or `wailing caverns`.
- Pickup notes name known prerequisites but do not determine whether you meet requirements. The pickup list hides quests known to be held or completed and warns when it cannot check the status of displayed entries. Only the character's active quests produce objective routes.
- The Normal-mode Persistent Tip Window shows a compact hint for the current dungeon only. Boss tips and manual previews take priority. Guidance is English; objective text comes from the client when readable. The addon prints locally and never accepts, tracks, or turns in quests on your behalf.

## Deadmines — instance 36

All seven covered pickups are Alliance, as listed by the Forever dungeon quest guide[1]. Quest titles alone are ambiguous: the Defias Traitor escort (`155`) unlocks the VanCleef quest (`166`) and is not treated as the dungeon objective[3][4].

| Quest ID | Pickup and prerequisite | Route and turn-in |
| --- | --- | --- |
| `168` Collecting Memories | Wilder Thistlenettle, Stormwind | Loot 4 Miners' Union Cards from the undead miners before the Moonbrook portal; return to Wilder[1][5]. |
| `167` Oh Brother... | Wilder Thistlenettle, Stormwind | Loot Foreman Thistlenettle's badge in the same pre-portal mine; return to Wilder[1][16]. |
| `214` Red Silk Bandanas | Scout Riell, Sentinel Hill; finish the Defias Traitor escort (`155`) | Collect 10 bandanas from Defias; return to Scout Riell[1][4][15]. |
| `2040` Underground Assault | Shoni the Shilent, Stormwind | Loot the Gnoam Sprecklesprocket from Sneed's Shredder and return it to Shoni[1][17]. |
| `92753` Destruction in Deadmines | Alba Fairmoon, Westfall; start at Testing the Wells (`92742`), through Explosive Consultation (Stormwind City, `92752`) | Plant the explosives at the forge in Gilnid's room; meet Alba at the exit in the hills behind Moonbrook, not at the pickup[1][7][8]. |
| `166` The Defias Brotherhood | Gryan Stoutmantle, Sentinel Hill; finish the Defias Traitor escort (`155`) | Loot Edwin VanCleef's head on the ship and return to Gryan[1][3][4]. |
| `373` The Unsent Letter | Use the letter dropped by Edwin VanCleef | Bring it to Baros Alexston in Cathedral Square, Stormwind[1][6]. |

## Wailing Caverns — instance 43

The covered Ratchet and cavern starters are shared; Serpentbloom and Leaders of the Fang are Horde pickups[2]. The skull cave and the approach tunnels are outside the portal; Deviate Eradication and the Fang leaders require going inside[2].

| Quest ID | Pickup and prerequisite | Route and turn-in |
| --- | --- | --- |
| `959` Trouble at the Docks | Crane Operator Bigglefuzz, Ratchet | Follow the right-hand route before the portal and loot the port from Mad Magglish; return to Bigglefuzz[2][12]. |
| `1486` Deviate Hides | Nalpak, cave above the skull | Loot 20 hides from beasts before or inside the portal; return to Nalpak[2][9]. |
| `1491` Smart Drinks | Mebok Mizzyrix, Ratchet; turn in Raptor Horns (`865`) first | Loot 6 Wailing Essence from ectoplasms before or inside the portal; return to Mebok[2][10][11]. |
| `1487` Deviate Eradication | Ebru, cave above the skull | Kill 7 each of four Deviate types inside the portal; return to Ebru[2][18]. |
| `962` Serpentbloom | Apothecary Zamah, Thunder Bluff | Gather 10 Serpentbloom on either side of the portal; return to Zamah[2][19]. |
| `914` Leaders of the Fang | Nara Wildmane, Thunder Bluff; start at The Barrens Oases (`886`) and finish through Nara Wildmane (`1490`) | Loot one gem from each of the four Fang leaders, then return to Nara[2][20]. |
| `6981` The Glowing Shard | After the four Fang leaders, escort the Disciple of Naralex to reach Mutanus the Devourer and use his shard[2][21]. | Ask Sputtervalve in Ratchet about the shard, then turn it in to Falla Sagewind on the mountain above the cavern[13][22]. |

## Evidence and limits

Quest IDs, objective counts and turn-in NPCs come from individual Forever IcyDB records. The Forever guides corroborate route landmarks and faction restrictions. Instance IDs are the ones already registered by the addon and documented in [Deadmines instance evidence](FOREVER_DEADMINES_IDS_70790.json) and [Wailing Caverns instance evidence](FOREVER_WAILING_CAVERNS_IDS_70790.json). Existing routes retain their [Maraudon evidence](FOREVER_MARAUDON_QUESTS.md).

The public API export is interface `16001`, build `70790`; it documents `C_QuestLog.IsOnQuest`, `IsQuestFlaggedCompleted`, `ReadyForTurnIn`, `GetQuestObjectives`, and `QUEST_LOG_UPDATE`[14]. The packaged Lua runtime tests use synthetic quest state. They exercise the real addon slash and event handlers, not live quest availability, navigation, client updates, or rendering.

## Sources

[1] https://www.icy-veins.com/wow-forever/deadmines-quests
[2] https://www.icy-veins.com/wow-forever/wailing-caverns-quests
[3] https://db.icy-veins.com/wow-forever/quests/166
[4] https://db.icy-veins.com/wow-forever/quests/155
[5] https://db.icy-veins.com/wow-forever/quests/168
[6] https://db.icy-veins.com/wow-forever/quests/373
[7] https://db.icy-veins.com/wow-forever/quests/92753
[8] https://db.icy-veins.com/wow-forever/quests/92742
[9] https://db.icy-veins.com/wow-forever/quests/1486
[10] https://db.icy-veins.com/wow-forever/quests/1491
[11] https://db.icy-veins.com/wow-forever/quests/865
[12] https://db.icy-veins.com/wow-forever/quests/959
[13] https://db.icy-veins.com/wow-forever/quests/6981
[14] https://atraeau.github.io/WoW-Addons/api.json
[15] https://db.icy-veins.com/wow-forever/quests/214
[16] https://db.icy-veins.com/wow-forever/quests/167
[17] https://db.icy-veins.com/wow-forever/quests/2040
[18] https://db.icy-veins.com/wow-forever/quests/1487
[19] https://db.icy-veins.com/wow-forever/quests/962
[20] https://db.icy-veins.com/wow-forever/quests/914
[21] https://www.icy-veins.com/wow-forever/wailing-caverns-guide
[22] https://m.youtube.com/watch?v=ESu9vzaio-4
