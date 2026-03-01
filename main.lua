local Map = require("src.world.map")
local Player = require("src.entities.player")
local Enemy = require("src.entities.enemy")
local Experience = require("src.systems.experience")
local Upgrade = require("src.systems.upgrade")
local UI = require("src.ui.ui")
local Save = require("src.core.save")
local Effects = require("src.systems.effects")
local Config = require("src.core.config")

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
local gold = 0
local gameState = "menu"
local previousState = nil
local defeatedBosses = {}
local isVictory = false

function love.load()
    math.randomseed(os.time())
    Config:load()
    Save:load()
    highScore = Save:getHighScore()
end

function love.update(dt)
    local adjustedDt = dt * Config:getGameSpeed()
    
    if gameState == "playing" then
        gameTime = gameTime + adjustedDt
        effects:update(adjustedDt, player, enemies)
        player:update(adjustedDt, map, enemies, gameTime)
        map:update(player.x, player.y)
        
        if experience:update(adjustedDt, player) then
            experience:levelUp()
            upgradeOptions = Upgrade:getRandomOptions(3, player.equipmentSlot, player.weapons)
            gameState = "upgrade"
        end
        
        local spawnCallback = function(x, y, type)
            local enemy = Enemy:new(x, y, type, false, false, waveNumber)
            enemy:setEffects(effects)
            table.insert(enemies, enemy)
        end
        
        for i = #enemies, 1, -1 do
            enemies[i]:update(adjustedDt, player, enemies, spawnCallback)
            if enemies[i].health <= 0 then
                local expValue = enemies[i].expValue or 10
                expValue = expValue * Config:getExpMultiplier()
                experience:addGem(enemies[i].x, enemies[i].y, expValue)
                
                local goldValue = enemies[i].goldValue or math.random(1, 3)
                gold = gold + goldValue * player:getTotalGoldMultiplier()
                
                if enemies[i].isBoss and enemies[i].bossType then
                    defeatedBosses[enemies[i].bossType] = true
                end
                
                if enemies[i]:shouldSplit() then
                    local children = enemies[i]:getSplitChildren()
                    for _, child in ipairs(children) do
                        child:setEffects(effects)
                        table.insert(enemies, child)
                    end
                end
                
                kills = kills + 1
                score = score + (enemies[i].isBoss and 100 or (enemies[i].isElite and 30 or 10))
                table.remove(enemies, i)
            end
        end
        
        spawnTimer = spawnTimer + adjustedDt
        local spawnInterval = math.max(0.3, 2 - waveNumber * 0.05)
        if spawnTimer >= spawnInterval then
            local enemiesToSpawn = 1 + math.floor(waveNumber / 5)
            for i = 1, enemiesToSpawn do
                spawnEnemy()
            end
            spawnTimer = 0
        end
        
        waveTimer = waveTimer + adjustedDt
        if waveTimer >= 30 then
            waveNumber = waveNumber + 1
            waveTimer = 0
            
            if waveNumber % 10 == 0 and waveNumber < 60 then
                spawnElite()
            end
            
            if waveNumber % 20 == 0 then
                spawnBoss()
            end
        end
        
        if player.health <= 0 then
            gameState = "gameover"
            Save:save(score, gameTime, kills)
            highScore = Save:getHighScore()
        end
        
        if waveNumber > 60 and #enemies == 0 then
            isVictory = true
            gameState = "victory"
        end
    end
end

