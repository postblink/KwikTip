<p align="center">
  <img src="assets/showcase/kwiktip-hero.png" alt="KwikTip: a compact dungeon HUD for World of Warcraft. Retail HUD example shown." />
</p>

# KwikTip

**The right tip, right when it matters.**

KwikTip puts short encounter reminders in a movable in-game HUD, so your group can stay focused on the fight. There are separate editions for World of Warcraft: Retail and WoW Forever.

Inspired by QE Dungeon Tips by QEdev.

## Pick your edition

| | Retail | WoW Forever |
|---|---|---|
| **Package** | `KwikTip` | `KwikTip_Forever` |
| **Release** | v3.8.0 | 0.1.0-alpha.10 |
| **Download** | [CurseForge](https://www.curseforge.com/wow/addons/kwiktip) · [Wago](https://addons.wago.io/addons/kwiktip) · [WoWInterface](https://www.wowinterface.com/downloads/info27074-KwikTip.html) | [GitHub](https://github.com/postblink/KwikTip/releases/tag/forever-v0.1.0-alpha.10) · [Wago alpha](https://addons.wago.io/addons/kwiktip/versions?stability=alpha) · [CurseForge files](https://www.curseforge.com/wow/addons/kwiktip/files) |
| **Good to know** | Tips for selected dungeons, raids, delves and Timewalking content. | Partial Normal-mode dungeon coverage and two raids; the alpha is still being verified in game. |

CurseForge and Wago list the editions on the same project page. For Forever, select a file marked **Forever** and **Alpha**; CurseForge may require **Show alpha files**. WoWInterface distributes the Retail edition.

## See it in action

### Retail

![Animated presentation of a Retail KwikTip HUD screenshot](assets/showcase/retail-tip-tour.gif)

*An animated presentation of a Retail screenshot, not gameplay footage.*

### Forever

![Animated presentation of a simulated Forever boss tip preview](assets/showcase/forever-tip-tour.gif)

*Rendered from the actual Forever addon in an offline simulator with synthetic dungeon state. This is not a gameplay capture.*

<details>
<summary>More Retail screenshots</summary>

![Retail settings and example preview](assets/example.png)

![Retail HUD with a boss tip and custom note](assets/tipwindow.png)

</details>

## Retail

KwikTip surfaces authored tips for supported encounters and mapped areas. Depending on the content, you may see boss mechanics, trash priorities, and notes for tanks, healers or damage dealers.

- **Mapped areas:** the HUD can change as you move through supported subzones, including some boss rooms before the pull.
- **Trash between bosses:** enable **Persistent Tip Window** to see trash tips for the packs leading up to the next boss. `/kwik trash` prints the full list, and `/kwik trash 2` switches to the second boss's section.
- **Mythic+:** see active affix tips and Blizzard's banked Enemy Forces progress when available.
- **Raids and delves:** use encounter guidance in supported content; delve tips are opt-in.
- **Timewalking:** every registered dungeon boss has a short tip. Most are basic reminders that have not been checked in a Timewalking run.

Retail v3.8.0 targets patch 12.1.7. Content and area detection vary by instance; not every boss or trash pack has a tip. Trash tips are grouped by the boss they lead up to; the addon does not identify the pack in front of you.

## WoW Forever

The Forever alpha brings the same compact HUD to Normal-mode dungeons and to The Barrow Deeps and Hyjal Summit raids, with its own encounter data. It is a separate package, not the Retail addon renamed.

- **Prepare between fights:** enable **Persistent Tip Window** to see dungeon-wide preparation and trash advice.
- **Preview before the pull:** choose a boss in settings or use `/kwik boss` in a supported dungeon or raid.
- **During the fight:** a matching encounter event takes over the HUD. A manual preview clears when combat starts.

**Alpha limits:** coverage is partial and some optional encounters are not mapped. The addon does not automatically identify your wing, room or current trash pack, and it does not support alternate difficulty modes. Dungeon IDs were checked against readable data from build 1.60.1.71427, without a hotfix cache from that build. In play on earlier builds the addon received the encounter event for 177 of its 242 registered dungeon tips, which does not show how the HUD displayed them. Raid encounter IDs cannot be read from client data: five Barrow Deeps events come from the same saved record, and the other 17 raid events come from IDs published by boss-mod and collection addons, which KwikTip has not yet seen in play. Raid tips appear only in that raid at that size. In-game display, persistence and encounter behavior have not yet been fully verified for this alpha.

Alpha.10 adds [tips for every Hyjal Summit boss and the last four Barrow Deeps bosses](docs/FOREVER_RAIDS_20261219.md), plus four optional dungeon bosses. Alpha.9 added [Barrow Deeps raid tips](docs/FOREVER_BARROW_DEEPS_20261214.md) for Chillhowl, Elder Tangleclaw, Amethrax, Khalith the Dreadspinner and Well of Sorrow. Alpha.8 added nine dungeon boss tips, including the four Dungeon Set 2 summons, a manual Blackrock Spire wing filter, and [Maraudon quest guidance](docs/FOREVER_MARAUDON_QUESTS.md) via `/kwik quests` and `/kwik quests pickup`. See [what changed in alpha.8](docs/FOREVER_ALPHA8_20261214.md), the [coverage ledger](Forever/Coverage.json), and the [ID evidence](docs/FOREVER_CURRENT_IDS_71427.json) for readable rows on build 1.60.1.71427.

## Make it yours

Both editions let you move and resize the HUD, adjust its appearance, keep personal notes alongside tips, and choose a chat channel for the HUD's send button. Optional LibSharedMedia support adds fonts from your other addons; built-in fonts work without it.

Open settings with `/kwik` or the minimap button. The bundled interface includes German localization; authored tips remain in English where a translation is unavailable.

## Installation

1. Download the package for your edition from the table above.
2. Extract the addon folder into the matching client directory:

   ```text
   World of Warcraft/_retail_/Interface/AddOns/KwikTip
   World of Warcraft/_forever_/Interface/AddOns/KwikTip_Forever
   ```

3. Enable the matching addon on the character selection screen. After updating Lua files while logged in, `/reload` normally loads the update.

For Forever, use the packaged ZIP: the repository's `Forever/` source folder alone does not contain the complete addon. An existing character can retain its previous addon enablement setting.

## Commands

| Command | What it does |
|---|---|
| `/kwik` or `/kwiktip` | Open settings. |
| `/kwik move` | Show and move or resize the HUD. |
| `/kwik preview` | Preview the role-note display. |
| `/kwik boss` | List available bosses in the current supported instance. |
| `/kwik boss <number or name>` | Preview a full tip before the pull. Combat clears the preview. |
| `/kwik boss clear` | Dismiss the manual boss preview. |
| `/kwik prep` | Print instance guidance in local chat outside combat. |
| `/kwik compact on` or `/kwik compact off` | Use shorter combat tips with role cues where available. Full tips are the default. |
| `/kwik debug` | Print the current instance detection state. |
| `/kwik feedback` | Show the feedback link. |
| `/kwik help` | List available commands. |

## Feedback

Found a missing tip or a mechanic that needs a correction? [Open an issue](https://github.com/postblink/KwikTip/issues) and include the edition, dungeon, boss, and what happened. Please don't post your full SavedVariables files; they can contain personal notes and other logs.

KwikTip is free and open source under the [GPL-3.0 license](LICENSE).
