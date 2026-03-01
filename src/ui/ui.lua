local UI = {}

local weaponSlotSprites = {}
local hoveredSlot = nil
local hoveredSlotInfo = nil

function UI:loadWeaponSprites()
    local spriteFiles = {
        sword = "assets/images/weapons/sword.png",
        boomerang = "assets/images/weapons/boomerang.png"
    }
    
    for name, path in pairs(spriteFiles) do
        local success, image = pcall(love.graphics.newImage, path)
        if success then
            weaponSlotSprites[name] = image
        end
    end
end

UI:loadWeaponSprites()

local menuButtons = {"Start Game", "Settings", "Item List", "Exit Game"}
local selectedMenuIndex = 1
local hoveredMenuIndex = 0

local pauseButtons = {"Resume", "Shop", "Settings", "Main Menu"}
local selectedPauseIndex = 1
local hoveredPauseIndex = 0

local itemListTabs = {"Enemies", "Weapons", "Items"}
local selectedTab = 1
local scrollOffset = 0

local enemyData = {
    {name = "Zombie", desc = "Basic enemy", stats = "HP: 20, Speed: 50, Damage: 10"},
    {name = "Bat", desc = "Fast enemy", stats = "HP: 10, Speed: 150, Damage: 5"},
    {name = "Gargoyle", desc = "Tank enemy", stats = "HP: 100, Speed: 30, Damage: 25"},
    {name = "Ghost", desc = "Phasing enemy", stats = "HP: 15, Speed: 120, Damage: 8"},
    {name = "Slime", desc = "Splits on death", stats = "HP: 30, Speed: 40, Damage: 8"},
    {name = "Mage", desc = "Ranged attacker", stats = "HP: 25, Speed: 60, Damage: 15"},
    {name = "Skeleton", desc = "High damage", stats = "HP: 35, Speed: 70, Damage: 18"},
    {name = "Spider", desc = "Web crawler", stats = "HP: 20, Speed: 100, Damage: 12"},
    {name = "Wraith", desc = "Invisible stalker", stats = "HP: 40, Speed: 80, Damage: 20"},
    {name = "Zombie King (Boss)", desc = "Summons zombies", stats = "HP: 500, Speed: 40, Damage: 30"},
    {name = "Bat Queen (Boss)", desc = "Summons bats", stats = "HP: 400, Speed: 100, Damage: 20"},
    {name = "Stone Golem (Boss)", desc = "Earthquake attack", stats = "HP: 800, Speed: 25, Damage: 40"},
    {name = "Shadow Lord (Boss)", desc = "Creates clones", stats = "HP: 600, Speed: 60, Damage: 35"},
    {name = "Dragon (Boss)", desc = "Fire breath", stats = "HP: 1000, Speed: 50, Damage: 50"}
}

local weaponData = {
    {name = "Sword", desc = "Melee weapon", stats = "Damage: 20, Cooldown: 1s, Range: 100"},
    {name = "Bow", desc = "Ranged weapon", stats = "Damage: 15, Cooldown: 0.8s, Range: 500"},
    {name = "Bomb", desc = "Area weapon", stats = "Damage: 30, Cooldown: 2s, Range: 150"},
    {name = "Boomerang", desc = "Returning weapon", stats = "Damage: 25, Cooldown: 1.5s, Range: 400"},
    {name = "Poison Cloud", desc = "DoT weapon", stats = "Damage: 10/s, Cooldown: 3s, Range: 50"},
    {name = "Laser", desc = "Piercing weapon", stats = "Damage: 40, Cooldown: 2s, Range: 2000"}
}

local itemData = {
    {name = "Sharp Blade", desc = "All weapon damage +15%", type = "Weapon", rarity = "Common"},
    {name = "Swift Gloves", desc = "All weapon cooldown -10%", type = "Weapon", rarity = "Common"},
    {name = "Health Amulet", desc = "Max health +30", type = "Armor", rarity = "Common"},
    {name = "EXP Badge", desc = "Experience gained +25%", type = "Accessory", rarity = "Common"},
    {name = "Battle Axe", desc = "All weapon damage +25%", type = "Weapon", rarity = "Rare"},
    {name = "Swift Boots", desc = "Movement speed +20%", type = "Accessory", rarity = "Rare"},
    {name = "Iron Armor", desc = "Max health +50", type = "Armor", rarity = "Rare"},
    {name = "Lucky Coin", desc = "EXP gain +50%", type = "Accessory", rarity = "Rare"},
    {name = "Dragon Blade", desc = "All weapon damage +40%", type = "Weapon", rarity = "Epic"},
    {name = "Phoenix Heart", desc = "Max health +100", type = "Armor", rarity = "Epic"},
    {name = "Time Crystal", desc = "All cooldowns -20%", type = "Accessory", rarity = "Epic"},
    {name = "Shield Generator", desc = "Shield every 30s", type = "Armor", rarity = "Epic"}
}

