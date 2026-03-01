local Save = {}

local saveData = {
    highScore = 0,
    longestSurvivalTime = 0,
    totalKills = 0
}

function Save:load()
    local file = love.filesystem.read("save.json")
    if file then
        local func = load(file)
        if func then
            local ok, result = pcall(func)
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
