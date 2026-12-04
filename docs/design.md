# BetterLanguage - design

WoW Forever addon. Text language set to Spanish (esES), but item names, item stats
and quest names show in English everywhere. Everything else stays Spanish.

## Why

The player wants the rest of the game in Spanish, but English names for items,
stats and quests (to match guides, databases and the community).

## Target

- Client: WoW Forever (`D:\Games\World of Warcraft\_forever_`), build 1.60.1.71139,
  `## Interface: 16001`, game type "camelot" (vanilla-based, modern API).
- Installed text packs: enUS and esES. Voice is separate and is not touched.
- Other addons in use: Auctionator, Bagnon (+BagBrother), BetterBlizzFrames,
  BronzeCasting, ClassAct, GatherMate2, KerzoPostalEnhacer, WhatsTraining.

## Goals

- English item names in every place the game shows one (list below).
- English stat lines on item tooltips.
- English quest names in every place the game shows one.
- No setup beyond one English harvest session.

## Non-goals

- Translating anything else: map, NPCs, zones, spells, UI, quest text bodies,
  quest objectives text other than the item/quest names inside them.
- Voice language.

## Anti-goals (failure even if it works)

- Any change to another addon's files or saved settings.
- Auction House search (Blizzard or Auctionator) stops finding items.
- "Interface action blocked" / taint errors.
- Noticeable FPS drops or hitches while playing.

## Approaches considered

1. **Rewrite each screen after the game draws it** (picked). Post-hooks on each
   window replace the Spanish text with English. Game functions keep returning
   Spanish, so other addons and AH search keep working.
2. Replace the game's name functions so everything sees English. Rejected: breaks
   AH search (server searches by Spanish name) and risks taint.

Data source:

- **A. Harvest at runtime** (picked). One session with text set to English; the
  addon walks all item and quest IDs and saves English names in its own file.
- B. Extract from game files offline. Rejected: needs a third-party CASC tool,
  and quest names are not in the client files.

## Design

### Modes

The addon reads `GetLocale()` at load.

- `enUS`: harvest mode. Only collects data, changes nothing on screen.
- any other locale: display mode. Rewrites names and stats using saved data.

### Data (SavedVariables)

Account-wide `BetterLanguageDB`, its own file under `WTF\Account\...\SavedVariables`.

- `items[id] = englishName`
- `itemStats[id] = { englishStatLines... }` (see Stats)
- `quests[id] = englishTitle`
- `strings[globalName] = englishValue` for the stat-related global strings
  (ITEM_MOD_*, ARMOR_TEMPLATE, DAMAGE_TEMPLATE, DPS_TEMPLATE, resistances,
  ITEM_SPELL_TRIGGER_*, ITEM_SET_BONUS, etc.)
- `build` = client build at harvest time, to warn after a patch.

### Harvest

- `/bl harvest` starts it; it also runs automatically if the DB is empty or from
  an older build, in enUS only.
- Items: walk IDs 1..N (N found by probing; vanilla is ~25k, WoW Forever may add
  more). Request each with `C_Item.RequestLoadItemDataByID`, read on
  `ITEM_DATA_LOAD_RESULT`. Throttled per frame so the game stays smooth.
- Quests: same pattern with `C_QuestLog.RequestLoadQuestByID` /
  `QUEST_DATA_LOAD_RESULT` and `C_QuestLog.GetTitleForQuestID`.
- Progress shown in chat every few seconds; resumable if interrupted (logout
  mid-harvest keeps what was saved and continues next time).
- Also record the English stat global strings and per-item English stat lines.

### Display

Never replace a global function. Only `hooksecurefunc`, script post-hooks and
`ChatFrame_AddMessageEventFilter`. Name lookup is by item/quest ID taken from
the link or the frame, never by matching Spanish text, except where the frame
only has text (then a Spanish->ID map built at login from `GetItemInfo`).

Places covered:

- Tooltips: all item tooltips (bags, Bagnon, bank, character, AH, loot, vendor,
  links, quest rewards) - name line and stat lines.
- Chat: item and quest links in every chat message (loot, trade, say, guild...).
- Quests: quest log, quest tracker, quest dialog (accept/progress/complete),
  gossip quest lists, quest reward item names.
- Loot window and group loot roll frames.
- Merchant (vendor) and buyback.
- Trade window.
- Mail: inbox/open mail item names, including Kerzo Postal Suite's lists.
- Auction House: Blizzard browse/bid/auctions lists and Auctionator's result lists.
- Profession/craft windows (recipe and reagent names).
- Item names inside quest objectives ("Wolf Fang: 3/8").

### Spells and talents (added 2026-12-04)

Spell and talent names in English, descriptions stay Spanish. Covered: spell, aura
and talent tooltip titles, spellbook, talent tree, trainer and profession windows,
cast bars, and spell/talent/profession links in chat (incoming and outgoing).
Spell names are read from client data during harvest (no server requests), IDs
1..1,500,000, stored in `spells[id]`.

### Stats

English for: base stats, armor, damage, speed, DPS, resistances, block, and
Equip / Use / Chance on hit lines, set bonus lines.
Stays Spanish (my call): item type and slot, binding, unique, durability,
requirements (level, class, skill), sell price, flavor text.

Matching: build a Lua pattern from each Spanish global string at runtime and the
matching English string from the DB; a tooltip line that matches the Spanish
pattern is rewritten with the same numbers in English. Equip/Use lines come from
the per-item English lines harvested by ID.

### Controls

- `/bl` - show status (counts, build, mode).
- `/bl on` / `/bl off` - turn display on or off without reloading.
- `/bl harvest` - start or resume the harvest (enUS only).

### Install and safety

- Source lives in `C:\dev\BetterLanguage`; installed by copying the addon folder
  into `_forever_\Interface\AddOns\BetterLanguage`. Nothing else in the game folder
  is written by the install.
- Backup of `WTF` and `Interface` taken 2026-12-04 at
  `OneDrive\Escritorio\WoWForever-backup-2026-12-04`.
- The user switches the text language themselves; the addon never changes CVars.

## Left to the builder

- Exact API availability on Interface 16001 must be checked in-game first
  (`C_TooltipInfo`, `TooltipDataProcessor`, `C_QuestLog.RequestLoadQuestByID`,
  quest tracker frame names, AH frame names). Fall back to older hooks where a
  modern one is missing.
- Highest item and quest ID to scan.
- Throttle rate.
- How to hook each of Auctionator's and Kerzo Postal's list rows.
- Pure Lua parts (link rewriting, pattern building) are tested with a local Lua
  interpreter; everything else is verified in-game by the user.
