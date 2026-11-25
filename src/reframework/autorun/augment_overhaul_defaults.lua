-- ============================================================================
-- Augment Overhaul — default values (EDIT THIS FILE)
-- ----------------------------------------------------------------------------
-- This file sets the numeric values used for every augment in the game, for
-- both the player and pawns. The in-game editor (REFramework UI -> "Augment
-- Overhaul") can override individual augments at runtime; those overrides are
-- saved to a separate config file and take precedence over this file.
--
-- Every augment has up to two float parameters:
--   value  - the augment's primary parameter
--   value2 - a secondary parameter (only some augments use it; omit it if
--            the augment has no second parameter)
--
-- To change an augment, edit its numbers below. The "vanilla" number in each
-- comment is the unmodded game value. Until you pick your own values, the
-- defaults below equal vanilla, so enabling the mod changes nothing yet.
--
-- Notes on the parameter meanings: they were derived from community data and
-- the game's behavior; entries marked (unverified) could not be confirmed
-- exactly — test them in-game before relying on them.
--
-- This file is also executed by REFramework's autorun loader; running it on
-- its own is a deliberate no-op (it just returns a table).
-- ============================================================================

local defaults = {
    -- ==========================================================================
    -- FIGHTER
    -- ==========================================================================
    -- 4 Provocation - Increases the likelihood of being targeted by foes.
    --   value: targeting weight multiplier (vanilla 2.0; higher = foes target you more)
    [4] = { value = 3.0 },

    -- 5 Mettle - Augments your physical defense.
    --   value : flat Physical Defense bonus (vanilla 45)
    --   value2: Physical Defense bonus, percent (vanilla 30)
    [5] = { value = 30.0, value2 = 20.0 },

    -- 6 Thew - Enables you to carry additional weight.
    --   value: extra carry capacity in kg (vanilla 10)
    [6] = { value = 10.0 },

    -- 7 Dominion - Allows you to lift up and pin down foes longer.
    --   value : lift duration in seconds (vanilla 2)
    --   value2: pin duration in seconds (vanilla 2)
    [7] = { value = 10.0, value2 = 10.0 },

    -- 8 Diligence - Hastens recovery when downed and when crawling.
    --   value : downed-recovery time factor (vanilla 0.3; lower = recovers faster)
    --   value2: crawling factor (vanilla 1.0) (unverified)
    [8] = { value = 0.3, value2 = 1 },

    -- ==========================================================================
    -- ARCHER
    -- ==========================================================================
    -- 9 Ambuscade - Increases damage dealt by your attacks when targets are not
    --   in battle stance.
    --   value: bonus damage fraction (vanilla 0.1, i.e. +10%)
    [9] = { value = 0.25 },

    -- 10 Endurance - Increases your maximum Stamina.
    --    value: max Stamina bonus (vanilla 150; magnitude implies flat addition)
    [10] = { value = 150.0 },

    -- 11 Radiance - Causes your lantern to consume less oil and illuminate a
    --    larger area.
    --    value : lantern oil consumption factor (vanilla 0.66; lower = lasts longer)
    --    value2: illumination radius factor (vanilla 2.0; higher = bigger light)
    [11] = { value = 0.9, value2 = 6.0 },

    -- 12 Lethality - Increases damage dealt when striking a target's vitals.
    --    value: vital-strike bonus damage fraction (vanilla 0.05)
    [12] = { value = 0.15 },

    -- 13 Avidity - Enables you to clamber up cliffs and scale foes and other
    --    surfaces faster.
    --    value : climbing speed factor (vanilla 1.1; higher = faster)
    --    value2: climbing-on-foes speed factor (vanilla 1.1)
    [13] = { value = 1.15, value2 = 1.15 },

    -- ==========================================================================
    -- MAGE
    -- ==========================================================================
    -- 14 Apotropaism - Augments your Magick Defense.
    --    value : flat Magick Defense bonus (vanilla 45)
    --    value2: Magick Defense bonus, percent (vanilla 30)
    [14] = { value = 30.0, value2 = 20.0 },

    -- 15 Beatitude - Increases the amount of Health recovered by curatives and
    --    curative magicks.
    --    value: health recovery bonus, percent (vanilla 10, i.e. +10%)
    [15] = { value = 25.0 },

    -- 16 Intervention - Reduces the duration of debilitations you are afflicted with.
    --    value: debilitation duration factor (vanilla 0.7; lower = shorter debuffs)
    [16] = { value = 0.7 },

    -- 17 Perpetuation - Extends the duration of enchantments and invigorations.
    --    value: buff duration factor (vanilla 1.2; higher = longer buffs)
    [17] = { value = 1.5 },

    -- 18 Exaltation - Augments your Stamina recovery speed.
    --    value: stamina recovery speed bonus fraction (vanilla 0.1, i.e. +10%)
    [18] = { value = 0.15 },

    -- ==========================================================================
    -- THIEF
    -- ==========================================================================
    -- 19 Subtlety - Decreases the likelihood of being targeted by foes.
    --    value: targeting weight multiplier (vanilla 0.85; lower = less attention)
    [19] = { value = 0.7 },

    -- 20 Gratification - Slightly restores Health when you deliver a killing blow.
    --    value : killing-blow health restore, percent (min) (vanilla 4)
    --    value2: killing-blow health restore, percent (max) (vanilla 4)
    [20] = { value = 4.0, value2 = 12.0 },

    -- 21 Poise - Reduces the Stamina consumed when struggling in a foe's grip.
    --    value: struggle stamina consumption factor (vanilla 0.8; lower = cheaper)
    [21] = { value = 0.8 },

    -- 22 Vigor - Reduces the Stamina consumed when clinging to or pinning down foes.
    --    value: cling/pin stamina consumption factor (vanilla 0.85; lower = cheaper)
    [22] = { value = 0.8 },

    -- 23 Verve - Augments your Strength.
    --    value : flat Strength bonus (vanilla 30)
    --    value2: Strength bonus, percent (vanilla 0)
    [23] = { value = 30.0, value2 = 30.0 },

    -- ==========================================================================
    -- WARRIOR
    -- ==========================================================================
    -- 24 Vitality - Increases your maximum Health.
    --    value: max Health bonus (vanilla 200; magnitude implies flat addition)
    [24] = { value = 300.0 },

    -- 25 Impact - Improves your ability to push and pull targets when grabbing hold.
    --    value: shove/pull efficiency factor (vanilla 1.5; higher = stronger)
    [25] = { value = 3.0 },

    -- 26 Pertinacity - Improves your ability to break through an opponent's guard.
    --    value: guard-break bonus (vanilla 30; likely percent) (unverified)
    [26] = { value = 100.0 },

    -- 27 Dominance - Augments your Knockdown Power.
    --    value: knockdown power bonus, percent (vanilla 15, i.e. +15%)
    [27] = { value = 15.0 },

    -- 28 Intrepidity - Reduces cumulation of the loss gauge when receiving damage.
    --    value: loss-gauge accumulation factor (vanilla 0.95; lower = slower buildup)
    [28] = { value = 0.7 },

    -- ==========================================================================
    -- SORCERER
    -- ==========================================================================
    -- 29 Asperity - Increases the likelihood of inflicting debilitations with your attacks.
    --    value: debilitation-inflict chance bonus, percent (vanilla 20)
    [29] = { value = 50.0 },

    -- 30 Stasis - Reduces the rate at which items deteriorate.
    --    value : item deterioration parameter (vanilla 75) (unverified)
    --    value2: item deterioration parameter (vanilla 90) (unverified)
    [30] = { value = 75.0, value2 = 90.0 },

    -- 31 Constancy - Augments your Knockdown Resistance.
    --    value: knockdown resistance bonus (vanilla 30; likely percent) (unverified)
    [31] = { value = 30.0 },

    -- 32 Catalysis - Increases damage dealt when exploiting a hostile target's
    --    elemental weakness.
    --    value: elemental-weakness bonus damage (vanilla 5; likely percent) (unverified)
    [32] = { value = 15.0 },

    -- 33 Sagacity - Augments your Magick.
    --    value : flat Magick bonus (vanilla 30)
    --    value2: Magick bonus, percent (vanilla 0)
    [33] = { value = 30.0, value2 = 30.0 },

    -- ==========================================================================
    -- MYSTIC SPEARHAND
    -- ==========================================================================
    -- 34 Conveyance - Hastens movement speed while carrying or lifting.
    --    value: carry/lift movement speed factor (vanilla 1.1; higher = faster)
    [34] = { value = 1.5 },

    -- 35 Opulence - Increases gold obtained when acquiring coin pouches.
    --    value: gold acquisition factor (vanilla 1.05, i.e. +5%)
    [35] = { value = 1.25 },

    -- 36 Polarity - Augments your Strength during the day and your Magick at night.
    --    value : flat bonus (Strength by day / Magick by night) (vanilla 0)
    --    value2: bonus, percent (vanilla 5)
    [36] = { value = 30.0, value2 = 12.0 },

    -- 37 Refulgence - Increases the amount of rift crystals obtained when acquiring
    --    rift fragments and the like.
    --    value: rift crystal acquisition factor (vanilla 1.05, i.e. +5%)
    [37] = { value = 1.25 },

    -- 38 Athleticism - Reduces Stamina consumed while dashing.
    --    value: dash stamina consumption factor (vanilla 0.9; lower = cheaper)
    [38] = { value = 0.8 },

    -- ==========================================================================
    -- MAGICK ARCHER
    -- ==========================================================================
    -- 39 Sustainment - Augments the physical Defense and Magick Defense of pawns
    --    in your party.
    --    value : flat Defense bonus for party pawns (vanilla 30)
    --    value2: Defense bonus, percent (vanilla 0)
    [39] = { value = 15.0, value2 = 10.0 },

    -- 40 Voracity - Recovers Stamina when you deliver the killing blow to a target.
    --    value: killing-blow stamina restore, percent (vanilla 10)
    [40] = { value = 15.0 },

    -- 41 Prolificity - Increases the likelihood that smaller targets will drop items.
    --    value: small-target item drop chance factor (vanilla 1.2; higher = more drops)
    [41] = { value = 1.5 },

    -- 42 Ascendancy - Augments the Strength and Magick of pawns in your party.
    --    value : flat Strength/Magick bonus for party pawns (vanilla 30)
    --    value2: Strength/Magick bonus, percent (vanilla 0)
    [42] = { value = 30.0, value2 = 15.0 },

    -- 43 Amelioration - Reduces the amount of time taken for fallen pawns to revive.
    --    value: revive time factor (vanilla 1.0; lower = faster revival)
    [43] = { value = 4.5 },

    -- ==========================================================================
    -- TRICKSTER
    -- ==========================================================================
    -- 44 Detection - Alerts you to the presence of any Seeker's Tokens or Wakestone
    --    shards in the vicinity with sound and blinking light.
    --    value: detection range (vanilla 1.5; format says meters, likely a factor
    --           on a base range) (unverified)
    [44] = { value = 1.5 },

    -- 45 Enlightenment - You have a chance of creating one more of the resulting
    --    product when combining materials.
    --    value: bonus-product chance, percent (vanilla 15)
    [45] = { value = 50.0 },

    -- 46 Fugacity - Decreases the likelihood of being beset by hostile targets while
    --    camping or riding in an oxcart.
    --    value: ambush-detection reduction factor (vanilla 0.35; lower = safer)
    [46] = { value = 0.0 },

    -- 47 Obfuscation - Decreases the likelihood that hostile targets will detect you
    --    when you are not in battle stance.
    --    value: detection factor while out of stance (vanilla 0.85; lower = stealthier)
    [47] = { value = 0.3 },

    -- 48 Allure - Enables you to raise your affinity with people more easily.
    --    value: affinity gain factor (vanilla 1.1; higher = faster affinity)
    [48] = { value = 3 },

    -- ==========================================================================
    -- WARFARER
    -- ==========================================================================
    -- 49 Zeal - Reduces the Stamina consumed when performing a weapon skill.
    --    value: weapon-skill stamina consumption factor (vanilla 0.95; lower = cheaper)
    [49] = { value = 0.88 },

    -- 50 Dynamism - Reduces the amount by which weight affects your movement speed.
    --    value: weight-speed penalty category adjustment (vanilla 1; integer-ish) (unverified)
    [50] = { value = 1.0 },

    -- ==========================================================================
    -- ALL VOCATIONS
    -- ==========================================================================
    -- 51 Advertence - Acquirable items dropped by foes are displayed on the minimap.
    --    No numeric parameters (fixed on/off effect). Nothing to tune.
    -- 52 Fortuity - You have a chance of acquiring an additional gold from treasure
    --    chests and meat from enemies.
    --    No numeric parameters were found for this augment. Nothing to tune.

    -- 53 Lupinity - Reduces Stamina consumed by jumping and dashing while accompanying
    --    the hound.
    --    value: hound jump/dash stamina consumption factor (vanilla 0.4; lower = cheaper)
    [53] = { value = 0.4 },

    -- 54 Generosity - Using items shares the effect to the whole party within a
    --    specified range.
    --    value : shared-effect range in meters (vanilla 10)
    --    value2: shared-effect strength factor (vanilla 0.3) (unverified)
    [54] = { value = 50.0, value2 = 1 },

    -- 55 Proficiency - Reduces Stamina consumed when performing advanced weapon skills.
    --    Partially stacks with Zeal.
    --    value: advanced weapon-skill stamina consumption factor (vanilla 0.85; lower = cheaper)
    [55] = { value = 0.85 },
}

-- ---------------------------------------------------------------------------
-- Vanilla baseline: unmodded game values, captured from the game. Used by the
-- "vanilla" reset button in the UI and when the mod is disabled. On first run
-- the mod re-reads the live values and stores them in its config file; those
-- live-captured values take precedence over these seeds.
-- ---------------------------------------------------------------------------
local vanilla = {
    [4]  = { value = 2.0,  value2 = 0.0 },
    [5]  = { value = 45.0, value2 = 30.0 },
    [6]  = { value = 10.0, value2 = 0.0 },
    [7]  = { value = 2.0,  value2 = 2.0 },
    [8]  = { value = 0.3,  value2 = 1.0 },
    [9]  = { value = 0.1,  value2 = 0.0 },
    [10] = { value = 150.0, value2 = 0.0 },
    [11] = { value = 0.66, value2 = 2.0 },
    [12] = { value = 0.05, value2 = 0.0 },
    [13] = { value = 1.1,  value2 = 1.1 },
    [14] = { value = 45.0, value2 = 30.0 },
    [15] = { value = 10.0, value2 = 0.0 },
    [16] = { value = 0.7,  value2 = 0.0 },
    [17] = { value = 1.2,  value2 = 0.0 },
    [18] = { value = 0.1,  value2 = 0.0 },
    [19] = { value = 0.85, value2 = 0.0 },
    [20] = { value = 4.0,  value2 = 4.0 },
    [21] = { value = 0.8,  value2 = 0.0 },
    [22] = { value = 0.85, value2 = 0.0 },
    [23] = { value = 30.0, value2 = 0.0 },
    [24] = { value = 200.0, value2 = 0.0 },
    [25] = { value = 1.5,  value2 = 0.0 },
    [26] = { value = 30.0, value2 = 0.0 },
    [27] = { value = 15.0, value2 = 0.0 },
    [28] = { value = 0.95, value2 = 0.0 },
    [29] = { value = 20.0, value2 = 0.0 },
    [30] = { value = 75.0, value2 = 90.0 },
    [31] = { value = 30.0, value2 = 0.0 },
    [32] = { value = 5.0,  value2 = 0.0 },
    [33] = { value = 30.0, value2 = 0.0 },
    [34] = { value = 1.1,  value2 = 0.0 },
    [35] = { value = 1.05, value2 = 0.0 },
    [36] = { value = 0.0,  value2 = 5.0 },
    [37] = { value = 1.05, value2 = 0.0 },
    [38] = { value = 0.9,  value2 = 0.0 },
    [39] = { value = 30.0, value2 = 0.0 },
    [40] = { value = 10.0, value2 = 0.0 },
    [41] = { value = 1.2,  value2 = 0.0 },
    [42] = { value = 30.0, value2 = 0.0 },
    [43] = { value = 1.0,  value2 = 0.0 },
    [44] = { value = 1.5,  value2 = 0.0 },
    [45] = { value = 15.0, value2 = 0.0 },
    [46] = { value = 0.35, value2 = 0.0 },
    [47] = { value = 0.85, value2 = 0.0 },
    [48] = { value = 1.1,  value2 = 0.0 },
    [49] = { value = 0.95, value2 = 0.0 },
    [50] = { value = 1.0,  value2 = 0.0 },
    [53] = { value = 0.4,  value2 = 0.0 },
    [54] = { value = 10.0, value2 = 0.3 },
    [55] = { value = 0.85, value2 = 0.0 },
}

-- ---------------------------------------------------------------------------
-- Display metadata: augment names and one-line descriptions, used by the
-- in-game UI. (The detailed parameter notes above are the editing guide.)
-- ---------------------------------------------------------------------------
local meta = {
    [4]  = { name = "Provocation",   desc = "Increases the likelihood of being targeted by foes" },
    [5]  = { name = "Mettle",        desc = "Augments your physical defense" },
    [6]  = { name = "Thew",          desc = "Enables you to carry additional weight" },
    [7]  = { name = "Dominion",      desc = "Allows you to lift up and pin down foes longer" },
    [8]  = { name = "Diligence",     desc = "Hastens recovery when downed and when crawling" },
    [9]  = { name = "Ambuscade",     desc = "Increases damage dealt to targets not in battle stance" },
    [10] = { name = "Endurance",     desc = "Increases your maximum Stamina" },
    [11] = { name = "Radiance",      desc = "Lantern consumes less oil and illuminates a larger area" },
    [12] = { name = "Lethality",     desc = "Increases damage dealt when striking a target's vitals" },
    [13] = { name = "Avidity",       desc = "Enables you to clamber up cliffs and scale foes faster" },
    [14] = { name = "Apotropaism",   desc = "Augments your Magick Defense" },
    [15] = { name = "Beatitude",     desc = "Increases Health recovered by curatives and curative magicks" },
    [16] = { name = "Intervention",  desc = "Reduces the duration of debilitations on you" },
    [17] = { name = "Perpetuation",  desc = "Extends the duration of enchantments and invigorations" },
    [18] = { name = "Exaltation",    desc = "Augments your Stamina recovery speed" },
    [19] = { name = "Subtlety",      desc = "Decreases the likelihood of being targeted by foes" },
    [20] = { name = "Gratification", desc = "Slightly restores Health on a killing blow" },
    [21] = { name = "Poise",         desc = "Reduces Stamina consumed when struggling in a foe's grip" },
    [22] = { name = "Vigor",         desc = "Reduces Stamina consumed when clinging to or pinning foes" },
    [23] = { name = "Verve",         desc = "Augments your Strength" },
    [24] = { name = "Vitality",      desc = "Increases your maximum Health" },
    [25] = { name = "Impact",        desc = "Improves your ability to push and pull grabbed targets" },
    [26] = { name = "Pertinacity",   desc = "Improves your ability to break through an opponent's guard" },
    [27] = { name = "Dominance",     desc = "Augments your Knockdown Power" },
    [28] = { name = "Intrepidity",   desc = "Reduces cumulation of the loss gauge when receiving damage" },
    [29] = { name = "Asperity",      desc = "Increases the likelihood of inflicting debilitations" },
    [30] = { name = "Stasis",        desc = "Reduces the rate at which items deteriorate" },
    [31] = { name = "Constancy",     desc = "Augments your Knockdown Resistance" },
    [32] = { name = "Catalysis",     desc = "Increases damage dealt to elemental weaknesses" },
    [33] = { name = "Sagacity",      desc = "Augments your Magick" },
    [34] = { name = "Conveyance",    desc = "Hastens movement speed while carrying or lifting" },
    [35] = { name = "Opulence",      desc = "Increases gold obtained from coin pouches" },
    [36] = { name = "Polarity",      desc = "Augments Strength during the day and Magick at night" },
    [37] = { name = "Refulgence",    desc = "Increases rift crystals obtained from fragments" },
    [38] = { name = "Athleticism",   desc = "Reduces Stamina consumed while dashing" },
    [39] = { name = "Sustainment",   desc = "Augments the Defense of pawns in your party" },
    [40] = { name = "Voracity",      desc = "Recovers Stamina on a killing blow" },
    [41] = { name = "Prolificity",   desc = "Increases item drops from smaller targets" },
    [42] = { name = "Ascendancy",    desc = "Augments the Strength and Magick of party pawns" },
    [43] = { name = "Amelioration",  desc = "Reduces the time taken for fallen pawns to revive" },
    [44] = { name = "Detection",     desc = "Alerts you to nearby Seeker's Tokens and Wakestone shards" },
    [45] = { name = "Enlightenment", desc = "Chance of creating an extra product when combining materials" },
    [46] = { name = "Fugacity",      desc = "Decreases the chance of being beset while camping or in an oxcart" },
    [47] = { name = "Obfuscation",   desc = "Decreases detection while not in battle stance" },
    [48] = { name = "Allure",        desc = "Enables you to raise affinity with people more easily" },
    [49] = { name = "Zeal",          desc = "Reduces Stamina consumed by weapon skills" },
    [50] = { name = "Dynamism",      desc = "Reduces the amount by which weight affects movement speed" },
    [51] = { name = "Advertence",    desc = "Items dropped by foes are displayed on the minimap (no numeric parameters)" },
    [52] = { name = "Fortuity",      desc = "Chance of extra gold from chests and meat from enemies (no numeric parameters)" },
    [53] = { name = "Lupinity",      desc = "Reduces Stamina consumed by jumping and dashing with the hound" },
    [54] = { name = "Generosity",    desc = "Item effects are shared to the party within a range" },
    [55] = { name = "Proficiency",   desc = "Reduces Stamina consumed by advanced weapon skills" },
}

return { defaults = defaults, vanilla = vanilla, meta = meta }
