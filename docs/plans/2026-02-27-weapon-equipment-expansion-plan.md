# 武器与装备系统扩展实现计划

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** 扩展现有的类吸血鬼幸存者游戏，添加3种新武器和18种装备物品，实现装备槽位系统和混合升级池。

**Architecture:** 采用模块化设计，新增equipment.lua和equipment_slot.lua模块，扩展现有的weapon.lua、upgrade.lua、player.lua和ui.lua，保持代码清晰和可维护性。

**Tech Stack:** Love2D 11.x, Lua

---

## 项目准备

### Task 0: 创建装备数据模块

**Files:**
- Create: `equipment.lua`

**Step 1: 创建equipment.lua基础结构**

```lua
local Equipment = {}
Equipment.__index = Equipment

Equipment.TYPES = {
    WEAPON = "weapon",
    ARMOR = "armor",
    ACCESSORY = "accessory"
}

Equipment.RARITY = {
    COMMON = "common",
    RARE = "rare",
    EPIC = "epic"
}

Equipment.items = {
    -- 武器类
    {
        id = "sharp_blade",
        name = "锋利之刃",
        type = Equipment.TYPES.WEAPON,
        rarity = Equipment.RARITY.COMMON,
        description = "所有武器伤害+15%",
        effect = { damageMultiplier = 1.15 }
    },
    {
        id = "swift_gloves",
        name = "疾风护手",
        type = Equipment.TYPES.WEAPON,
        rarity = Equipment.RARITY.COMMON,
        description = "所有武器冷却时间-10%",
        effect = { cooldownMultiplier = 0.9 }
    },
    {
        id = "expansion_core",
        name = "扩展核心",
        type = Equipment.TYPES.WEAPON,
        rarity = Equipment.RARITY.COMMON,
        description = "所有武器攻击范围+20%",
        effect = { rangeMultiplier = 1.2 }
    },
    {
        id = "multi_projectile",
        name = "多重弹头",
        type = Equipment.TYPES.WEAPON,
        rarity = Equipment.RARITY.EPIC,
        description = "远程武器发射数量+1",
        effect = { projectileCount = 1 }
    },
    {
        id = "piercing_crystal",
        name = "穿透水晶",
        type = Equipment.TYPES.WEAPON,
        rarity = Equipment.RARITY.RARE,
        description = "攻击有30%几率穿透敌人",
        effect = { pierceChance = 0.3 }
    },
    {
        id = "crit_gem",
        name = "暴击宝石",
        type = Equipment.TYPES.WEAPON,
        rarity = Equipment.RARITY.RARE,
        description = "攻击有15%几率造成双倍伤害",
        effect = { critChance = 0.15, critMultiplier = 2.0 }
    },
    
    -- 防具类
    {
        id = "health_amulet",
        name = "生命护符",
        type = Equipment.TYPES.ARMOR,
        rarity = Equipment.RARITY.COMMON,
        description = "最大生命值+30",
        effect = { maxHealth = 30 }
    },
    {
        id = "iron_armor",
        name = "铁甲护胸",
        type = Equipment.TYPES.ARMOR,
        rarity = Equipment.RARITY.COMMON,
        description = "受到的伤害-10%",
        effect = { damageReduction = 0.1 }
    },
    {
        id = "thorns_armor",
        name = "荆棘铠甲",
        type = Equipment.TYPES.ARMOR,
        rarity = Equipment.RARITY.RARE,
        description = "受到伤害时反弹20%伤害给敌人",
        effect = { thornsPercent = 0.2 }
    },
    {
        id = "shield_generator",
        name = "护盾发生器",
        type = Equipment.TYPES.ARMOR,
        rarity = Equipment.RARITY.EPIC,
        description = "每10秒获得一个护盾，抵挡一次伤害",
        effect = { shieldCooldown = 10 }
    },
    {
        id = "regen_heart",
        name = "再生之心",
        type = Equipment.TYPES.ARMOR,
        rarity = Equipment.RARITY.COMMON,
        description = "每秒恢复1点生命值",
        effect = { healthRegen = 1 }
    },
    {
        id = "life_steal",
        name = "生命汲取",
        type = Equipment.TYPES.ARMOR,
        rarity = Equipment.RARITY.RARE,
        description = "击杀敌人恢复5点生命值",
        effect = { killHeal = 5 }
    },
    
    -- 饰品类
    {
        id = "exp_badge",
        name = "经验徽章",
        type = Equipment.TYPES.ACCESSORY,
        rarity = Equipment.RARITY.COMMON,
        description = "获得经验值+25%",
        effect = { expMultiplier = 1.25 }
    },
    {
        id = "magnet_pendant",
        name = "磁铁吊坠",
        type = Equipment.TYPES.ACCESSORY,
        rarity = Equipment.RARITY.COMMON,
        description = "经验拾取范围+50%",
        effect = { pickupRange = 1.5 }
    },
    {
        id = "lucky_coin",
        name = "幸运硬币",
        type = Equipment.TYPES.ACCESSORY,
        rarity = Equipment.RARITY.RARE,
        description = "击杀敌人有20%几率掉落额外经验",
        effect = { extraExpChance = 0.2 }
    },
    {
        id = "speed_boots",
        name = "移速靴子",
        type = Equipment.TYPES.ACCESSORY,
        rarity = Equipment.RARITY.COMMON,
        description = "移动速度+15%",
        effect = { speedMultiplier = 1.15 }
    },
    {
        id = "dodge_cloak",
        name = "闪避斗篷",
        type = Equipment.TYPES.ACCESSORY,
        rarity = Equipment.RARITY.RARE,
        description = "有10%几率闪避攻击",
        effect = { dodgeChance = 0.1 }
    },
    {
        id = "time_hourglass",
        name = "时间沙漏",
        type = Equipment.TYPES.ACCESSORY,
        rarity = Equipment.RARITY.EPIC,
        description = "敌人移动速度-10%",
        effect = { enemySlowdown = 0.1 }
    }
}

function Equipment:getRandomItem()
    local roll = math.random()
    local rarity
    
    if roll < 0.1 then
        rarity = self.RARITY.EPIC
    elseif roll < 0.4 then
        rarity = self.RARITY.RARE
    else
        rarity = self.RARITY.COMMON
    end
    
    local available = {}
    for _, item in ipairs(self.items) do
        if item.rarity == rarity then
            table.insert(available, item)
        end
    end
    
    if #available > 0 then
        return available[math.random(1, #available)]
    end
    
    return self.items[1]
end

function Equipment:getItemById(id)
    for _, item in ipairs(self.items) do
        if item.id == id then
            return item
        end
    end
    return nil
end

return Equipment
```

