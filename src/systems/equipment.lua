local Equipment = {}
Equipment.__index = Equipment

Equipment.TYPES = {
    WEAPON = "weapon",
    ARMOR = "armor",
    ACCESSORY = "accessory"
}

Equipment.RARITY = {
    COMMON = "common",
    RARE = "rare",
    EPIC = "epic"
}

local itemAbilities = {
    sharp_blade = {
        [3] = {name = "Razor Edge", desc = "Damage bonus +10%", effect = "damageMultiplierAdd", value = 0.1},
        [6] = {name = "Critical Edge", desc = "Crit chance +10%", effect = "critChance", value = 0.1},
        [9] = {name = "Blade Master", desc = "Damage bonus +20%", effect = "damageMultiplierAdd", value = 0.2}
    },
    swift_gloves = {
        [3] = {name = "Quick Hands", desc = "Cooldown -5%", effect = "cooldownMultiplierAdd", value = -0.05},
        [6] = {name = "Lightning Fast", desc = "Attack speed +15%", effect = "attackSpeedBonus", value = 0.15},
        [9] = {name = "Time Warp", desc = "Cooldown -10%", effect = "cooldownMultiplierAdd", value = -0.1}
    },
    expansion_core = {
        [3] = {name = "Extended Reach", desc = "Range +15%", effect = "rangeMultiplierAdd", value = 0.15},
        [6] = {name = "Area Master", desc = "All AoE +25%", effect = "aoeBonus", value = 0.25},
        [9] = {name = "Infinite Range", desc = "Range +30%", effect = "rangeMultiplierAdd", value = 0.3}
    },
    multi_projectile = {
        [3] = {name = "Triple Shot", desc = "Projectiles +1", effect = "projectileCount", value = 1},
        [6] = {name = "Spread Shot", desc = "Projectiles +1", effect = "projectileCount", value = 1},
        [9] = {name = "Bullet Storm", desc = "Projectiles +2", effect = "projectileCount", value = 2}
    },
    piercing_crystal = {
        [3] = {name = "Sharp Point", desc = "Pierce chance +20%", effect = "pierceChance", value = 0.2},
        [6] = {name = "Phase Shift", desc = "Pierce chance +25%", effect = "pierceChance", value = 0.25},
        [9] = {name = "Ghost Shot", desc = "100% pierce", effect = "pierceChance", value = 0.45}
    },
    crit_gem = {
        [3] = {name = "Lucky Strike", desc = "Crit chance +10%", effect = "critChance", value = 0.1},
        [6] = {name = "Devastating Blow", desc = "Crit damage +50%", effect = "critMultiplier", value = 0.5},
        [9] = {name = "Perfect Crit", desc = "Crit chance +20%", effect = "critChance", value = 0.2}
    },
    health_amulet = {
        [3] = {name = "Vitality", desc = "Max HP +20", effect = "maxHealth", value = 20},
        [6] = {name = "Life Force", desc = "Max HP +30", effect = "maxHealth", value = 30},
        [9] = {name = "Immortal Heart", desc = "Max HP +50", effect = "maxHealth", value = 50}
    },
    iron_armor = {
        [3] = {name = "Hardened", desc = "Damage reduction +5%", effect = "damageReduction", value = 0.05},
        [6] = {name = "Fortified", desc = "Damage reduction +10%", effect = "damageReduction", value = 0.1},
        [9] = {name = "Impenetrable", desc = "Damage reduction +15%", effect = "damageReduction", value = 0.15}
    },
    thorns_armor = {
        [3] = {name = "Sharp Spikes", desc = "Reflect +10%", effect = "thornsPercent", value = 0.1},
        [6] = {name = "Poison Thorns", desc = "Reflect deals poison", effect = "thornsPoison", value = true},
        [9] = {name = "Crown of Thorns", desc = "Reflect +20%", effect = "thornsPercent", value = 0.2}
    },
    shield_generator = {
        [3] = {name = "Quick Shield", desc = "Shield cooldown -2s", effect = "shieldCooldownAdd", value = -2},
        [6] = {name = "Strong Shield", desc = "Shield blocks all damage", effect = "shieldFullBlock", value = true},
        [9] = {name = "Permanent Shield", desc = "Shield cooldown -3s", effect = "shieldCooldownAdd", value = -3}
    },
    regen_heart = {
        [3] = {name = "Fast Regen", desc = "HP regen +1/s", effect = "healthRegen", value = 1},
        [6] = {name = "Super Regen", desc = "HP regen +1/s", effect = "healthRegen", value = 1},
        [9] = {name = "Immortal Heart", desc = "HP regen +2/s", effect = "healthRegen", value = 2}
    },
    life_steal = {
        [3] = {name = "Vampiric", desc = "Heal +3 on kill", effect = "killHeal", value = 3},
        [6] = {name = "Blood Thirst", desc = "5% life steal on hit", effect = "lifeStealPercent", value = 0.05},
        [9] = {name = "Soul Reaper", desc = "Heal +5 on kill", effect = "killHeal", value = 5}
    },
    exp_badge = {
        [3] = {name = "Quick Learner", desc = "EXP +15%", effect = "expMultiplierAdd", value = 0.15},
        [6] = {name = "Knowledge Seeker", desc = "EXP +20%", effect = "expMultiplierAdd", value = 0.2},
        [9] = {name = "Master Scholar", desc = "EXP +30%", effect = "expMultiplierAdd", value = 0.3}
    },
    magnet_pendant = {
        [3] = {name = "Attraction", desc = "Pickup range +30%", effect = "pickupRangeAdd", value = 0.3},
        [6] = {name = "Magnetic Field", desc = "Pickup range +40%", effect = "pickupRangeAdd", value = 0.4},
        [9] = {name = "Gravity Well", desc = "Pickup range +50%", effect = "pickupRangeAdd", value = 0.5}
    },
    lucky_coin = {
        [3] = {name = "Fortune", desc = "Extra EXP chance +15%", effect = "extraExpChance", value = 0.15},
        [6] = {name = "Treasure Hunter", desc = "Gold +25%", effect = "goldMultiplier", value = 0.25},
        [9] = {name = "Jackpot", desc = "Extra EXP chance +25%", effect = "extraExpChance", value = 0.25}
    },
    speed_boots = {
        [3] = {name = "Sprint", desc = "Speed +10%", effect = "speedMultiplierAdd", value = 0.1},
        [6] = {name = "Dash", desc = "Dash ability", effect = "dashAbility", value = true},
        [9] = {name = "Flash", desc = "Speed +20%", effect = "speedMultiplierAdd", value = 0.2}
    },
    dodge_cloak = {
        [3] = {name = "Evasion", desc = "Dodge chance +10%", effect = "dodgeChance", value = 0.1},
        [6] = {name = "Shadow Step", desc = "Dodge chance +15%", effect = "dodgeChance", value = 0.15},
        [9] = {name = "Untouchable", desc = "Dodge chance +20%", effect = "dodgeChance", value = 0.2}
    },
    time_hourglass = {
        [3] = {name = "Slow Time", desc = "Enemy speed -5%", effect = "enemySlowdownAdd", value = 0.05},
        [6] = {name = "Time Dilation", desc = "Enemy speed -10%", effect = "enemySlowdownAdd", value = 0.1},
        [9] = {name = "Time Stop", desc = "Enemy speed -15%", effect = "enemySlowdownAdd", value = 0.15}
    }
}

