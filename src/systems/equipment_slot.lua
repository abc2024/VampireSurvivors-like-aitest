local EquipmentSlot = {}
EquipmentSlot.__index = EquipmentSlot

function EquipmentSlot:new()
    return setmetatable({
        weaponSlots = { nil, nil, nil, nil, nil },
        itemSlots = { nil, nil, nil, nil, nil },
        unlockedSlots = {
            weapon = { true, true, false, false, false },
            item = { true, true, false, false, false }
        }
    }, EquipmentSlot)
end

function EquipmentSlot:unlockSlot(slotType, index, playerLevel)
    if slotType == "weapon" then
        if index == 3 and playerLevel >= 5 then
            self.unlockedSlots.weapon[3] = true
        elseif index == 4 and playerLevel >= 10 then
            self.unlockedSlots.weapon[4] = true
        elseif index == 5 and playerLevel >= 15 then
            self.unlockedSlots.weapon[5] = true
        end
    elseif slotType == "item" then
        if index == 3 and playerLevel >= 3 then
            self.unlockedSlots.item[3] = true
        elseif index == 4 and playerLevel >= 8 then
            self.unlockedSlots.item[4] = true
        elseif index == 5 and playerLevel >= 12 then
            self.unlockedSlots.item[5] = true
        end
    end
end

function EquipmentSlot:equip(item)
    local slots = nil
    local unlocked = nil
    
    slots = self.itemSlots
    unlocked = self.unlockedSlots.item
    
    for i, slot in ipairs(slots) do
        if unlocked[i] and slot == nil then
            slots[i] = item
            return true, nil
        end
    end
    
    return false, slots
end

function EquipmentSlot:replace(index, newItem)
    local oldItem = self.itemSlots[index]
    self.itemSlots[index] = newItem
    return oldItem
end

function EquipmentSlot:getAllEquipped()
    local equipped = {}
    
    for _, item in ipairs(self.weaponSlots) do
        if item then table.insert(equipped, item) end
    end
    for _, item in ipairs(self.itemSlots) do
        if item then table.insert(equipped, item) end
    end
    
    return equipped
end

function EquipmentSlot:getEquippedCount()
    local count = 0
    for _, item in ipairs(self.itemSlots) do
        if item then count = count + 1 end
    end
    return count
end

function EquipmentSlot:getUnlockedSlotCount()
    local count = 0
    for i, unlocked in ipairs(self.unlockedSlots.item) do
        if unlocked then count = count + 1 end
    end
    return count
end

function EquipmentSlot:getWeaponCount()
    return 0
end

function EquipmentSlot:isFull()
    local unlockedCount = self:getUnlockedSlotCount()
    return self:getEquippedCount() >= unlockedCount
end

function EquipmentSlot:getTotalEffects()
    local effects = {}
    local equipped = self:getAllEquipped()
    
    for _, item in ipairs(equipped) do
        if item.effect then
            for key, value in pairs(item.effect) do
                if effects[key] then
                    if key == "damageMultiplier" or key == "rangeMultiplier" or 
                       key == "speedMultiplier" or key == "expMultiplier" or
                       key == "pickupRange" or key == "goldMultiplier" or
                       key == "cooldownMultiplier" then
                        effects[key] = effects[key] * value
                    else
                        effects[key] = effects[key] + value
                    end
                else
                    effects[key] = value
                end
            end
        end
    end
    
    return effects
end

return EquipmentSlot
