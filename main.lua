local gameState = "menu"

function love.load()
    -- 初始化游戏
end

function love.update(dt)
    if gameState == "playing" then
        -- 更新游戏逻辑
    end
end

function love.draw()
    if gameState == "menu" then
        -- 绘制菜单
    elseif gameState == "playing" then
        -- 绘制游戏
    end
end

function love.keypressed(key)
    if key == "escape" then
        love.event.quit()
    end
end