function Equipment:createItem(baseItem)
    local item = {}
    for k, v in pairs(baseItem) do
        item[k] = v
    end
    item.level = 1
    item.abilities = {}
    item.unlockedAbilities = {}
    return item
end

function Equipment:upgradeItem(item)
    if not item.level then
        item.level = 1
        item.abilities = {}
        item.unlockedAbilities = {}
    end
    
    item.level = item.level + 1
    
    local abilities = itemAbilities[item.id]
    if abilities and abilities[item.level] then
        local ability = abilities[item.level]
        item.unlockedAbilities[item.level] = ability
        self:applyAbilityEffect(item, ability)
        return ability
    end
    return nil
end

function Equipment:applyAbilityEffect(item, ability)
    if ability.effect == "damageMultiplierAdd" then
        item.effect.damageMultiplier = (item.effect.damageMultiplier or 1) + ability.value
    elseif ability.effect == "cooldownMultiplierAdd" then
        item.effect.cooldownMultiplier = (item.effect.cooldownMultiplier or 1) + ability.value
    elseif ability.effect == "rangeMultiplierAdd" then
        item.effect.rangeMultiplier = (item.effect.rangeMultiplier or 1) + ability.value
    elseif ability.effect == "speedMultiplierAdd" then
        item.effect.speedMultiplier = (item.effect.speedMultiplier or 1) + ability.value
    elseif ability.effect == "expMultiplierAdd" then
        item.effect.expMultiplier = (item.effect.expMultiplier or 1) + ability.value
    elseif ability.effect == "pickupRangeAdd" then
        item.effect.pickupRange = (item.effect.pickupRange or 1) + ability.value
    elseif ability.effect == "enemySlowdownAdd" then
        item.effect.enemySlowdown = (item.effect.enemySlowdown or 0) + ability.value
    elseif ability.effect == "shieldCooldownAdd" then
        item.effect.shieldCooldown = (item.effect.shieldCooldown or 10) + ability.value
    elseif ability.effect == "goldMultiplier" then
        item.effect.goldMultiplier = (item.effect.goldMultiplier or 1) + ability.value
    else
        if item.effect[ability.effect] then
            if type(item.effect[ability.effect]) == "number" then
                item.effect[ability.effect] = item.effect[ability.effect] + ability.value
            else
                item.effect[ability.effect] = ability.value
            end
        else
            item.effect[ability.effect] = ability.value
        end
    end
    item.abilities[ability.effect] = item.effect[ability.effect]
