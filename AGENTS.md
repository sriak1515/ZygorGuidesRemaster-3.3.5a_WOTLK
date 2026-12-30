- Read `DECISIONS.md`, `METHOD.md` and `STATUS.md` first. `docs/archive/` is history, not authority.
- Before any change: survey the code it touches.
- Always stop and ask before schema changes, server config changes, DB writes outside the stated scope, or changes to another repo.
- Spoiler rule: in anything shown to the owner, unplayed content appears as IDs and counts only.

- Our code lives in its own files (e.g. Narration.lua) with a minimal hook into Zygor's files; don't spread changes through original code.
- Target: WoW 3.3.5a client, Lua 5.1 and its API only.

These documents are in the campaign repository, `~/wow-solo-adventure`.