local settingsOptions = nil
local selectedSettingIndex = 1

local function initSettingsOptions()
    if not settingsOptions then
        local Config = require("src.core.config")
        settingsOptions = {
            {name = "Game Speed", min = 0.5, max = 2.0, step = 0.1, getValue = function() return Config:getGameSpeed() end, setValue = function(v) Config:setGameSpeed(v) end},
            {name = "EXP Multiplier", min = 0.5, max = 5.0, step = 0.5, getValue = function() return Config:getExpMultiplier() end, setValue = function(v) Config:setExpMultiplier(v) end}
        }
    end
end

local function formatTime(seconds)
    local minutes = math.floor(seconds / 60)
    local secs = math.floor(seconds % 60)
    return string.format("%d:%02d", minutes, secs)
end

function UI:drawGameUI(player, experience, waveNumber, gameTime, gold)
    love.graphics.setColor(0, 0, 0, 0.7)
    love.graphics.rectangle("fill", 10, 10, 250, 100)
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Level: " .. experience.level, 20, 15)
    
    love.graphics.setColor(0, 0, 0)
    love.graphics.rectangle("fill", 20, 35, 200, 15)
    love.graphics.setColor(0, 1, 1)
    love.graphics.rectangle("fill", 20, 35, 200 * (experience.experience / experience.experienceToNext), 15)
    
    love.graphics.setColor(0, 0, 0)
    love.graphics.rectangle("fill", 20, 55, 200, 15)
    love.graphics.setColor(1, 0, 0)
    love.graphics.rectangle("fill", 20, 55, 200 * (player.health / player.maxHealth), 15)
    
    if gold then
        love.graphics.setColor(1, 1, 0)
        love.graphics.print("Gold: " .. math.floor(gold), 20, 80)
    end
    
    love.graphics.setColor(0, 0, 0, 0.7)
    love.graphics.rectangle("fill", love.graphics.getWidth() - 160, 10, 150, 50)
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Wave: " .. waveNumber, love.graphics.getWidth() - 150, 15)
    love.graphics.print("Time: " .. formatTime(gameTime), love.graphics.getWidth() - 150, 35)
    
    self:drawEquipmentSlots(player)
end

function UI:drawEquipmentSlots(player)
    local slotSize = 40
    local padding = 5
    local columnGap = 10
    local startX = love.graphics.getWidth() - slotSize * 2 - columnGap - 20
    local startY = 80
    
    hoveredSlot = nil
    hoveredSlotInfo = nil
    
    local mx, my = love.mouse.getPosition()
    
    for i = 1, 5 do
        local y = startY + (i - 1) * (slotSize + padding)
        local weaponX = startX
        local itemX = startX + slotSize + columnGap
        
        local weapon = player.weapons and player.weapons[i]
        local item = player.equipmentSlot.itemSlots[i]
        local itemUnlocked = player.equipmentSlot.unlockedSlots.item[i]
        
        local weaponSlotUnlocked = i <= 2 or player.equipmentSlot.unlockedSlots.weapon[i]
        
        if weapon then
            self:drawWeaponSlot(weaponX, y, slotSize, weapon, mx, my)
        elseif weaponSlotUnlocked then
            love.graphics.setColor(0.2, 0.2, 0.25)
            love.graphics.rectangle("fill", weaponX, y, slotSize, slotSize)
            love.graphics.setColor(0.4, 0.4, 0.45)
            love.graphics.rectangle("line", weaponX, y, slotSize, slotSize)
        else
            love.graphics.setColor(0.15, 0.15, 0.15)
            love.graphics.rectangle("fill", weaponX, y, slotSize, slotSize)
        end
        
        if itemUnlocked then
            if item then
                self:drawItemSlotIcon(itemX, y, slotSize, item, mx, my)
            else
                love.graphics.setColor(0.2, 0.2, 0.25)
                love.graphics.rectangle("fill", itemX, y, slotSize, slotSize)
                love.graphics.setColor(0.4, 0.4, 0.45)
                love.graphics.rectangle("line", itemX, y, slotSize, slotSize)
            end
        else
            love.graphics.setColor(0.15, 0.15, 0.15)
            love.graphics.rectangle("fill", itemX, y, slotSize, slotSize)
        end
    end
    
    if hoveredSlotInfo then
        self:drawSlotTooltip(mx, my, hoveredSlotInfo)
    end
end

