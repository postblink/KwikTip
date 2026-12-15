# Maraudon quest guidance

- `/kwik quests` prints the covered quests in your character's log, including objectives, landmarks, and turn-in locations. When the client reports a quest ready for turn-in, the guide shows the destination instead of sending you back to the objective.
- `/kwik quests pickup` is available before entry and inside the dungeon. It shows pickup locations for your faction; with readable quest status, it leaves out quests already held or completed. It does not check level or chain eligibility.
- The Normal-mode Maraudon overview shows a short prompt when Persistent Tip Window is enabled. Detailed text is local chat, not party chat. Boss tips take priority. There is no inferred current wing, arrow, auto-accept, or saved quest history.

## Quest and route evidence

| Quest IDs | Where to look |
| --- | --- |
| `7070` Alliance / `7068` Horde — Shadowshard Fragments | Shadowshard Rumblers and Smashers in the outer purple approach, before the portal.[1][6][7] |
| `7041` Alliance / `7029` Horde — Vyletongue Corruption | Fill the vial at the orange-crystal pool before the portal; use it on Vylestem Vines inside the orange wing and kill the Scions.[1][8][9] |
| `7028` — Twisted Evils | Loot across either wing. Forever's quest record requires 25 carvings; the older Classic-based guide lists 15.[1][10][5] |
| `7067` — The Pariah's Instructions | Kill the Nameless Prophet for the amulet. Kolk, Gelk, and Magra are outside the portals; Maraudos is inside purple, Veng inside orange. Use the amulet on each Khan and combine the gems.[1][2][11] |
| `7044` and `7046` — Legends and The Scepter of Celebras | Pick up from Cavindra before the orange portal. Loot the Rod from Noxxion (orange) and Diamond from Lord Vyletongue (purple); defeat Celebras the Cursed where the wings meet and speak to the Redeemed for the ritual.[2][12][13] |
| `93404` — Rot and Regret | Woodwyrd's chain comes through Razorfen Downs; the water is in Rotgrip's pools in inner Maraudon.[1][4][17] |
| `96776` Horde — An'she's Radiance | Olana Brighthoof in Mulgore; look in the high part of the white-crystal chamber behind Landslide, past Earth Song Falls.[1][2][18] |
| `7065` Alliance / `7064` Horde — Corruption of Earth and Seed | Defeat Princess Theradras at Zaetar's Grave.[3][14][15] |
| `7066` — Seed of Life | Speak to Zaetar's Spirit after the Princess; bring the seed to Keeper Remulos in Moonglade.[1][3][16] |

## Client behavior

`C_QuestLog.IsOnQuest`, `ReadyForTurnIn`, `IsQuestFlaggedCompleted`, `GetQuestObjectives`, and `QUEST_LOG_UPDATE` were checked against the generated API documentation extracted from the local Forever client. Runtime tests use synthetic quest data and execute the packaged addon's actual slash and event handlers. They do not establish live quest, waypoint, or wing detection behavior. Guidance prose is English; objective text, when readable, comes from the client's quest log.

## Sources

[1] https://www.icy-veins.com/wow-forever/maraudon-quests
[2] https://www.wowhead.com/forever/guide/maraudon-dungeon-overview-location-rewards
[3] https://mmonster.co/wow-forever/guides/dungeons/maraudon
[4] https://frostyboost.com/blog/guides/wow-forever-maraudon-quests
[5] https://www.warcrafttavern.com/forever/guides/maraudon-quests
[6] https://forever.warcraftdb.com/data/quest/7070
[7] https://forever.warcraftdb.com/data/quest/7068
[8] https://forever.warcraftdb.com/data/quest/7041
[9] https://forever.warcraftdb.com/data/quest/7029
[10] https://forever.warcraftdb.com/data/quest/7028
[11] https://forever.warcraftdb.com/data/quest/7067
[12] https://forever.warcraftdb.com/data/quest/7044
[13] https://forever.warcraftdb.com/data/quest/7046
[14] https://forever.warcraftdb.com/data/quest/7065
[15] https://forever.warcraftdb.com/data/quest/7064
[16] https://forever.warcraftdb.com/data/quest/7066
[17] https://forever.warcraftdb.com/data/quest/93404
[18] https://forever.warcraftdb.com/data/quest/96776
