KwikTip Forever 0.1.0-alpha.10 -- Dungeon and raid alpha

THE RIGHT TIP, RIGHT WHEN IT MATTERS.

KwikTip is a compact dungeon and raid HUD for World of Warcraft: Forever. It
keeps encounter reminders close at hand and lets you preview a boss before the
pull.
This is a separate edition from Retail and installs as KwikTip_Forever.

GET STARTED

- Type /kwik to open settings, or use the minimap button.
- Turn on Persistent Tip Window for dungeon-wide preparation and trash advice.
  Or use /kwik prep out of combat for a local copy without changing the HUD.
- Selected raid previews include Before pull assignments. These disappear
  when the encounter takes over.
- Choose a boss in settings or type /kwik boss in a supported dungeon or raid
  to list available boss tips. Use /kwik boss <number or name> to preview one.
- Filter the boss picker by wing in Blackrock Spire and Hyjal Summit. This
  changes the list only, not boss numbers or encounter triggers.
- Use /kwik compact on for short combat tips and assigned-role advice where
  available. Previews stay full. Use /kwik compact off for full tips (default).
- Use /kwik quests for active routes or /kwik quests pickup for starters in
  Maraudon, Deadmines and Wailing Caverns. To narrow the list, try
  /kwik quests pickup deadmines. Pickup notes do not check eligibility.
- Use /kwik trash in The Hall of Thanes, Krol'dok Stronghold or Zul'Farrak
  to list sections, then /kwik trash 1 for the first section. Trash and
  quest commands print to local chat only.
- A matching boss encounter takes over the HUD. Combat clears a manual preview;
  after the fight, the overview returns if you enabled it, otherwise the HUD
  stays quiet. /kwik boss clear dismisses a manual preview.
- Use /kwik move to position and resize the HUD, and /kwik preview to preview
  role-note formatting. Settings include appearance, personal notes and a
  selectable chat channel for the HUD's send button.

COVERAGE

This alpha provides partial Normal-mode dungeon coverage across 28 runtime
maps. Shared-map wings are labeled in the preparation advice; the addon does
not automatically detect the current wing, room or trash pack. Alternate
modes and some optional encounters are not covered. The Dungeon Set 2 summons
(Theldren, Isalien, Jarien and Sothos, Mor Grayhoof) have boss tips, and each
dungeon's preparation advice says where they are summoned. Bossman Toof has
bridge preparation but no automatic boss tip; Demon Fall Canyon and Karazhan
Crypts have client data rows but their live availability is unconfirmed.

Two raids have boss tips: all nine bosses of The Barrow Deeps (10 players),
including the hidden Umbrinoth, and all thirteen bosses of Hyjal Summit (20
players). Three Hyjal Summit fights use the game's own event names: Priestess
of the Eclipse is Anara Chillwind, The Restoration of Ala'ro is Elder Minderel,
and Sylvestris and Stormwraith is Sylvestris Dusksong. Raid tips appear only
in that raid at that size. There is no raid trash advice, and Onyxia's Lair
has no tips yet.

Registered map, Normal-mode and encounter IDs were checked against readable
Forever 1.60.1.71427 client data. No hotfix cache from that build was
available, and some table sections remain unreadable. In play on earlier
builds the addon received the encounter event for 177 of the 242 registered
dungeon tips; that record does not show how the HUD displayed them. Raid
encounter IDs are not readable in client data. Five Barrow Deeps events come
from the same record. The other four, and all of Hyjal Summit, come from IDs
published by widely used boss-mod and collection addons, and KwikTip has not
yet seen those events in play. If one is wrong, its tip stays hidden. The
Umbrinoth tip follows early kill reports. The alpha has
passed offline load and routing tests, but in-client display, persistence and
encounter behavior have not been fully verified. The picker and newer tips use English where a
translation is unavailable.

INSTALLATION

Extract the KwikTip_Forever folder into:
World of Warcraft/_forever_/Interface/AddOns/KwikTip_Forever

Enable KwikTip: Forever (Alpha) in the Forever client. The addon is enabled by
default for new installations, but existing character settings can be kept.
After updating Lua files while logged in, /reload normally loads the update.
Do not install the repository's Forever/ source folder by itself; the packaged
ZIP includes the shared files it needs.

COMMANDS

/kwik                       Open settings
/kwik move                  Move and resize the HUD
/kwik preview               Preview role-note formatting
/kwik boss                  List available bosses in a supported instance
/kwik boss <number or name> Preview a boss tip
/kwik boss clear            Dismiss the manual boss preview
/kwik help                  List available commands

DOWNLOADS AND FEEDBACK

GitHub: https://github.com/postblink/KwikTip/releases
Wago: https://addons.wago.io/addons/kwiktip/versions?stability=alpha
CurseForge: https://www.curseforge.com/wow/addons/kwiktip/files
Report a missing or incorrect tip: https://github.com/postblink/KwikTip/issues

Include your edition, dungeon, boss and what happened in a report. Do not post
full SavedVariables files; they can contain personal notes and unrelated logs.
The repository includes a detailed coverage ledger and build evidence.
