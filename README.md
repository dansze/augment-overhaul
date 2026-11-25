# Augment Overhaul (Dragon's Dogma 2)

Overrides the numeric values of every vocation's augments with your own
defaults instead of the vanilla ones — for both the player and party pawns.
Runs as a REFramework Lua mod; no game files are touched.

## What it does

- Every augment (IDs 4–55, all ten vocations plus the all-vocation augments)
  has one or two numeric parameters (`Value` / `Value2`). This mod rewrites
  them at runtime with:
  1. per-augment values you save from the in-game editor, then
  2. the defaults in `augment_overhaul_defaults.lua`, then
  3. the vanilla game values (captured live on first run).
- Disabling the mod in the UI writes the captured vanilla values back.
- Values are re-synced automatically on scene change, vocation change, party
  changes and status recalculations, so they survive save/reload cycles.

## Requirements

- [REFramework](https://www.nexusmods.com/dragonsdogma2/mods/104) (recent build)
- Dragon's Dogma 2

## Install

**Fluffy Mod Manager / Vortex:** run `tools/package.sh` (or grab a release zip)
and install the produced `dist/AugmentOverhaul-<version>.zip`. The archive
root mirrors the game folder (`modinfo.ini` + `reframework/...`).

**Manual:** copy the contents of `src/` into your game folder so you have:

```
<game>/reframework/autorun/augment_overhaul.lua
<game>/reframework/autorun/augment_overhaul_defaults.lua
```

## Usage

1. Launch the game and load a save (the mod waits for the player character).
2. Open the REFramework UI (`~` or your REFramework menu key) and find the
   **Augment Overhaul** node.
3. Toggles at the top:
   - **Enable augment overrides** — master switch. Off = vanilla values are
     written back.
   - **Player** / **Pawns (party)** — which characters get patched.
4. Each vocation is a collapsible group; each augment shows its description,
   its current `Value`/`Value2` (with the vanilla value in parentheses), a
   text input per parameter, and a small **vanilla** button that stages the
   vanilla value for that parameter.
5. Type new numbers and press **Save changes**. Saved values take precedence
   over the defaults file.

The REFramework log (`reframework.log` in your game folder) records every
value written, e.g. `Player: augment 5 Value 45 -> 60`, plus a one-time
`Captured live vanilla values for N augments (Player).` line on first run.

## Editing the defaults file

The shipped defaults are **vanilla placeholders** — enabling the mod changes
nothing until you pick your own numbers. The file to edit is:

```
reframework/autorun/augment_overhaul_defaults.lua
```

Each augment is a one-line table entry preceded by a comment block explaining
what `value` and `value2` do and what the vanilla number is, e.g.:

```lua
-- 5 Mettle - Augments your physical defense.
--   value : flat Physical Defense bonus (vanilla 45)
--   value2: Physical Defense bonus, percent (vanilla 30)
[5] = { value = 45.0, value2 = 30.0 },
```

- Change the numbers to set your new defaults for everyone (player + pawns).
- Omit `value2` if an augment has no second parameter.
- Entries marked `(unverified)` in the comments have parameter meanings that
  could not be confirmed exactly — test before relying on them.
- Augments 51 (Advertence) and 52 (Fortuity) have no numeric parameters and
  are listed as comments only.
- After editing, restart the game or use REFramework's *reset scripts*
  option; the file is re-read on every script start. Values you saved from
  the in-game editor still take precedence over this file — clear them in
  the UI (or delete `reframework/data/augment_overhaul_config.json`) if you
  want the file to be authoritative again.

## How it works (and how to verify pawn support)

Augment parameters live on each character's `HumanParam`:

```
human -> get_Param() -> get_Ability() -> getParam(id)   -- id 4..55, fields Value / Value2
```

The player is reached via `app.CharacterManager`; party pawns via
`app.PawnManager` (`get_MainPawn()` + `get_PartyPawnList()`), with the same
`get_Param()` accessor on their human objects. If a pawn ever shows vanilla
values in-game, paste this into the REFramework console (F8) and report the
output — it prints how pawn parameters are actually reached in your build:

```lua
local function Log(msg)
    local prev = log.get_level and log.get_level() or "error"
    log.set_level("info")
    pcall(log.info, "[pawn-probe] " .. msg)
    log.set_level(prev)
end
local function list_names(items)
    local out = {}
    for i = 1, #items do out[i] = items[i]:get_name() end
    return table.concat(out, ", ")
end
local pmTdef = sdk.find_type_definition("app.PawnManager")
Log("PawnManager methods: " .. list_names(pmTdef and pmTdef:get_methods() or {}))
local pm = sdk.get_managed_singleton("app.PawnManager")
local ok, mp = pcall(function() return pm and pm:call("get_MainPawn") end)
Log("main pawn available: " .. tostring(ok and mp ~= nil))
if ok and mp then
    local h = mp:get_field("<CachedHuman>k__BackingField")
    if h == nil then
        local c = mp:get_field("<CachedCharacter>k__BackingField")
        local okc, ch = pcall(function() return c and c:call("get_Human") end)
        h = okc and ch or nil
    end
    Log("pawn human available: " .. tostring(h ~= nil))
    if h then
        local tdef = h:get_type_definition()
        while tdef do
            for _, m in ipairs(tdef:get_methods()) do
                local n = m:get_name()
                if n:find("Param") or n:find("Ability") then Log("method: " .. n) end
            end
            for _, f in ipairs(tdef:get_fields()) do
                local n = f:get_name()
                if n:find("Param") or n:find("Ability") then Log("field: " .. n) end
            end
            tdef = tdef:get_parent_type()
        end
        local okp, param = pcall(function() return h:call("get_Param") end)
        Log("get_Param: " .. tostring(okp and param ~= nil))
        if okp and param then
            local oka, ability = pcall(function() return param:call("get_Ability") end)
            Log("get_Ability: " .. tostring(oka and ability ~= nil))
            if oka and ability then
                local okg, p5 = pcall(function() return ability:call("getParam", 5) end)
                if okg and p5 then
                    Log(string.format("augment 5 (Mettle): Value=%.4g Value2=%.4g",
                        p5:get_field("Value"), p5:get_field("Value2")))
                else
                    Log("getParam(5) failed: " .. tostring(p5))
                end
            end
        end
    end
end
```

## Files

| File | Purpose |
|---|---|
| `src/reframework/autorun/augment_overhaul.lua` | Main mod: apply engine, hooks, in-game editor UI |
| `src/reframework/autorun/augment_overhaul_defaults.lua` | **Edit this** — documented new defaults + vanilla baseline + display metadata |
| `src/modinfo.ini` | FMM/Vortex bundle metadata |
| `tools/package.sh` | Builds the FMM zip into `dist/` |
| `reframework/data/augment_overhaul_config.json` | Generated at runtime (saved UI values, captured vanilla) — don't hand-edit |

## Uninstall

Remove the two autorun scripts (or disable the mod in FMM). On next load the
game runs with vanilla augment values again; any saved config file is inert.
