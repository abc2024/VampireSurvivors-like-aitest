local Shop = {}
Shop.__index = Shop

local Equipment = require("src.systems.equipment")

Shop.items = {
    {id = "damage_boost", name = "Damage Boost", desc = "All damage +10%", type = "attribute", cost = 50, effect = {damageMultiplier = 1.1}, permanent = true},
    {id = "health_boost", name = "Health Boost", desc = "Max HP +20", type = "attribute", cost = 40, effect = {maxHealth = 20}, permanent = true},
    {id = "speed_boost", name = "Speed Boost", desc = "Move speed +10%", type = "attribute", cost = 30, effect = {speedMultiplier = 1.1}, permanent = true},
    {id = "cooldown_reduce", name = "Cooldown Reduce", desc = "All cooldowns -5%", type = "attribute", cost = 60, effect = {cooldownMultiplier = 0.95}, permanent = true},
    {id = "range_boost", name = "Range Boost", desc = "All ranges +10%", type = "attribute", cost = 35, effect = {rangeMultiplier = 1.1}, permanent = true},
    {id = "exp_boost", name = "EXP Boost", desc = "EXP gain +15%", type = "attribute", cost = 45, effect = {expMultiplier = 1.15}, permanent = true},
    {id = "gold_boost", name = "Gold Boost", desc = "Gold gain +20%", type = "attribute", cost = 40, effect = {goldMultiplier = 1.2}, permanent = true},
    {id = "crit_chance", name = "Critical Eye", desc = "Crit chance +5%", type = "attribute", cost = 55, effect = {critChance = 0.05}, permanent = true},
    
    {id = "heal_small", name = "Small Heal", desc = "Restore 25 HP", type = "consumable", cost = 20, effect = {heal = 25}, permanent = false},
    {id = "heal_large", name = "Large Heal", desc = "Restore 50 HP", type = "consumable", cost = 35, effect = {heal = 50}, permanent = false},
    {id = "shield", name = "Shield", desc = "Gain a shield", type = "consumable", cost = 30, effect = {shield = true}, permanent = false},
    
    {id = "weapon_sword", name = "Sword", desc = "Melee weapon", type = "weapon", cost = 100, weaponType = "Sword"},
    {id = "weapon_bow", name = "Bow", desc = "Ranged weapon", type = "weapon", cost = 120, weaponType = "Arrow"},
    {id = "weapon_bomb", name = "Bomb", desc = "Area weapon", type = "weapon", cost = 150, weaponType = "Bomb"},
    {id = "weapon_boomerang", name = "Boomerang", desc = "Returning weapon", type = "weapon", cost = 180, weaponType = "Boomerang"},
    {id = "weapon_poison", name = "Poison Cloud", desc = "DoT weapon", type = "weapon", cost = 200, weaponType = "PoisonCloud"},
    {id = "weapon_laser", name = "Laser", desc = "Piercing weapon", type = "weapon", cost = 250, weaponType = "Laser"},
    
    {id = "item_sharp_blade", name = "Sharp Blade", desc = "Damage +15%", type = "item", cost = 80, itemType = "weapon", itemData = {id = "sharp_blade", name = "Sharp Blade", type = "weapon", rarity = "common", description = "All weapon damage +15%", effect = {damageMultiplier = 1.15}}},
    {id = "item_swift_gloves", name = "Swift Gloves", desc = "Cooldown -10%", type = "item", cost = 80, itemType = "weapon", itemData = {id = "swift_gloves", name = "Swift Gloves", type = "weapon", rarity = "common", description = "All weapon cooldown -10%", effect = {cooldownMultiplier = 0.9}}},
    {id = "item_health_amulet", name = "Health Amulet", desc = "Max HP +30", type = "item", cost = 70, itemType = "armor", itemData = {id = "health_amulet", name = "Health Amulet", type = "armor", rarity = "common", description = "Max health +30", effect = {maxHealth = 30}}},
    {id = "item_exp_badge", name = "EXP Badge", desc = "EXP +25%", type = "item", cost = 90, itemType = "accessory", itemData = {id = "exp_badge", name = "EXP Badge", type = "accessory", rarity = "common", description = "Experience gained +25%", effect = {expMultiplier = 1.25}}},
    {id = "item_battle_axe", name = "Battle Axe", desc = "Damage +25%", type = "item", cost = 150, itemType = "weapon", itemData = {id = "sharp_blade", name = "Battle Axe", type = "weapon", rarity = "rare", description = "All weapon damage +25%", effect = {damageMultiplier = 1.25}}},
    {id = "item_swift_boots", name = "Swift Boots", desc = "Speed +20%", type = "item", cost = 140, itemType = "accessory", itemData = {id = "speed_boots", name = "Swift Boots", type = "accessory", rarity = "rare", description = "Movement speed +20%", effect = {speedMultiplier = 1.2}}},
    {id = "item_iron_armor", name = "Iron Armor", desc = "Max HP +50", type = "item", cost = 130, itemType = "armor", itemData = {id = "iron_armor", name = "Iron Armor", type = "armor", rarity = "rare", description = "Max health +50", effect = {maxHealth = 50}}},
    {id = "item_lucky_coin", name = "Lucky Coin", desc = "EXP +50%", type = "item", cost = 160, itemType = "accessory", itemData = {id = "lucky_coin", name = "Lucky Coin", type = "accessory", rarity = "rare", description = "EXP gain +50%", effect = {expMultiplier = 1.5}}}
}

