local Player = {}
Player.__index = Player

function Player:new(x, y)
    local player = setmetatable({
        x = x,
        y = y,
        radius = 20,
        speed = 200,
        health = 100,
        maxHealth = 100,
        invincibleTime = 0,
        weapons = {}
    }, Player)
    
    local Weapon = require("weapon")
    player.weapons[1] = Weapon.Sword:new()
    
    return player
end

function Player:update(dt, map, enemies)
    -- 移动控制
    local dx, dy = 0, 0
    if love.keyboard.isDown("w") or love.keyboard.isDown("up") then
        dy = dy - 1
    end
    if love.keyboard.isDown("s") or love.keyboard.isDown("down") then
        dy = dy + 1
    end
    if love.keyboard.isDown("a") or love.keyboard.isDown("left") then
        dx = dx - 1
    end
    if love.keyboard.isDown("d") or love.keyboard.isDown("right") then
        dx = dx + 1
    end
    
    -- 归一化移动向量
    if dx ~= 0 or dy ~= 0 then
        local length = math.sqrt(dx * dx + dy * dy)
        dx = dx / length
        dy = dy / length
    end
    
    -- 更新位置
    local newX = self.x + dx * self.speed * dt
    local newY = self.y + dy * self.speed * dt
    
    -- 边界检查
    if map:isInBounds(newX, self.y, self.radius) then
        self.x = newX
    end
    if map:isInBounds(self.x, newY, self.radius) then
        self.y = newY
    end
    
    -- 更新无敌时间
    if self.invincibleTime > 0 then
        self.invincibleTime = self.invincibleTime - dt
    end
    
    -- 更新武器
    for _, weapon in ipairs(self.weapons) do
        weapon:update(dt, self, enemies)
    end
end

function Player:draw()
    -- 绘制武器
    for _, weapon in ipairs(self.weapons) do
        weapon:draw(self)
    end
    
    -- 无敌时闪烁
    if self.invincibleTime > 0 and math.floor(self.invincibleTime * 10) % 2 == 0 then
        return
    end
    
    love.graphics.setColor(0.2, 0.6, 1)
    love.graphics.circle("fill", self.x, self.y, self.radius)
    
    -- 绘制生命值条
    love.graphics.setColor(1, 0, 0)
    love.graphics.rectangle("fill", self.x - 25, self.y - 35, 50, 5)
    love.graphics.setColor(0, 1, 0)
    love.graphics.rectangle("fill", self.x - 25, self.y - 35, 50 * (self.health / self.maxHealth), 5)
end

function Player:takeDamage(damage)
    if self.invincibleTime > 0 then
        return false
    end
    self.health = self.health - damage
    self.invincibleTime = 1
    return self.health <= 0
end

return Player
