-- Brute's Shooting Enchantment: create a cage of individual Fire Walls
-- on the unobstructed hexes around the target (6 / 8 for wide stacks).
-- No global state: all placement happens on the server after each ranged hit.
local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

local FIRE_WALL = "core:fireWall"
local FIRE_WALL_TRIGGER = "core:fireWallTrigger"

local function isFree(battle, hex)
    if not hex or not hex:isAvailable() then return false end
    if battle:getUnitByPos(hex, true) ~= nil then return false end
    if #battle:getObstaclesOnPos(hex, false) > 0 then return false end

    if battle:hasFortifications() then
        local part = battle:hexToWallPart(hex)
        if part ~= ENUM.WallPart.invalid then
            if part == ENUM.WallPart.indestructiblePart
                or part == ENUM.WallPart.indestructibleGate
                or part == ENUM.WallPart.bottomTower
                or part == ENUM.WallPart.upperTower then
                return false
            end
            local health = battle:getWallState(part)
            if health ~= nil and health > 0 then return false end
        end
    end
    return true
end

function Script:onAfterAttack(server, battle, unit, other, payload)
    if not payload or not payload.ranged or payload.isCounter
        or not unit or not unit:isAlive() or not other then return end
    local hit = payload.targets and payload.targets[1]
    if not hit or not hit.unit or hit.unit:unitID() ~= other:unitID() then return end

    local spell = LIBRARY:getSpellByName(FIRE_WALL)
    if not spell then return end

    local surrounding = other:getSurroundingHexes()
    local seen = {}
    for i = 1, surrounding:size() do
        local hex = surrounding:at(i)
        local key = hex:getX() .. ":" .. hex:getY()
        if not seen[key] then
            seen[key] = true
            if isFree(battle, hex) then
                server:addObstacle(battle, {
                    pos = hex,
                    obstacleType = ENUM.ObstacleType.spellCreated,
                    spell = spell,
                    casterSpellPower = 1,
                    spellLevel = 0,
                    casterSide = unit:getSide(),
                    turnsRemaining = 2,
                    minimalDamage = 0,
                    hidden = false,
                    passable = true,
                    trap = false,
                    removeOnTrigger = false,
                    nativeVisible = true,
                    trigger = FIRE_WALL_TRIGGER,
                    customSize = {hex},
                    appearSound = "FIREWALL",
                    appearAnimation = "C07SPF60",
                    animation = "C07SPF61",
                    removalAnimation = "C07SPF62"
                })
            end
        end
    end
end

return Script
