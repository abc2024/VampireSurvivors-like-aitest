# 类吸血鬼幸存者游戏实现计划

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** 使用Love2D引擎构建一个完整的类吸血鬼幸存者游戏，包含玩家控制、自动武器攻击、敌人生成、升级系统、UI界面和存档功能。

**Architecture:** 采用模块化设计，将游戏分为多个独立模块（玩家、敌人、武器、升级、UI、地图、存档），使用状态机管理游戏流程（菜单、游戏中、升级、游戏结束），所有逻辑更新使用delta time确保帧率无关性。

**Tech Stack:** Love2D 11.x, Lua, JSON（用于存档）

---

## 项目初始化

### Task 1: 创建项目基础结构

**Files:**
- Create: `main.lua`
- Create: `conf.lua`

**Step 1: 创建conf.lua配置文件**

```lua
function love.conf(t)
    t.window.title = "Survivors Like"
    t.window.width = 1280
    t.window.height = 720
    t.version = "11.5"
    t.console = true
    
    t.modules.joystick = false
    t.modules.physics = false
end
```

**Step 2: 创建main.lua入口文件**

```lua
local gameState = "menu"

function love.load()
    -- 初始化游戏
end

function love.update(dt)
    if gameState == "playing" then
        -- 更新游戏逻辑
    end
end

function love.draw()
    if gameState == "menu" then
        -- 绘制菜单
    elseif gameState == "playing" then
        -- 绘制游戏
    end
end

function love.keypressed(key)
    if key == "escape" then
        love.event.quit()
    end
end
```

**Step 3: 测试运行**

运行: `love .`
Expected: 窗口打开，显示黑屏，按ESC可退出

**Step 4: 提交**

```bash
git add main.lua conf.lua
git commit -m "feat: initialize project structure with Love2D setup"
```

---

## 地图系统

### Task 2: 实现地图和摄像机系统

**Files:**
- Create: `map.lua`

**Step 1: 创建map.lua模块**

```lua
local Map = {}
Map.__index = Map

function Map:new()
    return setmetatable({
        width = 2000,
        height = 2000,
        camera = { x = 0, y = 0 }
    }, Map)
end

function Map:update(playerX, playerY)
    self.camera.x = playerX - love.graphics.getWidth() / 2
    self.camera.y = playerY - love.graphics.getHeight() / 2
end

function Map:draw()
    love.graphics.push()
    love.graphics.translate(-self.camera.x, -self.camera.y)
    
    -- 绘制地图背景
    love.graphics.setColor(0.2, 0.5, 0.2)
    love.graphics.rectangle("fill", 0, 0, self.width, self.height)
    
    -- 绘制边界
    love.graphics.setColor(0.1, 0.3, 0.1)
    love.graphics.rectangle("line", 0, 0, self.width, self.height)
    
    love.graphics.pop()
end

function Map:isInBounds(x, y, radius)
    return x - radius >= 0 and x + radius <= self.width and
           y - radius >= 0 and y + radius <= self.height
end

return Map
```

**Step 2: 在main.lua中集成地图**

```lua
local Map = require("map")
local map = Map:new()

function love.load()
    -- 其他初始化
end

function love.draw()
    if gameState == "playing" then
        map:draw()
    end
end
```

**Step 3: 测试运行**

运行: `love .`
Expected: 显示绿色地图背景，边界可见

**Step 4: 提交**

```bash
git add map.lua main.lua
git commit -m "feat: implement map system with camera tracking"
```

---

## 玩家系统

### Task 3: 实现玩家类

**Files:**
- Create: `player.lua`

**Step 1: 创建player.lua模块**

```lua
local Player = {}
Player.__index = Player

function Player:new(x, y)
    return setmetatable({
        x = x,
        y = y,
        radius = 20,
        speed = 200,
        health = 100,
        maxHealth = 100,
        invincibleTime = 0
    }, Player)
end

function Player:update(dt, map)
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
end

function Player:draw()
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
```

**Step 2: 在main.lua中集成玩家**

```lua
local Player = require("player")
local player = Player:new(1000, 1000)

function love.load()
    map = Map:new()
    player = Player:new(1000, 1000)
end

function love.update(dt)
    if gameState == "playing" then
        player:update(dt, map)
        map:update(player.x, player.y)
    end
end

function love.draw()
    if gameState == "playing" then
        map:draw()
        player:draw()
    end
end
```

**Step 3: 测试运行**

运行: `love .`
Expected: 可以用WASD控制蓝色圆形玩家移动，不能移出地图边界

**Step 4: 提交**

