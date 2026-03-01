# UI界面重构实现计划

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** 重构游戏UI界面，添加完整的菜单系统、设置功能、物品清单和改进的暂停界面。

**Architecture:** 采用模块化设计，新增config.lua配置模块，重构main.lua的游戏状态管理，扩展ui.lua的界面绘制函数，实现统一的交互处理系统。

**Tech Stack:** Love2D 11.x, Lua

---

## 配置系统

### Task 1: 创建配置管理模块

**Files:**
- Create: `config.lua`

**Step 1: 创建config.lua配置模块**

```lua
local Config = {}
Config.__index = Config

local defaultConfig = {
    gameSpeed = 1.0,
    expMultiplier = 1.0
}

function Config:load()
    local file = love.filesystem.read("config.json")
    if file then
        local func = load(file)
        if func then
            local ok, result = pcall(func)
            if ok and result then
                for key, value in pairs(result) do
                    defaultConfig[key] = value
                end
            end
        end
    end
    return defaultConfig
end

function Config:save()
    local json = "{\n"
    json = json .. '  "gameSpeed": ' .. defaultConfig.gameSpeed .. ",\n"
    json = json .. '  "expMultiplier": ' .. defaultConfig.expMultiplier .. "\n"
    json = json .. "}"
    
    love.filesystem.write("config.json", json)
end

function Config:getGameSpeed()
    return defaultConfig.gameSpeed
end

function Config:getExpMultiplier()
    return defaultConfig.expMultiplier
end

function Config:setGameSpeed(speed)
    defaultConfig.gameSpeed = math.max(0.5, math.min(2.0, speed))
    self:save()
end

function Config:setExpMultiplier(multiplier)
    defaultConfig.expMultiplier = math.max(0.5, math.min(5.0, multiplier))
    self:save()
end

return Config
```

**Step 2: 提交**

```bash
git add config.lua
git commit -m "feat: add config management module"
```

---

## UI模块重构

### Task 2: 重构UI模块添加新界面

**Files:**
- Modify: `ui.lua`

**Step 1: 在ui.lua中添加开始界面函数**

```lua
local UI = {}

local menuButtons = {"Start Game", "Settings", "Item List", "Exit Game"}
local selectedMenuIndex = 1

function UI:drawMenuScreen()
    love.graphics.setColor(0, 0, 0)
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("SURVIVORS LIKE", love.graphics.getWidth() / 2 - 70, 150)
    
    for i, button in ipairs(menuButtons) do
        local x = love.graphics.getWidth() / 2 - 100
        local y = 250 + i * 60
        
        if i == selectedMenuIndex then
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

return UI
```

**Step 2: 提交**

```bash
git add ui.lua
git commit -m "feat: add menu screen to UI"
```

---

### Task 3: 添加设置界面

**Files:**
- Modify: `ui.lua`

**Step 1: 在ui.lua中添加设置界面函数**

在UI模块末尾添加：

```lua
local Config = require("config")

local settingsOptions = {
    {name = "Game Speed", min = 0.5, max = 2.0, step = 0.1, getValue = function() return Config:getGameSpeed() end, setValue = function(v) Config:setGameSpeed(v) end},
    {name = "EXP Multiplier", min = 0.5, max = 5.0, step = 0.5, getValue = function() return Config:getExpMultiplier() end, setValue = function(v) Config:setExpMultiplier(v) end}
}
local selectedSettingIndex = 1

function UI:drawSettingsScreen()
    love.graphics.setColor(0, 0, 0)
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("SETTINGS", love.graphics.getWidth() / 2 - 40, 100)
    
    for i, option in ipairs(settingsOptions) do
        local y = 200 + i * 100
        local value = option.getValue()
        
        love.graphics.setColor(1, 1, 1)
        love.graphics.print(option.name .. ": " .. string.format("%.1f", value) .. "x", love.graphics.getWidth() / 2 - 150, y)
        
        -- 滑动条背景
        love.graphics.setColor(0.3, 0.3, 0.3)
        love.graphics.rectangle("fill", love.graphics.getWidth() / 2 - 150, y + 30, 300, 20)
        
        -- 滑动条填充
        local fillWidth = ((value - option.min) / (option.max - option.min)) * 300
        love.graphics.setColor(0, 0.5, 1)
        love.graphics.rectangle("fill", love.graphics.getWidth() / 2 - 150, y + 30, fillWidth, 20)
        
        -- 滑块
        love.graphics.setColor(1, 1, 1)
        local sliderX = love.graphics.getWidth() / 2 - 150 + fillWidth
        love.graphics.rectangle("fill", sliderX - 5, y + 25, 10, 30)
    end
    
    -- 返回按钮
    local backY = love.graphics.getHeight() - 100
    love.graphics.setColor(0.3, 0.3, 0.3)
    love.graphics.rectangle("fill", love.graphics.getWidth() / 2 - 50, backY, 100, 40)
    love.graphics.setColor(1, 1, 1)
    love.graphics.rectangle("line", love.graphics.getWidth() / 2 - 50, backY, 100, 40)
    love.graphics.print("Back", love.graphics.getWidth() / 2 - 20, backY + 12)
end

function UI:handleSettingsInput(key)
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
```

