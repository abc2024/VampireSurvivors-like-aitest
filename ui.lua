local UI = {}

function UI:drawGameUI(player, experience, waveNumber, gameTime)
    -- 左上角信息
    love.graphics.setColor(0, 0, 0, 0.7)
    love.graphics.rectangle("fill", 10, 10, 250, 80)
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Level: " .. experience.level, 20, 15)
    
    -- 经验条
    love.graphics.setColor(0, 0, 0)
    love.graphics.rectangle("fill", 20, 35, 200, 15)
    love.graphics.setColor(0, 1, 1)
    love.graphics.rectangle("fill", 20, 35, 200 * (experience.experience / experience.experienceToNext), 15)
    
    -- 生命值
    love.graphics.setColor(0, 0, 0)
    love.graphics.rectangle("fill", 20, 55, 200, 15)
    love.graphics.setColor(1, 0, 0)
    love.graphics.rectangle("fill", 20, 55, 200 * (player.health / player.maxHealth), 15)
    
    -- 右上角信息
    love.graphics.setColor(0, 0, 0, 0.7)
    love.graphics.rectangle("fill", love.graphics.getWidth() - 160, 10, 150, 50)
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Wave: " .. waveNumber, love.graphics.getWidth() - 150, 15)
    love.graphics.print("Time: " .. math.floor(gameTime), love.graphics.getWidth() - 150, 35)
end

function UI:drawMenu(highScore)
    love.graphics.setColor(0, 0, 0)
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("SURVIVORS LIKE", love.graphics.getWidth() / 2 - 70, 200)
    
    love.graphics.print("Press SPACE to start", love.graphics.getWidth() / 2 - 80, 300)
    love.graphics.print("High Score: " .. highScore, love.graphics.getWidth() / 2 - 50, 400)
    love.graphics.print("WASD to move", love.graphics.getWidth() / 2 - 50, 500)
end

function UI:drawGameOver(score, time, kills, highScore)
    love.graphics.setColor(0, 0, 0, 0.9)
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
    
    love.graphics.setColor(1, 0, 0)
    love.graphics.print("GAME OVER", love.graphics.getWidth() / 2 - 50, 200)
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Time: " .. math.floor(time), love.graphics.getWidth() / 2 - 30, 300)
    love.graphics.print("Kills: " .. kills, love.graphics.getWidth() / 2 - 30, 350)
    love.graphics.print("Score: " .. score, love.graphics.getWidth() / 2 - 30, 400)
    love.graphics.print("High Score: " .. highScore, love.graphics.getWidth() / 2 - 50, 450)
    
    love.graphics.print("Press SPACE to restart", love.graphics.getWidth() / 2 - 90, 550)
end

return UI