function UI:drawWeaponSlot(x, y, size, weapon, mx, my)
    local sprite = weaponSlotSprites[weapon.name]
    
    love.graphics.setColor(0.25, 0.25, 0.3)
    love.graphics.rectangle("fill", x, y, size, size)
    love.graphics.setColor(0.6, 0.6, 0.65)
    love.graphics.rectangle("line", x, y, size, size)
    
    if sprite then
        local imgWidth = sprite:getWidth()
        local imgHeight = sprite:getHeight()
        local scale = (size - 8) / math.max(imgWidth, imgHeight)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.draw(
            sprite,
            x + (size - imgWidth * scale) / 2,
            y + (size - imgHeight * scale) / 2,
            0,
            scale,
            scale
        )
    else
        love.graphics.setColor(0.8, 0.8, 0.8)
        local cx, cy = x + size / 2, y + size / 2
        local triSize = size * 0.35
        love.graphics.polygon("fill", 
            cx, cy - triSize,
            cx - triSize, cy + triSize,
            cx + triSize, cy + triSize
        )
    end
    
    if weapon.level then
        love.graphics.setColor(1, 1, 0)
        love.graphics.print(weapon.level, x + size - 12, y + size - 14)
    end
    
    if mx >= x and mx <= x + size and my >= y and my <= y + size then
        hoveredSlot = "weapon"
        hoveredSlotInfo = {
            name = weapon.name,
            level = weapon.level,
            damage = weapon.damage,
            cooldown = weapon.cooldown,
            range = weapon.range
        }
    end
end

function UI:drawItemSlotIcon(x, y, size, item, mx, my)
    local borderColor = {0.5, 0.5, 0.5}
    if item.rarity == "rare" then
        borderColor = {0, 0.6, 1}
    elseif item.rarity == "epic" then
        borderColor = {0.7, 0.2, 0.8}
    end
    
    love.graphics.setColor(0.2, 0.2, 0.25)
    love.graphics.rectangle("fill", x, y, size, size)
    love.graphics.setColor(borderColor)
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line", x, y, size, size)
    love.graphics.setLineWidth(1)
    
    love.graphics.setColor(0.7, 0.7, 0.7)
    local innerSize = size * 0.5
    local innerX = x + (size - innerSize) / 2
    local innerY = y + (size - innerSize) / 2
    love.graphics.rectangle("fill", innerX, innerY, innerSize, innerSize)
    
    if item.level then
        love.graphics.setColor(1, 1, 0)
        love.graphics.print(item.level, x + size - 12, y + size - 14)
    end
    
    if mx >= x and mx <= x + size and my >= y and my <= y + size then
        hoveredSlot = "item"
        hoveredSlotInfo = {
            name = item.name,
            level = item.level,
            description = item.description or "",
            rarity = item.rarity
        }
    end
end

function UI:drawSlotTooltip(mx, my, info)
    local tooltipWidth = 150
    local tooltipHeight = 80
    local tx = mx - tooltipWidth - 10
    local ty = my + 10
    
    if tx < 0 then tx = mx + 10 end
    if ty + tooltipHeight > love.graphics.getHeight() then
        ty = love.graphics.getHeight() - tooltipHeight - 10
    end
    
    love.graphics.setColor(0.1, 0.1, 0.15, 0.95)
    love.graphics.rectangle("fill", tx, ty, tooltipWidth, tooltipHeight)
    love.graphics.setColor(0.6, 0.6, 0.65)
    love.graphics.rectangle("line", tx, ty, tooltipWidth, tooltipHeight)
    
    love.graphics.setColor(1, 1, 1)
    local name = string.upper(string.sub(info.name, 1, 1)) .. string.sub(info.name, 2)
    love.graphics.print(name, tx + 8, ty + 8)
    
    if info.level then
        love.graphics.setColor(1, 1, 0)
        love.graphics.print("Lv." .. info.level, tx + 8, ty + 28)
    end
    
    if info.damage then
        love.graphics.setColor(0.8, 0.8, 0.8)
        love.graphics.print("DMG: " .. math.floor(info.damage), tx + 8, ty + 45)
        love.graphics.print("CD: " .. string.format("%.1f", info.cooldown) .. "s", tx + 8, ty + 60)
    elseif info.description then
        love.graphics.setColor(0.7, 0.7, 0.7)
        love.graphics.print(info.description, tx + 8, ty + 45)
    end
end