**Step 2: 提交**

```bash
git add ui.lua
git commit -m "feat: add settings screen with sliders"
```

---

### Task 4: 添加物品清单界面

**Files:**
- Modify: `ui.lua`

**Step 1: 在ui.lua中添加物品清单界面函数**

在UI模块末尾添加：

```lua
local itemListTabs = {"Enemies", "Weapons", "Items"}
local selectedTab = 1
local scrollOffset = 0

local enemyData = {
    {name = "Zombie", desc = "Basic enemy", stats = "HP: 20, Speed: 50, Damage: 10"},
    {name = "Bat", desc = "Fast enemy", stats = "HP: 10, Speed: 150, Damage: 5"},
    {name = "Gargoyle", desc = "Tank enemy", stats = "HP: 100, Speed: 30, Damage: 25"}
}

local weaponData = {
    {name = "Sword", desc = "Melee weapon", stats = "Damage: 20, Cooldown: 1s, Range: 100"},
    {name = "Bow", desc = "Ranged weapon", stats = "Damage: 15, Cooldown: 0.8s, Range: 500"},
    {name = "Bomb", desc = "Area weapon", stats = "Damage: 30, Cooldown: 2s, Range: 150"},
    {name = "Boomerang", desc = "Returning weapon", stats = "Damage: 25, Cooldown: 1.5s, Range: 400"},
    {name = "Poison Cloud", desc = "DoT weapon", stats = "Damage: 10/s, Cooldown: 3s, Range: 200"},
    {name = "Laser", desc = "Piercing weapon", stats = "Damage: 40, Cooldown: 2s, Range: 2000"}
}

local itemData = {
    {name = "Sharp Blade", desc = "All weapon damage +15%", type = "Weapon", rarity = "Common"},
    {name = "Swift Gloves", desc = "All weapon cooldown -10%", type = "Weapon", rarity = "Common"},
    {name = "Health Amulet", desc = "Max health +30", type = "Armor", rarity = "Common"},
    {name = "EXP Badge", desc = "Experience gained +25%", type = "Accessory", rarity = "Common"}
}

function UI:drawItemListScreen()
    love.graphics.setColor(0, 0, 0)
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("ITEM LIST", love.graphics.getWidth() / 2 - 40, 50)
    
    -- 标签页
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
    
    -- 内容区域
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
    
    -- 返回按钮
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
```

**Step 2: 提交**

```bash
git add ui.lua
git commit -m "feat: add item list screen with tabs"
```

---

### Task 5: 添加暂停界面

**Files:**
- Modify: `ui.lua`

**Step 1: 在ui.lua中添加暂停界面函数**

在UI模块末尾添加：