function spawnEnemy()
    local angle = math.random() * math.pi * 2
    local distance = 1200
    local x = player.x + math.cos(angle) * distance
    local y = player.y + math.sin(angle) * distance
    
    x = math.max(50, math.min(1950, x))
    y = math.max(50, math.min(1950, y))
    
    local types = {"zombie", "bat", "gargoyle", "ghost", "slime", "mage", "skeleton", "spider", "wraith"}
    local typeIndex = math.random(1, math.min(waveNumber, #types))
    local type = types[typeIndex]
    
    local enemy = Enemy:new(x, y, type, false, false, waveNumber)
    enemy:setEffects(effects)
    table.insert(enemies, enemy)
end

function spawnElite()
    local types = {"zombie", "bat", "gargoyle", "ghost", "slime", "mage", "skeleton", "spider", "wraith"}
    local type = types[math.random(1, #types)]
    
    local angle = math.random() * math.pi * 2
    local distance = 1000
    local x = player.x + math.cos(angle) * distance
    local y = player.y + math.sin(angle) * distance
    
    x = math.max(50, math.min(1950, x))
    y = math.max(50, math.min(1950, y))
    
    local enemy = Enemy:new(x, y, type, true, false, waveNumber)
    enemy:setEffects(effects)
    table.insert(enemies, enemy)
end

function spawnBoss()
    local availableBosses = {}
    local bossTypes = {"zombie_king", "bat_queen", "stone_golem", "shadow_lord", "dragon"}
    
    for _, bossType in ipairs(bossTypes) do
        if not defeatedBosses[bossType] then
            table.insert(availableBosses, bossType)
        end
    end
    
    if #availableBosses == 0 then
        defeatedBosses = {}
        availableBosses = bossTypes
    end
    
    local bossType = availableBosses[math.random(1, #availableBosses)]
    
    local angle = math.random() * math.pi * 2
    local distance = 800
    local x = player.x + math.cos(angle) * distance
    local y = player.y + math.sin(angle) * distance
    
    x = math.max(100, math.min(1900, x))
    y = math.max(100, math.min(1900, y))
    
    local enemy = Enemy:new(x, y, bossType, false, true)
    enemy:setEffects(effects)
    enemy.bossType = bossType
    table.insert(enemies, enemy)
end

function love.draw()
    if gameState == "menu" then
        UI:drawMenuScreen(highScore)
    elseif gameState == "settings" then
        UI:drawSettingsScreen()
    elseif gameState == "item_list" then
        UI:drawItemListScreen()
    elseif gameState == "playing" then
        map:drawBackground()
        experience:draw()
        effects:draw()
        for _, enemy in ipairs(enemies) do
            enemy:draw()
        end
        player:draw()
        map:drawForeground()
        UI:drawGameUI(player, experience, waveNumber, gameTime, gold)
        love.graphics.setColor(1, 1, 1)
        love.graphics.print("FPS: " .. love.timer.getFPS(), 10, love.graphics.getHeight() - 30)
    elseif gameState == "upgrade" then
        map:drawBackground()
        experience:draw()
        effects:draw()
        for _, enemy in ipairs(enemies) do
            enemy:draw()
        end
        player:draw()
        map:drawForeground()
        drawUpgradeScreen()
    elseif gameState == "paused" then
        map:drawBackground()
        experience:draw()
        effects:draw()
        for _, enemy in ipairs(enemies) do
            enemy:draw()
        end
        player:draw()
        map:drawForeground()
        UI:drawGameUI(player, experience, waveNumber, gameTime, gold)
        UI:drawPauseScreen(player)
    elseif gameState == "shop" then
        map:drawBackground()
        experience:draw()
        effects:draw()
        for _, enemy in ipairs(enemies) do
            enemy:draw()
        end
        player:draw()
        map:drawForeground()
        UI:drawShopScreen(player, gold)
    elseif gameState == "gameover" then
        UI:drawGameOver(score, gameTime, kills, highScore, gold)
    elseif gameState == "victory" then
        UI:drawVictory(score, gameTime, kills, highScore, gold)
    end
end

function drawUpgradeScreen()
    local screenWidth = love.graphics.getWidth()
    local screenHeight = love.graphics.getHeight()
    
    love.graphics.setColor(0, 0, 0, 0.8)
    love.graphics.rectangle("fill", 0, 0, screenWidth, screenHeight)
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Choose an upgrade:", screenWidth / 2 - 60, 200)
    
    for i, option in ipairs(upgradeOptions) do
        local x = screenWidth / 2 - 150
        local y = 250 + i * 100
        
        love.graphics.setColor(0.2, 0.2, 0.3)
        love.graphics.rectangle("fill", x, y, 300, 80)
        
        love.graphics.setColor(1, 1, 1)
        love.graphics.print(option.name, x + 10, y + 10)
        love.graphics.print(option.description, x + 10, y + 40)
        love.graphics.print("Press " .. i, x + 260, y + 35)
    end
end

function love.keypressed(key)
    if key == "escape" then
        if gameState == "playing" then
            gameState = "paused"
        elseif gameState == "paused" then
            gameState = "playing"
        elseif gameState == "shop" then
            gameState = "paused"
        elseif gameState == "settings" then
            if previousState then
                gameState = previousState
                previousState = nil
            else
                gameState = "menu"
            end
        elseif gameState == "item_list" then
            gameState = "menu"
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
    elseif gameState == "item_list" then
        UI:handleItemListInput(key)
    elseif gameState == "paused" then
        local action = UI:handlePauseInput(key)
        if action == "Resume" then
            gameState = "playing"
        elseif action == "Shop" then
            gameState = "shop"
        elseif action == "Settings" then
            previousState = "paused"
            gameState = "settings"
        elseif action == "Main Menu" then
            gameState = "menu"
        end
    elseif gameState == "shop" then
        local success, cost = UI:handleShopInput(key, player, gold)
        if success then
            gold = gold - cost
        end
    elseif gameState == "upgrade" then
        local index = tonumber(key)
        if index and upgradeOptions[index] then
            Upgrade:applyUpgrade(player, upgradeOptions[index])
            gameState = "playing"
        end
    elseif gameState == "gameover" then
        if key == "space" then
            startGame()
        end
    elseif gameState == "victory" then
        if key == "space" then
            gameState = "menu"
        end
    end
end

function love.mousemoved(x, y, dx, dy)
    if gameState == "menu" then
        UI:updateMenuHover(x, y)
    elseif gameState == "paused" then
        UI:updatePauseHover(x, y)
    end
end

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
                if previousState then
                    gameState = previousState
                    previousState = nil
                else
                    gameState = "menu"
                end
            else
                UI:handleSettingsSliderClick(x, y)
            end
        elseif gameState == "item_list" then
            if UI:isBackButtonClicked(x, y) then
                gameState = "menu"
            else
                UI:handleItemListClick(x, y)
            end
        elseif gameState == "paused" then
            local clicked = UI:getPauseButtonAt(x, y)
            if clicked == "Resume" then
                gameState = "playing"
            elseif clicked == "Shop" then
                gameState = "shop"
            elseif clicked == "Settings" then
                previousState = "paused"
                gameState = "settings"
            elseif clicked == "Main Menu" then
                gameState = "menu"
            end
        elseif gameState == "shop" then
            if UI:isShopBackClicked(x, y) then
                gameState = "paused"
            else
                local success, cost = UI:handleShopClick(x, y, player, gold)
                if success then
                    gold = gold - cost
                end
            end
        elseif gameState == "upgrade" then
            local screenWidth = love.graphics.getWidth()
            for i, option in ipairs(upgradeOptions) do
                local optionX = screenWidth / 2 - 150
                local optionY = 250 + i * 100
                local optionWidth = 300
                local optionHeight = 80
                
                if x >= optionX and x <= optionX + optionWidth and
                   y >= optionY and y <= optionY + optionHeight then
                    Upgrade:applyUpgrade(player, option)
                    gameState = "playing"
                    break
                end
            end
        elseif gameState == "gameover" then
            local screenWidth = love.graphics.getWidth()
            local screenHeight = love.graphics.getHeight()
            local restartTextX = screenWidth / 2 - 90
            local restartTextY = 550
            local restartTextWidth = 180
            local restartTextHeight = 20
            
            if x >= restartTextX and x <= restartTextX + restartTextWidth and
               y >= restartTextY and y <= restartTextY + restartTextHeight then
                startGame()
            end
        end
    end
end

function startGame()
    gameState = "playing"
    map = Map:new()
    player = Player:new(1500, 1500)
    enemies = {}
    experience = Experience:new()
    effects = Effects:new()
    upgradeOptions = {}
    gameTime = 0
    kills = 0
    score = 0
    gold = 0
    waveNumber = 1
    waveTimer = 0
    spawnTimer = 0
    defeatedBosses = {}
    isVictory = false
end
