-- Undead Brand: 60 HP of permanent Animate Undead healing, only on Undead.
-- The other spell effect (25% Fire Shield) is independent and works on all targets.
-- Inherit standard heal mechanics, including valid-target and battle-end handling.
local Heal = require("spells/heal")
local Script = setmetatable({}, { __index = Heal })
Script.__index = Script

function Script:isValidTarget(mechanics, unit)
    if unit:getBonuses({ type = "UNDEAD" }):size() == 0 then
        return false
    end
    return Heal.isValidTarget(self, mechanics, unit)
end

function Script:getHealAmount(mechanics, unit, server)
    return self.healAmount or 60
end

return Script
