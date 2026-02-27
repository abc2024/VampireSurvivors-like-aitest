local Enemy = {}
Enemy.__index = Enemy

function Enemy:new(x, y, type)
    local enemyTypes = {
        zombie = { health = 20, speed = 50, damage = 10, color = {0.5, 0.3, 0.3}, radius = 15 },
        bat = { health = 10, speed = 150, damage = 5, color = {0.4, 0.2, 0.5}, radius = 10 },
        gargoyle = { health = 100, speed = 30, damage = 25, color = {0.4, 0.4, 0.4}, radius = 25 }
    }
    
    local stats = enemyTypes[type] or enemyTypes.zombie
    
    return setmetatable({
        x = x,
        y = y,
        type = type,
        health = stats.health,
        maxHealth = stats.health,
        speed = stats.speed,
        damage = stats.damage,
        color = stats.color,
        radius = stats.radius,
        effects = nil
    }, Enemy)
end

function Enemy:setEffects(effects)
    self.effects = effects
end

function Enemy:update(dt, player)
    -- 追踪玩家
    local dx = player.x - self.x
    local dy = player.y - self.y
    local dist = math.sqrt(dx * dx + dy * dy)
    
    if dist > 0 then
        self.x = self.x + (dx / dist) * self.speed * dt
        self.y = self.y + (dy / dist) * self.speed * dt
    end
    
    -- 碰撞检测
    if dist < self.radius + player.radius then
        player:takeDamage(self.damage)
    end
end

function Enemy:draw()
    love.graphics.setColor(self.color)
    love.graphics.circle("fill", self.x, self.y, self.radius)
    
    -- 生命值条
    if self.health < self.maxHealth then
        love.graphics.setColor(1, 0, 0)
        love.graphics.rectangle("fill", self.x - 15, self.y - self.radius - 10, 30, 4)
        love.graphics.setColor(0, 1, 0)
        love.graphics.rectangle("fill", self.x - 15, self.y - self.radius - 10, 30 * (self.health / self.maxHealth), 4)
    end
end

function Enemy:takeDamage(damage)
    self.health = self.health - damage
    if self.effects then
        self.effects:addDamageNumber(self.x, self.y - 20, damage)
        self.effects:addParticle(self.x, self.y, {1, 0, 0})
    end
    return self.health <= 0
end

return Enemy
