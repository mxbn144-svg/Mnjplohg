--[[
    Мобильный ESP + Aimbot + Невидимость (локальная)
    - ESP врагов
    - Aimbot (автонаведение в голову)
    - Невидимость персонажа (только для вас)
--]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then return end

-- ===== Настройки =====
local Settings = {
    ESP = true,
    Aimbot = false,
    TeamCheck = true,
    FOV = 120,
    Smoothness = 0.3,
    Invisible = false,        -- новая настройка
    ESP_Color = Color3.new(0, 1, 0),
    ESP_TextColor = Color3.new(1, 1, 1)
}

-- ===== GUI (меню) =====
local function createGUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "AimbotMenu"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 220, 0, 250)
    frame.Position = UDim2.new(0, 10, 0, 100)
    frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    frame.BackgroundTransparency = 0.2
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Draggable = true
    frame.Parent = screenGui

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 30)
    title.Position = UDim2.new(0, 0, 0, 0)
    title.Text = "🔫 Меню"
    title.TextColor3 = Color3.new(1,1,1)
    title.BackgroundTransparency = 1
    title.TextScaled = true
    title.Parent = frame

    -- Кнопка ESP
    local espBtn = Instance.new("TextButton")
    espBtn.Size = UDim2.new(0, 80, 0, 30)
    espBtn.Position = UDim2.new(0, 10, 0, 40)
    espBtn.Text = "ESP: Вкл"
    espBtn.TextColor3 = Color3.new(1,1,1)
    espBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    espBtn.BorderSizePixel = 0
    espBtn.Parent = frame
    espBtn.MouseButton1Click:Connect(function()
        Settings.ESP = not Settings.ESP
        espBtn.Text = Settings.ESP and "ESP: Вкл" or "ESP: Выкл"
        espBtn.TextColor3 = Settings.ESP and Color3.new(0,1,0) or Color3.new(1,0,0)
    end)
    espBtn.TextColor3 = Settings.ESP and Color3.new(0,1,0) or Color3.new(1,0,0)

    -- Кнопка Aimbot
    local aimBtn = Instance.new("TextButton")
    aimBtn.Size = UDim2.new(0, 80, 0, 30)
    aimBtn.Position = UDim2.new(0, 110, 0, 40)
    aimBtn.Text = "Aim: Выкл"
    aimBtn.TextColor3 = Color3.new(1,1,1)
    aimBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    aimBtn.BorderSizePixel = 0
    aimBtn.Parent = frame
    aimBtn.MouseButton1Click:Connect(function()
        Settings.Aimbot = not Settings.Aimbot
        aimBtn.Text = Settings.Aimbot and "Aim: Вкл" or "Aim: Выкл"
        aimBtn.TextColor3 = Settings.Aimbot and Color3.new(0,1,0) or Color3.new(1,0,0)
    end)
    aimBtn.TextColor3 = Settings.Aimbot and Color3.new(0,1,0) or Color3.new(1,0,0)

    -- Кнопка Невидимость
    local invisBtn = Instance.new("TextButton")
    invisBtn.Size = UDim2.new(0, 80, 0, 30)
    invisBtn.Position = UDim2.new(0, 10, 0, 80)
    invisBtn.Text = "Невидимость: Выкл"
    invisBtn.TextColor3 = Color3.new(1,1,1)
    invisBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    invisBtn.BorderSizePixel = 0
    invisBtn.Parent = frame
    invisBtn.MouseButton1Click:Connect(function()
        Settings.Invisible = not Settings.Invisible
        invisBtn.Text = Settings.Invisible and "Невидимость: Вкл" or "Невидимость: Выкл"
        invisBtn.TextColor3 = Settings.Invisible and Color3.new(0,1,0) or Color3.new(1,0,0)
        applyInvisibility(Settings.Invisible)
    end)
    invisBtn.TextColor3 = Settings.Invisible and Color3.new(0,1,0) or Color3.new(1,0,0)

    -- FOV
    local fovLabel = Instance.new("TextLabel")
    fovLabel.Size = UDim2.new(1, 0, 0, 20)
    fovLabel.Position = UDim2.new(0, 0, 0, 120)
    fovLabel.Text = "FOV: " .. Settings.FOV
    fovLabel.TextColor3 = Color3.new(1,1,1)
    fovLabel.BackgroundTransparency = 1
    fovLabel.TextScaled = true
    fovLabel.Parent = frame

    local fovBox = Instance.new("TextBox")
    fovBox.Size = UDim2.new(0, 60, 0, 25)
    fovBox.Position = UDim2.new(0, 70, 0, 145)
    fovBox.Text = tostring(Settings.FOV)
    fovBox.TextColor3 = Color3.new(1,1,1)
    fovBox.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    fovBox.BorderSizePixel = 0
    fovBox.Parent = frame
    fovBox.FocusLost:Connect(function(enterPressed)
        if enterPressed then
            local num = tonumber(fovBox.Text)
            if num and num > 0 and num <= 360 then
                Settings.FOV = num
                fovLabel.Text = "FOV: " .. num
            else
                fovBox.Text = tostring(Settings.FOV)
            end
        end
    end)

    -- Закрыть
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 30, 0, 30)
    closeBtn.Position = UDim2.new(1, -35, 0, 5)
    closeBtn.Text = "✕"
    closeBtn.TextColor3 = Color3.new(1,1,1)
    closeBtn.BackgroundColor3 = Color3.fromRGB(80, 0, 0)
    closeBtn.BorderSizePixel = 0
    closeBtn.Parent = frame
    closeBtn.MouseButton1Click:Connect(function()
        frame.Visible = not frame.Visible
    end)

    -- Кнопка вызова
    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(0, 50, 0, 50)
    toggleBtn.Position = UDim2.new(1, -60, 0, 10)
    toggleBtn.Text = "⚙"
    toggleBtn.TextColor3 = Color3.new(1,1,1)
    toggleBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    toggleBtn.BorderSizePixel = 0
    toggleBtn.Parent = screenGui
    toggleBtn.MouseButton1Click:Connect(function()
        frame.Visible = not frame.Visible
    end)
