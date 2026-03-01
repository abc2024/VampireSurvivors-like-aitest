local Config = {}
Config.__index = Config

local defaultConfig = {
    gameSpeed = 1.0,
    expMultiplier = 2.5
}

function Config:load()
    local file = love.filesystem.read("config.json")
    if file then
        local func = load(file)
        if func then
            local ok, result = pcall(func)
            if ok and result then
                for key, value in pairs(result) do
                    defaultConfig[key] = value
                end
            end
        end
    end
    return defaultConfig
end

function Config:save()
    local json = "{\n"
    json = json .. '  "gameSpeed": ' .. defaultConfig.gameSpeed .. ",\n"
    json = json .. '  "expMultiplier": ' .. defaultConfig.expMultiplier .. "\n"
    json = json .. "}"
    
    love.filesystem.write("config.json", json)
end

function Config:getGameSpeed()
    return defaultConfig.gameSpeed
end

function Config:getExpMultiplier()
    return defaultConfig.expMultiplier
end

function Config:setGameSpeed(speed)
    defaultConfig.gameSpeed = math.max(0.5, math.min(2.0, speed))
    self:save()
end

function Config:setExpMultiplier(multiplier)
    defaultConfig.expMultiplier = math.max(0.5, math.min(5.0, multiplier))
    self:save()
end

return Config
