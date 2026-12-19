# KwikTip — Decision Log

This is the concise record of **durable decisions**: choices that affect addon architecture, data identity, content sourcing, localization, or user-facing behavior. It is not a feature wish list or a session diary.

## How to use this log

Add an entry only for settled decisions or explicit supersessions. Describe the choice, the reason, and the operational consequence. Link to implementation or source data rather than copying it here.

## Current decisions

### 2026-12-19 — Forever raid encounters may also be admitted from published encounter records

- **Decision:** A Forever raid encounter the saved log has not shown may be registered when a pinned published source gives its encounter ID, instance and client name, and the raid's difficulty ID is either observed or given by two published sources. The ledger marks every raid encounter as observed or published and lists any ID that has one source. This extends the 2026-12-14 rule; an observed start remains the stronger class.
- **Why:** Owner direction on 2026-12-19 is to complete the Forever content from sources, and in-game ID collection is not planned. The boss-mod modules used as sources listen for the same `ENCOUNTER_START` IDs, and every identity the saved log can test (five encounter IDs and difficulty 243) matches them.
- **Consequence:** Hyjal Summit (13 events, difficulty 242) and the last four Barrow Deeps events are served without an observed start. A wrong ID or difficulty fails closed: the tip does not appear. A raid with no sourced difficulty stays unregistered, as Onyxia's Lair does. When the saved log later shows a published event, move it to the observed list.
- **Source:** `docs/FOREVER_RAIDS_20261219.md`, `docs/FOREVER_RAID_PUBLISHED_IDS_20261219.json`, `tests/test_forever_coverage.py`.

### 2026-12-14 — Retail trash tips are shown by boss section

- **Decision:** Each Retail trash entry names the boss it leads up to (`section`). Between fights, the Persistent Tip Window shows the section for the next boss, limited to six entries or about 500 characters. `/kwik trash` prints the whole section and `/kwik trash <n>` selects one by hand.
- **Why:** Hostile units cannot be identified in 12.x and only boss rooms have confirmed subzone names, so per-mob trash tips had been authored but not displayed since 1.5.25.
- **Consequence:** Sections follow the "<Boss> Trash" headings of the guide the tips come from. The current section is the last boss pulled, or the one after the last kill, and is not saved across a reload. In a key the section replaces the affix-details view; the one-line affix summary stays. Area tips remain the way to attach advice to a confirmed subzone.
- **Source:** `Core.lua` (Trash sections), `tests/test_trash_sections.lua`.

### 2026-12-14 — Forever raid encounters are admitted from observed encounter starts

- **Decision:** A Forever raid encounter is registered only when the saved encounter log shows the client sending its `ENCOUNTER_START` in that raid, and it is served only in a raid instance on the difficulty it was observed on. Dungeon entries keep the existing rule: readable client rows, party instances, Normal only.
- **Why:** The `DungeonEncounter` rows for the Forever raids are in a table section the offline reader cannot decode, so the dungeon rule cannot admit them. An observed start is direct evidence of the event the addon listens for.
- **Consequence:** Raids are listed under `included_raids` in `Forever/Coverage.json` with the evidence class `observed encounter starts`. Encounters seen only in a hotfix cache stay excluded with a recorded reason. A new raid size or difficulty needs its own observation before it is served.
- **Source:** `docs/FOREVER_BARROW_DEEPS_20261214.md`, `tests/test_forever_coverage.py`.

### 2026-09-27 — Forever release scope is full dungeon coverage

- **Decision:** The Forever-specific KwikTip release targets all Vanilla-era dungeon content units/wings plus all nine new Forever dungeons; it is not a two-dungeon preview or a nine-new-dungeon-only flavor. The current matrix has 26 Classic units (including Upper Blackrock Spire) plus nine new dungeons, but the exact total stays provisional until the client resolves the 34-vs-35 roster discrepancy.
- **Why:** Forever retains the Classic dungeon progression while adding nine dungeons. Owner reports the returning dungeons so far behave like Classic/Vanilla; their strategies are promising reuse candidates, but Forever identity, encounter coverage, and changes still need verification.
- **Consequence:** Keep Forever data/package isolated from Retail. Inventory wings/sides separately where independently runnable; verify Forever IDs/modes and all encounter/tip triggers. KwikTip remains a strategy-tip addon, not a loot-table browser; new itemization does not silently expand its data model. Raid coverage is separate; keep Upper Blackrock Spire in the candidate set pending its Forever dungeon/raid classification.
- **Source:** Owner direction; `docs/FOREVER_COVERAGE_MATRIX.md`.

### 2026-09-09 — Identity is ID-based; display is locale-aware

- **Decision:** Detect instances, encounters, NPCs, and maps from canonical game IDs. Use Blizzard APIs for localized display names and locale files only for authored tip prose.
- **Why:** Names vary by locale and game patch; IDs preserve the stable data contract.
- **Consequence:** Resolve missing IDs from DB2 first; use runtime/in-game checks only for genuinely dynamic subzone names or positions.
- **Source:** `AGENTS.md` (local project rules; git-ignored, not in this repo).

### 2026-09-09 — Game data and strategy content remain separate

- **Decision:** Static client data provides IDs and names; tips come from ranked guide sources, led by Tactyks/method.gg for Mythic+.
- **Why:** It keeps data correctness independent from mutable strategy advice.
- **Consequence:** Review the local source-monitor report (`tools/.monitor/updates.md`, git-ignored) before any tip-content work; source monitoring may trigger prose updates without changing IDs.
- **Source:** `AGENTS.md` (local project rules; git-ignored, not in this repo).

### 2026-09-09 — The HUD is contextual and deliberately quiet

- **Decision:** The HUD surfaces area-relevant information inside supported instances and stays hidden elsewhere unless move mode is active.
- **Why:** A pull-time aid should reduce cognitive load rather than become another UI panel to manage.
- **Consequence:** HUD mouse passthrough is disabled by default and only enabled in move mode.
- **Source:** `AGENTS.md` (local project rules; git-ignored, not in this repo).

### 2026-09-17 — Forever content targets the modern client API

- **Decision:** Any KwikTip coverage for **Forever** uses the modern client API; do not constrain its design to legacy/Classic API compatibility.
- **Why:** Forever's supported client contract is modern, so a compatibility layer for older API behavior would add complexity without serving its target environment.
- **Consequence:** Keep Forever data/content isolated from Midnight and other game branches, but prefer current client APIs and events when adding it. Treat the exact interface version, API surface, instance IDs, and runtime behavior as a release/build verification gate rather than assuming they match Midnight.
- **Source:** Owner direction, 2026-09-17.
