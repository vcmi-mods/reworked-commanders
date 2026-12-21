-- Reworked Commanders: battle-start support unit summons.
-- Every support creature is an independent combat stack, not one multi-creature stack.
-- The script has no persistent state; VCMI calls onBattleStart once per commander.
-- Mutually exclusive base/upgraded bonus limiters select the machine type.
local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, { __index = Base })
Script.__index = Script

local COUNT_BY_MODE = {
    one = function(_level)
        return 1
    end,
    three = function(_level)
        return 3
    end,
    level = function(level)
        return level
    end,
    quarterPlusOne = function(level)
        return math.floor(level / 4) + 1
    end
}

local function getSummonCount(mode, level)
    local rule = COUNT_BY_MODE[mode]
    if not rule or type(level) ~= "number" or level ~= level then
        return 0
    end
    return rule(math.max(1, math.floor(level)))
end

-- The upgraded Soul Eater adds one more point of enemy morale penalty
-- to the existing -1 Grim Reaper aura. Refreshing with cumulative=false
-- also covers enemies that join the combat after the initial setup.
function Script:applyEnemyMorale(server, battle, unit)
    local penalty = tonumber(self.enemyMoralePenalty) or 0
    if penalty <= 0 or not unit or not unit:isAlive() or not unit:isCommander() then
        return
    end
    local side = unit:getSide()
    for _, enemy in ipairs(battle:getUnitsIf(function(candidate)
        return candidate:isAlive() and candidate:getSide() ~= side
    end)) do
        server:addUnitBonus(battle, enemy, {
            type = "MORALE",
            val = -penalty,
            duration = "ONE_BATTLE",
            stacking = "rcSoulEaterAbilityMorale",
            sourceType = "CREATURE_ABILITY",
            sourceID = unit:getCreature():getJsonKey()
        }, false)
    end
end

function Script:onRoundStart(server, battle, unit)
    self:applyEnemyMorale(server, battle, unit)
end

function Script:onBattleStart(server, battle, unit)
    if not unit or not unit:isAlive() or not unit:isCommander() then
        return
    end
    self:applyEnemyMorale(server, battle, unit)

    local count = getSummonCount(self.countMode, unit:getLevel())
    if count < 1 then
        return
    end

    local creature = LIBRARY:getCreatureByName(self.creature)
    if not creature then
        return
    end

    local side = unit:getSide()
    local spawned = 0
    local fortuneBearer
    for _ = 1, count do
        -- Re-evaluate accessibility after every successful spawn: war machines
        -- cannot occupy the same hex, and a tent may require two free hexes.
        local hex = battle:getAvailableHex(creature, side)
        if not hex or not hex:isValid() then
            break
        end

        local summonedUnit = server:addUnit(battle, {
            type = creature,
            side = side,
            position = hex,
            count = 1,
            summoned = true
        })
        if not summonedUnit then
            break
        end
        spawned = spawned + 1
        if self.initialFortune then
            fortuneBearer = summonedUnit
        end
    end

    if spawned > 0 then
        server:refreshBattleUnits(battle)
        -- BATTLE_START iterates a snapshot of the original stacks. A Totem
        -- summoned during that event misses its own enchanted:onBattleStart.
        -- Apply the same core enchantment once now; its normal round-start
        -- trigger handles all subsequent refreshes, including after Dispel.
        if fortuneBearer then
            local Enchanted = require("battleEvent/enchanted")
            local enchantment = setmetatable({spell = "core:fortune", level = 3, massive = true},
                {__index = Enchanted})
            enchantment:onBattleStart(server, battle, fortuneBearer)
        end
    end
end

return Script
