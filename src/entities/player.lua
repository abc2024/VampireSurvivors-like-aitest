local Player = {}
Player.__index = Player

local EquipmentSlot = require("src.systems.equipment_slot")
local Animator = require("src.core.animator")

local DIR_DOWN = 1
local DIR_LEFT = 2
local DIR_RIGHT = 3
local DIR_UP = 4

function Player:new(x, y)
    local player = setmetatable({
        x = x,
        y = y,
        radius = 18,
        speed = 200,
        health = 100,
        maxHealth = 100,
        invincibleTime = 0,
        weapons = {},
        equipmentSlot = EquipmentSlot:new(),
        shieldTimer = 0,
        hasShield = false,
        level = 1,
        permanentBoosts = {
            damageMultiplier = 1,
            speedMultiplier = 1,
            rangeMultiplier = 1,
            expMultiplier = 1,
            goldMultiplier = 1,
            cooldownMultiplier = 1,
            critChance = 0,
            maxHealth = 0
        },
        animator = Animator:new(),
        isMoving = false,
        isDead = false,
        facingDirection = DIR_DOWN,
        lastDirection = DIR_DOWN
    }, Player)
    
    player:loadAnimations()
    
    local Weapon = require("src.systems.weapon")
    player.weapons[1] = Weapon.Sword:new()
    
    return player
end

function Player:loadAnimations()
    self.animator:loadSpritesheet("idle", "assets/images/player/Player_idle_w.png", 64, 128, 8, 4)
    self.animator:loadSpritesheet("run", "assets/images/player/Player_run_w.png", 64, 128, 8, 4)
    
    self.animator:defineAnimation("idle", "idle", 0.12, true)
    self.animator:defineAnimation("run", "run", 0.08, true)
    
    self.animator:setDirection(DIR_DOWN)
    self.animator:play("idle")
end

function Player:update(dt, map, enemies, gameTime)
    if self.isDead then
        return
    end
    
    self.level = math.floor(gameTime / 30) + 1
    self.equipmentSlot:unlockSlot("weapon", 3, self.level)
    self.equipmentSlot:unlockSlot("weapon", 4, self.level)
    self.equipmentSlot:unlockSlot("weapon", 5, self.level)
    self.equipmentSlot:unlockSlot("item", 3, self.level)
    self.equipmentSlot:unlockSlot("item", 4, self.level)
    self.equipmentSlot:unlockSlot("item", 5, self.level)
    
    local effects = self.equipmentSlot:getTotalEffects()
    
    local totalMaxHealth = 100 + (self.permanentBoosts.maxHealth or 0)
    if effects.maxHealth then
        totalMaxHealth = totalMaxHealth + effects.maxHealth
    end
    self.maxHealth = totalMaxHealth
    
    if effects.healthRegen then
        self.health = math.min(self.maxHealth, self.health + effects.healthRegen * dt)
    end
    
    if effects.shieldCooldown then
        self.shieldTimer = self.shieldTimer + dt
        if self.shieldTimer >= effects.shieldCooldown then
            self.hasShield = true
            self.shieldTimer = 0
        end
    end
    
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
    
    if dx ~= 0 or dy ~= 0 then
        local length = math.sqrt(dx * dx + dy * dy)
        dx = dx / length
        dy = dy / length
        self.isMoving = true
    else
        self.isMoving = false
    end
    
    if dx ~= 0 or dy ~= 0 then
        self:updateDirection(dx, dy)
    end
    
    local actualSpeed = self.speed * self.permanentBoosts.speedMultiplier
    if effects.speedMultiplier then
        actualSpeed = actualSpeed * effects.speedMultiplier
    end
    
    local newX = self.x + dx * actualSpeed * dt
    local newY = self.y + dy * actualSpeed * dt
    
    if map:isInBounds(newX, self.y, self.radius) then
        self.x = newX
    end
    if map:isInBounds(self.x, newY, self.radius) then
        self.y = newY
    end
    
    if self.invincibleTime > 0 then
        self.invincibleTime = self.invincibleTime - dt
    end
    
    local totalDamageMultiplier = self.permanentBoosts.damageMultiplier
    if effects.damageMultiplier then
        totalDamageMultiplier = totalDamageMultiplier * effects.damageMultiplier
    end
    
    local totalRangeMultiplier = self.permanentBoosts.rangeMultiplier
    if effects.rangeMultiplier then
        totalRangeMultiplier = totalRangeMultiplier * effects.rangeMultiplier
    end
    
    local totalCooldownMultiplier = self.permanentBoosts.cooldownMultiplier
    if effects.cooldownMultiplier then
        totalCooldownMultiplier = totalCooldownMultiplier * effects.cooldownMultiplier
    end
    
    for _, weapon in ipairs(self.weapons) do
        if weapon and weapon.update then
            local originalDamage = weapon.damage
            local originalRange = weapon.range
            local originalCooldown = weapon.cooldown
            
            weapon.damage = originalDamage * totalDamageMultiplier
            weapon.range = originalRange * totalRangeMultiplier
            weapon.cooldown = originalCooldown * totalCooldownMultiplier
            
            weapon:update(dt, self, enemies)
            
            weapon.damage = originalDamage
            weapon.range = originalRange
            weapon.cooldown = originalCooldown
        end
    end
    
    self:updateAnimation()
    self.animator:update(dt)