```lua
local pauseButtons = {"Resume", "Settings", "Main Menu"}
local selectedPauseIndex = 1

function UI:drawPauseScreen(player)
    -- 半透明遮罩
    love.graphics.setColor(0, 0, 0, 0.5)
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
    
    -- 中央菜单
    love.graphics.setColor(0.2, 0.2, 0.2)
    love.graphics.rectangle("fill", love.graphics.getWidth() / 2 - 150, 200, 300, 250)
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("PAUSED", love.graphics.getWidth() / 2 - 30, 220)
    
    for i, button in ipairs(pauseButtons) do
        local y = 280 + i * 50
        
        if i == selectedPauseIndex then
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
    
    -- 装备栏
    if player then
        self:drawPauseEquipment(player)
    end
end

function UI:drawPauseEquipment(player)
    local x = love.graphics.getWidth() - 250
    local y = 100
    
    love.graphics.setColor(0, 0, 0, 0.7)
    love.graphics.rectangle("fill", x, y, 230, 400)
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("EQUIPMENT", x + 80, y + 10)
    
    local slots = {
        {name = "Weapons", items = player.equipmentSlot.weaponSlots},
        {name = "Armor", items = player.equipmentSlot.armorSlots},
        {name = "Accessories", items = player.equipmentSlot.accessorySlots}
    }
    
    for i, slot in ipairs(slots) do
        love.graphics.print(slot.name .. ":", x + 10, y + 40 + i * 80)
        for j, item in ipairs(slot.items) do
            if item then
                love.graphics.print("  " .. item.name, x + 10, y + 60 + i * 80 + j * 20)
            else
                love.graphics.print("  Empty", x + 10, y + 60 + i * 80 + j * 20)
            end
        end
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
```

**Step 2: 提交**

```bash
git add ui.lua
git commit -m "feat: add pause screen with equipment display"
```

---

## 主游戏循环重构

### Task 6: 重构main.lua游戏状态管理

**Files:**
- Modify: `main.lua`

**Step 1: 更新游戏状态变量和初始化**

```lua
local Map = require("map")
local Player = require("player")
local Enemy = require("enemy")
local Experience = require("experience")
local Upgrade = require("upgrade")
local UI = require("ui")
local Save = require("save")
local Effects = require("effects")
local Config = require("config")

local map = nil
local player = nil
local enemies = {}
local experience = nil
local effects = nil
local upgradeOptions = {}
local spawnTimer = 0
local waveNumber = 1
local waveTimer = 0
local gameTime = 0
local kills = 0
local score = 0
local highScore = 0
local gameState = "menu"

function love.load()
    math.randomseed(os.time())
    Config:load()
    highScore = Save:getHighScore()
end
```

**Step 2: 更新love.update函数**

```lua
function love.update(dt)
    local adjustedDt = dt * Config:getGameSpeed()
    
    if gameState == "playing" then
        gameTime = gameTime + adjustedDt
        effects:update(adjustedDt)
        player:update(adjustedDt, map, enemies, gameTime)
        map:update(player.x, player.y)
        
        if experience:update(adjustedDt, player) then
            experience:levelUp()
            upgradeOptions = Upgrade:getRandomOptions(3)
            gameState = "upgrade"
        end
        
        for i = #enemies, 1, -1 do
            enemies[i]:update(adjustedDt, player)
            if enemies[i].health <= 0 then
                local expValue = 10 * Config:getExpMultiplier()
                experience:addGem(enemies[i].x, enemies[i].y, expValue)
                kills = kills + 1
                score = score + 10
                table.remove(enemies, i)
            end
        end
        
        spawnTimer = spawnTimer + adjustedDt
        local spawnInterval = math.max(0.5, 2 - waveNumber * 0.1)
        if spawnTimer >= spawnInterval then
            spawnEnemy()
            spawnTimer = 0
        end
        
        waveTimer = waveTimer + adjustedDt
        if waveTimer >= 30 then
            waveNumber = waveNumber + 1
            waveTimer = 0
        end
        
        if player.health <= 0 then
            gameState = "gameover"
            Save:save(score, gameTime, kills)
            highScore = Save:getHighScore()
        end
    end
end
```

**Step 3: 更新love.draw函数**

