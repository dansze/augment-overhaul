-- ============================================================================
-- Augment Overhaul (main script)
-- ----------------------------------------------------------------------------
-- Overrides the numeric values of every D&D2 augment (player + party pawns)
-- with the defaults from augment_overhaul_defaults.lua, plus any per-augment
-- overrides saved from the in-game editor below.
--
-- How it works:
--   * Augment parameters live on each character's HumanParam object:
--       human -> get_Param() -> get_Ability() -> getParam(id)  (id 4..55)
--     Each param has float fields "Value" and "Value2".
--   * On load the mod captures the live vanilla values once (stored in its
--     config file), then writes the effective values:
--       user overrides (this UI, saved) > defaults file > vanilla.
--   * With the master toggle off, captured vanilla values are written back.
--   * Values are re-synced on scene change, vocation change, party changes
--     and whenever the game recalculates status, so they survive reloads.
-- ============================================================================

local re = re
local sdk = sdk
local json = json
local ui = imgui

local MOD_NAME = "Augment Overhaul"
local CONFIG_PATH = "augment_overhaul_config.json"
local ABILITY_MIN, ABILITY_MAX = 4, 55
local FLOAT_EPS = 0.0001
local PARTY_CHECK_INTERVAL = 30 -- frames between party-composition checks

-- ---------------------------------------------------------------------------
-- Logging (temporary level bump so info/warn lines reach the REFramework log)
-- ---------------------------------------------------------------------------
local function Log(message, level)
    level = level or "info"
    local previousLevel = log.get_level and log.get_level() or "error"
    log.set_level(level)
    local ok, err = pcall(log[level], "[" .. MOD_NAME .. "] " .. message)
    log.set_level(previousLevel)
    if not ok then error(err, 0) end
end

-- ---------------------------------------------------------------------------
-- Defaults module (the file the user edits)
-- ---------------------------------------------------------------------------
package.loaded["augment_overhaul_defaults"] = nil -- always re-read on (re)start
local okDefaults, defaultsMod = pcall(require, "augment_overhaul_defaults")
if not okDefaults then
    Log("Could not load augment_overhaul_defaults.lua: " .. tostring(defaultsMod), "error")
end
-- The defaults file uses numeric keys ([5] = ...); everything else in this
-- script (config JSON, param ids) uses string keys. Normalize once here.
local function asStringKeys(t)
    local out = {}
    for k, v in pairs(t or {}) do out[tostring(k)] = v end
    return out
end
local DEFAULTS = okDefaults and asStringKeys(defaultsMod.defaults) or {}
local VANILLA_SEED = okDefaults and asStringKeys(defaultsMod.vanilla) or {}
local FORMATS = okDefaults and asStringKeys(defaultsMod.formats) or {}
local NL_TEMPLATES = okDefaults and asStringKeys(defaultsMod.descriptions) or {}
local META = okDefaults and asStringKeys(defaultsMod.meta) or {}

-- Vocation groups, in display order. IDs without a param entry (51/52) are
-- listed for completeness but skipped by the UI.
local VOCATIONS = {
    { name = "Fighter",           ids = { 4, 5, 6, 7, 8 } },
    { name = "Archer",            ids = { 9, 10, 11, 12, 13 } },
    { name = "Mage",              ids = { 14, 15, 16, 17, 18 } },
    { name = "Thief",             ids = { 19, 20, 21, 22, 23 } },
    { name = "Warrior",           ids = { 24, 25, 26, 27, 28 } },
    { name = "Sorcerer",          ids = { 29, 30, 31, 32, 33 } },
    { name = "Mystic Spearhand",  ids = { 34, 35, 36, 37, 38 } },
    { name = "Magick Archer",     ids = { 39, 40, 41, 42, 43 } },
    { name = "Trickster",         ids = { 44, 45, 46, 47, 48 } },
    { name = "Warfarer",          ids = { 49, 50 } },
    { name = "All vocations",     ids = { 51, 52, 53, 54, 55 } },
}

-- ---------------------------------------------------------------------------
-- Config (persisted to reframework/data/augment_overhaul_config.json)
-- ---------------------------------------------------------------------------
local config = {
    enabled = true,
    targets = { player = true, pawns = true },
    overrides = {}, -- [id] = { value = x, value2 = y }  (partial allowed)
    vanilla = {},   -- live-captured vanilla values, [id] = { value, value2 }
}