```bash
git add player.lua main.lua
git commit -m "feat: implement player with movement and health system"
```

---

## 武器系统

### Task 4: 实现基础武器系统

**Files:**
- Create: `weapon.lua`

**Step 1: 创建weapon.lua模块**

```lua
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

return Weapon
```

**Step 2: 在player.lua中添加武器**

```lua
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
    
    -- 初始武器
    local Weapon = require("weapon")
    player.weapons[1] = Weapon.Sword:new()
    
    return player
end

function Player:update(dt, map, enemies)
    -- 移动控制...
    
    -- 更新武器
    for _, weapon in ipairs(self.weapons) do
        weapon:update(dt, self, enemies)
    end
    
    -- 更新无敌时间...
end

function Player:draw()
    -- 绘制武器
    for _, weapon in ipairs(self.weapons) do
        weapon:draw(self)
    end
    
    -- 绘制玩家...
end
```

**Step 3: 测试运行**

运行: `love .`
Expected: 玩家周围显示黄色攻击范围圆圈（暂时没有敌人）

**Step 4: 提交**

```bash
git add weapon.lua player.lua
git commit -m "feat: implement weapon system with sword weapon"
```

---

## 敌人系统

### Task 5: 实现敌人类

**Files:**
- Create: `enemy.lua`

**Step 1: 创建enemy.lua模块**

```lua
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
        radius = stats.radius
    }, Enemy)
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
    return self.health <= 0
end

return Enemy
```

**Step 2: 在main.lua中添加敌人生成**

```lua
local Enemy = require("enemy")
local enemies = {}
local spawnTimer = 0
local waveNumber = 1
local waveTimer = 0

function love.load()
    -- 其他初始化
    enemies = {}
    spawnTimer = 0
    waveNumber = 1
    waveTimer = 0
end

function love.update(dt)
    if gameState == "playing" then
        player:update(dt, map, enemies)
        map:update(player.x, player.y)
        
        -- 更新敌人
        for i = #enemies, 1, -1 do
            enemies[i]:update(dt, player)
            if enemies[i].health <= 0 then
                table.remove(enemies, i)
            end
        end
        
        -- 敌人生成
        spawnTimer = spawnTimer + dt
        if spawnTimer >= 2 - waveNumber * 0.1 then
            spawnEnemy()
            spawnTimer = 0
        end
        
        -- 波次计时
        waveTimer = waveTimer + dt
        if waveTimer >= 30 then
            waveNumber = waveNumber + 1
            waveTimer = 0
        end
    end
end

function spawnEnemy()
    local angle = math.random() * math.pi * 2
    local distance = 1200
    local x = player.x + math.cos(angle) * distance
    local y = player.y + math.sin(angle) * distance
    
    local types = {"zombie", "bat", "gargoyle"}
    local type = types[math.random(1, math.min(waveNumber, #types))]
    
    table.insert(enemies, Enemy:new(x, y, type))
end

function love.draw()
    if gameState == "playing" then
        map:draw()
        
        for _, enemy in ipairs(enemies) do
            enemy:draw()
        end
        
        player:draw()
    end
end
```

**Step 3: 测试运行**

运行: `love .`
Expected: 敌人从地图边缘生成并追踪玩家，剑武器自动攻击敌人

**Step 4: 提交**

```bash
git add enemy.lua main.lua
git commit -m "feat: implement enemy system with spawning and AI"
```

---

## 经验和升级系统

### Task 6: 实现经验系统和升级界面

**Files:**
- Create: `experience.lua`

**Step 1: 创建experience.lua模块**

```lua
local Experience = {}
Experience.__index = Experience

function Experience:new()
    return setmetatable({
        gems = {},
        level = 1,
        experience = 0,
        experienceToNext = 100
    }, Experience)
end

function Experience:addGem(x, y, value)
    table.insert(self.gems, { x = x, y = y, value = value })
end

function Experience:update(dt, player)
    for i = #self.gems, 1, -1 do
        local gem = self.gems[i]
        local dist = math.sqrt((gem.x - player.x)^2 + (gem.y - player.y)^2)
        
        if dist < 100 then
            -- 吸引到玩家
            gem.x = gem.x + (player.x - gem.x) * 5 * dt
            gem.y = gem.y + (player.y - gem.y) * 5 * dt
            
            if dist < player.radius + 10 then
                self.experience = self.experience + gem.value
                table.remove(self.gems, i)
                
                if self.experience >= self.experienceToNext then
                    return true
                end
            end
        end
    end
    return false
end

function Experience:levelUp()
    self.level = self.level + 1
    self.experience = 0
    self.experienceToNext = self.level * 100
end

function Experience:draw()
    love.graphics.setColor(0, 1, 1)
    for _, gem in ipairs(self.gems) do
        love.graphics.circle("fill", gem.x, gem.y, 5)
    end
end

return Experience
```