function UI:drawEquipmentSlot(x, y, size, item)
    local borderColor = {0.5, 0.5, 0.5}
    if item.rarity == "rare" then
        borderColor = {0, 0.5, 1}
    elseif item.rarity == "epic" then
        borderColor = {0.5, 0, 0.5}
    end
    
    love.graphics.setColor(0.2, 0.2, 0.2)
    love.graphics.rectangle("fill", x, y, size, size)
    love.graphics.setColor(borderColor)
    love.graphics.rectangle("line", x, y, size, size)
    
    love.graphics.setColor(1, 1, 1)
    local firstChar = string.sub(item.name, 1, 1)
    love.graphics.print(firstChar, x + 12, y + 5)
    
    if item.level then
        love.graphics.setColor(1, 1, 0)
        love.graphics.print(item.level, x + size - 12, y + size - 15)
    end
end

function UI:drawMenuScreen(highScore)
    love.graphics.setColor(0, 0, 0)
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("SURVIVORS LIKE", love.graphics.getWidth() / 2 - 70, 150)
    
    if highScore and highScore > 0 then
        love.graphics.print("High Score: " .. highScore, love.graphics.getWidth() / 2 - 50, 190)
    end
    
    for i, button in ipairs(menuButtons) do
        local x = love.graphics.getWidth() / 2 - 100
        local y = 250 + i * 60
        
        local isHovered = (i == hoveredMenuIndex)
        local isSelected = (i == selectedMenuIndex)
        
        if isHovered or isSelected then
            love.graphics.setColor(0, 0, 0.5)
            love.graphics.rectangle("fill", x, y, 200, 40)
            love.graphics.setColor(1, 1, 0)
        else
            love.graphics.setColor(0.3, 0.3, 0.3)
            love.graphics.rectangle("fill", x, y, 200, 40)
            love.graphics.setColor(1, 1, 1)
        end
        
        love.graphics.rectangle("line", x, y, 200, 40)
        love.graphics.print(button, x + 100 - string.len(button) * 4, y + 12)
    end
end

function UI:handleMenuInput(key)
    if key == "up" then
        selectedMenuIndex = selectedMenuIndex - 1
        if selectedMenuIndex < 1 then
            selectedMenuIndex = #menuButtons
        end
    elseif key == "down" then
        selectedMenuIndex = selectedMenuIndex + 1
        if selectedMenuIndex > #menuButtons then
            selectedMenuIndex = 1
        end
    elseif key == "return" or key == "space" then
        return menuButtons[selectedMenuIndex]
    end
    return nil
end

function UI:updateMenuHover(x, y)
    hoveredMenuIndex = 0
    for i, button in ipairs(menuButtons) do
        local bx = love.graphics.getWidth() / 2 - 100
        local by = 250 + i * 60
        
        if x >= bx and x <= bx + 200 and y >= by and y <= by + 40 then
            hoveredMenuIndex = i
            selectedMenuIndex = i
            break
        end
    end
end

function UI:getMenuButtonAt(x, y)
    for i, button in ipairs(menuButtons) do
        local bx = love.graphics.getWidth() / 2 - 100
        local by = 250 + i * 60
        
        if x >= bx and x <= bx + 200 and y >= by and y <= by + 40 then
            return button
        end
    end
    return nil
end

function UI:drawSettingsScreen()
    initSettingsOptions()
    
    love.graphics.setColor(0, 0, 0)
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("SETTINGS", love.graphics.getWidth() / 2 - 40, 100)
    
    for i, option in ipairs(settingsOptions) do
        local y = 200 + i * 100
        local value = option.getValue()
        
        if i == selectedSettingIndex then
            love.graphics.setColor(1, 1, 0)
        else
            love.graphics.setColor(1, 1, 1)
        end
        love.graphics.print(option.name .. ": " .. string.format("%.1f", value) .. "x", love.graphics.getWidth() / 2 - 150, y)
        
        love.graphics.setColor(0.3, 0.3, 0.3)
        love.graphics.rectangle("fill", love.graphics.getWidth() / 2 - 150, y + 30, 300, 20)
        
        local fillWidth = ((value - option.min) / (option.max - option.min)) * 300
        love.graphics.setColor(0, 0.5, 1)
        love.graphics.rectangle("fill", love.graphics.getWidth() / 2 - 150, y + 30, fillWidth, 20)
        
        love.graphics.setColor(1, 1, 1)
        local sliderX = love.graphics.getWidth() / 2 - 150 + fillWidth
        love.graphics.rectangle("fill", sliderX - 5, y + 25, 10, 30)
    end
    
    local backY = love.graphics.getHeight() - 100
    love.graphics.setColor(0.3, 0.3, 0.3)
    love.graphics.rectangle("fill", love.graphics.getWidth() / 2 - 50, backY, 100, 40)
    love.graphics.setColor(1, 1, 1)
    love.graphics.rectangle("line", love.graphics.getWidth() / 2 - 50, backY, 100, 40)
    love.graphics.print("Back", love.graphics.getWidth() / 2 - 20, backY + 12)
