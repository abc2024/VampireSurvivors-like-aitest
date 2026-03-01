local Weapon = {}
Weapon.__index = Weapon

local weaponSprites = {}

function Weapon:loadSprites()
    local spriteFiles = {
        sword = "assets/images/weapons/sword.png",
        boomerang = "assets/images/weapons/boomerang.png"
    }
    
    for name, path in pairs(spriteFiles) do
        local success, image = pcall(love.graphics.newImage, path)
        if success then
            weaponSprites[name] = image
        end
    end
end

Weapon:loadSprites()

Weapon.weaponAbilities = {
    sword = {
        [3] = {name = "Piercing Strike", desc = "Attacks pierce 1 enemy", effect = "pierce", value = 1},
        [6] = {name = "Whirlwind", desc = "Attack range +50%", effect = "rangeMultiplier", value = 1.5},
        [9] = {name = "Critical Master", desc = "Crit chance +30%", effect = "critChance", value = 0.3}
    },
    bow = {
        [3] = {name = "Multi-Shot", desc = "Fire 2 arrows", effect = "multishot", value = 2},
        [6] = {name = "Piercing Arrows", desc = "Arrows pierce enemies", effect = "pierce", value = 3},
        [9] = {name = "Homing Arrows", desc = "Arrows track enemies", effect = "homing", value = true}
    },
    bomb = {
        [3] = {name = "Big Blast", desc = "Explosion range +50%", effect = "rangeMultiplier", value = 1.5},
        [6] = {name = "Chain Reaction", desc = "Explosions chain to nearby enemies", effect = "chain", value = 2},
        [9] = {name = "Napalm", desc = "Burns enemies in area", effect = "burn", value = 5}
    },
    boomerang = {
        [3] = {name = "Double Hit", desc = "Damages on return", effect = "doubleHit", value = true},
        [6] = {name = "Ricochet", desc = "Bounces +2 times", effect = "bounces", value = 2},
        [9] = {name = "Knockback", desc = "Pushes enemies back", effect = "knockback", value = 100}
    },
    poison = {
        [3] = {name = "Lingering Fog", desc = "Duration +50%", effect = "durationMultiplier", value = 1.5},
        [6] = {name = "Toxic Slow", desc = "Slows enemies by 50%", effect = "slowAmount", value = 0.5},
        [9] = {name = "Plague Spread", desc = "Poison spreads to nearby enemies", effect = "spread", value = true}
    },
    laser = {
        [3] = {name = "Wide Beam", desc = "Beam width +50%", effect = "widthMultiplier", value = 1.5},
        [6] = {name = "Rapid Fire", desc = "Cooldown -30%", effect = "cooldownMultiplier", value = 0.7},
        [9] = {name = "Burn Damage", desc = "Burns enemies for extra damage", effect = "burn", value = 10}
    }
}

local weaponAbilities = Weapon.weaponAbilities

function Weapon:new(name, damage, cooldown, range)
    local w = setmetatable({
        name = name,
        level = 1,
        damage = damage,
        cooldown = cooldown,
        range = range,
        cooldownTimer = 0,
        abilities = {},
        unlockedAbilities = {}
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
    
    self:checkAbilityUnlock()
end

function Weapon:checkAbilityUnlock()
    local abilities = weaponAbilities[self.name]
    if abilities and abilities[self.level] then
        local ability = abilities[self.level]
        self.unlockedAbilities[self.level] = ability
        self.abilities[ability.effect] = ability.value
        return ability
    end
    return nil
end

function Weapon:hasAbility(effect)
    return self.abilities[effect] ~= nil
end

function Weapon:getAbilityValue(effect)
    return self.abilities[effect]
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
        cooldownTimer = 0,
        abilities = {},
        unlockedAbilities = {}
    }, Sword)
    return w
end

function Sword:attack(player, enemies)
    local hitCount = 0
    local maxHits = (self:hasAbility("pierce") and self:getAbilityValue("pierce") + 1) or 1
    local range = self.range * (self:hasAbility("rangeMultiplier") and self:getAbilityValue("rangeMultiplier") or 1)
    
    local sortedEnemies = {}
    for _, enemy in ipairs(enemies) do
        local dist = math.sqrt((enemy.x - player.x)^2 + (enemy.y - player.y)^2)
        if dist <= range then
            table.insert(sortedEnemies, {enemy = enemy, dist = dist})
        end
    end
    table.sort(sortedEnemies, function(a, b) return a.dist < b.dist end)
    
    for i, entry in ipairs(sortedEnemies) do
        if hitCount < maxHits then
            local damage = self.damage
            if self:hasAbility("critChance") and math.random() < self:getAbilityValue("critChance") then
                damage = damage * 2
            end
            entry.enemy:takeDamage(damage)
            hitCount = hitCount + 1
        end
    end