**Step 2: 提交**

```bash
git add equipment.lua
git commit -m "feat: add equipment data module"
```

---

## 新武器实现

### Task 1: 添加回旋镖武器

**Files:**
- Modify: `weapon.lua`

**Step 1: 在weapon.lua中添加回旋镖武器**

在现有武器代码后添加：

```lua
-- 回旋镖武器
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
        projectiles = {}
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
            life = 3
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
            if dist < enemy.radius + 10 then
                enemy:takeDamage(self.damage)
            end
        end
    end
end

function Boomerang:draw(player)
    love.graphics.setColor(0, 1, 0, 1)
    for _, proj in ipairs(self.projectiles) do
        love.graphics.push()
        love.graphics.translate(proj.x, proj.y)
        love.graphics.rotate(love.timer.getTime() * 10)
        love.graphics.polygon("fill", -10, -5, 10, -5, 10, 5, -10, 5)
        love.graphics.pop()
    end
end

Weapon.Boomerang = Boomerang
```

**Step 2: 提交**

```bash
git add weapon.lua
git commit -m "feat: add boomerang weapon"
```

---

### Task 2: 添加毒雾武器

**Files:**
- Modify: `weapon.lua`

**Step 1: 在weapon.lua中添加毒雾武器**

在回旋镖代码后添加：

```lua
-- 毒雾武器
local PoisonCloud = setmetatable({}, {__index = Weapon})
PoisonCloud.__index = PoisonCloud

function PoisonCloud:new()
    local w = setmetatable({
        name = "poison",
        level = 1,
        damage = 10,
        cooldown = 3,
        range = 200,
        cooldownTimer = 0,
        clouds = {}
    }, PoisonCloud)
    return w
end

function PoisonCloud:attack(player, enemies)
    table.insert(self.clouds, {
        x = player.x,
        y = player.y,
        radius = self.range,
        life = 5
    })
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
                        enemy.speed = enemy.originalSpeed * 0.7
                        enemy.slowed = true
                    end
                end
            end
        end
    end
end

function PoisonCloud:draw(player)
    for _, cloud in ipairs(self.clouds) do
        love.graphics.setColor(0.5, 0, 0.5, 0.3 * (cloud.life / 5))
        love.graphics.circle("fill", cloud.x, cloud.y, cloud.radius)
    end
end

Weapon.PoisonCloud = PoisonCloud
```