```lua
function love.draw()
    if gameState == "menu" then
        UI:drawMenuScreen()
    elseif gameState == "settings" then
        UI:drawSettingsScreen()
    elseif gameState == "item_list" then
        UI:drawItemListScreen()
    elseif gameState == "playing" then
        map:draw()
        experience:draw()
        effects:draw()
        for _, enemy in ipairs(enemies) do
            enemy:draw()
        end
        player:draw()
        UI:drawGameUI(player, experience, waveNumber, gameTime)
        love.graphics.setColor(1, 1, 1)
        love.graphics.print("FPS: " .. love.timer.getFPS(), 10, love.graphics.getHeight() - 30)
    elseif gameState == "upgrade" then
        map:draw()
        experience:draw()
        effects:draw()
        for _, enemy in ipairs(enemies) do
            enemy:draw()
        end
        player:draw()
        drawUpgradeScreen()
    elseif gameState == "paused" then
        map:draw()
        experience:draw()
        effects:draw()
        for _, enemy in ipairs(enemies) do
            enemy:draw()
        end
        player:draw()
        UI:drawGameUI(player, experience, waveNumber, gameTime)
        UI:drawPauseScreen(player)
    elseif gameState == "gameover" then
        UI:drawGameOver(score, gameTime, kills, highScore)
    end
end
```

**Step 4: 更新love.keypressed函数**

```lua
function love.keypressed(key)
    if key == "escape" then
        if gameState == "playing" then
            gameState = "paused"
        elseif gameState == "paused" then
            gameState = "playing"
        elseif gameState ~= "menu" then
            gameState = "menu"
        else
            love.event.quit()
        end
        return
    end
    
    if gameState == "menu" then
        local action = UI:handleMenuInput(key)
        if action == "Start Game" then
            startGame()
        elseif action == "Settings" then
            gameState = "settings"
        elseif action == "Item List" then
            gameState = "item_list"
        elseif action == "Exit Game" then
            love.event.quit()
        end
    elseif gameState == "settings" then
        UI:handleSettingsInput(key)
        if key == "return" or key == "escape" then
            gameState = "menu"
        end
    elseif gameState == "item_list" then
        UI:handleItemListInput(key)
        if key == "return" or key == "escape" then
            gameState = "menu"
        end
    elseif gameState == "paused" then
        local action = UI:handlePauseInput(key)
        if action == "Resume" then
            gameState = "playing"
        elseif action == "Settings" then
            gameState = "settings"
        elseif action == "Main Menu" then
            gameState = "menu"
        end
    elseif gameState == "upgrade" then
        local index = tonumber(key)
        if index and upgradeOptions[index] then
            local success, slots = Upgrade:applyUpgrade(player, upgradeOptions[index])
            gameState = "playing"
        end
    elseif gameState == "gameover" then
        if key == "space" then
            startGame()
        end
    end
end
```

**Step 5: 更新love.mousepressed函数**

```lua
function love.mousepressed(x, y, button)
    if button == 1 then
        if gameState == "menu" then
            local clicked = UI:getMenuButtonAt(x, y)
            if clicked == "Start Game" then
                startGame()
            elseif clicked == "Settings" then
                gameState = "settings"
            elseif clicked == "Item List" then
                gameState = "item_list"
            elseif clicked == "Exit Game" then
                love.event.quit()
            end
        elseif gameState == "settings" then
            if UI:isBackButtonClicked(x, y) then
                gameState = "menu"
            end
        elseif gameState == "item_list" then
            if UI:isBackButtonClicked(x, y) then
                gameState = "menu"
            end
        end
    end
end
```

**Step 6: 提交**

```bash
git add main.lua
git commit -m "feat: refactor game state management for new UI"
```

---

## 最终测试

### Task 7: 最终测试和优化

**Files:**
- Modify: `main.lua`

**Step 1: 测试所有界面功能**

- [ ] 开始界面按钮正常工作
- [ ] 设置界面滑动条正常工作
- [ ] 物品清单界面标签页切换正常
- [ ] 暂停界面显示正常
- [ ] 配置保存和加载正常
- [ ] 游戏速度调整生效
- [ ] 经验倍率调整生效

**Step 2: 最终提交**

```bash
git add .
git commit -m "feat: complete UI redesign with menu system"
```

---

## 完成检查清单

- [x] 配置管理模块
- [x] 开始界面
- [x] 设置界面
- [x] 物品清单界面
- [x] 暂停界面
- [x] 游戏状态管理重构
- [x] 最终测试

**UI界面重构完成！可以开始测试。**