end

function UI:handleSettingsInput(key)
    initSettingsOptions()
    
    if key == "up" then
        selectedSettingIndex = selectedSettingIndex - 1
        if selectedSettingIndex < 1 then
            selectedSettingIndex = #settingsOptions
        end
    elseif key == "down" then
        selectedSettingIndex = selectedSettingIndex + 1
        if selectedSettingIndex > #settingsOptions then
            selectedSettingIndex = 1
        end
    elseif key == "left" then
        local option = settingsOptions[selectedSettingIndex]
        local newValue = option.getValue() - option.step
        option.setValue(math.max(option.min, newValue))
    elseif key == "right" then
        local option = settingsOptions[selectedSettingIndex]
        local newValue = option.getValue() + option.step
        option.setValue(math.min(option.max, newValue))
    end
end

function UI:isBackButtonClicked(x, y)
    local backY = love.graphics.getHeight() - 100
    return x >= love.graphics.getWidth() / 2 - 50 and x <= love.graphics.getWidth() / 2 + 50 and
           y >= backY and y <= backY + 40
end

function UI:handleSettingsSliderClick(x, y)
    initSettingsOptions()
    
    for i, option in ipairs(settingsOptions) do
        local sliderY = 200 + i * 100 + 30
        local sliderX = love.graphics.getWidth() / 2 - 150
        
        if x >= sliderX and x <= sliderX + 300 and y >= sliderY and y <= sliderY + 20 then
            local ratio = (x - sliderX) / 300
            local newValue = option.min + ratio * (option.max - option.min)
            newValue = math.floor(newValue / option.step + 0.5) * option.step
            option.setValue(math.max(option.min, math.min(option.max, newValue)))
            selectedSettingIndex = i
            return true
        end
    end
    return false
end

function UI:drawItemListScreen()
    love.graphics.setColor(0, 0, 0)
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("ITEM LIST", love.graphics.getWidth() / 2 - 40, 50)
    
    for i, tab in ipairs(itemListTabs) do
        local x = love.graphics.getWidth() / 2 - 150 + (i - 1) * 100
        local y = 100
        
        if i == selectedTab then
            love.graphics.setColor(0, 0.5, 1)
        else
            love.graphics.setColor(0.3, 0.3, 0.3)
        end
        love.graphics.rectangle("fill", x, y, 100, 30)
        love.graphics.setColor(1, 1, 1)
        love.graphics.rectangle("line", x, y, 100, 30)
        love.graphics.print(tab, x + 50 - string.len(tab) * 4, y + 8)
    end
    
    local data = {}
    if selectedTab == 1 then data = enemyData
    elseif selectedTab == 2 then data = weaponData
    else data = itemData end
    
    for i, item in ipairs(data) do
        local y = 150 + (i - 1) * 90 - scrollOffset
        if y > 100 and y < love.graphics.getHeight() - 100 then
            love.graphics.setColor(0.2, 0.2, 0.3)
            love.graphics.rectangle("fill", love.graphics.getWidth() / 2 - 200, y, 400, 80)
            love.graphics.setColor(1, 1, 1)
            love.graphics.rectangle("line", love.graphics.getWidth() / 2 - 200, y, 400, 80)
            
            love.graphics.print(item.name, love.graphics.getWidth() / 2 - 190, y + 10)
            love.graphics.print(item.desc, love.graphics.getWidth() / 2 - 190, y + 30)
            love.graphics.print(item.stats or (item.type .. " - " .. item.rarity), love.graphics.getWidth() / 2 - 190, y + 50)
        end
    end
    
    local backY = love.graphics.getHeight() - 50
    love.graphics.setColor(0.3, 0.3, 0.3)
    love.graphics.rectangle("fill", love.graphics.getWidth() / 2 - 50, backY, 100, 40)
    love.graphics.setColor(1, 1, 1)
    love.graphics.rectangle("line", love.graphics.getWidth() / 2 - 50, backY, 100, 40)
    love.graphics.print("Back", love.graphics.getWidth() / 2 - 20, backY + 12)
end

function UI:handleItemListInput(key)
    if key == "left" then
        selectedTab = selectedTab - 1
        if selectedTab < 1 then selectedTab = #itemListTabs end
        scrollOffset = 0
    elseif key == "right" then
        selectedTab = selectedTab + 1
        if selectedTab > #itemListTabs then selectedTab = 1 end
        scrollOffset = 0
    end
end