end

function Equipment:hasAbility(item, effect)
    return item.abilities and item.abilities[effect] ~= nil
end

function Equipment:getAbilityValue(item, effect)
    return item.abilities and item.abilities[effect]
end

function Equipment:getItemAbilities(item)
    return itemAbilities[item.id] or {}
end

Equipment.items = {
    {
        id = "sharp_blade",
        name = "Sharp Blade",
        type = Equipment.TYPES.WEAPON,
        rarity = Equipment.RARITY.COMMON,
        description = "All weapon damage +15%",
        effect = { damageMultiplier = 1.15 }
    },
    {
        id = "swift_gloves",
        name = "Swift Gloves",
        type = Equipment.TYPES.WEAPON,
        rarity = Equipment.RARITY.COMMON,
        description = "All weapon cooldown -10%",
        effect = { cooldownMultiplier = 0.9 }
    },
    {
        id = "expansion_core",
        name = "Expansion Core",
        type = Equipment.TYPES.WEAPON,
        rarity = Equipment.RARITY.COMMON,
        description = "All weapon range +20%",
        effect = { rangeMultiplier = 1.2 }
    },
    {
        id = "multi_projectile",
        name = "Multi Projectile",
        type = Equipment.TYPES.WEAPON,
        rarity = Equipment.RARITY.EPIC,
        description = "Ranged weapon projectiles +1",
        effect = { projectileCount = 1 }
    },
    {
        id = "piercing_crystal",
        name = "Piercing Crystal",
        type = Equipment.TYPES.WEAPON,
        rarity = Equipment.RARITY.RARE,
        description = "30% chance to pierce enemies",
        effect = { pierceChance = 0.3 }
    },
    {
        id = "crit_gem",
        name = "Crit Gem",
        type = Equipment.TYPES.WEAPON,
        rarity = Equipment.RARITY.RARE,
        description = "15% chance for double damage",
        effect = { critChance = 0.15, critMultiplier = 2.0 }
    },
    {
        id = "health_amulet",
        name = "Health Amulet",
        type = Equipment.TYPES.ARMOR,
        rarity = Equipment.RARITY.COMMON,
        description = "Max health +30",
        effect = { maxHealth = 30 }
    },
    {
        id = "iron_armor",
        name = "Iron Armor",
        type = Equipment.TYPES.ARMOR,
        rarity = Equipment.RARITY.COMMON,
        description = "Damage taken -10%",
        effect = { damageReduction = 0.1 }
    },
    {
        id = "thorns_armor",
        name = "Thorns Armor",
        type = Equipment.TYPES.ARMOR,
        rarity = Equipment.RARITY.RARE,
        description = "Reflect 20% damage to enemies",
        effect = { thornsPercent = 0.2 }
    },
    {
        id = "shield_generator",
        name = "Shield Generator",
        type = Equipment.TYPES.ARMOR,
        rarity = Equipment.RARITY.EPIC,
        description = "Shield every 10 seconds",
        effect = { shieldCooldown = 10 }
    },
    {
        id = "regen_heart",
        name = "Regen Heart",
        type = Equipment.TYPES.ARMOR,
        rarity = Equipment.RARITY.COMMON,
        description = "Regenerate 1 HP per second",
        effect = { healthRegen = 1 }
    },
    {
        id = "life_steal",
        name = "Life Steal",
        type = Equipment.TYPES.ARMOR,
        rarity = Equipment.RARITY.RARE,
        description = "Heal 5 HP on kill",
        effect = { killHeal = 5 }
    },
    {
        id = "exp_badge",
        name = "EXP Badge",
        type = Equipment.TYPES.ACCESSORY,
        rarity = Equipment.RARITY.COMMON,
        description = "Experience gained +25%",
        effect = { expMultiplier = 1.25 }
    },
    {
        id = "magnet_pendant",
        name = "Magnet Pendant",
        type = Equipment.TYPES.ACCESSORY,
        rarity = Equipment.RARITY.COMMON,
        description = "Pickup range +50%",
        effect = { pickupRange = 1.5 }
    },
    {
        id = "lucky_coin",
        name = "Lucky Coin",
        type = Equipment.TYPES.ACCESSORY,
        rarity = Equipment.RARITY.RARE,
        description = "20% chance for extra EXP",
        effect = { extraExpChance = 0.2 }
    },
    {
        id = "speed_boots",
        name = "Speed Boots",
        type = Equipment.TYPES.ACCESSORY,
        rarity = Equipment.RARITY.COMMON,
        description = "Movement speed +15%",
        effect = { speedMultiplier = 1.15 }
    },
    {
        id = "dodge_cloak",
        name = "Dodge Cloak",
        type = Equipment.TYPES.ACCESSORY,
        rarity = Equipment.RARITY.RARE,
        description = "10% chance to dodge attacks",
        effect = { dodgeChance = 0.1 }
    },
    {
        id = "time_hourglass",
        name = "Time Hourglass",
        type = Equipment.TYPES.ACCESSORY,
        rarity = Equipment.RARITY.EPIC,
        description = "Enemy speed -10%",
        effect = { enemySlowdown = 0.1 }
    }
}

function Equipment:getRandomItem()
    local roll = math.random()
    local rarity
    
    if roll < 0.1 then
        rarity = self.RARITY.EPIC
    elseif roll < 0.4 then
        rarity = self.RARITY.RARE
    else
        rarity = self.RARITY.COMMON
    end
    
    local available = {}
    for _, item in ipairs(self.items) do
        if item.rarity == rarity then
            table.insert(available, item)
        end
    end
    
    if #available > 0 then
        return self:createItem(available[math.random(1, #available)])
    end
    
    return self:createItem(self.items[1])
end

function Equipment:getItemById(id)
    for _, item in ipairs(self.items) do
        if item.id == id then
            return item
        end
    end
    return nil
end

return Equipment