local function loadConfig()
    local ok, data = pcall(json.load_file, CONFIG_PATH)
    if not ok or type(data) ~= "table" then return end
    config.enabled = data.enabled ~= false
    if type(data.targets) == "table" then
        config.targets.player = data.targets.player ~= false
        config.targets.pawns = data.targets.pawns ~= false
    end
    if type(data.overrides) == "table" then config.overrides = data.overrides end
    if type(data.vanilla) == "table" and next(data.vanilla) ~= nil then
        config.vanilla = data.vanilla
    end
end

local function saveConfig()
    local ok, err = pcall(json.dump_file, CONFIG_PATH, config)
    if not ok then Log("Could not save config: " .. tostring(err), "error") end
end

-- Effective value for an augment id. Returns value, value2; nil = leave alone.
local function effective(id)
    local key = tostring(id)
    if not config.enabled then
        local v = config.vanilla[key] or VANILLA_SEED[key]
        if v ~= nil then return v.value, v.value2 end
        return nil, nil
    end
    local o = config.overrides[key]
    local d = DEFAULTS[key]
    if o == nil and d == nil then return nil, nil end
    local v1, v2
    if o ~= nil then
        v1, v2 = o.value, o.value2
    end
    if d ~= nil then
        if v1 == nil then v1 = d.value end
        if v2 == nil then v2 = d.value2 end
    end
    return v1, v2
end

-- ---------------------------------------------------------------------------
-- Character / param access
-- ---------------------------------------------------------------------------
local function getPlayerHuman()
    local cm = sdk.get_managed_singleton("app.CharacterManager")
    if cm == nil then return nil end
    local ok, h = pcall(function() return cm:call("get_ManualPlayerHuman()") end)
    return ok and h or nil
end

-- human -> ability param container (has getParam(id)); nil on failure.
local function getAbilityParams(human, isPlayer)
    if human == nil then return nil end
    local ok, param = pcall(function() return human:call("get_Param") end)
    if (not ok or param == nil) and isPlayer then
        -- Fallback: the CharacterManager path used by older reference mods.
        ok, param = pcall(function()
            local cm = sdk.get_managed_singleton("app.CharacterManager")
            return cm and cm:call("get_HumanParam")
        end)
    end
    if not ok or param == nil then return nil end
    local ok2, ability = pcall(function() return param:call("get_Ability") end)
    return ok2 and ability or nil
end

local function pawnToHuman(pawn)
    if pawn == nil then return nil end
    local h = pawn:get_field("<CachedHuman>k__BackingField")
    if h ~= nil then return h end
    local c = pawn:get_field("<CachedCharacter>k__BackingField")
    if c ~= nil then
        local ok, h2 = pcall(function() return c:call("get_Human") end)
        if ok and h2 ~= nil then return h2 end
    end
    return nil
end