end

-- ===== Невидимость (локальная) =====
local function applyInvisibility(enable)
    local char = LocalPlayer.Character
    if not char then return end
    for _, part in pairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.Transparency = enable and 1 or 0
        end
    end
end

-- Обработчик появления персонажа
LocalPlayer.CharacterAdded:Connect(function(char)
    wait(0.5) -- ждём загрузки
    if Settings.Invisible then
        applyInvisibility(true)
    end
end)

-- ===== ESP =====
local espObjects = {}

local function isEnemy(player)
    if player == LocalPlayer then return false end
    if not Settings.TeamCheck then return true end
    if LocalPlayer.Team and player.Team then
        return LocalPlayer.Team ~= player.Team
    end
    return true
end

local function updateESP()
    if not Settings.ESP then
        for _, obj in pairs(espObjects) do
            pcall(function() obj.box:Remove() end)
            pcall(function() obj.name:Remove() end)
            pcall(function() obj.dist:Remove() end)
        end
        espObjects = {}
        return
    end

    local players = Players:GetPlayers()
    local cameraPos = Camera.CFrame.Position

    for player, obj in pairs(espObjects) do
        if not player or not player.Character or not isEnemy(player) then
            pcall(function() obj.box:Remove() end)
            pcall(function() obj.name:Remove() end)
            pcall(function() obj.dist:Remove() end)
            espObjects[player] = nil
        end
    end

    for _, player in pairs(players) do
        if isEnemy(player) and player.Character then
            local char = player.Character
            local head = char:FindFirstChild("Head")
            local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
            if head and torso then
                local headPos, onScreen = Camera:WorldToViewportPoint(head.Position)
                if onScreen then
                    local dist = (head.Position - cameraPos).Magnitude

                    local obj = espObjects[player]
                    if not obj then
                        obj = {}
                        obj.box = Drawing.new("Box")
                        obj.box.Thickness = 2
                        obj.box.Filled = false
                        obj.box.Visible = true
                        obj.box.ZIndex = 5

                        obj.name = Drawing.new("Text")
                        obj.name.Size = 14
                        obj.name.Color = Color3.new(1,1,1)
                        obj.name.Visible = true
                        obj.name.ZIndex = 5
                        obj.name.Center = true

                        obj.dist = Drawing.new("Text")
                        obj.dist.Size = 12
                        obj.dist.Color = Color3.new(1,1,1)
                        obj.dist.Visible = true
                        obj.dist.ZIndex = 5
                        obj.dist.Center = true

                        espObjects[player] = obj
                    end

                    local headScreen = Vector2.new(headPos.X, headPos.Y)
                    local scale = math.clamp(200 / (dist + 1), 30, 150)
                    local size = Vector2.new(scale * 0.8, scale * 1.2)

                    obj.box.Position = Vector2.new(headScreen.X - size.X/2, headScreen.Y - size.Y)
                    obj.box.Size = size
                    obj.box.Color = Settings.ESP_Color

                    obj.name.Position = Vector2.new(headScreen.X, headScreen.Y - size.Y - 20)
                    obj.name.Text = player.Name
                    obj.name.Color = Settings.ESP_TextColor

                    obj.dist.Position = Vector2.new(headScreen.X, headScreen.Y + 5)
                    obj.dist.Text = string.format("%.1f м", dist)
                    obj.dist.Color = Settings.ESP_TextColor
                else
                    if espObjects[player] then
                        espObjects[player].box.Visible = false
                        espObjects[player].name.Visible = false
                        espObjects[player].dist.Visible = false
                    end
                end
            end
        end
    end
end

-- ===== Aimbot =====
local function getClosestEnemy()
    local closest, minDist = nil, math.huge
    local cameraPos = Camera.CFrame.Position
    local lookVector = Camera.CFrame.LookVector

    for _, player in pairs(Players:GetPlayers()) do
        if isEnemy(player) and player.Character then
            local head = player.Character:FindFirstChild("Head")
            if head then
                local dir = (head.Position - cameraPos).Unit
                local angle = math.deg(math.acos(lookVector:Dot(dir)))
                if angle <= Settings.FOV then
                    local dist = (head.Position - cameraPos).Magnitude
                    if dist < minDist then
                        minDist = dist
                        closest = player
                    end
                end
            end
        end
    end
    return closest
end

local function aimAtHead(headPos)
    local cameraPos = Camera.CFrame.Position
    local targetCF = CFrame.lookAt(cameraPos, headPos)
    if Settings.Smoothness and Settings.Smoothness > 0 then
        local currentCF = Camera.CFrame
        local newPos = currentCF.Position:lerp(targetCF.Position, Settings.Smoothness)
        local newLook = currentCF.LookVector:lerp(targetCF.LookVector, Settings.Smoothness)
        Camera.CFrame = CFrame.lookAt(newPos, newPos + newLook)
    else
        Camera.CFrame = targetCF
    end
end

-- ===== Основной цикл =====
RunService.RenderStepped:Connect(function()
    updateESP()

    if Settings.Aimbot then
        local enemy = getClosestEnemy()
        if enemy and enemy.Character and enemy.Character:FindFirstChild("Head") then
            aimAtHead(enemy.Character.Head.Position)
        end
    end
end)

-- Создаём GUI
pcall(createGUI)
print("Скрипт загружен! ⚙ – меню.")