Shop.categories = {"Attributes", "Weapons", "Items", "Consumables"}
Shop.selectedCategory = 1
Shop.selectedItem = 1

function Shop:getItemsByCategory(category)
    local result = {}
    for _, item in ipairs(self.items) do
        if category == "Attributes" and item.type == "attribute" then
            table.insert(result, item)
        elseif category == "Weapons" and item.type == "weapon" then
            table.insert(result, item)
        elseif category == "Items" and item.type == "item" then
            table.insert(result, item)
        elseif category == "Consumables" and item.type == "consumable" then
            table.insert(result, item)
        end
    end
    return result
end

function Shop:canAfford(gold, cost)
    return gold >= cost
end

function Shop:purchase(player, item, gold)
    if not self:canAfford(gold, item.cost) then
        return false, "Not enough gold!"
    end
    
    if item.type == "weapon" then
        local Weapon = require("src.systems.weapon")
        local weaponNames = {
            Sword = "sword",
            Arrow = "bow",
            Bomb = "bomb",
            Boomerang = "boomerang",
            PoisonCloud = "poison",
            Laser = "laser"
        }
        
        local targetWeaponName = weaponNames[item.weaponType]
        local existingWeapon = nil
        
        for _, w in ipairs(player.weapons) do
            if w.name == targetWeaponName then
                existingWeapon = w
                break
            end
        end
        
        if existingWeapon then
            if existingWeapon.level >= 9 then
                return false, "Weapon is max level!"
            end
            existingWeapon:upgrade()
            return true, item.cost
        else
            if #player.weapons >= 5 then
                return false, "Weapon slots full!"
            end
            local weaponClass = Weapon[item.weaponType]
            if weaponClass then
                table.insert(player.weapons, weaponClass:new())
                return true, item.cost
            end
        end
    elseif item.type == "item" then
        local newItem = Equipment:createItem(item.itemData)
        local success, msg = player.equipmentSlot:equip(newItem)
        if not success then
            return false, "Item slots full!"
        end
        return true, item.cost
    elseif item.type == "attribute" then
        for key, value in pairs(item.effect) do
            if player.permanentBoosts then
                if player.permanentBoosts[key] then
                    if key == "damageMultiplier" or key == "speedMultiplier" or 
                       key == "rangeMultiplier" or key == "expMultiplier" or
                       key == "goldMultiplier" or key == "cooldownMultiplier" then
                        player.permanentBoosts[key] = player.permanentBoosts[key] * value
                    else
                        player.permanentBoosts[key] = player.permanentBoosts[key] + value
                    end
                else
                    player.permanentBoosts[key] = value
                end
            end
        end
        return true, item.cost
    elseif item.type == "consumable" then
        if item.effect.heal then
            player.health = math.min(player.maxHealth, player.health + item.effect.heal)
        end
        if item.effect.shield then
            player.hasShield = true
        end
        return true, item.cost
    end
    
    return false, "Unknown item type"
end

return Shop
