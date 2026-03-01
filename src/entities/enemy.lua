local Enemy = {}
Enemy.__index = Enemy

local enemySprites = {}
local enemyQuads = {}
local enemyAnimTimers = {}

function Enemy:loadSprites()
    local spriteFiles = {
        zombie = "assets/images/enemies/zombie.png",
        bat = "assets/images/enemies/bat.png",
        gargoyle = "assets/images/enemies/gargoyle.png",
        ghost = "assets/images/enemies/ghost.png",
        slime = "assets/images/enemies/slime.png",
        mage = "assets/images/enemies/mage.png",
        skeleton = "assets/images/enemies/skeleton.png",
        spider = "assets/images/enemies/spider.png",
        wraith = "assets/images/enemies/wraith.png"
    }
    
    for name, path in pairs(spriteFiles) do
        local success, image = pcall(love.graphics.newImage, path)
        if success then
            enemySprites[name] = image
            local imgWidth = image:getWidth()
            local imgHeight = image:getHeight()
            local frameWidth = 16
            local frameHeight = 16
            local frameCount = 4
            
            enemyQuads[name] = {}
            for i = 1, frameCount do
                local quad = love.graphics.newQuad(
                    (i - 1) * frameWidth, 0,
                    frameWidth, frameHeight,
                    imgWidth, imgHeight
                )
                table.insert(enemyQuads[name], quad)
            end
        end
    end
end

Enemy:loadSprites()

function Enemy:new(x, y, type, isElite, isBoss, waveNumber)
    local enemyTypes = {
        zombie = { health = 20, speed = 50, damage = 10, color = {0.5, 0.3, 0.3}, radius = 15, expValue = 10, goldValue = 1 },
        bat = { health = 10, speed = 150, damage = 5, color = {0.4, 0.2, 0.5}, radius = 10, expValue = 8, goldValue = 1 },
        gargoyle = { health = 100, speed = 30, damage = 25, color = {0.4, 0.4, 0.4}, radius = 25, expValue = 25, goldValue = 3 },
        ghost = { health = 15, speed = 120, damage = 8, color = {0.7, 0.7, 1, 0.6}, radius = 12, expValue = 12, goldValue = 2, canPhase = true },
        slime = { health = 30, speed = 40, damage = 8, color = {0.2, 0.8, 0.2}, radius = 18, expValue = 15, goldValue = 2, canSplit = true },
        mage = { health = 25, speed = 60, damage = 15, color = {0.6, 0.2, 0.6}, radius = 14, expValue = 18, goldValue = 2, isRanged = true, attackRange = 300 },
        skeleton = { health = 35, speed = 70, damage = 18, color = {0.9, 0.9, 0.8}, radius = 16, expValue = 15, goldValue = 2 },
        spider = { health = 20, speed = 100, damage = 12, color = {0.3, 0.3, 0.3}, radius = 12, expValue = 12, goldValue = 2, canWeb = true },
        wraith = { health = 40, speed = 80, damage = 20, color = {0.2, 0.1, 0.3}, radius = 16, expValue = 20, goldValue = 3, canInvis = true },
        
        zombie_king = { health = 500, speed = 40, damage = 30, color = {0.3, 0.1, 0.1}, radius = 40, expValue = 200, goldValue = 50, isBoss = true, canSummon = true },
        bat_queen = { health = 400, speed = 100, damage = 20, color = {0.3, 0.1, 0.4}, radius = 35, expValue = 180, goldValue = 45, isBoss = true, canSummonBat = true },
        stone_golem = { health = 800, speed = 25, damage = 40, color = {0.5, 0.5, 0.4}, radius = 50, expValue = 250, goldValue = 60, isBoss = true, canQuake = true },
        shadow_lord = { health = 600, speed = 60, damage = 35, color = {0.1, 0.05, 0.2}, radius = 38, expValue = 220, goldValue = 55, isBoss = true, canClone = true },
        dragon = { health = 1000, speed = 50, damage = 50, color = {0.8, 0.2, 0.1}, radius = 55, expValue = 300, goldValue = 80, isBoss = true, canBreath = true }
    }
    
    local stats = enemyTypes[type] or enemyTypes.zombie
    
    local health = stats.health
    local damage = stats.damage
    local speed = stats.speed
    local radius = stats.radius
    local expValue = stats.expValue
    local goldValue = stats.goldValue
    
    if waveNumber and waveNumber > 1 and not isBoss then
        local waveMultiplier = 1 + (waveNumber - 1) * 0.15
        health = health * waveMultiplier
        damage = damage * (1 + (waveNumber - 1) * 0.01)
        expValue = math.floor(expValue * (1 + (waveNumber - 1) * 0.1))
        goldValue = math.floor(goldValue * (1 + (waveNumber - 1) * 0.1))
    end
    
    if isElite then
        health = health * 3
        damage = damage * 1.5
        speed = speed * 1.2
        radius = radius * 1.5
        expValue = expValue * 3
        goldValue = goldValue * 5
    end
    
    local enemy = setmetatable({
        x = x,
        y = y,
        type = type,
        health = health,
        maxHealth = health,
        speed = speed,
        originalSpeed = speed,
        damage = damage,
        color = stats.color,
        radius = radius,
        expValue = expValue,
        goldValue = goldValue,
        effects = nil,
        isElite = isElite,
        isBoss = isBoss or stats.isBoss,
        waveNumber = waveNumber or 1,
        canPhase = stats.canPhase,
        canSplit = stats.canSplit,
        isRanged = stats.isRanged,
        attackRange = stats.attackRange,
        canWeb = stats.canWeb,
        canInvis = stats.canInvis,
        canSummon = stats.canSummon,
        canSummonBat = stats.canSummonBat,
        canQuake = stats.canQuake,
        canClone = stats.canClone,
        canBreath = stats.canBreath,
        attackTimer = 0,
        specialTimer = 0,
        invisTimer = 0,
        isInvisible = false,
        slowed = false,
        children = {},
        animFrame = 1,
        animTimer = 0,
        animSpeed = 0.15
    }, Enemy)
    
    return enemy
