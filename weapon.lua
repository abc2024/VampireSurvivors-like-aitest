local Weapon = {}
Weapon.__index = Weapon

function Weapon:new(name, damage, cooldown, range)
    local w = setmetatable({
        name = name,
        level = 1,
        damage = damage,
        cooldown = cooldown,
        range = range,
        cooldownTimer = 0
    }, Weapon)
    return w
end

function Weapon:update(dt, player, enemies)
    self.cooldownTimer = self.cooldownTimer - dt
    
    if self.cooldownTimer <= 0 then
        self:attack(player, enemies)
        self.cooldownTimer = self.cooldown
    end
end

function Weapon:attack(player, enemies)
end

function Weapon:upgrade()
    self.level = self.level + 1
    self.damage = self.damage * 1.2
    self.cooldown = self.cooldown * 0.95
    self.range = self.range * 1.1
end

function Weapon:draw(player)
end

local Sword = setmetatable({}, {__index = Weapon})
Sword.__index = Sword

function Sword:new()
    local w = setmetatable({
        name = "sword",
        level = 1,
        damage = 20,
        cooldown = 1,
        range = 100,
        cooldownTimer = 0
    }, Sword)
    return w
end

function Sword:attack(player, enemies)
    for _, enemy in ipairs(enemies) do
        local dist = math.sqrt((enemy.x - player.x)^2 + (enemy.y - player.y)^2)
        if dist <= self.range then
            enemy:takeDamage(self.damage)
        end
    end
end

function Sword:draw(player)
    love.graphics.setColor(1, 0.8, 0.2, 0.3)
    love.graphics.circle("line", player.x, player.y, self.range)
end

Weapon.Sword = Sword

local Arrow = setmetatable({}, {__index = Weapon})
Arrow.__index = Arrow

function Arrow:new()
    local w = setmetatable({
        name = "bow",
        level = 1,
        damage = 15,
        cooldown = 0.8,
        range = 500,
        cooldownTimer = 0,
        projectiles = {}
    }, Arrow)
    return w
end

function Arrow:attack(player, enemies)
    local nearestEnemy = nil
    local nearestDist = self.range
    
    for _, enemy in ipairs(enemies) do
        local dist = math.sqrt((enemy.x - player.x)^2 + (enemy.y - player.y)^2)
        if dist < nearestDist then
            nearestDist = dist
            nearestEnemy = enemy
        end
    end
    
    if nearestEnemy then
        local dx = nearestEnemy.x - player.x
        local dy = nearestEnemy.y - player.y
        local dist = math.sqrt(dx * dx + dy * dy)
        
        table.insert(self.projectiles, {
            x = player.x,
            y = player.y,
            dx = (dx / dist) * 400,
            dy = (dy / dist) * 400,
            life = 2
        })
    end
end

function Arrow:update(dt, player, enemies)
    self.cooldownTimer = self.cooldownTimer - dt
    
    if self.cooldownTimer <= 0 then
        self:attack(player, enemies)
        self.cooldownTimer = self.cooldown
    end
    
    for i = #self.projectiles, 1, -1 do
        local proj = self.projectiles[i]
        proj.x = proj.x + proj.dx * dt
        proj.y = proj.y + proj.dy * dt
        proj.life = proj.life - dt
        
        if proj.life <= 0 then
            table.remove(self.projectiles, i)
        else
            for _, enemy in ipairs(enemies) do
                local dist = math.sqrt((enemy.x - proj.x)^2 + (enemy.y - proj.y)^2)
                if dist < enemy.radius + 5 then
                    enemy:takeDamage(self.damage)
                    table.remove(self.projectiles, i)
                    break
                end
            end
        end
    end
end

function Arrow:draw(player)
    love.graphics.setColor(1, 0.5, 0, 1)
    for _, proj in ipairs(self.projectiles) do
        love.graphics.circle("fill", proj.x, proj.y, 5)
    end
end

Weapon.Arrow = Arrow

local Bomb = setmetatable({}, {__index = Weapon})
Bomb.__index = Bomb

function Bomb:new()
    local w = setmetatable({
        name = "bomb",
        level = 1,
        damage = 30,
        cooldown = 2,
        range = 150,
        cooldownTimer = 0,
        explosions = {}
    }, Bomb)
    return w
end

function Bomb:attack(player, enemies)
    local nearestEnemy = nil
    local nearestDist = self.range * 2
    
    for _, enemy in ipairs(enemies) do
        local dist = math.sqrt((enemy.x - player.x)^2 + (enemy.y - player.y)^2)
        if dist < nearestDist then
            nearestDist = dist
            nearestEnemy = enemy
        end
    end
    
    if nearestEnemy then
        table.insert(self.explosions, {
            x = nearestEnemy.x,
            y = nearestEnemy.y,
            radius = 0,
            maxRadius = self.range,
            life = 0.5
        })
    end
end

function Bomb:update(dt, player, enemies)
    self.cooldownTimer = self.cooldownTimer - dt
    
    if self.cooldownTimer <= 0 then
        self:attack(player, enemies)
        self.cooldownTimer = self.cooldown
    end
    
    for i = #self.explosions, 1, -1 do
        local exp = self.explosions[i]
        exp.radius = exp.radius + 300 * dt
        exp.life = exp.life - dt
        
        if exp.life <= 0 then
            table.remove(self.explosions, i)
        else
            for _, enemy in ipairs(enemies) do
                local dist = math.sqrt((enemy.x - exp.x)^2 + (enemy.y - exp.y)^2)
                if dist < exp.radius and dist > exp.radius - 50 then
                    enemy:takeDamage(self.damage * dt)
                end
            end
        end
    end
end

function Bomb:draw(player)
    for _, exp in ipairs(self.explosions) do
        love.graphics.setColor(1, 0.5, 0, 0.5)
        love.graphics.circle("fill", exp.x, exp.y, exp.radius)
    end
end

Weapon.Bomb = Bomb

return Weapon