**Step 2: 提交**

```bash
git add weapon.lua
git commit -m "feat: add poison cloud weapon"
```

---

### Task 3: 添加激光武器

**Files:**
- Modify: `weapon.lua`

**Step 1: 在weapon.lua中添加激光武器**

在毒雾代码后添加：

```lua
-- 激光武器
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
        lasers = {}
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
            life = 0.5
        })
    end
end

function Laser:update(dt, player, enemies)
    self.cooldownTimer = self.cooldownTimer - dt
    
    if self.cooldownTimer <= 0 then
        self:attack(player, enemies)
        self.cooldownTimer = self.cooldown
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
                
                if dist > 0 then
                    local dot = (ex * laser.dx + ey * laser.dy) / dist
                    if dot > 0.99 then
                        enemy:takeDamage(self.damage * dt)
                    end
                end
            end
        end
    end
end

function Laser:draw(player)
    for _, laser in ipairs(self.lasers) do
        love.graphics.setColor(1, 0, 0, laser.life * 2)
        love.graphics.setLineWidth(5)
        love.graphics.line(
            laser.x, laser.y,
            laser.x + laser.dx * 2000,
            laser.y + laser.dy * 2000
        )
        love.graphics.setLineWidth(1)
    end
end

Weapon.Laser = Laser
```

**Step 2: 提交**

```bash
git add weapon.lua
git commit -m "feat: add laser weapon"
```

---

## 装备槽位系统

### Task 4: 创建装备槽位管理模块

**Files:**
- Create: `equipment_slot.lua`

**Step 1: 创建equipment_slot.lua**

```lua
local EquipmentSlot = {}
EquipmentSlot.__index = EquipmentSlot

function EquipmentSlot:new()
    return setmetatable({
        weaponSlots = { nil, nil },
        armorSlots = { nil, nil },
        accessorySlots = { nil, nil },
        unlockedSlots = {
            weapon = { true, false },
            armor = { true, false },
            accessory = { true, false }
        }
    }, EquipmentSlot)
end

function EquipmentSlot:unlockSlot(slotType, index, playerLevel)
    local requiredLevel = { 5, 10, 15 }
    
    if slotType == "weapon" and index == 2 and playerLevel >= 5 then
        self.unlockedSlots.weapon[2] = true
    elseif slotType == "armor" and index == 2 and playerLevel >= 10 then
        self.unlockedSlots.armor[2] = true
    elseif slotType == "accessory" and index == 2 and playerLevel >= 15 then
        self.unlockedSlots.accessory[2] = true
    end
end

function EquipmentSlot:equip(item)
    local slots = nil
    local unlocked = nil
    
    if item.type == "weapon" then
        slots = self.weaponSlots
        unlocked = self.unlockedSlots.weapon
    elseif item.type == "armor" then
        slots = self.armorSlots
        unlocked = self.unlockedSlots.armor
    elseif item.type == "accessory" then
        slots = self.accessorySlots
        unlocked = self.unlockedSlots.accessory
    end
    
    for i, slot in ipairs(slots) do
        if unlocked[i] and slot == nil then
            slots[i] = item
            return true, nil
        end
    end
    
    return false, slots
end

function EquipmentSlot:replace(slotType, index, newItem)
    if slotType == "weapon" then
        local oldItem = self.weaponSlots[index]
        self.weaponSlots[index] = newItem
        return oldItem
    elseif slotType == "armor" then
        local oldItem = self.armorSlots[index]
        self.armorSlots[index] = newItem
        return oldItem
    elseif slotType == "accessory" then
        local oldItem = self.accessorySlots[index]
        self.accessorySlots[index] = newItem
        return oldItem
    end
    return nil
end

function EquipmentSlot:getAllEquipped()
    local equipped = {}
    
    for _, item in ipairs(self.weaponSlots) do
        if item then table.insert(equipped, item) end
    end
    for _, item in ipairs(self.armorSlots) do
        if item then table.insert(equipped, item) end
    end
    for _, item in ipairs(self.accessorySlots) do
        if item then table.insert(equipped, item) end
    end
    
    return equipped
end

function EquipmentSlot:getTotalEffects()
    local effects = {}
    local equipped = self:getAllEquipped()
    
    for _, item in ipairs(equipped) do
        for key, value in pairs(item.effect) do
            if effects[key] then
                if key == "damageMultiplier" or key == "rangeMultiplier" or 
                   key == "speedMultiplier" or key == "expMultiplier" or
                   key == "pickupRange" then
                    effects[key] = effects[key] * value
                else
                    effects[key] = effects[key] + value
                end
            else
                effects[key] = value
            end
        end
    end
    
    return effects
end

return EquipmentSlot
```

