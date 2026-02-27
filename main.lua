local Map = require("map")
local Player = require("player")
local Enemy = require("enemy")
local map = Map:new()
local player = Player:new(1000, 1000)
local enemies = {}
local spawnTimer = 0
local waveNumber = 1
local waveTimer = 0
local gameState = "menu"

function love.load()
    map = Map:new()
    player = Player:new(1000, 1000)
    enemies = {}
    spawnTimer = 0
    waveNumber = 1
    waveTimer = 0
end

function love.update(dt)
    if gameState == "playing" then
        player:update(dt, map, enemies)
        map:update(player.x, player.y)
        
        -- 更新敌人
        for i = #enemies, 1, -1 do
            enemies[i]:update(dt, player)
            if enemies[i].health <= 0 then
                table.remove(enemies, i)
            end
        end
        
        -- 敌人生成
        spawnTimer = spawnTimer + dt
        if spawnTimer >= 2 - waveNumber * 0.1 then
            spawnEnemy()
            spawnTimer = 0
        end
        
        -- 波次计时
        waveTimer = waveTimer + dt
        if waveTimer >= 30 then
            waveNumber = waveNumber + 1
            waveTimer = 0
        end
    end
end

function spawnEnemy()
    local angle = math.random() * math.pi * 2
    local distance = 1200
    local x = player.x + math.cos(angle) * distance
    local y = player.y + math.sin(angle) * distance
    
    local types = {"zombie", "bat", "gargoyle"}
    local type = types[math.random(1, math.min(waveNumber, #types))]
    
    table.insert(enemies, Enemy:new(x, y, type))
end

function love.draw()
    if gameState == "menu" then
        -- 绘制菜单
    elseif gameState == "playing" then
        map:draw()
        
        for _, enemy in ipairs(enemies) do
            enemy:draw()
        end
        
        player:draw()
    end
end

function love.keypressed(key)
    if key == "escape" then
        love.event.quit()
    end
end
