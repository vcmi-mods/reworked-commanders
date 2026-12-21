-- Lycan Curse: one permanent transmutation of an eligible enemy stack.
-- As in the built-in VCMI transmutation script, summoned=false preserves
-- surviving replacements after combat; defeated or removed units are not retained.
-- The engine removes the original stack and later reclaims its army slot.
local Base = require("battleEvent/transmutation")
local Script = setmetatable({}, { __index = Base })
Script.__index = Script

function Script:isImmune(unit)
    if not unit or Base.isImmune(self, unit) then
        return true
    end
    local creature = unit:getCreature()
    return not creature or creature:getLevel() < 1 or creature:getLevel() > 6
end

function Script:onAfterAttack(server, battle, unit, target)
    if not unit or not unit:isAlive() or not target or not target:isAlive()
       or not target:isLiving() or not battle:isHostile(unit, target)
       or self:isImmune(target) then
        return
    end
    if not server:rollAbility(battle, unit, self.val or 0) then
        return
    end

    local creature = self.creature and LIBRARY:getCreatureByName(self.creature) or unit:getCreature()
    if not creature or target:getCreature():getJsonKey() == creature:getJsonKey() then
        return
    end
    local count = self:resultingCount(target, creature)
    if not count or count < 1 then
        return
    end

    local position, side = target:getPosition(), target:getSide()
    server:removeUnit(battle, target)
    server:addUnit(battle, {
        count = count,
        type = creature,
        side = side,
        position = position,
        summoned = false -- permanent replacement, as in battleEvent/transmutation.lua
    })
    server:removeUnit(battle, unit) -- one curse may transform only one stack
    server:refreshBattleUnits(battle)
end

return Script