end

function Player:updateDirection(dx, dy)
    local absDx = math.abs(dx)
    local absDy = math.abs(dy)
    
    if absDx > absDy then
        if dx > 0 then
            self.facingDirection = DIR_RIGHT
        else
            self.facingDirection = DIR_LEFT
        end
    else
        if dy > 0 then
            self.facingDirection = DIR_DOWN
        else
            self.facingDirection = DIR_UP
        end
    end
    
    self.animator:setDirection(self.facingDirection)
end

function Player:updateAnimation()
    if self.isDead then
        return
    end
    
    if self.isMoving then
        self.animator:play("run")
    else
        self.animator:play("idle")
    end
end

function Player:draw()
    for _, weapon in ipairs(self.weapons) do
        if weapon and weapon.draw then
            weapon:draw(self)
        end
    end
    
    if self.invincibleTime > 0 and math.floor(self.invincibleTime * 10) % 2 == 0 then
        return
    end
    
    local frameW, frameH = self.animator:getFrameSize()
    local scale = 0.5
    local drawX = self.x - frameW * scale / 2
    local drawY = self.y - frameH * scale / 2
    
    self.animator:draw(drawX, drawY, scale)
    
    if self.hasShield then
        love.graphics.setColor(0, 0.5, 1, 0.5)
        love.graphics.circle("line", self.x, self.y, self.radius + 5)
    end
    
    love.graphics.setColor(1, 0, 0, 1)
    love.graphics.rectangle("fill", self.x - 20, self.y - 40, 40, 4)
    love.graphics.setColor(0, 1, 0, 1)
    love.graphics.rectangle("fill", self.x - 20, self.y - 40, 40 * (self.health / self.maxHealth), 4)
end

function Player:takeDamage(damage, enemy)
    if self.isDead then return true end
    if self.invincibleTime > 0 then
        return false
    end
    
    local effects = self.equipmentSlot:getTotalEffects()
    
    local totalDodgeChance = self.permanentBoosts.dodgeChance or 0
    if effects.dodgeChance then
        totalDodgeChance = totalDodgeChance + effects.dodgeChance
    end
    if math.random() < totalDodgeChance then
        return false
    end
    
    if self.hasShield then
        self.hasShield = false
        return false
    end
    
    local actualDamage = damage
    if effects.damageReduction then
        actualDamage = damage * (1 - effects.damageReduction)
    end
    
    self.health = self.health - actualDamage
    self.invincibleTime = 1
    
    if self.health <= 0 then
        self.isDead = true
    end
    
    if effects.thornsPercent and enemy then
        enemy:takeDamage(damage * effects.thornsPercent)
    end
    
    return self.health <= 0
end

function Player:getTotalExpMultiplier()
    local effects = self.equipmentSlot:getTotalEffects()
    local total = self.permanentBoosts.expMultiplier
    if effects.expMultiplier then
        total = total * effects.expMultiplier
    end
    return total
end

function Player:getTotalGoldMultiplier()
    local effects = self.equipmentSlot:getTotalEffects()
    local total = self.permanentBoosts.goldMultiplier
    if effects.goldMultiplier then
        total = total * effects.goldMultiplier
    end
    return total
end

return Player
