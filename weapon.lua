local Weapon = {}
Weapon.__index = Weapon

function Weapon:new(name, damage, cooldown, range)
    return setmetatable({
        name = name,
        level = 1,
        damage = damage,
        cooldown = cooldown,
        range = range,
        cooldownTimer = 0
    }, Weapon)
end

function Weapon:update(dt, player, enemies)
    self.cooldownTimer = self.cooldownTimer - dt
    
    if self.cooldownTimer <= 0 then
        self:attack(player, enemies)
        self.cooldownTimer = self.cooldown
    end
end

function Weapon:attack(player, enemies)
    -- 子类实现
end

function Weapon:upgrade()
    self.level = self.level + 1
    self.damage = self.damage * 1.2
    self.cooldown = self.cooldown * 0.95
    self.range = self.range * 1.1
end

function Weapon:draw(player)
    -- 子类实现
end

-- 剑武器
local Sword = {}
Sword.__index = Sword
setmetatable(Sword, {__index = Weapon})

function Sword:new()
    local weapon = Weapon:new("sword", 20, 1, 100)
    setmetatable(weapon, Sword)
    return weapon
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

return Weapon
