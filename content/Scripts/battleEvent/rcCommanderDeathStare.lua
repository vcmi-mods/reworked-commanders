-- Commander-specific Death Stare. Reuse core immunity, spell and logging.
-- Keep the native commander ratio but skip a physical miss due to Dazzle.
local Base = require("battleEvent/deathStare")
local Script = setmetatable({}, { __index = Base })
Script.__index = Script

function Script:killsIn(server, battle, unit, other, payload)
    if payload and payload.targets then
        local hit = payload.targets[1]
        if hit and hit.unit and hit.unit:unitID() == other:unitID()
            and hit.damage == 0 and unit:hasBonuses({
                type = "BATTLE_EVENT_TRIGGER",
                subtype = "reworked-commanders:rcDazzleMiss"
            }) then
            return 0
        end
    end
    local defenderLevel = other:getLevel()
    if defenderLevel <= 0 then return 0 end
    return math.floor(unit:getLevel() * (self.val or 0) / defenderLevel)
end

return Script
