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
| **Release** | [v3.8.0](https://github.com/postblink/KwikTip/releases/tag/v3.8.0) | [0.1.0-alpha.10](https://github.com/postblink/KwikTip/releases/tag/forever-v0.1.0-alpha.10) |
| **Download** | [Retail ZIP](https://github.com/postblink/KwikTip/releases/download/v3.8.0/KwikTip-v3.8.0.zip) · [CurseForge](https://www.curseforge.com/wow/addons/kwiktip) · [Wago](https://addons.wago.io/addons/kwiktip) · [WoWInterface](https://www.wowinterface.com/downloads/info27074-KwikTip.html) | [Forever ZIP](https://github.com/postblink/KwikTip/releases/download/forever-v0.1.0-alpha.10/KwikTip_Forever-0.1.0-alpha.10.zip) · [Wago alpha](https://addons.wago.io/addons/kwiktip/versions?stability=alpha) · [CurseForge alpha](https://www.curseforge.com/wow/addons/kwiktip/files/10466410) |
| **Good to know** | Tips for selected dungeons, raids, delves and Timewalking content. | Partial Normal-mode dungeon coverage and two raids; not yet verified in game. |

CurseForge and Wago list the editions on the same project page. For Forever, select a file marked **Forever** and **Alpha**; CurseForge may require **Show alpha files**. WoWInterface distributes the Retail edition.

## Try it on your next pull

In either edition, enter a supported instance and try these commands:

1. Type `/kwik prep` for a quick briefing in your own chat window.
2. Type `/kwik boss` to list bosses, then `/kwik boss 2` to preview the second entry. The numbers are for selection, not a recommended pull order.
3. Prefer less text during fights? Type `/kwik compact on`. You still get the full preview before the pull. When combat starts, the preview clears and supported encounters show shorter reminders with role cues where available.

Full tips are the default. Switch back with `/kwik compact off`.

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

**New in v3.8.0:** Compact tips cover all 28 bosses in the eight Midnight Season 2 Mythic+ dungeons. This release also updates [six boss strategies](docs/RETAIL_BOSS_REFRESH.md) and adds [24 trash entries](docs/RETAIL_TRASH_REFRESH.md), including the packs before the Golden Serpent in Kings’ Rest.

- **Mapped areas:** the HUD can change as you move through supported subzones, including some boss rooms before the pull.
- **Trash between bosses:** enable **Persistent Tip Window** to see trash tips for the packs leading up to the next boss. `/kwik trash` prints the full list, and `/kwik trash 2` switches to the second boss's section.
- **Mythic+:** see active affix tips and Blizzard's banked Enemy Forces progress when available.
- **Raids and delves:** use encounter guidance in supported content; delve tips are opt-in.
- **Timewalking:** every registered dungeon boss has a short tip. Most are basic reminders that have not been checked in a Timewalking run.

Retail v3.8.0 targets patch 12.1.7 and was tested offline, not in the live client. Content and area detection vary by instance; not every boss or trash pack has a tip. Trash tips are grouped by the boss they lead up to; the addon does not identify the pack in front of you.

## WoW Forever

**New in alpha.10:** All 13 Hyjal Summit bosses and all nine Barrow Deeps bosses now have [raid tips](docs/FOREVER_RAIDS_20261219.md). Compact mode covers 54 encounters across both raids and six dungeons, with role cues for 46. Selected raid previews include assignments that disappear when the fight starts.

- **Choose a wing:** Filter the boss picker in Blackrock Spire or Hyjal Summit. Filters change the list, not boss numbers or encounter triggers.
- **Plan a quest run:** `/kwik quests` shows routes and turn-ins for covered quests in your log. Try `/kwik quests pickup deadmines` before leaving town. [Quest guides](docs/FOREVER_DUNGEON_QUESTS.md) also cover Wailing Caverns and Maraudon.
- **Check the next packs:** `/kwik trash` lists [sections](docs/FOREVER_TRASH_SOURCES.md) in The Hall of Thanes, Krol'dok Stronghold and Zul'Farrak. Use `/kwik trash 1` to print the first section locally. Enable **Persistent Tip Window** for the instance overview between fights.

**Alpha limits:** Dungeon coverage is partial and Normal only. KwikTip does not detect your wing, room or current pack. Raid tips require the matching raid and size. Alpha.10 was tested offline, not in the live client.

<details>
<summary>How Forever encounter IDs were checked</summary>

Dungeon IDs were checked against readable data from build 1.60.1.71427, without a hotfix cache from that build. In play on earlier builds the addon received the encounter event for 177 of its 242 registered dungeon tips, which does not show how the HUD displayed them. Raid encounter IDs cannot be read from client data: five Barrow Deeps events come from the same saved record, and the other 17 raid events come from IDs published by boss-mod and collection addons, which KwikTip has not yet seen in play.

See the [coverage ledger](Forever/Coverage.json) and [ID evidence](docs/FOREVER_CURRENT_IDS_71427.json).

</details>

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
| `/kwik trash` or `/kwik trash 2` | **Retail:** print the current section or switch to the second boss’s section. **Forever:** list sections or print the second one without changing the HUD. |
| `/kwik quests` or `/kwik quests pickup` | **Forever:** show active quest routes or potential pickups. Append a dungeon name to narrow the list. |
| `/kwik debug` | Print the current instance detection state. |
| `/kwik feedback` | Show the feedback link. |
| `/kwik help` | List available commands. |

## Feedback

Found a missing tip or a mechanic that needs a correction? [Open an issue](https://github.com/postblink/KwikTip/issues) and include the edition, dungeon, boss, and what happened. Please don't post your full SavedVariables files; they can contain personal notes and other logs.

KwikTip is free and open source under the [GPL-3.0 license](LICENSE).