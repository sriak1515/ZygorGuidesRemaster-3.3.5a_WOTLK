Guide01.lua in this directory loads on startup. To load another guide file, place it here, add a matching <Script file="Guide02.lua"/> line to `Guides\Autoload.xml`, then restart the game.

Optional leveling profile switch:
- Default (recommended): `Leveling\ZygorGuidesAlliance.lua` (TrinityCore-oriented).
- Optional fallback: `Leveling_Original\ZygorGuidesAlliance.lua` (original, unmodified Zygor source content).
- To use fallback, edit `Guides\Autoload.xml`: disable the default Alliance leveling script line and enable the `Leveling_Original` line.