end

function Sword:draw(player)
    local range = self.range * (self:hasAbility("rangeMultiplier") and self:getAbilityValue("rangeMultiplier") or 1)
    love.graphics.setColor(1, 0.8, 0.2, 0.3)
    love.graphics.circle("line", player.x, player.y, range)
    
    local sprite = weaponSprites["sword"]
    if sprite then
        local imgWidth = sprite:getWidth()
        local imgHeight = sprite:getHeight()
        local scale = 0.5
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.draw(
            sprite,
            player.x - imgWidth * scale / 2,
            player.y - imgHeight * scale / 2,
            0,
            scale,
            scale
        )
    end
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
        projectiles = {},
        abilities = {},
        unlockedAbilities = {}
    }, Arrow)
    return w
end

function Arrow:attack(player, enemies)
    local targets = {}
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
        local arrowCount = self:hasAbility("multishot") and self:getAbilityValue("multishot") or 1
        
        for i = 1, arrowCount do
            local angle = math.atan2(nearestEnemy.y - player.y, nearestEnemy.x - player.x)
            if arrowCount > 1 then
                angle = angle + (i - (arrowCount + 1) / 2) * 0.2
            end
            
            table.insert(self.projectiles, {
                x = player.x,
                y = player.y,
                dx = math.cos(angle) * 400,
                dy = math.sin(angle) * 400,
                life = 2,
                pierceCount = self:hasAbility("pierce") and self:getAbilityValue("pierce") or 0,
                homing = self:hasAbility("homing"),
                hitEnemies = {}
            })
        end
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
        
        if proj.homing then
            local nearestEnemy = nil
            local nearestDist = 200
            for _, enemy in ipairs(enemies) do
                if not proj.hitEnemies[enemy] then
                    local dist = math.sqrt((enemy.x - proj.x)^2 + (enemy.y - proj.y)^2)
                    if dist < nearestDist then
                        nearestDist = dist
                        nearestEnemy = enemy
                    end
                end
            end
            if nearestEnemy then
                local angle = math.atan2(nearestEnemy.y - proj.y, nearestEnemy.x - proj.x)
                proj.dx = proj.dx * 0.9 + math.cos(angle) * 400 * 0.1
                proj.dy = proj.dy * 0.9 + math.sin(angle) * 400 * 0.1
            end
        end
        
        proj.x = proj.x + proj.dx * dt
        proj.y = proj.y + proj.dy * dt
        proj.life = proj.life - dt
        
        if proj.life <= 0 then
            table.remove(self.projectiles, i)
        else
            for _, enemy in ipairs(enemies) do
                if not proj.hitEnemies[enemy] then
                    local dist = math.sqrt((enemy.x - proj.x)^2 + (enemy.y - proj.y)^2)
                    if dist < enemy.radius + 5 then
                        enemy:takeDamage(self.damage)
                        proj.hitEnemies[enemy] = true
                        
                        if proj.pierceCount > 0 then
                            proj.pierceCount = proj.pierceCount - 1
                        else
                            table.remove(self.projectiles, i)
                            break
                        end
                    end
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
        range = 50,
        cooldownTimer = 0,
        explosions = {},
        abilities = {},
        unlockedAbilities = {}
    }, Bomb)
    return w
end

