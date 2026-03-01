local Effects = {}
Effects.__index = Effects

function Effects:new()
    return setmetatable({
        damageNumbers = {},
        particles = {},
        projectiles = {},
        quakes = {},
        breaths = {}
    }, Effects)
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

function Effects:addProjectile(x, y, targetX, targetY, damage, color)
    local dx = targetX - x
    local dy = targetY - y
    local dist = math.sqrt(dx * dx + dy * dy)
    
    table.insert(self.projectiles, {
        x = x,
        y = y,
        dx = (dx / dist) * 200,
        dy = (dy / dist) * 200,
        damage = damage,
        color = color or {0.8, 0.2, 0.8},
        life = 3,
        radius = 5
    })
end

function Effects:addQuake(x, y, radius, damage)
    table.insert(self.quakes, {
        x = x,
        y = y,
        radius = 0,
        maxRadius = radius,
        damage = damage,
        life = 0.5,
        hitEntities = {}
    })
end

function Effects:addBreath(x, y, dx, dy, length, damage)
    table.insert(self.breaths, {
        x = x,
        y = y,
        dx = dx,
        dy = dy,
        length = length,
        damage = damage,
        life = 1,
        width = 30
    })
end

function Effects:update(dt, player, enemies)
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
    
    for i = #self.projectiles, 1, -1 do
        local proj = self.projectiles[i]
        proj.x = proj.x + proj.dx * dt
        proj.y = proj.y + proj.dy * dt
        proj.life = proj.life - dt
        
        if proj.life <= 0 then
            table.remove(self.projectiles, i)
        else
            if player then
                local dist = math.sqrt((player.x - proj.x)^2 + (player.y - proj.y)^2)
                if dist < player.radius + proj.radius then
                    player:takeDamage(proj.damage)
                    table.remove(self.projectiles, i)
                end
            end
        end
    end
    
    for i = #self.quakes, 1, -1 do
        local quake = self.quakes[i]
        quake.radius = quake.radius + 400 * dt
        quake.life = quake.life - dt
        
        if quake.life <= 0 then
            table.remove(self.quakes, i)
        else
            if player then
                local dist = math.sqrt((player.x - quake.x)^2 + (player.y - quake.y)^2)
                if dist < quake.radius and dist > quake.radius - 50 then
                    if not quake.hitEntities[player] then
                        player:takeDamage(quake.damage)
                        quake.hitEntities[player] = true
                    end
                end
            end
        end
    end
    
    for i = #self.breaths, 1, -1 do
        local breath = self.breaths[i]
        breath.life = breath.life - dt
        
        if breath.life <= 0 then
            table.remove(self.breaths, i)
        else
            if player then
                local ex = player.x - breath.x
                local ey = player.y - breath.y
                local dist = math.sqrt(ex * ex + ey * ey)
                
                if dist < breath.length and dist > 0 then
                    local dot = (ex * breath.dx + ey * breath.dy) / dist
                    if dot > 0.9 then
                        player:takeDamage(breath.damage * dt)
                    end
                end
            end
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
    
    for _, proj in ipairs(self.projectiles) do
        love.graphics.setColor(proj.color)
        love.graphics.circle("fill", proj.x, proj.y, proj.radius)
    end
    
    for _, quake in ipairs(self.quakes) do
        love.graphics.setColor(0.6, 0.4, 0.2, quake.life * 2)
        love.graphics.circle("line", quake.x, quake.y, quake.radius)
    end
    
    for _, breath in ipairs(self.breaths) do
        love.graphics.setColor(1, 0.3, 0, breath.life)
        local endX = breath.x + breath.dx * breath.length
        local endY = breath.y + breath.dy * breath.length
        love.graphics.setLineWidth(breath.width * breath.life)
        love.graphics.line(breath.x, breath.y, endX, endY)
        love.graphics.setLineWidth(1)
    end
end

return Effects
