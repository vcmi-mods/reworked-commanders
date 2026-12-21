-- Reworked Commanders: a Sun Ray may dazzle ONE eligible enemy during a battle.
-- Casting through VCMI's spell engine preserves spell immunity and resistance.
local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, { __index = Base })
Script.__index = Script

local SPELL = "reworked-commanders:dazzleTarget"
local USED_BONUS = "RC_SUN_RAY_DAZZLE_USED"
local TROGLODYTES = {
    ["core:troglodyte"] = true,
    ["core:infernalTroglodyte"] = true,
    ["reworked-commanders:abyssalThrall1"] = true
}

local function eligibleTarget(battle, attacker, target, spell)
    if not target or not target:isAlive() or not battle:isHostile(attacker, target) then
        return false
    end
    if target:isTurret() or target:hasBonuses({type = "SIEGE_WEAPON"}) then
        return false
    end
    if TROGLODYTES[target:getCreature():getJsonKey()] then
        return false
    end
    return not target:hasAbsoluteImmunity(spell)
end

function Script:onAfterAttack(server, battle, unit, other)
    if not unit or not unit:isAlive() or unit:hasBonuses({type = USED_BONUS}) then
        return
    end

    local spell = LIBRARY:getSpellByName(SPELL)
    if not spell or not eligibleTarget(battle, unit, other, spell) then
        return
    end

    -- An attempt consumes the ray even if the target resists the spell's magic.
    server:addUnitBonus(battle, unit, {
        type = USED_BONUS,
        val = 1,
        duration = "ONE_BATTLE",
        sourceType = "CREATURE_ABILITY",
        sourceID = unit:getCreature():getJsonKey()
    }, false)
    server:castSpell(battle, unit, spell, {other}, 0)
end

return Script