function UI:handleItemListClick(x, y)
    for i, tab in ipairs(itemListTabs) do
        local tabX = love.graphics.getWidth() / 2 - 150 + (i - 1) * 100
        local tabY = 100
        
        if x >= tabX and x <= tabX + 100 and y >= tabY and y <= tabY + 30 then
            selectedTab = i
            scrollOffset = 0
            return true
        end
    end
    return false
end

function UI:drawPauseScreen(player)
    love.graphics.setColor(0, 0, 0, 0.5)
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
    
    love.graphics.setColor(0.2, 0.2, 0.2)
    love.graphics.rectangle("fill", love.graphics.getWidth() / 2 - 150, 200, 300, 250)
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("PAUSED", love.graphics.getWidth() / 2 - 30, 220)
    
    for i, button in ipairs(pauseButtons) do
        local y = 280 + i * 50
        
        local isHovered = (i == hoveredPauseIndex)
        local isSelected = (i == selectedPauseIndex)
        
        if isHovered or isSelected then
            love.graphics.setColor(0, 0, 0.5)
            love.graphics.rectangle("fill", love.graphics.getWidth() / 2 - 100, y, 200, 40)
            love.graphics.setColor(1, 1, 0)
        else
            love.graphics.setColor(0.3, 0.3, 0.3)
            love.graphics.rectangle("fill", love.graphics.getWidth() / 2 - 100, y, 200, 40)
            love.graphics.setColor(1, 1, 1)
        end
        
        love.graphics.rectangle("line", love.graphics.getWidth() / 2 - 100, y, 200, 40)
        love.graphics.print(button, love.graphics.getWidth() / 2 - string.len(button) * 4, y + 12)
    end
end

function UI:handlePauseInput(key)
    if key == "up" then
        selectedPauseIndex = selectedPauseIndex - 1
        if selectedPauseIndex < 1 then selectedPauseIndex = #pauseButtons end
    elseif key == "down" then
        selectedPauseIndex = selectedPauseIndex + 1
        if selectedPauseIndex > #pauseButtons then selectedPauseIndex = 1 end
    elseif key == "return" or key == "space" then
        return pauseButtons[selectedPauseIndex]
    end
    return nil
end

function UI:updatePauseHover(x, y)
    hoveredPauseIndex = 0
    for i, button in ipairs(pauseButtons) do
        local by = 280 + i * 50
        
        if x >= love.graphics.getWidth() / 2 - 100 and x <= love.graphics.getWidth() / 2 + 100 and
           y >= by and y <= by + 40 then
            hoveredPauseIndex = i
            selectedPauseIndex = i
            break
        end
    end
end

function UI:getPauseButtonAt(x, y)
    for i, button in ipairs(pauseButtons) do
        local by = 280 + i * 50
        
        if x >= love.graphics.getWidth() / 2 - 100 and x <= love.graphics.getWidth() / 2 + 100 and
           y >= by and y <= by + 40 then
            return button
        end
    end
    return nil
end

function UI:drawGameOver(score, time, kills, highScore, gold)
    love.graphics.setColor(0, 0, 0, 0.9)
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
    
    love.graphics.setColor(1, 0, 0)
    love.graphics.print("GAME OVER", love.graphics.getWidth() / 2 - 50, 200)
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Time: " .. formatTime(time), love.graphics.getWidth() / 2 - 30, 300)
    love.graphics.print("Kills: " .. kills, love.graphics.getWidth() / 2 - 30, 350)
    love.graphics.print("Score: " .. score, love.graphics.getWidth() / 2 - 30, 400)
    if gold then
        love.graphics.setColor(1, 1, 0)
        love.graphics.print("Gold: " .. math.floor(gold), love.graphics.getWidth() / 2 - 30, 430)
    end
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("High Score: " .. highScore, love.graphics.getWidth() / 2 - 50, 460)
    
    love.graphics.print("Press SPACE to restart", love.graphics.getWidth() / 2 - 90, 550)
end

function UI:drawVictory(score, time, kills, highScore, gold)
    love.graphics.setColor(0, 0, 0, 0.9)
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
    
    love.graphics.setColor(0, 1, 0)
    love.graphics.print("VICTORY!", love.graphics.getWidth() / 2 - 40, 150)
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("You have conquered all 60 waves!", love.graphics.getWidth() / 2 - 100, 200)
    
    love.graphics.print("Time: " .. formatTime(time), love.graphics.getWidth() / 2 - 30, 280)
    love.graphics.print("Kills: " .. kills, love.graphics.getWidth() / 2 - 30, 320)
    love.graphics.print("Score: " .. score, love.graphics.getWidth() / 2 - 30, 360)
    if gold then
        love.graphics.setColor(1, 1, 0)
        love.graphics.print("Gold: " .. math.floor(gold), love.graphics.getWidth() / 2 - 30, 400)
    end
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("High Score: " .. highScore, love.graphics.getWidth() / 2 - 50, 440)
    
    love.graphics.print("Press SPACE to return to menu", love.graphics.getWidth() / 2 - 100, 550)
