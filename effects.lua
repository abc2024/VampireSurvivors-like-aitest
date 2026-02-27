local Effects = {}

function Effects:new()
    return setmetatable({
        damageNumbers = {},
        particles = {}
    }, {__index = Effects})
end

function Effects:addDamageNumber(x, y, damage)
    table.insert(self.damageNumbers, {
        x = x,
        y = y,
        damage = damage,
        life = 1,
        vy = -50
    })
end

function Effects:addParticle(x, y, color)
    for i = 1, 5 do
        table.insert(self.particles, {
            x = x,
            y = y,
            dx = (math.random() - 0.5) * 100,
            dy = (math.random() - 0.5) * 100,
            life = 0.5,
            color = color
        })
    end
end

function Effects:update(dt)
    for i = #self.damageNumbers, 1, -1 do
        local num = self.damageNumbers[i]
        num.y = num.y + num.vy * dt
        num.life = num.life - dt
        
        if num.life <= 0 then
            table.remove(self.damageNumbers, i)
        end
    end
    
    for i = #self.particles, 1, -1 do
        local p = self.particles[i]
        p.x = p.x + p.dx * dt
        p.y = p.y + p.dy * dt
        p.life = p.life - dt
        
        if p.life <= 0 then
            table.remove(self.particles, i)
        end
    end
end

function Effects:draw()
    for _, num in ipairs(self.damageNumbers) do
        love.graphics.setColor(1, 1, 0, num.life)
        love.graphics.print(tostring(math.floor(num.damage)), num.x, num.y)
    end
    
    for _, p in ipairs(self.particles) do
        love.graphics.setColor(p.color[1], p.color[2], p.color[3], p.life)
        love.graphics.circle("fill", p.x, p.y, 3)
    end
end

return Effects
