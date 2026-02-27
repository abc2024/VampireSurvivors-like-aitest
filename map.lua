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

function Map:drawBackground()
    love.graphics.push()
    love.graphics.translate(-self.camera.x, -self.camera.y)
    
    love.graphics.setColor(0.2, 0.5, 0.2)
    love.graphics.rectangle("fill", 0, 0, self.width, self.height)
    
    love.graphics.setColor(0.1, 0.3, 0.1)
    love.graphics.rectangle("line", 0, 0, self.width, self.height)
end

function Map:drawForeground()
    love.graphics.pop()
end

function Map:getCamera()
    return self.camera.x, self.camera.y
end

function Map:isInBounds(x, y, radius)
    return x - radius >= 0 and x + radius <= self.width and
           y - radius >= 0 and y + radius <= self.height
end

return Map
