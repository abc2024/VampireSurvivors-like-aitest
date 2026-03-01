local Animator = {}
Animator.__index = Animator

function Animator:new()
    local anim = setmetatable({
        spritesheets = {},
        animations = {},
        currentAnimation = nil,
        currentFrame = 1,
        frameTimer = 0,
        frameDuration = 0.1,
        direction = 1,
        directionsPerSheet = 4,
        framesPerDirection = 8
    }, Animator)
    
    return anim
end

function Animator:loadSpritesheet(name, path, frameWidth, frameHeight, framesPerDir, directions)
    local success, image = pcall(love.graphics.newImage, path)
    if not success then
        return false
    end
    
    local quads = {}
    local totalFrames = framesPerDir * directions
    
    for dir = 1, directions do
        quads[dir] = {}
        for frame = 1, framesPerDir do
            local quad = love.graphics.newQuad(
                (frame - 1) * frameWidth,
                (dir - 1) * frameHeight,
                frameWidth,
                frameHeight,
                image:getWidth(),
                image:getHeight()
            )
            table.insert(quads[dir], quad)
        end
    end
    
    self.spritesheets[name] = {
        image = image,
        quads = quads,
        frameWidth = frameWidth,
        frameHeight = frameHeight,
        framesPerDirection = framesPerDir,
        directions = directions
    }
    
    return true
end

function Animator:defineAnimation(name, spritesheetName, frameDuration, loop)
    self.animations[name] = {
        spritesheet = spritesheetName,
        frameDuration = frameDuration or 0.1,
        loop = loop ~= false
    }
end

function Animator:play(animationName, reset)
    if self.currentAnimation ~= animationName then
        self.currentAnimation = animationName
        if reset ~= false then
            self.currentFrame = 1
            self.frameTimer = 0
        end
    end
end

function Animator:setDirection(dir)
    self.direction = math.max(1, math.min(4, dir))
end

function Animator:getDirection()
    return self.direction
end

function Animator:update(dt)
    if not self.currentAnimation then return end
    
    local anim = self.animations[self.currentAnimation]
    if not anim then return end
    
    self.frameTimer = self.frameTimer + dt
    
    if self.frameTimer >= anim.frameDuration then
        self.frameTimer = self.frameTimer - anim.frameDuration
        self.currentFrame = self.currentFrame + 1
        
        local sheet = self.spritesheets[anim.spritesheet]
        if sheet and self.currentFrame > sheet.framesPerDirection then
            if anim.loop then
                self.currentFrame = 1
            else
                self.currentFrame = sheet.framesPerDirection
            end
        end
    end
end

function Animator:draw(x, y, scale)
    if not self.currentAnimation then return end
    
    local anim = self.animations[self.currentAnimation]
    if not anim then return end
    
    local sheet = self.spritesheets[anim.spritesheet]
    if not sheet then return end
    
    local dirQuads = sheet.quads[self.direction]
    if not dirQuads then return end
    
    local quad = dirQuads[self.currentFrame]
    if not quad then return end
    
    scale = scale or 1
    
    love.graphics.setColor(1, 1, 1, 1)
    
    love.graphics.draw(
        sheet.image,
        quad,
        x,
        y,
        0,
        scale,
        scale
    )
end

function Animator:getFrameSize()
    if not self.currentAnimation then return 0, 0 end
    
    local anim = self.animations[self.currentAnimation]
    if not anim then return 0, 0 end
    
    local sheet = self.spritesheets[anim.spritesheet]
    if not sheet then return 0, 0 end
    
    return sheet.frameWidth, sheet.frameHeight
end

function Animator:isAnimationFinished()
    if not self.currentAnimation then return true end
    
    local anim = self.animations[self.currentAnimation]
    if not anim then return true end
    
    local sheet = self.spritesheets[anim.spritesheet]
    if not sheet then return true end
    
    return self.currentFrame >= sheet.framesPerDirection and not anim.loop
end

function Animator:getCurrentAnimation()
    return self.currentAnimation
end

return Animator