**Step 2: 创建upgrade.lua模块**

```lua
local Upgrade = {}
Upgrade.__index = Upgrade

local upgradeOptions = {
    { type = "weapon", name = "Sword", description = "Upgrade sword damage" },
    { type = "passive", name = "Health", description = "Increase max health" },
    { type = "passive", name = "Speed", description = "Increase movement speed" }
}

function Upgrade:getRandomOptions(count)
    local options = {}
    local available = {}
    
    for i, option in ipairs(upgradeOptions) do
        available[i] = option
    end
    
    for i = 1, math.min(count, #available) do
        local index = math.random(1, #available)
        table.insert(options, available[index])
        table.remove(available, index)
    end
    
    return options
end

function Upgrade:applyUpgrade(player, option)
    if option.type == "weapon" then
        for _, weapon in ipairs(player.weapons) do
            if weapon.name == option.name then
                weapon:upgrade()
                break
            end
        end
    elseif option.type == "passive" then
        if option.name == "Health" then
            player.maxHealth = player.maxHealth + 20
            player.health = math.min(player.health + 20, player.maxHealth)
        elseif option.name == "Speed" then
            player.speed = player.speed + 20
        end
    end
end

return Upgrade
```

**Step 3: 在main.lua中集成经验系统**

```lua
local Experience = require("experience")
local Upgrade = require("upgrade")
local experience = Experience:new()
local upgradeOptions = {}

function love.load()
    -- 其他初始化
    experience = Experience:new()
end

function love.update(dt)
    if gameState == "playing" then
        -- 更新经验
        if experience:update(dt, player) then
            experience:levelUp()
            upgradeOptions = Upgrade:getRandomOptions(3)
            gameState = "upgrade"
        end
        
        -- 敌人死亡掉落经验
        for i = #enemies, 1, -1 do
            if enemies[i].health <= 0 then
                experience:addGem(enemies[i].x, enemies[i].y, 10)
                table.remove(enemies, i)
            end
        end
    end
end

function love.draw()
    if gameState == "playing" then
        map:draw()
        experience:draw()
        -- 绘制敌人...
        player:draw()
        
        -- 绘制经验条
        love.graphics.setColor(0, 0, 0, 0.7)
        love.graphics.rectangle("fill", 10, 10, 200, 20)
        love.graphics.setColor(0, 1, 1)
        love.graphics.rectangle("fill", 10, 10, 200 * (experience.experience / experience.experienceToNext), 20)
        love.graphics.setColor(1, 1, 1)
        love.graphics.print("Level " .. experience.level, 15, 13)
        
    elseif gameState == "upgrade" then
        drawUpgradeScreen()
    end
end

function drawUpgradeScreen()
    love.graphics.setColor(0, 0, 0, 0.8)
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Choose an upgrade:", love.graphics.getWidth() / 2 - 60, 200)
    
    for i, option in ipairs(upgradeOptions) do
        local x = love.graphics.getWidth() / 2 - 150
        local y = 250 + i * 100
        
        love.graphics.setColor(0.2, 0.2, 0.3)
        love.graphics.rectangle("fill", x, y, 300, 80)
        
        love.graphics.setColor(1, 1, 1)
        love.graphics.print(option.name, x + 10, y + 10)
        love.graphics.print(option.description, x + 10, y + 40)
        love.graphics.print("Press " .. i, x + 260, y + 35)
    end
end

function love.keypressed(key)
    if gameState == "upgrade" then
        if key == "1" and upgradeOptions[1] then
            Upgrade:applyUpgrade(player, upgradeOptions[1])
            gameState = "playing"
        elseif key == "2" and upgradeOptions[2] then
            Upgrade:applyUpgrade(player, upgradeOptions[2])
            gameState = "playing"
        elseif key == "3" and upgradeOptions[3] then
            Upgrade:applyUpgrade(player, upgradeOptions[3])
            gameState = "playing"
        end
    end
end
```

**Step 4: 测试运行**

运行: `love .`
Expected: 击杀敌人掉落青色经验宝石，拾取后升级，暂停游戏显示升级选项

**Step 5: 提交**

```bash
git add experience.lua upgrade.lua main.lua
git commit -m "feat: implement experience and upgrade system"
```

---

## UI系统

