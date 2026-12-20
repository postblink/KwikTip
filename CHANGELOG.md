# KwikTip (Retail)

## 3.8.0

For patch 12.1.7.

- Turn on compact combat tips in settings or with `/kwik compact on` for short reminders and role cues on all 28 Season 2 Mythic+ bosses. Full tips remain the default. Use `/kwik compact off` to switch back.
- Before a pull, use `/kwik boss` to list bosses, then `/kwik boss <number or name>` to preview a full tip. Combat dismisses the preview, or use `/kwik boss clear`.
- `/kwik prep` prints instance guidance in local chat without sharing your notes.
- Updated six boss strategies and added 24 trash entries, including the approach to the Golden Serpent in Kings' Rest.

Tested offline, not in the live client.

## 3.7.0

For patch 12.1.7.

- Trash tips are back. With **Persistent Tip Window** enabled, the HUD shows tips for the packs leading up to the next boss between fights, in 16 dungeons including all eight Season 2 Mythic+ dungeons.
- `/kwik trash` prints the full list for the current section; `/kwik trash 2` switches to the second boss's section.
- In a key, the trash section takes the place of the affix details between fights; the one-line affix summary stays.
- Timewalking: tips for 109 more bosses in 29 dungeons from the Burning Crusade, Wrath of the Lich King, Mists of Pandaria, Warlords of Draenor and Legion pools. Every registered Timewalking boss now has a tip.

Trash tips are grouped by boss section from the guides. The addon cannot see which pack you are fighting, and the section resets after a reload until the next boss pull.

The new Timewalking tips are short reminders based on each boss's wiki page. They have not been checked in a Timewalking run.

## 3.6.0

For patch 12.1.7.

- New raid tips: Kith'ix (The Unbinding of Kith'ix) and Rotmire (Sporefall), with role notes.
- New delve tips: Den'Zara and Kindo'jan in The Labyrinth of Kindo'jan.
- Nymrissa Wavecaller's tip (The Tidebound Grotto) now appears when the fight starts; it was registered under the wrong encounter ID.
- Delve boss tips now appear at the pull for Drakta, Gnok, Gralka Snake-Eater and the Osseous Amalgamation, which had no encounter ID.
- Added a second encounter ID for Esuritus and for the four Nexus Timewalking bosses.
- The Shadow Enclave is now recognised by its map as well as its instance. The Grudge Pit no longer shares The Darkway's map ID.
- Zaen Bladesorrow: the Murder in a Row tip now mentions the marked safe zone each barrel gained in a hotfix.
- The download no longer includes development tools, tests or README images.

Earlier releases: https://github.com/postblink/KwikTip/releases
