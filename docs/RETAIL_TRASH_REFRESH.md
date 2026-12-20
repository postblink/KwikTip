# Retail Midnight Season 2 trash refresh

**Audit: December 20, 2026.** Scope is the eight live Season 2 Mythic+ dungeons in Blizzard's rotation, not past rotations or the announced Eclipse/Season 3 pool[9][10]. The Turbulent Timeways event in Echoes of the Worldcore is outside this Mythic+ refresh[21]. Compared every Method trash section with the shipped Lua sections and cross-checked against Icy Veins' Season 2 guides (November 30). These are written-guide checks, not in-game validation.

| Dungeon | Method update | Findings and changes |
| --- | --- | --- |
| Altar of Fangs | Aug 22 | Added the six interactable Caustic Mist Totems before Rav'i; the four Infusion Totems and ensuing Ascendant Serpent kill before Zul'jan; and the optional Unfinished Mixture profession buff. Prioritized the Ritual Chieftain and Piercing Hiss; Fetid Spit is damage on a random target, not a dodge cue[1][11]. |
| Den of Nalorakk | Oct 14 | Added Scavenge near offerings, prioritized Healing Breeze over Earth Bolt, and clarified the Mother's Wrath trigger and Starvation Effigy response. Foregrounded snow-free cover and the optional Winter Squall kill; added Glacial Tomb freedom, Snowdrift avoidance, Shred Armor and Volatile Totem responses[2][12]. |
| Kings' Rest | Aug 18 | Filled the empty Golden Serpent approach (Hex Volley, the purge-killed Minion of Zul, Animated Guardian, Shadow-Borne Champion and Umbral Warrior). Added the missing Mchimba gauntlet/construct cues, prioritizing the Interment Construct rescue and Wretched Discharge interrupt. Added Honored Raptor before the council; Shadow of Zul remains in Dazar's section[3][13]. |
| Murder Row | Aug 18 | The existing roster matched Method's sections. Promoted the Seduction stop and captain/death-AoE warnings, distinguished spare Fel Missiles stops, and clarified the Curse of Doom dispel-or-soak choice and what spawns a Doomguard[4][14]. |
| Ruby Life Pools | Oct 14 | Added Defier Draghar before Melidrussa, plus egg pathing and the whelp stack reset. Updated the last approach to avoid overlapping Thundercloud detonations, without relying on the differing shield spell names in the two guides[5][15]. |
| Temple of Sethraliss | Aug 18 | Corrected the Serrated Charge response to a bleed. Added the bridge crossing and Dutiful Tamer before Merektha, the Spark Channeler gauntlet before Galvazzt, and the two eye channels and their protection before the Avatar[6][16]. |
| The Blinding Vale | Oct 14 | Moved Light Bolt Volley and dormant-Lasher activation guidance to Radiant Spellsower; moved Uproot to Virid Grovekeeper. Method gives a Lightbloom Pollination shield response while Icy Veins recommends the kick; the tip only promises what to do if the shield goes up. Added Lightwarden's Blight death hazards and two recurring trash cues before Ruia. Neither guide documents a separate Ikuzz approach, so section 2 remains empty rather than inventing a route[7][17]. |
| Voidscar Arena | Aug 18 | Put both opening paths' lieutenant cues and earned buffs up front without choosing a route. Prioritized Magma Totems over Lava Bolt and added the three-Brutalizer gate requirement and why to stop Devour before Charonus[8][18]. |

Blizzard's November 24 and December 15 hotfix rollups were checked for section-relevant changes. The matching trash entries in the November rollup adjust damage, cooldown or health, not the counterplay captured here[19][20].

## Routing and validation

- Existing boss indices, maps, NPC/encounter identities, and section progress rules are unchanged. New entries use the existing unset `npcID = 0` convention. Named approach hazards and interactables are player reminders; they do not detect packs or select a route.
- `/kwik trash <n>` still selects an approach manually; `/kwik trash` still prints the full current section. The opt-in HUD still shows a capped prefix. Put the most important kicks, gates, or hazards early so they are not hidden by overflow.
- `tests/test_trash_sections.lua` exercises these reminders through the production display and slash paths with mocked client APIs, including manual selection, no cross-section leakage, overflow and an intentionally empty section. Live HUD readability and spell behavior were not tested.

## Sources

[1] https://www.method.gg/guides/dungeons/altar-of-fangs — altar-of-fangs
[2] https://www.method.gg/guides/dungeons/den-of-nalorakk — den-of-nalorakk
[3] https://www.method.gg/guides/dungeons/kings-rest — kings-rest
[4] https://www.method.gg/guides/dungeons/murder-row — murder-row
[5] https://www.method.gg/guides/dungeons/ruby-life-pools — ruby-life-pools
[6] https://www.method.gg/guides/dungeons/temple-of-sethraliss — temple-of-sethraliss
[7] https://www.method.gg/guides/dungeons/the-blinding-vale — the-blinding-vale
[8] https://www.method.gg/guides/dungeons/voidscar-arena — voidscar-arena
[9] https://worldofwarcraft.blizzard.com/news/24294369/midnight-season-2-is-now-live — blizzard-season-2
[10] https://worldofwarcraft.blizzard.com/en-us/news/24315285 — blizzard-eclipse
[11] https://www.icy-veins.com/wow/altar-of-fangs-dungeon-guide — Icy Veins: altar-of-fangs-dungeon-guide
[12] https://www.icy-veins.com/wow/den-of-nalorakk-dungeon-guide — Icy Veins: den-of-nalorakk-dungeon-guide
[13] https://www.icy-veins.com/wow/kings-rest-dungeon-guide — Icy Veins: kings-rest-dungeon-guide
[14] https://www.icy-veins.com/wow/murder-row-dungeon-guide — Icy Veins: murder-row-dungeon-guide
[15] https://www.icy-veins.com/wow/ruby-life-pools-dungeon-guide — Icy Veins: ruby-life-pools-dungeon-guide
[16] https://www.icy-veins.com/wow/temple-of-sethraliss-dungeon-guide — Icy Veins: temple-of-sethraliss-dungeon-guide
[17] https://www.icy-veins.com/wow/blinding-vale-dungeon-guide — Icy Veins: blinding-vale-dungeon-guide
[18] https://www.icy-veins.com/wow/voidscar-arena-dungeon-guide — Icy Veins: voidscar-arena-dungeon-guide
[19] https://worldofwarcraft.blizzard.com/news/24315749/hotfixes-december-15-2026 — blizzard-dec15
[20] https://worldofwarcraft.blizzard.com/news/24307310/hotfixes-november-24-2026 — blizzard-nov24
[21] https://worldofwarcraft.blizzard.com/news/24317868/midnight-echoes-of-the-worldcore-content-update-notes — blizzard-echoes