end

function Enemy:setEffects(effects)
    self.effects = effects
end

function Enemy:update(dt, player, enemies, spawnCallback)
    if self.slowed then
        self.speed = self.originalSpeed * 0.7
    else
        self.speed = self.originalSpeed
    end
    
    if self.canInvis then
        self.invisTimer = self.invisTimer + dt
        if self.invisTimer > 3 then
            self.isInvisible = not self.isInvisible
            self.invisTimer = 0
        end
    end
    
    self.animTimer = self.animTimer + dt
    if self.animTimer >= self.animSpeed then
        self.animTimer = self.animTimer - self.animSpeed
        self.animFrame = self.animFrame + 1
        if self.animFrame > 4 then
            self.animFrame = 1
        end
    end
    
    local dx = player.x - self.x
    local dy = player.y - self.y
    local dist = math.sqrt(dx * dx + dy * dy)
    
    if self.isRanged and dist < (self.attackRange or 300) then
        self.attackTimer = self.attackTimer + dt
        if self.attackTimer > 2 then
            self:rangeAttack(player)
            self.attackTimer = 0
        end
    else
        if dist > 0 then
            self.x = self.x + (dx / dist) * self.speed * dt
            self.y = self.y + (dy / dist) * self.speed * dt
        end
    end
    
    if self.isBoss then
        self.specialTimer = self.specialTimer + dt
        if self.specialTimer > 5 then
            self:bossSpecial(player, enemies, spawnCallback)
            self.specialTimer = 0
        end
    end
    
    if dist < self.radius + player.radius then
        player:takeDamage(self.damage, self)
    end
end

function Enemy:rangeAttack(player)
    if self.effects then
        self.effects:addProjectile(self.x, self.y, player.x, player.y, self.damage, {0.8, 0.2, 0.8})
    end
end

