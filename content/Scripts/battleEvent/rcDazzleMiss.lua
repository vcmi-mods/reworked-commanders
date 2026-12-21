local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script
local MISS = "reworked-commanders:RC_DAZZLE_MISS"
local function clear(server, battle, unit)
    if unit:hasBonuses({type = MISS}) then
        server:removeUnitBonuses(battle, unit, unit:getBonuses({type = MISS}))
    end
end
function Script:onBeforeAttack(server, battle, unit, other, payload)
    if not unit or not unit:isAlive() then return end
    clear(server, battle, unit)
    if server:rollAbility(battle, unit, self.val or 50) then
        server:addUnitBonus(battle, unit, {type = MISS, val = 1,
            duration = "ONE_BATTLE", sourceType = "CREATURE_ABILITY",
            sourceID = unit:getCreature():getJsonKey()}, false)
    end
end
function Script:onAfterAttack(server, battle, unit, other, payload)
    if unit then clear(server, battle, unit) end
end
function Script:onActionFinished(server, battle, unit)
    if unit then clear(server, battle, unit) end
end
return Script