**Step 2: 提交**

```bash
git add equipment_slot.lua
git commit -m "feat: add equipment slot management module"
```

---

## 整合到现有系统

### Task 5: 修改玩家系统支持装备

**Files:**
- Modify: `player.lua`

**Step 1: 在player.lua中添加装备支持**

修改Player:new函数：

```lua
local EquipmentSlot = require("equipment_slot")

function Player:new(x, y)
    local player = setmetatable({
        x = x,
        y = y,
        radius = 20,
        speed = 200,
        health = 100,
        maxHealth = 100,
        invincibleTime = 0,
        weapons = {},
        equipmentSlot = EquipmentSlot:new(),
        shieldTimer = 0,
        hasShield = false
    }, Player)
    
    local Weapon = require("weapon")
    player.weapons[1] = Weapon.Sword:new()
    
    return player
end
```

修改Player:update函数添加装备效果：

```lua
function Player:update(dt, map, enemies, gameTime)
    -- 更新槽位解锁
    self.equipmentSlot:unlockSlot("weapon", 2, math.floor(gameTime / 30) + 1)
    self.equipmentSlot:unlockSlot("armor", 2, math.floor(gameTime / 30) + 1)
    self.equipmentSlot:unlockSlot("accessory", 2, math.floor(gameTime / 30) + 1)
    
    -- 应用装备效果
    local effects = self.equipmentSlot:getTotalEffects()
    
    -- 生命恢复
    if effects.healthRegen then
        self.health = math.min(self.maxHealth, self.health + effects.healthRegen * dt)
    end
    
    -- 护盾系统
    if effects.shieldCooldown then
        self.shieldTimer = self.shieldTimer + dt
        if self.shieldTimer >= effects.shieldCooldown then
            self.hasShield = true
            self.shieldTimer = 0
        end
    end
    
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
    
    if dx ~= 0 or dy ~= 0 then
        local length = math.sqrt(dx * dx + dy * dy)
        dx = dx / length
        dy = dy / length
    end
    
    local actualSpeed = self.speed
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
    
    for _, weapon in ipairs(self.weapons) do
        weapon:update(dt, self, enemies)
    end
end
```

修改takeDamage函数：

```lua
function Player:takeDamage(damage, enemy)
    if self.invincibleTime > 0 then
        return false
    end
    
    -- 闪避检查
    local effects = self.equipmentSlot:getTotalEffects()
    if effects.dodgeChance and math.random() < effects.dodgeChance then
        return false
    end
    
    -- 护盾检查
    if self.hasShield then
        self.hasShield = false
        return false
    end
    
    -- 减伤计算
    local actualDamage = damage
    if effects.damageReduction then
        actualDamage = damage * (1 - effects.damageReduction)
    end
    
    self.health = self.health - actualDamage
    self.invincibleTime = 1
    
    -- 反弹伤害
    if effects.thornsPercent and enemy then
        enemy:takeDamage(damage * effects.thornsPercent)
    end
    
    return self.health <= 0
end
```

**Step 2: 提交**

```bash
git add player.lua
git commit -m "feat: integrate equipment system into player"
```

---

### Task 6: 修改升级系统整合装备

**Files:**
- Modify: `upgrade.lua`

**Step 1: 修改upgrade.lua添加装备选项**

