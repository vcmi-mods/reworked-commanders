-- Reworked Commanders: Totem's Anger, triggered only when an enemy attacks the Totem.
-- The spell duplicates expert Curse and uses VCMI's normal spell/immunity handling.
local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, { __index = Base })
Script.__index = Script

local SHAMAN = "reworked-commanders:gnollShaman"
local SPELL = "reworked-commanders:totemsCurseTrigger"
local BASE_CURSE = "core:curse"

function Script:onAfterAttacked(server, battle, unit, other, payload)
    if not unit or not other or not battle:isHostile(unit, other) then
        return
    end

    -- Only the Shaman owning this Totem may trigger the retaliatory curse.
    local shaman
    for _, candidate in ipairs(battle:getUnitsIf(function(stack)
        return stack:isAlive() and stack:isCommander()
            and stack:getSide() == unit:getSide()
            and stack:getCreature():getJsonKey() == SHAMAN
    end)) do
        shaman = candidate
        break
    end
    if not shaman then
        return
    end

    -- Respect immunity to the original Curse spell as well as the customized
    -- mass-cast effect used for expert-level strength at caster mastery 0.
    local nativeCurse = LIBRARY:getSpellByName(BASE_CURSE)
    local targets = battle:getUnitsIf(function(candidate)
        return candidate:isAlive() and battle:isHostile(shaman, candidate)
            and (not nativeCurse or not candidate:hasAbsoluteImmunity(nativeCurse))
    end)
    if #targets == 0 then
        return
    end
    local spell = LIBRARY:getSpellByName(SPELL)
    if spell then
        -- castSpell checks each recipient's resistance and immunities, unlike applySpellEffects.
        server:castSpell(battle, shaman, spell, targets, 0)
    end
end

return Script
