-- Astral Spirit's Shooting Enchantment can still pacify surrounding enemies
-- if the primary shot kills its target. VCMI's SPELL_AFTER_ATTACK skips casts
-- whose primary target died; for surviving targets the native cast is retained.
local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

-- Single-target version: allows each adjacent enemy to roll its own magic
-- resistance and immunity without expanding the area around a new anchor.
local PACIFIST = "reworked-commanders:astralSerenity"

function Script:onAfterAttack(server, battle, unit, other, payload)
    if not payload or not payload.ranged or payload.isCounter
        or not unit or not unit:isAlive() or not other or other:isAlive() then return end

    local hit = payload.targets and payload.targets[1]
    if not hit or not hit.unit or hit.unit:unitID() ~= other:unitID() then return end

    local nearby = {}
    local seen = {}
    local hexes = other:getSurroundingHexes()
    for i = 1, hexes:size() do
        local target = battle:getUnitByPos(hexes:at(i), true)
        if target and target:isAlive() and battle:isHostile(unit, target)
            and not seen[target:unitID()] then
            seen[target:unitID()] = true
            nearby[#nearby + 1] = target
        end
    end
    if #nearby == 0 then return end
    if not server:rollAbility(battle, unit, self.val or 50) then return end

    local spell = LIBRARY:getSpellByName(PACIFIST)
    if not spell then return end
    for _, target in ipairs(nearby) do
        server:castSpell(battle, unit, spell, {target}, 0)
    end
end

return Script