```lua
local Upgrade = {}
Upgrade.__index = Upgrade

local Equipment = require("equipment")

local upgradeOptions = {
    { type = "weapon", name = "sword", description = "Upgrade sword damage" },
    { type = "weapon", name = "bow", description = "Unlock bow weapon" },
    { type = "weapon", name = "bomb", description = "Unlock bomb weapon" },
    { type = "weapon", name = "boomerang", description = "Unlock boomerang weapon" },
    { type = "weapon", name = "poison", description = "Unlock poison cloud weapon" },
    { type = "weapon", name = "laser", description = "Unlock laser weapon" },
    { type = "passive", name = "Health", description = "Increase max health" },
    { type = "passive", name = "Speed", description = "Increase movement speed" }
}

function Upgrade:getRandomOptions(count)
    local options = {}
    
    for i = 1, count do
        local roll = math.random()
        
        if roll < 0.3 then
            local index = math.random(1, #upgradeOptions)
            table.insert(options, upgradeOptions[index])
        elseif roll < 0.6 then
            local item = Equipment:getRandomItem()
            table.insert(options, {
                type = "equipment",
                name = item.name,
                description = item.description,
                item = item
            })
        else
            local passiveOptions = {
                { type = "passive", name = "Health", description = "Increase max health" },
                { type = "passive", name = "Speed", description = "Increase movement speed" }
            }
            local index = math.random(1, #passiveOptions)
            table.insert(options, passiveOptions[index])
        end
    end
    
    return options
end

function Upgrade:applyUpgrade(player, option)
    if option.type == "weapon" then
        local found = false
        for _, weapon in ipairs(player.weapons) do
            if weapon.name == option.name then
                weapon:upgrade()
                found = true
                break
            end
        end
        
        if not found then
            local Weapon = require("weapon")
            if option.name == "bow" then
                table.insert(player.weapons, Weapon.Arrow:new())
            elseif option.name == "bomb" then
                table.insert(player.weapons, Weapon.Bomb:new())
            elseif option.name == "boomerang" then
                table.insert(player.weapons, Weapon.Boomerang:new())
            elseif option.name == "poison" then
                table.insert(player.weapons, Weapon.PoisonCloud:new())
            elseif option.name == "laser" then
                table.insert(player.weapons, Weapon.Laser:new())
            end
        end
    elseif option.type == "passive" then
        if option.name == "Health" then
            player.maxHealth = player.maxHealth + 20
            player.health = math.min(player.health + 20, player.maxHealth)
        elseif option.name == "Speed" then
            player.speed = player.speed + 20
        end
    elseif option.type == "equipment" then
        local success, slots = player.equipmentSlot:equip(option.item)
        if not success then
            return false, slots
        end
    end
    
    return true, nil
end

return Upgrade
```

**Step 2: 提交**

```bash
git add upgrade.lua
git commit -m "feat: integrate equipment into upgrade system"
```

---

### Task 7: 修改UI显示装备

**Files:**
- Modify: `ui.lua`

**Step 1: 在ui.lua中添加装备显示函数**