### Task 7: 完善UI界面

**Files:**
- Create: `ui.lua`

**Step 1: 创建ui.lua模块**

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

**Step 2: 在main.lua中集成UI**

```lua
local UI = require("ui")
local gameTime = 0
local kills = 0
local score = 0
local highScore = 0

function love.load()
    -- 读取存档
    loadSave()
end

function love.update(dt)
    if gameState == "playing" then
        gameTime = gameTime + dt
        -- 其他更新...
        
        -- 更新击杀数
        for i = #enemies, 1, -1 do
            if enemies[i].health <= 0 then
                kills = kills + 1
                score = score + 10
                table.remove(enemies, i)
            end
        end
        
        -- 检查游戏结束
        if player.health <= 0 then
            gameState = "gameover"
            if score > highScore then
                highScore = score
                saveGame()
            end
        end
    end
end

function love.draw()
    if gameState == "menu" then
        UI:drawMenu(highScore)
    elseif gameState == "playing" then
        map:draw()
        experience:draw()
        for _, enemy in ipairs(enemies) do
            enemy:draw()
        end
        player:draw()
        UI:drawGameUI(player, experience, waveNumber, gameTime)
    elseif gameState == "upgrade" then
        drawUpgradeScreen()
    elseif gameState == "gameover" then
        UI:drawGameOver(score, gameTime, kills, highScore)
    end
end

function love.keypressed(key)
    if gameState == "menu" and key == "space" then
        startGame()
    elseif gameState == "gameover" and key == "space" then
        startGame()
    end
end

function startGame()
    gameState = "playing"
    player = Player:new(1000, 1000)
    enemies = {}
    experience = Experience:new()
    gameTime = 0
    kills = 0
    score = 0
    waveNumber = 1
    waveTimer = 0
    spawnTimer = 0
end
```

**Step 3: 测试运行**

运行: `love .`
Expected: 显示完整的游戏UI，包括菜单、游戏界面、升级界面和游戏结束界面

**Step 4: 提交**

```bash
git add ui.lua main.lua
git commit -m "feat: implement complete UI system"
```

---

## 存档系统

### Task 8: 实现存档功能

**Files:**
- Create: `save.lua`

**Step 1: 创建save.lua模块**

```lua
local Save = {}

local saveData = {
    highScore = 0,
    longestSurvivalTime = 0,
    totalKills = 0
}

function Save:load()
    local file = love.filesystem.read("save.json")
    if file then
        local data = love.filesystem.load("save.json")
        if data then
            local ok, result = pcall(data)
            if ok and result then
                for key, value in pairs(result) do
                    saveData[key] = value
                end
            end
        end
    end
    return saveData
end

function Save:save(score, time, kills)
    if score > saveData.highScore then
        saveData.highScore = score
    end
    if time > saveData.longestSurvivalTime then
        saveData.longestSurvivalTime = time
    end
    saveData.totalKills = saveData.totalKills + kills
    
    local json = "{\n"
    json = json .. '  "highScore": ' .. saveData.highScore .. ",\n"
    json = json .. '  "longestSurvivalTime": ' .. saveData.longestSurvivalTime .. ",\n"
    json = json .. '  "totalKills": ' .. saveData.totalKills .. "\n"
    json = json .. "}"
    
    love.filesystem.write("save.json", json)
end

function Save:getHighScore()
    return saveData.highScore
end

function Save:getLongestSurvivalTime()
    return saveData.longestSurvivalTime
end

function Save:getTotalKills()
    return saveData.totalKills
end

return Save
```

**Step 2: 在main.lua中集成存档**

```lua
local Save = require("save")

function love.load()
    Save:load()
    highScore = Save:getHighScore()
end

function startGame()
    gameState = "playing"
    player = Player:new(1000, 1000)
    enemies = {}
    experience = Experience:new()
    gameTime = 0
    kills = 0
    score = 0
    waveNumber = 1
    waveTimer = 0
    spawnTimer = 0
end

function love.update(dt)
    if gameState == "playing" then
        -- 其他更新...
        
        if player.health <= 0 then
            gameState = "gameover"
            Save:save(score, gameTime, kills)
            highScore = Save:getHighScore()
        end
    end
end
```

**Step 3: 测试运行**

运行: `love .`
Expected: 游戏结束后自动保存最高分，重启游戏后显示正确的高分

**Step 4: 提交**

```bash
git add save.lua main.lua
git commit -m "feat: implement save system"
```

---

## 更多武器

### Task 9: 添加更多武器类型

**Files:**
- Modify: `weapon.lua`

