local Map = {}
Map.__index = Map

local TILE_SIZE = 32

function Map:new()
    local map = setmetatable({
        width = 3000,
        height = 3000,
        camera = { x = 0, y = 0 },
        tiles = {},
        tileImages = {},
        tileSize = TILE_SIZE
    }, Map)
    
    map:loadTiles()
    map:generateDesertMap()
    
    return map
end

function Map:loadTiles()
    local files = {
        { id = 1, path = "assets/tiles/desert_1.png" },
        { id = 2, path = "assets/tiles/desert_2.png" },
        { id = 3, path = "assets/tiles/stone.png" },
        { id = 4, path = "assets/tiles/wall.png" }
    }
    
    for _, file in ipairs(files) do
        local success, image = pcall(love.graphics.newImage, file.path)
        if success then
            self.tileImages[file.id] = image
        else
            self.tileImages[file.id] = nil
        end
    end
end

function Map:generateDesertMap()
    local cols = math.ceil(self.width / self.tileSize)
    local rows = math.ceil(self.height / self.tileSize)
    
    math.randomseed(os.time())
    
    for y = 1, rows do
        self.tiles[y] = {}
        for x = 1, cols do
            local tileId
            
            local rand = math.random()
            if rand < 0.7 then
                tileId = 1
            elseif rand < 0.9 then
                tileId = 2
            else
                tileId = 3
            end
            
            if x == 1 or x == cols or y == 1 or y == rows then
                tileId = 4
            end
            
            self.tiles[y][x] = tileId
        end
    end
    
    for y = 2, rows - 1 do
        for x = 2, cols - 1 do
            if self.tiles[y][x] == 3 then
                if math.random() < 0.3 then
                    self.tiles[y][x] = math.random(1, 2)
                end
            end
        end
    end
end

function Map:update(playerX, playerY)
    self.camera.x = playerX - love.graphics.getWidth() / 2
    self.camera.y = playerY - love.graphics.getHeight() / 2
end

function Map:drawBackground()
    love.graphics.push()
    love.graphics.translate(-self.camera.x, -self.camera.y)
    
    local startCol = math.max(1, math.floor(self.camera.x / self.tileSize) + 1)
    local endCol = math.min(#self.tiles[1], math.floor((self.camera.x + love.graphics.getWidth()) / self.tileSize) + 2)
    local startRow = math.max(1, math.floor(self.camera.y / self.tileSize) + 1)
    local endRow = math.min(#self.tiles, math.floor((self.camera.y + love.graphics.getHeight()) / self.tileSize) + 2)
    
    for y = startRow, endRow do
        for x = startCol, endCol do
            local tileId = self.tiles[y] and self.tiles[y][x]
            if tileId and self.tileImages[tileId] then
                local image = self.tileImages[tileId]
                local imgWidth = image:getWidth()
                local imgHeight = image:getHeight()
                local scale = self.tileSize / math.max(imgWidth, imgHeight)
                
                love.graphics.setColor(1, 1, 1, 1)
                love.graphics.draw(
                    image,
                    (x - 1) * self.tileSize,
                    (y - 1) * self.tileSize,
                    0,
                    scale,
                    scale
                )
            else
                love.graphics.setColor(0.8, 0.7, 0.5)
                love.graphics.rectangle("fill", (x - 1) * self.tileSize, (y - 1) * self.tileSize, self.tileSize, self.tileSize)
            end
        end
    end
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