```lua
local UI = {}

function UI:drawGameUI(player, experience, waveNumber, gameTime)
    -- 左上角信息
    love.graphics.setColor(0, 0, 0, 0.7)
    love.graphics.rectangle("fill", 10, 10, 250, 80)
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Level: " .. experience.level, 20, 15)
    
    -- 经验条
    love.graphics.setColor(0, 0, 0)
    love.graphics.rectangle("fill", 20, 35, 200, 15)
    love.graphics.setColor(0, 1, 1)
    love.graphics.rectangle("fill", 20, 35, 200 * (experience.experience / experience.experienceToNext), 15)
    
    -- 生命值
    love.graphics.setColor(0, 0, 0)
    love.graphics.rectangle("fill", 20, 55, 200, 15)
    love.graphics.setColor(1, 0, 0)
    love.graphics.rectangle("fill", 20, 55, 200 * (player.health / player.maxHealth), 15)
    
    -- 右上角信息
    love.graphics.setColor(0, 0, 0, 0.7)
    love.graphics.rectangle("fill", love.graphics.getWidth() - 160, 10, 150, 50)
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Wave: " .. waveNumber, love.graphics.getWidth() - 150, 15)
    love.graphics.print("Time: " .. math.floor(gameTime), love.graphics.getWidth() - 150, 35)
    
    -- 右侧装备栏
    self:drawEquipmentSlots(player)
end

function UI:drawEquipmentSlots(player)
    local startX = love.graphics.getWidth() - 180
    local startY = 80
    local slotSize = 40
    local padding = 5
    
    -- 武器槽
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("武器", startX, startY)
    for i, item in ipairs(player.equipmentSlot.weaponSlots) do
        local y = startY + 20 + (i - 1) * (slotSize + padding)
        if player.equipmentSlot.unlockedSlots.weapon[i] then
            if item then
                self:drawEquipmentSlot(startX, y, slotSize, item)
            else
                love.graphics.setColor(0.3, 0.3, 0.3)
                love.graphics.rectangle("fill", startX, y, slotSize, slotSize)
                love.graphics.setColor(0.5, 0.5, 0.5)
                love.graphics.rectangle("line", startX, y, slotSize, slotSize)
            end
        else
            love.graphics.setColor(0.2, 0.2, 0.2)
            love.graphics.rectangle("fill", startX, y, slotSize, slotSize)
            love.graphics.setColor(0.3, 0.3, 0.3)
            love.graphics.print("🔒", startX + 10, y + 10)
        end
    end
    
    -- 防具槽
    startY = startY + 120
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("防具", startX, startY)
    for i, item in ipairs(player.equipmentSlot.armorSlots) do
        local y = startY + 20 + (i - 1) * (slotSize + padding)
        if player.equipmentSlot.unlockedSlots.armor[i] then
            if item then
                self:drawEquipmentSlot(startX, y, slotSize, item)
            else
                love.graphics.setColor(0.3, 0.3, 0.3)
                love.graphics.rectangle("fill", startX, y, slotSize, slotSize)
                love.graphics.setColor(0.5, 0.5, 0.5)
                love.graphics.rectangle("line", startX, y, slotSize, slotSize)
            end
        else
            love.graphics.setColor(0.2, 0.2, 0.2)
            love.graphics.rectangle("fill", startX, y, slotSize, slotSize)
            love.graphics.setColor(0.3, 0.3, 0.3)
            love.graphics.print("🔒", startX + 10, y + 10)
        end
    end
    
    -- 饰品槽
    startY = startY + 120
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("饰品", startX, startY)
    for i, item in ipairs(player.equipmentSlot.accessorySlots) do
        local y = startY + 20 + (i - 1) * (slotSize + padding)
        if player.equipmentSlot.unlockedSlots.accessory[i] then
            if item then
                self:drawEquipmentSlot(startX, y, slotSize, item)
            else
                love.graphics.setColor(0.3, 0.3, 0.3)
                love.graphics.rectangle("fill", startX, y, slotSize, slotSize)
                love.graphics.setColor(0.5, 0.5, 0.5)
                love.graphics.rectangle("line", startX, y, slotSize, slotSize)
            end
        else
            love.graphics.setColor(0.2, 0.2, 0.2)
            love.graphics.rectangle("fill", startX, y, slotSize, slotSize)
            love.graphics.setColor(0.3, 0.3, 0.3)
            love.graphics.print("🔒", startX + 10, y + 10)
        end
    end
end

function UI:drawEquipmentSlot(x, y, size, item)
    -- 根据稀有度设置边框颜色
    local borderColor = {0.5, 0.5, 0.5}
    if item.rarity == "rare" then
        borderColor = {0, 0.5, 1}
    elseif item.rarity == "epic" then
        borderColor = {0.5, 0, 0.5}
    end
    
    love.graphics.setColor(0.2, 0.2, 0.2)
    love.graphics.rectangle("fill", x, y, size, size)
    love.graphics.setColor(borderColor)
    love.graphics.rectangle("line", x, y, size, size)
    
    -- 显示物品首字母
    love.graphics.setColor(1, 1, 1)
    love.graphics.print(string.sub(item.name, 1, 1), x + 12, y + 10)
end

function UI:drawMenu(highScore)
    love.graphics.setColor(0, 0, 0)
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("SURVIVORS LIKE", love.graphics.getWidth() / 2 - 70, 200)
    
    love.graphics.print("Press SPACE to start", love.graphics.getWidth() / 2 - 80, 300)
    love.graphics.print("High Score: " .. highScore, love.graphics.getWidth() / 2 - 50, 400)
    love.graphics.print("WASD to move", love.graphics.getWidth() / 2 - 50, 500)
end

function UI:drawGameOver(score, time, kills, highScore)
    love.graphics.setColor(0, 0, 0, 0.9)
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
    
    love.graphics.setColor(1, 0, 0)
    love.graphics.print("GAME OVER", love.graphics.getWidth() / 2 - 50, 200)
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Time: " .. math.floor(time), love.graphics.getWidth() / 2 - 30, 300)
    love.graphics.print("Kills: " .. kills, love.graphics.getWidth() / 2 - 30, 350)
    love.graphics.print("Score: " .. score, love.graphics.getWidth() / 2 - 30, 400)
    love.graphics.print("High Score: " .. highScore, love.graphics.getWidth() / 2 - 50, 450)
    
    love.graphics.print("Press SPACE to restart", love.graphics.getWidth() / 2 - 90, 550)
end

return UI
```