function Enemy:bossSpecial(player, enemies, spawnCallback)
    if self.canSummon and spawnCallback then
        for i = 1, 3 do
            local angle = math.random() * math.pi * 2
            local dist = 100
            spawnCallback(self.x + math.cos(angle) * dist, self.y + math.sin(angle) * dist, "zombie")
        end
    end
    
    if self.canSummonBat and spawnCallback then
        for i = 1, 5 do
            local angle = math.random() * math.pi * 2
            local dist = 80
            spawnCallback(self.x + math.cos(angle) * dist, self.y + math.sin(angle) * dist, "bat")
        end
    end
    
    if self.canQuake and self.effects then
        self.effects:addQuake(self.x, self.y, 200, self.damage * 0.5)
    end
    
    if self.canClone and spawnCallback then
        local angle = math.random() * math.pi * 2
        spawnCallback(self.x + math.cos(angle) * 100, self.y + math.sin(angle) * 100, "wraith")
    end
    
    if self.canBreath and self.effects then
        local dx = player.x - self.x
        local dy = player.y - self.y
        local dist = math.sqrt(dx * dx + dy * dy)
        if dist > 0 then
            self.effects:addBreath(self.x, self.y, dx / dist, dy / dist, 300, self.damage * 0.3)
        end
    end
end

function Enemy:draw()
    local sprite = enemySprites[self.type]
    local quads = enemyQuads[self.type]
    
    if sprite and quads and quads[self.animFrame] then
        local frameSize = 16
        local scale = (self.radius * 2) / frameSize
        
        if self.isInvisible then
            love.graphics.setColor(1, 1, 1, 0.3)
        else
            love.graphics.setColor(1, 1, 1, 1)
        end
        
        love.graphics.draw(
            sprite,
            quads[self.animFrame],
            self.x - frameSize * scale / 2,
            self.y - frameSize * scale / 2,
            0,
            scale,
            scale
        )
    else
        if self.isInvisible then
            love.graphics.setColor(self.color[1], self.color[2], self.color[3], 0.3)
        else
            love.graphics.setColor(self.color)
        end
        
        love.graphics.circle("fill", self.x, self.y, self.radius)
    end
    
    if self.isElite then
        love.graphics.setColor(1, 1, 0, 0.5)
        love.graphics.circle("line", self.x, self.y, self.radius + 5)
    end
    
    if self.isBoss then
        love.graphics.setColor(1, 0.5, 0, 0.7)
        love.graphics.circle("line", self.x, self.y, self.radius + 8)
        love.graphics.circle("line", self.x, self.y, self.radius + 12)
    end
    
    if self.health < self.maxHealth then
        local barWidth = self.radius * 2
        love.graphics.setColor(1, 0, 0)
        love.graphics.rectangle("fill", self.x - barWidth/2, self.y - self.radius - 10, barWidth, 4)
        love.graphics.setColor(0, 1, 0)
        love.graphics.rectangle("fill", self.x - barWidth/2, self.y - self.radius - 10, barWidth * (self.health / self.maxHealth), 4)
    end
end

function Enemy:takeDamage(damage)
    if self.isInvisible then
        return false
    end
    
    self.health = self.health - damage
    if self.effects then
        self.effects:addDamageNumber(self.x, self.y - 20, damage)
        self.effects:addParticle(self.x, self.y, {1, 0, 0})
    end
    return self.health <= 0
end

function Enemy:shouldSplit()
    return self.canSplit and self.health <= 0
end

function Enemy:getSplitChildren()
    if not self.canSplit then return {} end
    
    local children = {}
    for i = 1, 2 do
        local angle = math.random() * math.pi * 2
        local dist = 30
        local child = Enemy:new(
            self.x + math.cos(angle) * dist,
            self.y + math.sin(angle) * dist,
            "slime",
            false,
            false,
            self.waveNumber
        )
        child.health = 15
        child.maxHealth = 15
        child.radius = 10
        child.canSplit = false
        table.insert(children, child)
    end
    return children
end

return Enemy