function Bomb:attack(player, enemies)
    local nearestEnemy = nil
    local nearestDist = 500
    
    for _, enemy in ipairs(enemies) do
        local dist = math.sqrt((enemy.x - player.x)^2 + (enemy.y - player.y)^2)
        if dist < nearestDist then
            nearestDist = dist
            nearestEnemy = enemy
        end
    end
    
    if nearestEnemy then
        local range = self.range * (self:hasAbility("rangeMultiplier") and self:getAbilityValue("rangeMultiplier") or 1)
        local duration = 0.5 * (self:hasAbility("durationMultiplier") and self:getAbilityValue("durationMultiplier") or 1)
        
        table.insert(self.explosions, {
            x = nearestEnemy.x,
            y = nearestEnemy.y,
            radius = 0,
            maxRadius = range,
            life = duration,
            chain = self:hasAbility("chain") and self:getAbilityValue("chain") or 0,
            burn = self:hasAbility("burn") and self:getAbilityValue("burn") or 0,
            hitEnemies = {}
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
                if not exp.hitEnemies[enemy] then
                    local dist = math.sqrt((enemy.x - exp.x)^2 + (enemy.y - exp.y)^2)
                    if dist < exp.radius and dist > exp.radius - 50 then
                        enemy:takeDamage(self.damage)
                        exp.hitEnemies[enemy] = true
                        
                        if exp.chain > 0 then
                            exp.chain = exp.chain - 1
                            local newExp = {
                                x = enemy.x,
                                y = enemy.y,
                                radius = 0,
                                maxRadius = exp.maxRadius * 0.7,
                                life = 0.3,
                                chain = 0,
                                burn = exp.burn,
                                hitEnemies = {}
                            }
                            table.insert(self.explosions, newExp)
                        end
                    end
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

local Boomerang = setmetatable({}, {__index = Weapon})
Boomerang.__index = Boomerang

function Boomerang:new()
    local w = setmetatable({
        name = "boomerang",
        level = 1,
        damage = 25,
        cooldown = 1.5,
        range = 400,
        cooldownTimer = 0,
        projectiles = {},
        abilities = {},
        unlockedAbilities = {}
    }, Boomerang)
    return w
end

function Boomerang:attack(player, enemies)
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
            dx = (dx / dist) * 300,
            dy = (dy / dist) * 300,
            returning = false,
            life = 3,
            hitEnemies = {},
            bounces = self:hasAbility("bounces") and self:getAbilityValue("bounces") or 0,
            knockback = self:hasAbility("knockback") and self:getAbilityValue("knockback") or 0
        })
    end
end

function Boomerang:update(dt, player, enemies)
    self.cooldownTimer = self.cooldownTimer - dt
    
    if self.cooldownTimer <= 0 then
        self:attack(player, enemies)
        self.cooldownTimer = self.cooldown
    end
    
    for i = #self.projectiles, 1, -1 do
        local proj = self.projectiles[i]
        
        if not proj.returning then
            proj.x = proj.x + proj.dx * dt
            proj.y = proj.y + proj.dy * dt
            proj.life = proj.life - dt
            
            if proj.life <= 1.5 then
                proj.returning = true
            end
        else
            local dx = player.x - proj.x
            local dy = player.y - proj.y
            local dist = math.sqrt(dx * dx + dy * dy)
            
            if dist < player.radius + 10 then
                table.remove(self.projectiles, i)
            else
                proj.x = proj.x + (dx / dist) * 300 * dt
                proj.y = proj.y + (dy / dist) * 300 * dt
            end
        end
        
        for _, enemy in ipairs(enemies) do
            local dist = math.sqrt((enemy.x - proj.x)^2 + (enemy.y - proj.y)^2)
            if dist < enemy.radius + 10 and not proj.hitEnemies[enemy] then
                enemy:takeDamage(self.damage)
                proj.hitEnemies[enemy] = true
                
                if proj.knockback > 0 then
                    local kx = enemy.x - proj.x
                    local ky = enemy.y - proj.y
                    local kd = math.sqrt(kx * kx + ky * ky)
                    if kd > 0 then
                        enemy.x = enemy.x + (kx / kd) * proj.knockback
                        enemy.y = enemy.y + (ky / kd) * proj.knockback
                    end
                end
                
                if self:hasAbility("doubleHit") and proj.returning then
                    proj.hitEnemies[enemy] = false
                end
            end
        end
    end
end

function Boomerang:draw(player)
    local sprite = weaponSprites["boomerang"]
    
    for _, proj in ipairs(self.projectiles) do
        love.graphics.push()
        love.graphics.translate(proj.x, proj.y)
        love.graphics.rotate(love.timer.getTime() * 10)
        
        if sprite then
            local imgWidth = sprite:getWidth()
            local imgHeight = sprite:getHeight()
            local scale = 0.4
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.draw(
                sprite,
                -imgWidth * scale / 2,
                -imgHeight * scale / 2,
                0,
                scale,
                scale
            )
        else
            love.graphics.setColor(0, 1, 0, 1)
            love.graphics.polygon("fill", -10, -5, 10, -5, 10, 5, -10, 5)
        end
        
        love.graphics.pop()
    end
end

Weapon.Boomerang = Boomerang

local PoisonCloud = setmetatable({}, {__index = Weapon})
PoisonCloud.__index = PoisonCloud

function PoisonCloud:new()
    local w = setmetatable({
        name = "poison",
        level = 1,
        damage = 10,
        cooldown = 3,
        range = 50,
        cooldownTimer = 0,
        clouds = {},
        abilities = {},
        unlockedAbilities = {}
    }, PoisonCloud)
    return w
end

