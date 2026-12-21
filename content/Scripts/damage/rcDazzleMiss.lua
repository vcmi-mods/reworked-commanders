local Script = setmetatable({}, {__index = Base})
Script.__index = Script

local MISS = "reworked-commanders:RC_DAZZLE_MISS"
function Script:getDamageCap(info)
    if self:hasBonusOfType(info.attackerBonuses, MISS) then return 0 end
    return Base.getDamageCap(self, info)
end
Script:declareBonus(MISS)
return Script