end

local Shop = nil
local shopCategories = {"Attributes", "Weapons", "Items", "Consumables"}
local selectedShopCategory = 1
local selectedShopItem = 1
local shopScrollOffset = 0
local shopMessage = ""
local shopMessageTimer = 0

local function initShop()
    if not Shop then
        Shop = require("src.systems.shop")
    end
end

function UI:drawShopScreen(player, gold)
    initShop()
    
    love.graphics.setColor(0, 0, 0, 0.95)
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
    
    love.graphics.setColor(1, 1, 0)
    love.graphics.print("SHOP", love.graphics.getWidth() / 2 - 25, 30)
    love.graphics.setColor(1, 1, 0)
    love.graphics.print("Gold: " .. math.floor(gold), love.graphics.getWidth() / 2 - 30, 55)
    
    for i, category in ipairs(shopCategories) do
        local x = 50 + (i - 1) * 120
        local y = 90
        
        if i == selectedShopCategory then
            love.graphics.setColor(0, 0.5, 1)
        else
            love.graphics.setColor(0.3, 0.3, 0.3)
        end
        love.graphics.rectangle("fill", x, y, 110, 30)
        love.graphics.setColor(1, 1, 1)
        love.graphics.rectangle("line", x, y, 110, 30)
        love.graphics.print(category, x + 55 - string.len(category) * 4, y + 8)
    end
    
    local items = Shop:getItemsByCategory(shopCategories[selectedShopCategory])
    local startY = 140
    local itemHeight = 60
    
    for i, item in ipairs(items) do
        local y = startY + (i - 1) * itemHeight - shopScrollOffset
        
        if y >= 130 and y < love.graphics.getHeight() - 100 then
            local canAfford = gold >= item.cost
            
            if i == selectedShopItem then
                love.graphics.setColor(0, 0.3, 0.5)
            elseif canAfford then
                love.graphics.setColor(0.2, 0.2, 0.3)
            else
                love.graphics.setColor(0.15, 0.15, 0.15)
            end
            love.graphics.rectangle("fill", 50, y, love.graphics.getWidth() - 100, itemHeight - 5)
            
            love.graphics.setColor(canAfford and {1, 1, 1} or {0.5, 0.5, 0.5})
            love.graphics.rectangle("line", 50, y, love.graphics.getWidth() - 100, itemHeight - 5)
            
            self:drawShopItemIcon(60, y + 10, 40, item, canAfford)
            
            love.graphics.print(item.name, 110, y + 5)
            love.graphics.print(item.desc, 110, y + 25)
            
            love.graphics.setColor(canAfford and {1, 1, 0} or {0.5, 0.5, 0})
            love.graphics.print(item.cost .. " G", love.graphics.getWidth() - 100, y + 20)
        end
    end
    
    if shopMessageTimer > 0 then
        love.graphics.setColor(1, 0.5, 0)
        love.graphics.print(shopMessage, love.graphics.getWidth() / 2 - string.len(shopMessage) * 4, love.graphics.getHeight() - 80)
    end
    
    local backY = love.graphics.getHeight() - 50
    love.graphics.setColor(0.3, 0.3, 0.3)
    love.graphics.rectangle("fill", love.graphics.getWidth() / 2 - 50, backY, 100, 40)
    love.graphics.setColor(1, 1, 1)
    love.graphics.rectangle("line", love.graphics.getWidth() / 2 - 50, backY, 100, 40)
    love.graphics.print("Back", love.graphics.getWidth() / 2 - 20, backY + 12)
end

