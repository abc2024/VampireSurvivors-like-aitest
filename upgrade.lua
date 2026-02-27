local Upgrade = {}
Upgrade.__index = Upgrade

local upgradeOptions = {
    { type = "weapon", name = "sword", description = "Upgrade sword damage" },
    { type = "weapon", name = "bow", description = "Unlock bow weapon" },
    { type = "weapon", name = "bomb", description = "Unlock bomb weapon" },
    { type = "passive", name = "Health", description = "Increase max health" },
    { type = "passive", name = "Speed", description = "Increase movement speed" }
}

function Upgrade:getRandomOptions(count)
    local options = {}
    local available = {}
    
    for i, option in ipairs(upgradeOptions) do
        available[i] = option
    end
    
    for i = 1, math.min(count, #available) do
        local index = math.random(1, #available)
        table.insert(options, available[index])
        table.remove(available, index)
    end
    
    return options
end

function Upgrade:applyUpgrade(player, option)
    if option.type == "weapon" then
        local found = false
        for _, weapon in ipairs(player.weapons) do
            if weapon.name == option.name then
                weapon:upgrade()
                found = true
                break
            end
        end
        
        if not found then
            local Weapon = require("weapon")
            if option.name == "bow" then
                table.insert(player.weapons, Weapon.Arrow:new())
            elseif option.name == "bomb" then
                table.insert(player.weapons, Weapon.Bomb:new())
            end
        end
    elseif option.type == "passive" then
        if option.name == "Health" then
            player.maxHealth = player.maxHealth + 20
            player.health = math.min(player.health + 20, player.maxHealth)
        elseif option.name == "Speed" then
            player.speed = player.speed + 20
        end
    end
end

return Upgrade