function PoisonCloud:attack(player, enemies)
    local nearestEnemy = nil
    local nearestDist = 500
    
    for _, enemy in ipairs(enemies) do
        local dist = math.sqrt((enemy.x - player.x)^2 + (enemy.y - player.y)^2)
        if dist < nearestDist then
            nearestDist = dist
            nearestEnemy = enemy
        end
    end
    
    if nearestEnemy then
        local duration = 5 * (self:hasAbility("durationMultiplier") and self:getAbilityValue("durationMultiplier") or 1)
        
        table.insert(self.clouds, {
            x = nearestEnemy.x,
            y = nearestEnemy.y,
            radius = self.range,
            life = duration,
            maxLife = duration,
            slowAmount = self:hasAbility("slowAmount") and self:getAbilityValue("slowAmount") or 0.7,
            spread = self:hasAbility("spread")
        })
    end
end

function PoisonCloud:update(dt, player, enemies)
    self.cooldownTimer = self.cooldownTimer - dt
    
    if self.cooldownTimer <= 0 then
        self:attack(player, enemies)
        self.cooldownTimer = self.cooldown
    end
    
    for i = #self.clouds, 1, -1 do
        local cloud = self.clouds[i]
        cloud.life = cloud.life - dt
        
        if cloud.life <= 0 then
            table.remove(self.clouds, i)
        else
            for _, enemy in ipairs(enemies) do
                local dist = math.sqrt((enemy.x - cloud.x)^2 + (enemy.y - cloud.y)^2)
                if dist < cloud.radius then
                    enemy:takeDamage(self.damage * dt)
                    if not enemy.slowed then
                        enemy.originalSpeed = enemy.originalSpeed or enemy.speed
                        enemy.speed = enemy.originalSpeed * cloud.slowAmount
                        enemy.slowed = true
                    end
                end
            end
        end
    end
end

function PoisonCloud:draw(player)
    for _, cloud in ipairs(self.clouds) do
        love.graphics.setColor(0.5, 0, 0.5, 0.3 * (cloud.life / cloud.maxLife))
        love.graphics.circle("fill", cloud.x, cloud.y, cloud.radius)
    end
end

Weapon.PoisonCloud = PoisonCloud

local Laser = setmetatable({}, {__index = Weapon})
Laser.__index = Laser

function Laser:new()
    local w = setmetatable({
        name = "laser",
        level = 1,
        damage = 40,
        cooldown = 2,
        range = 2000,
        cooldownTimer = 0,
        lasers = {},
        abilities = {},
        unlockedAbilities = {}
    }, Laser)
    return w
end

function Laser:attack(player, enemies)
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
        
        table.insert(self.lasers, {
            x = player.x,
            y = player.y,
            dx = dx / dist,
            dy = dy / dist,
            life = 0.5,
            width = 5 * (self:hasAbility("widthMultiplier") and self:getAbilityValue("widthMultiplier") or 1),
            burn = self:hasAbility("burn") and self:getAbilityValue("burn") or 0
        })
    end
end

function Laser:update(dt, player, enemies)
    local cooldown = self.cooldown * (self:hasAbility("cooldownMultiplier") and self:getAbilityValue("cooldownMultiplier") or 1)
    self.cooldownTimer = self.cooldownTimer - dt
    
    if self.cooldownTimer <= 0 then
        self:attack(player, enemies)
        self.cooldownTimer = cooldown
    end
    
    for i = #self.lasers, 1, -1 do
        local laser = self.lasers[i]
        laser.life = laser.life - dt
        
        if laser.life <= 0 then
            table.remove(self.lasers, i)
        else
            for _, enemy in ipairs(enemies) do
                local ex = enemy.x - laser.x
                local ey = enemy.y - laser.y
                local dist = math.sqrt(ex * ex + ey * ey)
                
                if dist > 0 and dist < self.range then
                    local dot = (ex * laser.dx + ey * laser.dy) / dist
                    if dot > 0.99 then
                        enemy:takeDamage(self.damage * dt)
                        if laser.burn > 0 then
                            enemy:takeDamage(laser.burn * dt)
                        end
                    end
                end
            end
        end
    end
end

function Laser:draw(player)
    for _, laser in ipairs(self.lasers) do
        love.graphics.setColor(1, 0, 0, laser.life * 2)
        love.graphics.setLineWidth(laser.width)
        love.graphics.line(
            laser.x, laser.y,
            laser.x + laser.dx * self.range,
            laser.y + laser.dy * self.range
        )
        love.graphics.setLineWidth(1)
    end
end

Weapon.Laser = Laser

return Weapon