function UI:drawShopItemIcon(x, y, size, item, canAfford)
    local alpha = canAfford and 1 or 0.5
    local cx, cy = x + size / 2, y + size / 2
    
    if item.type == "weapon" then
        local sprite = weaponSlotSprites[string.lower(item.name)]
        if sprite then
            local imgWidth = sprite:getWidth()
            local imgHeight = sprite:getHeight()
            local scale = (size - 4) / math.max(imgWidth, imgHeight)
            love.graphics.setColor(1, 1, 1, alpha)
            love.graphics.draw(
                sprite,
                x + (size - imgWidth * scale) / 2,
                y + (size - imgHeight * scale) / 2,
                0,
                scale,
                scale
            )
        else
            love.graphics.setColor(0.7, 0.7, 0.7, alpha)
            local triSize = size * 0.4
            love.graphics.polygon("fill", 
                cx, cy - triSize,
                cx - triSize, cy + triSize,
                cx + triSize, cy + triSize
            )
        end
    elseif item.type == "item" then
        local borderColor = {0.5, 0.5, 0.5}
        if item.itemData and item.itemData.rarity == "rare" then
            borderColor = {0, 0.6, 1}
        elseif item.itemData and item.itemData.rarity == "epic" then
            borderColor = {0.7, 0.2, 0.8}
        end
        
        love.graphics.setColor(0.3, 0.3, 0.35, alpha)
        love.graphics.rectangle("fill", x + 5, y + 5, size - 10, size - 10)
        love.graphics.setColor(borderColor[1], borderColor[2], borderColor[3], alpha)
        love.graphics.rectangle("line", x + 5, y + 5, size - 10, size - 10)
    elseif item.type == "attribute" then
        love.graphics.setColor(0.5, 0.8, 0.5, alpha)
        love.graphics.circle("fill", cx, cy, size * 0.4)
        love.graphics.setColor(0.3, 0.5, 0.3, alpha)
        love.graphics.circle("line", cx, cy, size * 0.4)
    elseif item.type == "consumable" then
        love.graphics.setColor(0.8, 0.6, 0.3, alpha)
        local halfSize = size * 0.35
        love.graphics.polygon("fill",
            cx, cy - halfSize,
            cx + halfSize, cy,
            cx, cy + halfSize,
            cx - halfSize, cy
        )
        love.graphics.setColor(0.5, 0.4, 0.2, alpha)
        love.graphics.polygon("line",
            cx, cy - halfSize,
            cx + halfSize, cy,
            cx, cy + halfSize,
            cx - halfSize, cy
        )
    end
end

function UI:handleShopInput(key, player, gold)
    initShop()
    
    local items = Shop:getItemsByCategory(shopCategories[selectedShopCategory])
    
    if key == "left" then
        selectedShopCategory = selectedShopCategory - 1
        if selectedShopCategory < 1 then selectedShopCategory = #shopCategories end
        selectedShopItem = 1
        shopScrollOffset = 0
    elseif key == "right" then
        selectedShopCategory = selectedShopCategory + 1
        if selectedShopCategory > #shopCategories then selectedShopCategory = 1 end
        selectedShopItem = 1
        shopScrollOffset = 0
    elseif key == "up" then
        selectedShopItem = selectedShopItem - 1
        if selectedShopItem < 1 then selectedShopItem = #items end
    elseif key == "down" then
        selectedShopItem = selectedShopItem + 1
        if selectedShopItem > #items then selectedShopItem = 1 end
    elseif key == "return" or key == "space" then
        if items[selectedShopItem] then
            local success, result = Shop:purchase(player, items[selectedShopItem], gold)
            if success then
                shopMessage = "Purchased " .. items[selectedShopItem].name .. "!"
                shopMessageTimer = 2
                return true, result
            else
                shopMessage = result
                shopMessageTimer = 2
            end
        end
    end
    
    return false, 0
end

function UI:updateShopMessage(dt)
    if shopMessageTimer > 0 then
        shopMessageTimer = shopMessageTimer - dt
    end
end

function UI:handleShopClick(x, y, player, gold)
    initShop()
    
    for i, category in ipairs(shopCategories) do
        local catX = 50 + (i - 1) * 120
        local catY = 90
        
        if x >= catX and x <= catX + 110 and y >= catY and y <= catY + 30 then
            selectedShopCategory = i
            selectedShopItem = 1
            shopScrollOffset = 0
            return false, 0
        end
    end
    
    local items = Shop:getItemsByCategory(shopCategories[selectedShopCategory])
    local startY = 140
    local itemHeight = 60
    
    for i, item in ipairs(items) do
        local itemY = startY + (i - 1) * itemHeight - shopScrollOffset
        
        if y >= itemY and y <= itemY + itemHeight - 5 then
            selectedShopItem = i
            if x >= 50 and x <= love.graphics.getWidth() - 50 then
                local success, result = Shop:purchase(player, item, gold)
                if success then
                    shopMessage = "Purchased " .. item.name .. "!"
                    shopMessageTimer = 2
                    return true, result
                else
                    shopMessage = result
                    shopMessageTimer = 2
                end
            end
            break
        end
    end
    
    return false, 0
end

function UI:isShopBackClicked(x, y)
    local backY = love.graphics.getHeight() - 50
    return x >= love.graphics.getWidth() / 2 - 50 and x <= love.graphics.getWidth() / 2 + 50 and
           y >= backY and y <= backY + 40
end

return UI
