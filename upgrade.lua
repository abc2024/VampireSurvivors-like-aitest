local Upgrade = {}
Upgrade.__index = Upgrade

local upgradeOptions = {
    { type = "weapon", name = "sword", description = "Upgrade sword damage" },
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
        for _, weapon in ipairs(player.weapons) do
            if weapon.name == option.name then
                weapon:upgrade()
                break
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
