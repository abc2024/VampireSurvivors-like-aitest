local Map = require("map")
local Player = require("player")
local Enemy = require("enemy")
local Experience = require("experience")
local Upgrade = require("upgrade")
local UI = require("ui")
local Save = require("save")
local Effects = require("effects")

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
    
    Save:load()
    highScore = Save:getHighScore()
    
    map = Map:new()
    player = Player:new(1000, 1000)
    enemies = {}
    experience = Experience:new()
    effects = Effects:new()
    upgradeOptions = {}
    spawnTimer = 0
    waveNumber = 1
    waveTimer = 0
    gameTime = 0
    kills = 0
    score = 0
end

function love.update(dt)
    if gameState == "playing" then
        gameTime = gameTime + dt
        effects:update(dt)
        player:update(dt, map, enemies)
        map:update(player.x, player.y)
        
        if experience:update(dt, player) then
            experience:levelUp()
            upgradeOptions = Upgrade:getRandomOptions(3)
            gameState = "upgrade"
        end
        
        for i = #enemies, 1, -1 do
            enemies[i]:update(dt, player)
            if enemies[i].health <= 0 then
                experience:addGem(enemies[i].x, enemies[i].y, 10)
                kills = kills + 1
                score = score + 10
                table.remove(enemies, i)
            end
        end
        
        spawnTimer = spawnTimer + dt
        local spawnInterval = math.max(0.5, 2 - waveNumber * 0.1)
        if spawnTimer >= spawnInterval then
            spawnEnemy()
            spawnTimer = 0
        end
        
        waveTimer = waveTimer + dt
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

function spawnEnemy()
    local angle = math.random() * math.pi * 2
    local distance = 1200
    local x = player.x + math.cos(angle) * distance
    local y = player.y + math.sin(angle) * distance
    
    x = math.max(50, math.min(1950, x))
    y = math.max(50, math.min(1950, y))
    
    local types = {"zombie", "bat", "gargoyle"}
    local typeIndex = math.random(1, math.min(waveNumber, #types))
    local type = types[typeIndex]
    
    local enemy = Enemy:new(x, y, type)
    enemy:setEffects(effects)
    table.insert(enemies, enemy)
end

function love.draw()
    if gameState == "menu" then
        UI:drawMenu(highScore)
        
    elseif gameState == "playing" then
        map:drawBackground()
        
        experience:draw()
        effects:draw()
        
        for _, enemy in ipairs(enemies) do
            enemy:draw()
        end
        
        player:draw()
        
        map:drawForeground()
        
        UI:drawGameUI(player, experience, waveNumber, gameTime)
        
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
        
    elseif gameState == "gameover" then
        UI:drawGameOver(score, gameTime, kills, highScore)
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
        love.event.quit()
    end
    
    if gameState == "menu" and key == "space" then
        startGame()
    elseif gameState == "gameover" and key == "space" then
        startGame()
    elseif gameState == "upgrade" then
        if key == "1" and upgradeOptions[1] then
            Upgrade:applyUpgrade(player, upgradeOptions[1])
            gameState = "playing"
        elseif key == "2" and upgradeOptions[2] then
            Upgrade:applyUpgrade(player, upgradeOptions[2])
            gameState = "playing"
        elseif key == "3" and upgradeOptions[3] then
            Upgrade:applyUpgrade(player, upgradeOptions[3])
            gameState = "playing"
        end
    end
end

function startGame()
    gameState = "playing"
    player = Player:new(1000, 1000)
    enemies = {}
    experience = Experience:new()
    effects = Effects:new()
    upgradeOptions = {}
    gameTime = 0
    kills = 0
    score = 0
    waveNumber = 1
    waveTimer = 0
    spawnTimer = 0
end
