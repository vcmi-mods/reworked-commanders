-- Reworked Commanders: Lightning Spear (Pleiad / Sun Seeker).
-- VCMI's SPELL_LIKE_ATTACK chains physical hits at their full separate damage;
-- the spell's chainFactor does not scale those hits. Keep the normal primary
-- shot and apply exactly two progressively weaker secondary hits afterwards.
local Base = require("battleEvent/battleEvent")
local BattleLog = require("battleLog")
local Script = setmetatable({}, { __index = Base })
Script.__index = Script

local SPELL = "reworked-commanders:lightningSpear"
local ANIMATION = "C11SPA1"
local SOUND = "CHAINLTE"

-- Pick the nearest eligible hostile unit to the previous link, using the same
-- hex-distance / side tiebreaker used by VCMI's built-in chain spell.
local function nextVictim(battle, attacker, origin, visited)
    local candidates = battle:getUnitsIf(function(other)
        return other:isAlive() and not other:isInvincible()
            and not visited[other:unitID()] and battle:isHostile(attacker, other)
    end)
    if #candidates == 0 then return nil end

    local hexes = candidates[1]:getHexes()
    for i = 2, #candidates do
        local more = candidates[i]:getHexes()
        for j = 1, more:size() do
            hexes:insert(more:at(j))
        end
    end

    local closest = origin:getClosestTile(attacker:getSide(), hexes)
    return battle:getUnitByPos(closest, true)
end

function Script:onAfterAttack(server, battle, unit, other, payload)
    if not payload or not payload.ranged or payload.isCounter then return end
    local hit = payload.targets and payload.targets[1]
    if not hit or not hit.unit or not other or hit.unit:unitID() ~= other:unitID() then return end
    local damage = math.floor(hit.damage or 0)
    if damage < 2 then return end

    local previousHex = hit.unit:getPosition()
    local visited = { [hit.unit:unitID()] = true, [unit:unitID()] = true }
    local spell = LIBRARY:getSpellByName(SPELL)

    -- The primary shot has already dealt full physical damage; there is no
    -- duplicate spell hit on it. Each subsequent link uses half the previous
    -- damage: 100% -> 50% -> 25% (floor rounding).
    for _ = 1, 2 do
        damage = math.floor(damage * (self.val or 50) / 100)
        if damage <= 0 then break end
        local target = nextVictim(battle, unit, previousHex, visited)
        if not target then break end
        visited[target:unitID()] = true
        previousHex = target:getPosition()

        server:showBattleAnimation(battle, {{ unit = target }}, ANIMATION, SOUND, 1)
        local actual, killed = server:damageUnit(battle, target, damage)
        if actual > 0 and server:describeChanges() then
            BattleLog.spellDamage(server, battle, spell, target, actual, killed)
        end
    end
end

return Script
