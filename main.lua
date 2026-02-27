local Map = require("map")
local Player = require("player")
local map = Map:new()
local player = Player:new(1000, 1000)
local gameState = "menu"

function love.load()
    map = Map:new()
    player = Player:new(1000, 1000)
end

function love.update(dt)
    if gameState == "playing" then
        player:update(dt, map)
        map:update(player.x, player.y)
    end
end

function love.draw()
    if gameState == "menu" then
        -- 绘制菜单
    elseif gameState == "playing" then
        map:draw()
        player:draw()
    end
end

function love.keypressed(key)
    if key == "escape" then
        love.event.quit()
    end
end
