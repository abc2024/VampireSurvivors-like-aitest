local Experience = {}
Experience.__index = Experience

function Experience:new()
    return setmetatable({
        gems = {},
        level = 1,
        experience = 0,
        experienceToNext = 100
    }, Experience)
end

function Experience:addGem(x, y, value)
    table.insert(self.gems, { x = x, y = y, value = value })
end

function Experience:update(dt, player)
    for i = #self.gems, 1, -1 do
        local gem = self.gems[i]
        local dist = math.sqrt((gem.x - player.x)^2 + (gem.y - player.y)^2)
        
        if dist < 100 then
            -- 吸引到玩家
            gem.x = gem.x + (player.x - gem.x) * 5 * dt
            gem.y = gem.y + (player.y - gem.y) * 5 * dt
            
            if dist < player.radius + 10 then
                self.experience = self.experience + gem.value
                table.remove(self.gems, i)
                
                if self.experience >= self.experienceToNext then
                    return true
                end
            end
        end
    end
    return false
end

function Experience:levelUp()
    self.level = self.level + 1
    self.experience = 0
    self.experienceToNext = self.level * 100
end

function Experience:draw()
    love.graphics.setColor(0, 1, 1)
    for _, gem in ipairs(self.gems) do
        love.graphics.circle("fill", gem.x, gem.y, 5)
    end
end

return Experience
