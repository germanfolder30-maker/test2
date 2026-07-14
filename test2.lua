--// X-Ray / ESP Script (Optimized)
local player = game.Players.LocalPlayer
local runService = game:GetService("RunService")
local teams = game:GetService("Teams")

local enabled = false
local espConnections = {}
local highlightCache = {}

-- Очистка при перезапуске
if shared.__espConnections then
    for _, conn in ipairs(shared.__espConnections) do
        pcall(function() conn:Disconnect() end)
    end
end
if shared.__espCache then
    for _, hl in pairs(shared.__espCache) do
        pcall(function() hl:Destroy() end)
    end
end

-- GUI
local gui = Instance.new("ScreenGui", game.CoreGui)
gui.Name = "ESPGUI"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local btn = Instance.new("TextButton", gui)
btn.Size = UDim2.new(0, 150, 0, 40)
btn.Position = UDim2.new(0, 20, 0, 170)
btn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
btn.Text = "ESP: OFF"
btn.TextColor3 = Color3.new(1, 1, 1)
btn.Font = Enum.Font.SourceSansBold
btn.TextSize = 14
btn.BorderSizePixel = 0
btn.AutoButtonColor = false
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

-- Функция создания подсветки
local function createHighlight(target)
    if highlightCache[target] then return end
    
    local highlight = Instance.new("Highlight")
    highlight.Name = "ESP_Highlight"
    highlight.FillColor = Color3.fromRGB(255, 255, 0)
    highlight.FillTransparency = 0.5
    highlight.OutlineColor = Color3.fromRGB(255, 170, 0)
    highlight.OutlineTransparency = 0
    highlight.Adornee = target
    highlight.Parent = target
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop -- X-Ray эффект
    highlight.Enabled = true
    
    highlightCache[target] = highlight
    
    -- Удаляем подсветку когда объект исчезает
    target.Destroying:Connect(function()
        highlightCache[target] = nil
    end)
end

-- Удаление подсветки
local function removeHighlight(target)
    local highlight = highlightCache[target]
    if highlight then
        pcall(function() highlight:Destroy() end)
        highlightCache[target] = nil
    end
end

-- Обработка одного игрока
local function processPlayer(plr)
    if plr == player then return end
    
    local function onCharAdded(char)
        local root = char:WaitForChild("HumanoidRootPart", 5)
        if root then
            if enabled then
                createHighlight(char)
            end
        end
    end
    
    if plr.Character then
        onCharAdded(plr.Character)
    end
    
    plr.CharacterAdded:Connect(onCharAdded)
end

-- Включение/выключение ESP
local function toggleESP()
    enabled = not enabled
    btn.Text = enabled and "ESP: ON" or "ESP: OFF"
    btn.BackgroundColor3 = enabled and Color3.fromRGB(50, 255, 50) or Color3.fromRGB(255, 50, 50)
    
    if enabled then
        -- Включаем для всех текущих игроков
        for _, plr in ipairs(game.Players:GetPlayers()) do
            if plr ~= player and plr.Character then
                createHighlight(plr.Character)
            end
        end
    else
        -- Выключаем всё
        for target, highlight in pairs(highlightCache) do
            pcall(function() highlight:Destroy() end)
        end
        highlightCache = {}
    end
end

btn.MouseButton1Click:Connect(toggleESP)

-- Клавиша F4 для быстрого переключения
local uis = game:GetService("UserInputService")
espConnections[1] = uis.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.F4 then
        toggleESP()
    end
end)

-- Отслеживание новых игроков
espConnections[2] = game.Players.PlayerAdded:Connect(function(plr)
    processPlayer(plr)
end)

-- Обработка текущих игроков
for _, plr in ipairs(game.Players:GetPlayers()) do
    processPlayer(plr)
end

-- Сохраняем для очистки
shared.__espConnections = espConnections
shared.__espCache = highlightCache