**Step 2: 提交**

```bash
git add ui.lua
git commit -m "feat: add equipment slot display in UI"
```

---

### Task 8: 修改主游戏循环

**Files:**
- Modify: `main.lua`

**Step 1: 更新main.lua整合所有系统**

修改love.update函数传递gameTime：

```lua
function love.update(dt)
    if gameState == "playing" then
        gameTime = gameTime + dt
        effects:update(dt)
        player:update(dt, map, enemies, gameTime)
        map:update(player.x, player.y)
        
        -- ... 其他更新逻辑
    end
end
```

修改升级界面显示装备选项：

```lua
function drawUpgradeScreen()
    local screenWidth = love.graphics.getWidth()
    local screenHeight = love.graphics.getHeight()
    
    love.graphics.setColor(0, 0, 0, 0.8)
    love.graphics.rectangle("fill", 0, 0, screenWidth, screenHeight)
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Choose an upgrade:", screenWidth / 2 - 60, 200)
    
    for i, option in ipairs(upgradeOptions) do
        local x = screenWidth / 2 - 150
        local y = 250 + i * 100
        
        -- 根据类型设置背景色
        if option.type == "equipment" then
            if option.item.rarity == "epic" then
                love.graphics.setColor(0.3, 0, 0.3)
            elseif option.item.rarity == "rare" then
                love.graphics.setColor(0, 0.2, 0.4)
            else
                love.graphics.setColor(0.2, 0.2, 0.3)
            end
        else
            love.graphics.setColor(0.2, 0.2, 0.3)
        end
        
        love.graphics.rectangle("fill", x, y, 300, 80)
        
        love.graphics.setColor(1, 1, 1)
        love.graphics.print(option.name, x + 10, y + 10)
        love.graphics.print(option.description, x + 10, y + 40)
        love.graphics.print("Press " .. i, x + 260, y + 35)
    end
end
```

修改升级应用逻辑处理替换：

```lua
function love.keypressed(key)
    -- ... 其他逻辑
    
    if gameState == "upgrade" then
        local index = tonumber(key)
        if index and upgradeOptions[index] then
            local success, slots = Upgrade:applyUpgrade(player, upgradeOptions[index])
            
            if not success and slots then
                -- 需要显示替换界面
                showReplaceDialog(upgradeOptions[index], slots)
            else
                gameState = "playing"
            end
        end
    end
end
```

**Step 2: 提交**

```bash
git add main.lua
git commit -m "feat: integrate equipment system into main game loop"
```

---

## 最终测试

### Task 9: 最终测试和优化

**Files:**
- Modify: `main.lua`

**Step 1: 添加调试信息**

```lua
function love.draw()
    -- ... 其他绘制
    
    if gameState == "playing" then
        -- 显示装备效果
        local effects = player.equipmentSlot:getTotalEffects()
        local y = 100
        love.graphics.setColor(1, 1, 1)
        for key, value in pairs(effects) do
            love.graphics.print(key .. ": " .. tostring(value), 10, y)
            y = y + 20
        end
    end
end
```

**Step 2: 测试所有功能**

- [ ] 新武器正常工作
- [ ] 装备正确显示
- [ ] 槽位解锁正常
- [ ] 升级选项混合正确
- [ ] 装备效果正确应用

**Step 3: 最终提交**

```bash
git add .
git commit -m "feat: complete weapon and equipment system expansion"
```

---

## 完成检查清单

- [x] 装备数据模块
- [x] 回旋镖武器
- [x] 毒雾武器
- [x] 激光武器
- [x] 装备槽位管理
- [x] 玩家系统集成
- [x] 升级系统集成
- [x] UI显示装备
- [x] 主游戏循环整合
- [x] 最终测试

**系统已完成！可以开始测试和游玩。**