local function getPartyPawns()
    local out = {}
    local pm = sdk.get_managed_singleton("app.PawnManager")
    if pm == nil then return out end
    local ok, mp = pcall(function() return pm:call("get_MainPawn") end)
    if ok and mp ~= nil then out[#out + 1] = mp end
    local ok2, list = pcall(function() return pm:get_PartyPawnList() end)
    if ok2 and list ~= nil then
        local ok3, n = pcall(function() return list:get_Count() end)
        if ok3 and type(n) == "number" then
            for i = 0, n - 1 do
                local ok4, pawn = pcall(function() return list:get_Item(i) end)
                if ok4 and pawn ~= nil then
                    local dup = false
                    for _, existing in ipairs(out) do
                        if existing == pawn or existing:get_address() == pawn:get_address() then
                            dup = true
                            break
                        end
                    end
                    if not dup then out[#out + 1] = pawn end
                end
            end
        end
    end
    return out
end

-- ---------------------------------------------------------------------------
-- Apply / sync (idempotent: only writes fields that actually differ)
-- ---------------------------------------------------------------------------
local vanillaCaptured = false
local hasInitialized = false
local warnedPawnAccess = false

local function captureVanilla(ability, label)
    if vanillaCaptured then return end
    local captured, count = {}, 0
    for id = ABILITY_MIN, ABILITY_MAX do
        local ok, param = pcall(function() return ability:call("getParam", id) end)
        if ok and param ~= nil then
            local v1 = param:get_field("Value")
            if type(v1) == "number" then
                local v2 = param:get_field("Value2")
                captured[tostring(id)] = { value = v1, value2 = type(v2) == "number" and v2 or 0.0 }
                count = count + 1
            end
        end
    end
    if count > 0 then
        config.vanilla = captured
        vanillaCaptured = true
        Log(("Captured live vanilla values for %d augments (%s)."):format(count, label))
        saveConfig()
    end
end

-- Syncs one human's augment params to the effective values.
local warnedPlayerAccess = false
local function syncHuman(human, label)
    local ability = getAbilityParams(human, label == "Player")
    if ability == nil then
        if label == "Player" and not warnedPlayerAccess then
            Log("Could not reach player augment parameters (get_Param/get_Ability failed). " ..
                "Values will not be applied; see README 'How it works' for a diagnostic probe.", "warn")
            warnedPlayerAccess = true
        end
        return false, 0
    end
    captureVanilla(ability, label)
    local wrote = 0
    for id = ABILITY_MIN, ABILITY_MAX do
        local v1, v2 = effective(id)
        if v1 ~= nil or v2 ~= nil then
            local ok, param = pcall(function() return ability:call("getParam", id) end)
            if ok and param ~= nil then
                if v1 ~= nil then
                    local cur = param:get_field("Value")
                    if type(cur) ~= "number" or math.abs(cur - v1) > FLOAT_EPS then
                        param:set_field("Value", v1)
                        Log(("%s: augment %d Value %.4g -> %.4g"):format(label, id, cur and cur or -1, v1))
                        wrote = wrote + 1
                    end
                end
                if v2 ~= nil then
                    local cur2 = param:get_field("Value2")
                    if type(cur2) ~= "number" or math.abs(cur2 - v2) > FLOAT_EPS then
                        param:set_field("Value2", v2)
                        Log(("%s: augment %d Value2 %.4g -> %.4g"):format(label, id, cur2 and cur2 or -1, v2))
                        wrote = wrote + 1
                    end
                end
            end
        end
    end
    return true, wrote
end

-- Rendered in-game description texts; cleared on every apply pass so a value
-- change shows up the next time an augment menu is opened.
local skillDescCache = {}

local function syncAll(reason)
    for k in pairs(skillDescCache) do skillDescCache[k] = nil end
    local total = 0
    if config.targets.player then
        local h = getPlayerHuman()
        if h ~= nil then
            local ok, n = pcall(syncHuman, h, "Player")
            if ok and n > 0 then total = total + n end
        end
    end
    if config.targets.pawns then
        for _, pawn in ipairs(getPartyPawns()) do
            local h = pawnToHuman(pawn)
            if h ~= nil then
                local ok, n = pcall(syncHuman, h, "Pawn")
                if not ok and not warnedPawnAccess then
                    Log("Pawn augment access failed: " .. tostring(n), "warn")
                    warnedPawnAccess = true
                end
                if ok and n > 0 then total = total + n end
            end
        end
    end
    return total
end

-- ---------------------------------------------------------------------------
-- Party composition tracking (pawns can join/leave at any time)
-- ---------------------------------------------------------------------------
local lastPartySignature = ""
local frameNo = 0

local function partySignature()
    local parts = {}
    for _, pawn in ipairs(getPartyPawns()) do
        local okAddr, addr = pcall(function() return pawn:get_address() end)
        parts[#parts + 1] = (okAddr and addr) or "?"
    end
    table.sort(parts)
    return table.concat(parts, ",")
end

-- ---------------------------------------------------------------------------
-- Hooks
-- ---------------------------------------------------------------------------
local function installHooks()
    -- Scene change: managed objects go stale; next sync re-fetches everything.
    local guiTdef = sdk.find_type_definition("app.GuiManager")
    if guiTdef then
        sdk.hook(guiTdef:get_method("OnChangeSceneType"), function() end, function()
            lastPartySignature = ""
        end)
    end

    -- Vocation change: re-sync so nothing is left behind.
    local jobTdef = sdk.find_type_definition("app.JobContext")
    if jobTdef then
        local m = jobTdef:get_method("setJobChanged(app.Character.JobEnum)")
        if m then
            sdk.hook(m, function() end, function()
                syncAll("job change")
            end)
        end
    end

    -- Status recalculation: the game's own sync point (proven by reference mods).
    local statusTdef = sdk.find_type_definition("app.PlayerStatusCalculatorParameter")
    if statusTdef then
        local m = statusTdef:get_method("getJobStatusParam")
        if m then
            sdk.hook(m, function()
                syncAll("status recalc")
            end, nil)
        end
    end

    re.on_frame(function()
        frameNo = frameNo + 1
        if not hasInitialized then
            -- Consider the mod initialized once the player character exists.
            if getPlayerHuman() ~= nil then
                hasInitialized = true
                local total = syncAll("init")
                Log(("%s applied (%s)."):format(
                    total > 0 and (total .. " values written") or "no changes needed", "init"))
            end
        elseif config.targets.pawns and frameNo % PARTY_CHECK_INTERVAL == 0 then
            local sig = partySignature()
            if sig ~= lastPartySignature then
                lastPartySignature = sig
                syncAll("party change")
            end
        end
    end)

    re.on_script_reset(function()
        hasInitialized = false
        warnedPlayerAccess = false
        warnedPawnAccess = false
        lastPartySignature = ""
        -- Never re-capture vanilla after a reset: live values may already be modded.
        vanillaCaptured = next(config.vanilla) ~= nil
    end)

    re.on_config_save(saveConfig)
end

-- ---------------------------------------------------------------------------
-- In-game editor UI
-- ---------------------------------------------------------------------------
local uiEdit = {} -- [id] = { v1 = "<text>", v2 = "<text>" } staged, unsaved edits

local function fmt(v)
    return type(v) == "number" and string.format("%g", v) or "?"
end

-- Formats one parameter value per its spec (see formats table in the defaults file).
local function fmtParam(spec, v)
    if type(v) ~= "number" then return nil end
    local f = spec.fmt
    if f == "flat" then
        local unit = spec.unit and (" " .. spec.unit) or ""
        return string.format("%s%.3g%s", v >= 0 and "+" or "", v, unit)
    elseif f == "pct" then
        return string.format("%s%.3g%%", v >= 0 and "+" or "", v)
    elseif f == "chance" then
        return string.format("%.3g%%", v)
    elseif f == "frac" then
        local p = v * 100
        return string.format("%s%.3g%%", p >= 0 and "+" or "", p)
    elseif f == "factor" then
        if math.abs(v - 1) < 0.0005 then return "no change" end
        if v < 1 then return string.format("%.3g%% reduction", (1 - v) * 100) end
        return string.format("+%.3g%%", (v - 1) * 100)
    elseif f == "mult" then
        return string.format("×%.3g", v)
    elseif f == "sec" then
        return string.format("%.3g s", v)
    elseif f == "m" then
        return string.format("%.3g m", v)
    end
    return string.format("%.3g", v) -- raw / unknown kind
end

-- Builds e.g. "(phys def +45, +30%)" from the augment's current effective values.
local function valueAnnotation(id)
    local key = tostring(id)
    local e1, e2 = effective(id)
    if e1 == nil and e2 == nil then return "" end
    local spec = FORMATS[key]
    if spec == nil then
        local parts = {}
        if e1 ~= nil then parts[#parts + 1] = "Value " .. fmtParam({ fmt = "raw" }, e1) end
        if e2 ~= nil then parts[#parts + 1] = "Value2 " .. fmtParam({ fmt = "raw" }, e2) end
        return "(" .. table.concat(parts, ", ") .. ")"
    end
    local parts = {}
    local function add(sp, v)
        local s = fmtParam(sp, v)
        if s then parts[#parts + 1] = (sp.label and (sp.label .. " " .. s)) or s end
    end
    if spec.v1 ~= nil then
        if spec.v1.fmt == "range_pct" then
            local lo, hi = fmtParam({ fmt = "chance" }, e1), fmtParam({ fmt = "chance" }, e2)
            if lo and hi then
                parts[#parts + 1] = (spec.v1.label and (spec.v1.label .. " ") or "") .. lo .. " to " .. hi
            end
        else
            add(spec.v1, e1)
        end
    end
    if spec.v2 ~= nil and (spec.v1 == nil or spec.v1.fmt ~= "range_pct") then
        add(spec.v2, e2)
    end
    if #parts == 0 then return "" end
    return "(" .. table.concat(parts, ", ") .. ")"
end

local function vanillaFor(id)
    local key = tostring(id)
    return config.vanilla[key] or VANILLA_SEED[key]
end

local function augmentHasParams(id)
    return DEFAULTS[tostring(id)] ~= nil or vanillaFor(id) ~= nil
end

-- In-game description rewrite ----------------------------------------------
-- The game fills augment description widgets when the job/vocation/status windows
-- are set up. Post-hook those setup methods and replace the widget's message with
-- our natural-language template (defaults file) filled with the values currently
-- in effect. Technique mirrors BetterBetterItemDescription.
local function fmtBare(spec, v)
    if type(v) ~= "number" then return nil end
    local f = spec.fmt
    if f == "flat" then
        return string.format("%.3g%s", v, spec.unit and (" " .. spec.unit) or "")
    elseif f == "pct" or f == "chance" then
        return string.format("%.3g%%", v)
    elseif f == "frac" then
        return string.format("%.3g%%", math.abs(v * 100))
    elseif f == "factor" then
        return string.format("%.3g%%", math.abs((v - 1) * 100))
    elseif f == "mult" then
        return string.format("×%.3g", v)
    elseif f == "sec" then
        return string.format("%.3g seconds", v)
    elseif f == "m" then
        return string.format("%.3g meters", v)
    end
    return string.format("%.3g", v) -- raw / unknown kind
end

-- Builds the natural-language description for an augment from its template
-- and the values currently in effect. Nil when no template exists.
local function nlDescription(id)
    local key = tostring(id)
    local tpl = NL_TEMPLATES[key]
    if tpl == nil then return nil end
    local spec = FORMATS[key] or {}
    local e1, e2 = effective(id)
    local function bare(slot, v)
        local sp = spec[slot] or { fmt = "raw" }
        local s = fmtBare(sp, v)
        return s or "?"
    end
    -- Literal substitution (gsub would mangle "%" in the replacement).
    local function sub(token, value)
        local i, j = tpl:find(token, 1, true)
        while i do
            tpl = tpl:sub(1, i - 1) .. value .. tpl:sub(j + 1)
            i, j = tpl:find(token, i + #value, true)
        end
    end
    sub("{v1}", bare("v1", e1))
    sub("{v2}", bare("v2", e2))
    return tpl
end

-- Rewrites the description widget for an ability id, when we manage it.
local function applyAugmentDesc(textWidget, abilityId)
    if textWidget == nil or abilityId == nil then return end
    local key = tostring(abilityId)
    if NL_TEMPLATES[key] == nil then return end
    local cached = skillDescCache[abilityId]
    if cached == nil then
        local nl = nlDescription(abilityId)
        if nl == nil then return end
        cached = nl
        skillDescCache[abilityId] = nl
    end
    textWidget:set_Message(sdk.create_managed_string(cached))
end

local descState = { nameMap = false, jobWindow = false, statusUi = false }
local name2id = {} -- in-game ability name text -> augment id

-- Builds the in-game ability-name -> augment id map (tunable augments only),
-- enumerating every job's ability sets exactly like BetterBetterItemDescription.
local function buildName2Id()
    local mm = sdk.get_managed_singleton("app.MessageManager")
    local gm = sdk.get_managed_singleton("app.GuiManager")
    if mm == nil or gm == nil then return false end
    local jobTdef = sdk.find_type_definition("app.Character.JobEnum")
    if jobTdef == nil then return false end
    local count = 0
    for _, field in pairs(jobTdef:get_fields()) do
        local job = field:get_data()
        if job ~= nil and job > 0 then
            pcall(function()
                local sets = gm:getAbilitySets(job)
                local iter = sets:call("System.Collections.IEnumerable.GetEnumerator()")
                iter:MoveNext()
                while iter._current.value ~= nil do
                    local ability = iter._current.value
                    local okN, name = pcall(function()
                        return mm:getMessage(ability:get_AbilityName())
                    end)
                    if okN and type(name) == "string" and name ~= "" then
                        local id = tonumber(ability:get_AbilityID())
                        if id ~= nil and NL_TEMPLATES[tostring(id)] ~= nil then
                            name2id[name] = id
                            count = count + 1
                        end
                    end
                    iter:MoveNext()
                end
            end)
        end
    end
    Log(("[AugmentOverhaul] in-game description name map built (%d augments)"):format(count))
    return true
end

local function installDescHooks()
    if not descState.nameMap and buildName2Id() then
        descState.nameMap = true
    end

    local jobTdef = sdk.find_type_definition("app.ui040101_00")
    if jobTdef ~= nil and not descState.jobWindow then
        local kindAbility = sdk.find_type_definition("app.ui040101_00.MainContentsInfo.Kind")
            :get_field("Ability"):get_data()
        local flowEqMenu = sdk.find_type_definition("app.ui040101_00.FlowId")
            :get_field("EqAbilityMenu"):get_data()

        -- Augments tab of the job window.
        local m1 = jobTdef:get_method("setupAbilityInfoWindow()")
        if m1 then
            local pending
            sdk.hook(m1, function(args)
                pending = sdk.to_managed_object(args[2])
            end, function()
                local w = pending
                pending = nil
                pcall(function()
                    if w == nil or not config.enabled then return end
                    local abilityId
                    local cursor = w._Main_ContentsListCtrl:get_SelectedInfo()
                    local rcursor = w._Ability_EqListCtrl and w._Ability_EqListCtrl:get_SelectedInfo() or nil
                    if w._FlowNow == flowEqMenu then
                        abilityId = rcursor and rcursor.AbilityID
                    elseif cursor ~= nil and cursor.ContenstsType == kindAbility and cursor.Ability then
                        abilityId = cursor.Ability.AbilityID
                    end
                    applyAugmentDesc(w._TxtAbilityInfo, abilityId)
                end)
            end)
        end

        -- Vocation tab of the job window.
        local m2 = jobTdef:get_method("setupJobAbilityInfoWindow()")
        if m2 then
            local pending
            sdk.hook(m2, function(args)
                pending = sdk.to_managed_object(args[2])
            end, function()
                local w = pending
                pending = nil
                pcall(function()
                    if w == nil or not config.enabled then return end
                    local cursor = w._Job_AbilityListCtrl:get_SelectedInfo()
                    local abilityId
                    if cursor ~= nil and cursor.ContenstsType == kindAbility and cursor.Ability then
                        abilityId = cursor.Ability.AbilityID
                    end
                    applyAugmentDesc(w._TxtJobAbilityInfo, abilityId)
                end)
            end)
        end
        descState.jobWindow = true
    end

    -- Status UI skill detail (DispType 3 = augment).
    local statusTdef = sdk.find_type_definition("app.ui060601_01")
    if statusTdef ~= nil and not descState.statusUi then
        local m3 = statusTdef:get_method("setupSkillDetail(app.ui060601_01.SkillInfo)")
        if m3 then
            local pendingW, pendingS
            sdk.hook(m3, function(args)
                pendingW = sdk.to_managed_object(args[2])
                pendingS = sdk.to_managed_object(args[3])
            end, function()
                local w, si = pendingW, pendingS
                pendingW, pendingS = nil, nil
                pcall(function()
                    if w == nil or si == nil or not config.enabled or not descState.nameMap then return end
                    if si.DispType == 3 then
                        local mm = sdk.get_managed_singleton("app.MessageManager")
                        if mm ~= nil then
                            local nameText = mm:getMessage(si.NameId)
                            if type(nameText) == "string" then
                                applyAugmentDesc(w.Movie.TxtDetail, name2id[nameText])
                            end
                        end
                    end
                end)
            end)
        end
        descState.statusUi = true
    end

    return descState.nameMap and descState.jobWindow and descState.statusUi
end

local function descReady()
    return descState.nameMap and descState.jobWindow and descState.statusUi
end

if not installDescHooks() then
    -- Type DB / singletons may not be ready at autorun time; retry once per second.
    Log("[AugmentOverhaul] description UI types not ready yet; retrying", "warn")
    local lastDescTry = 0
    re.on_frame(function()
        if not descReady() and os.time() >= lastDescTry + 1 then
            lastDescTry = os.time()
            installDescHooks()
        end
    end)
end

local function drawAugmentNode(id)
    local key = tostring(id)
    local info = META[key] or {}
    local label = ("%d %s"):format(id, info.name or "?") .. "##ao_" .. key
    if not ui.tree_node(label) then return end

    if info.desc then
        local ann = valueAnnotation(id)
        ui.text(ann ~= "" and (info.desc .. " " .. ann) or info.desc)
    end
    if not augmentHasParams(id) then -- 51/52: no numeric params to tune
        ui.tree_pop()
        return
    end

    local d = DEFAULTS[key]
    local v = vanillaFor(key)
    local e1, e2 = effective(id)
    local edit = uiEdit[key] or {}
    uiEdit[key] = edit

    local function drawField(which, hasIt, current, van)
        if not hasIt then return end
        local tag = which == "v1" and "Value" or "Value2"
        local bufKey = which
        ui.text(tag .. (van ~= nil and ("  (vanilla: " .. fmt(van) .. ")") or ""))
        local text = edit[bufKey]
        if text == nil then text = fmt(current) end
        local changed, value = ui.input_text("##ao_" .. key .. "_" .. bufKey, text)
        if changed then
            local parsed = tonumber(value)
            if parsed ~= nil then
                edit[bufKey] = value
            else
                Log(("Invalid number for augment %d %s: %q"):format(id, tag, value), "warn")
            end
        end
        ui.same_line()
        if van ~= nil and ui.small_button("vanilla##ao_" .. key .. "_rv" .. bufKey) then
            edit[bufKey] = fmt(van[which == "v1" and "value" or "value2"])
        end
    end

    drawField("v1", e1 ~= nil, e1, v and v.value)
    if d ~= nil and d.value2 ~= nil then
        drawField("v2", e2 ~= nil, e2, v and v.value2)
    elseif config.overrides[key] ~= nil and config.overrides[key].value2 ~= nil then
        drawField("v2", e2 ~= nil, e2, v and v.value2)
    end

    ui.tree_pop()
end

local function applyUiEdits()
    for key, edit in pairs(uiEdit) do
        local id = tonumber(key)
        if id then
            local p1, p2 = tonumber(edit.v1), tonumber(edit.v2)
            local d = DEFAULTS[key]
            local o = {}
            -- Compare against the defaults file: equal values need no override.
            if p1 ~= nil and (d == nil or p1 ~= d.value) then o.value = p1 end
            if p2 ~= nil and (d == nil or p2 ~= d.value2) then o.value2 = p2 end
            if next(o) ~= nil then
                config.overrides[key] = o
            else
                config.overrides[key] = nil
            end
        end
    end
    uiEdit = {}
end

local function drawUi()
    if not ui.tree_node(MOD_NAME) then return end

    if not okDefaults then
        ui.text_colored("augment_overhaul_defaults.lua failed to load; see REFramework log.", 0xFF3C3CE6)
        ui.tree_pop()
        return
    end

    local changed, val = ui.checkbox("Enable augment overrides", config.enabled)
    if changed then config.enabled = val end
    ui.same_line()
    local pc, pv = ui.checkbox("Player", config.targets.player)
    if pc then config.targets.player = pv end
    ui.same_line()
    local wc, wv = ui.checkbox("Pawns (party)", config.targets.pawns)
    if wc then config.targets.pawns = wv end
    if changed or pc or wc then
        syncAll("toggle")
        saveConfig()
    end

    if not hasInitialized then
        ui.text_colored("Waiting for game data... (load into the world first)", 0xFF00D7FF)
    else
        ui.text("In-game description rewrite: "
            .. (descReady() and "active" or "waiting for game UI types..."))
    end

    ui.separator()
    for _, voc in ipairs(VOCATIONS) do
        if ui.tree_node(voc.name .. "##aov_" .. voc.name) then
            for _, id in ipairs(voc.ids) do
                drawAugmentNode(id)
            end
            ui.tree_pop()
        end
    end

    ui.separator()
    if ui.button("Save changes") then
        applyUiEdits()
        saveConfig()
        syncAll("save")
    end
    ui.same_line()
    ui.text_colored("Saved values override the defaults file; disable the mod to restore vanilla.", 0xFF808080)

    ui.tree_pop()
end

re.on_draw_ui(drawUi)

-- ---------------------------------------------------------------------------
-- Init
-- ---------------------------------------------------------------------------
loadConfig()
installHooks()
Log(("%s loaded (enabled=%s, player=%s, pawns=%s)."):format(
    MOD_NAME, tostring(config.enabled),
    tostring(config.targets.player), tostring(config.targets.pawns)))