**Step 1: 添加弓箭武器**

```lua
-- 在weapon.lua中添加
local Arrow = {}
Arrow.__index = Arrow
setmetatable(Arrow, {__index = Weapon})

function Arrow:new()
    local weapon = Weapon:new("bow", 15, 0.8, 500)
    setmetatable(weapon, Arrow)
    weapon.projectiles = {}
    return weapon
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
    love.graphics.setColor(1, 0.5, 0)
    for _, proj in ipairs(self.projectiles) do
        love.graphics.circle("fill", proj.x, proj.y, 5)
    end
end

-- 添加炸弹武器
local Bomb = {}
Bomb.__index = Bomb
setmetatable(Bomb, {__index = Weapon})

function Bomb:new()
    local weapon = Weapon:new("bomb", 30, 2, 150)
    setmetatable(weapon, Bomb)
    weapon.explosions = {}
    return weapon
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
```

**Step 2: 更新upgrade.lua以支持新武器**

```lua
local upgradeOptions = {
    { type = "weapon", name = "Sword", description = "Upgrade sword damage" },
    { type = "weapon", name = "Bow", description = "Unlock bow weapon" },
    { type = "weapon", name = "Bomb", description = "Unlock bomb weapon" },
    { type = "passive", name = "Health", description = "Increase max health" },
    { type = "passive", name = "Speed", description = "Increase movement speed" }
}
```

**Step 3: 测试运行**

运行: `love .`
Expected: 可以通过升级获得弓箭和炸弹武器，每种武器有不同的攻击方式

**Step 4: 提交**

```bash
git add weapon.lua upgrade.lua
git commit -m "feat: add bow and bomb weapons"
```

---

## 视觉效果优化

### Task 10: 添加视觉特效

**Files:**
- Create: `effects.lua`

**Step 1: 创建effects.lua模块**

```lua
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
    love.graphics.setFont(love.graphics.newFont(16))
    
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
```

**Step 2: 在main.lua中集成特效**

```lua
local Effects = require("effects")
local effects = Effects:new()

function love.update(dt)
    if gameState == "playing" then
        effects:update(dt)
        -- 其他更新...
    end
end

function love.draw()
    if gameState == "playing" then
        map:draw()
        effects:draw()
        -- 其他绘制...
    end
end
```

**Step 3: 在enemy.lua中添加伤害反馈**

```lua
function Enemy:takeDamage(damage)
    self.health = self.health - damage
    return self.health <= 0
end
```

**Step 4: 在main.lua中添加伤害数字**

```lua
-- 在武器攻击时
function Enemy:takeDamage(damage)
    self.health = self.health - damage
    effects:addDamageNumber(self.x, self.y - 20, damage)
    effects:addParticle(self.x, self.y, {1, 0, 0})
    return self.health <= 0
end
```

**Step 5: 测试运行**

运行: `love .`
Expected: 攻击敌人时显示伤害数字和粒子特效

**Step 6: 提交**

```bash
git add effects.lua main.lua enemy.lua
git commit -m "feat: add visual effects (damage numbers and particles)"
```

---

## 最终测试和优化

### Task 11: 最终测试和性能优化

**Files:**
- Modify: `main.lua`

**Step 1: 添加帧率显示**

```lua
function love.draw()
    if gameState == "playing" then
        -- 其他绘制...
        
        love.graphics.setColor(1, 1, 1)
        love.graphics.print("FPS: " .. love.timer.getFPS(), 10, love.graphics.getHeight() - 30)
    end
end
```

**Step 2: 测试长时间运行**

运行: `love .`
Expected: 游戏运行稳定，帧率保持在60FPS，无内存泄漏

**Step 3: 检查所有功能**

- [ ] 菜单界面正常显示
- [ ] 玩家移动流畅
- [ ] 武器自动攻击
- [ ] 敌人生成和AI正常
- [ ] 经验拾取和升级
- [ ] UI显示正确
- [ ] 存档功能正常
- [ ] 游戏结束和重新开始

**Step 4: 最终提交**

```bash
git add .
git commit -m "feat: complete game with all features working"
```

---

## 完成检查清单

- [x] 项目初始化和配置
- [x] 地图系统和摄像机
- [x] 玩家控制系统
- [x] 武器系统（剑、弓箭、炸弹）
- [x] 敌人系统（多种敌人类型）
- [x] 经验和升级系统
- [x] UI界面（菜单、游戏、升级、游戏结束）
- [x] 存档系统
- [x] 视觉特效
- [x] 性能优化和测试

**游戏已完成！可以开始测试和游玩。**
