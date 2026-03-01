local Upgrade = {}
Upgrade.__index = Upgrade

local Equipment = require("src.systems.equipment")

function Upgrade:getRandomOptions(count, equipmentSlot, weapons)
    local options = {}
    local addedWeapons = {}
    local addedItems = {}
    local attempts = 0
    local maxAttempts = count * 20
    
    local isEquipmentFull = equipmentSlot:isFull()
    local weaponCount = 0
    for _ in ipairs(weapons) do
        weaponCount = weaponCount + 1
    end
    local isWeaponFull = weaponCount >= 5
    
    while #options < count and attempts < maxAttempts do
        attempts = attempts + 1
        local roll = math.random()
        
        if roll < 0.35 then
            local weaponOption = self:getWeaponUpgradeOption(weapons, addedWeapons)
            if weaponOption then
                local key = weaponOption.type .. "_" .. weaponOption.name
                if not addedWeapons[key] then
                    addedWeapons[key] = true
                    table.insert(options, weaponOption)
                end
            end
        elseif roll < 0.55 then
            local itemUpgradeOption = self:getItemUpgradeOption(equipmentSlot, addedItems)
            if itemUpgradeOption then
                local key = "item_" .. itemUpgradeOption.item.id
                if not addedItems[key] then
                    addedItems[key] = true
                    table.insert(options, itemUpgradeOption)
                end
            end
        elseif roll < 0.75 then
            if not isEquipmentFull then
                local item = Equipment:getRandomItem()
                local key = "new_" .. item.id
                if not addedItems[key] then
                    addedItems[key] = true
                    table.insert(options, {
                        type = "equipment",
                        name = item.name,
                        description = item.description,
                        item = item
                    })
                end
            end
        else
            if isEquipmentFull and isWeaponFull then
                local passiveOptions = {
                    { type = "passive", name = "Health", description = "Increase max health" },
                    { type = "passive", name = "Speed", description = "Increase movement speed" },
                    { type = "passive", name = "Damage", description = "Increase base damage" },
                    { type = "passive", name = "Armor", description = "Increase armor" }
                }
                local index = math.random(1, #passiveOptions)
                local key = "passive_" .. passiveOptions[index].name
                if not addedItems[key] then
                    addedItems[key] = true
                    table.insert(options, passiveOptions[index])
                end
            end
        end
    end
    
    while #options < count do
        if isEquipmentFull and isWeaponFull then
            local passiveOptions = {
                { type = "passive", name = "Health", description = "Increase max health" },
                { type = "passive", name = "Speed", description = "Increase movement speed" },
                { type = "passive", name = "Damage", description = "Increase base damage" },
                { type = "passive", name = "Armor", description = "Increase armor" }
            }
            local index = math.random(1, #passiveOptions)
            table.insert(options, passiveOptions[index])
        else
            local weaponOption = self:getWeaponUpgradeOption(weapons, addedWeapons)
            if weaponOption then
                table.insert(options, weaponOption)
            else
                local itemUpgradeOption = self:getItemUpgradeOption(equipmentSlot, addedItems)
                if itemUpgradeOption then
                    table.insert(options, itemUpgradeOption)
                end
            end
        end
    end
    
    return options
end

function Upgrade:getWeaponUpgradeOption(weapons, addedWeapons)
    local weaponCount = 0
    for _ in ipairs(weapons) do
        weaponCount = weaponCount + 1
    end
    
    if weaponCount == 0 then
        return { type = "weapon", name = "sword", description = "Unlock sword weapon" }
    end
    
    local existingWeaponTypes = {}
    for _, w in ipairs(weapons) do
        existingWeaponTypes[w.name] = true
    end
    
    if weaponCount < 5 and math.random() < 0.3 then
        local availableWeapons = {"bow", "bomb", "boomerang", "poison", "laser"}
        local missingWeapons = {}
        
        for _, wName in ipairs(availableWeapons) do
            if not existingWeaponTypes[wName] then
                table.insert(missingWeapons, wName)
            end
        end
        
        if #missingWeapons > 0 then
            local wName = missingWeapons[math.random(1, #missingWeapons)]
            return { type = "weapon", name = wName, description = "Unlock " .. wName .. " weapon" }
        end
    end
    
    local upgradableWeapons = {}
    for _, w in ipairs(weapons) do
        if w.level < 9 then
            table.insert(upgradableWeapons, w)
        end
    end
    
    if #upgradableWeapons == 0 then
        return nil
    end
    
    local weapon = upgradableWeapons[math.random(1, #upgradableWeapons)]
    local levelInfo = " (Lv." .. weapon.level .. " -> " .. (weapon.level + 1) .. ")"
    
    local abilityInfo = ""
    local nextAbilityLevel = nil
    for _, level in ipairs({3, 6, 9}) do
        if weapon.level + 1 == level and not weapon.unlockedAbilities[level] then
            nextAbilityLevel = level
            break
        end
    end
    
    if nextAbilityLevel then
        local Weapon = require("src.systems.weapon")
        local weaponAbilities = Weapon.weaponAbilities and Weapon.weaponAbilities[weapon.name]
        if weaponAbilities and weaponAbilities[nextAbilityLevel] then
            abilityInfo = " [" .. weaponAbilities[nextAbilityLevel].name .. "]"
        end
    end
    
    return {
        type = "weapon_upgrade",
        name = weapon.name,
        description = "Upgrade " .. weapon.name .. levelInfo .. abilityInfo,
        weapon = weapon
    }
end

function Upgrade:getItemUpgradeOption(equipmentSlot, addedItems)
    local upgradableItems = {}
    for _, item in ipairs(equipmentSlot.itemSlots) do
        if item and item.level and item.level < 9 then
            table.insert(upgradableItems, item)
        end
    end
    
    if #upgradableItems == 0 then
        return nil
    end
    
    local item = upgradableItems[math.random(1, #upgradableItems)]
    local levelInfo = " (Lv." .. item.level .. " -> " .. (item.level + 1) .. ")"
    
    local abilityInfo = ""
    local nextAbilityLevel = nil
    for _, level in ipairs({3, 6, 9}) do
        if item.level + 1 == level and (not item.unlockedAbilities or not item.unlockedAbilities[level]) then
            nextAbilityLevel = level
            break
        end
    end
    
    if nextAbilityLevel then
        local itemAbilities = Equipment:getItemAbilities(item)
        if itemAbilities and itemAbilities[nextAbilityLevel] then
            abilityInfo = " [" .. itemAbilities[nextAbilityLevel].name .. "]"
        end
    end
    
    return {
        type = "item_upgrade",
        name = item.name,
        description = "Upgrade " .. item.name .. levelInfo .. abilityInfo,
        item = item
    }
end

function Upgrade:applyUpgrade(player, option)
    if option.type == "weapon" then
        local found = false
        for _, weapon in ipairs(player.weapons) do
            if weapon.name == option.name then
                if weapon.level < 9 then
                    weapon:upgrade()
                end
                found = true
                break
            end
        end
        
        if not found then
            local Weapon = require("src.systems.weapon")
            local newWeapon = nil
            if option.name == "sword" then
                newWeapon = Weapon.Sword:new()
            elseif option.name == "bow" then
                newWeapon = Weapon.Arrow:new()
            elseif option.name == "bomb" then
                newWeapon = Weapon.Bomb:new()
            elseif option.name == "boomerang" then
                newWeapon = Weapon.Boomerang:new()
            elseif option.name == "poison" then
                newWeapon = Weapon.PoisonCloud:new()
            elseif option.name == "laser" then
                newWeapon = Weapon.Laser:new()
            end
            if newWeapon then
                table.insert(player.weapons, newWeapon)
            end
        end
    elseif option.type == "weapon_upgrade" then
        if option.weapon and option.weapon.upgrade and option.weapon.level < 9 then
            option.weapon:upgrade()
        end
    elseif option.type == "passive" then
        if option.name == "Health" then
            player.maxHealth = player.maxHealth + 20
            player.health = math.min(player.health + 20, player.maxHealth)
        elseif option.name == "Speed" then
            player.speed = player.speed + 20
        elseif option.name == "Damage" then
            player.baseDamage = (player.baseDamage or 0) + 5
        elseif option.name == "Armor" then
            player.armor = (player.armor or 0) + 1
        end
    elseif option.type == "equipment" then
        local success, slots = player.equipmentSlot:equip(option.item)
        if not success then
            return false, slots
        end
    elseif option.type == "item_upgrade" then
        if option.item and option.item.level and option.item.level < 9 then
            Equipment:upgradeItem(option.item)
        end
    end
    
    return true, nil
end

return Upgrade
