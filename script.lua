loadstring([[
-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")

-- Variáveis do LocalPlayer
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- Configurações
local Settings = {
    Enabled = true,
    ESP = {
        Enabled = true,
        Boxes = true,
        Names = true,
        Distance = true,
        Health = true,
        Tracer = false,
        Color = Color3.fromRGB(255, 0, 0),
        OutlineColor = Color3.fromRGB(0, 0, 0)
    },
    FOV = {
        Radius = 100,
        Color = Color3.fromRGB(255, 0, 0),
        Visible = true,
        Thickness = 1,
        Transparency = 0.5
    },
    Aim = {
        Part = "Head",
        Smoothness = 0.2,
        CheckWalls = true
    },
    Noclip = {
        Enabled = false
    }
}

-- Variáveis globais
local FOVCircle = nil
local ESPObjects = {}
local CurrentTarget = nil
local ScreenGui = nil
local IsDrawingSupported = pcall(Drawing.new, "Circle")
local NoclipConnection = nil

-- Criar círculo FOV se suportado
if IsDrawingSupported then
    FOVCircle = Drawing.new("Circle")
    FOVCircle.Radius = Settings.FOV.Radius
    FOVCircle.Color = Settings.FOV.Color
    FOVCircle.Thickness = Settings.FOV.Thickness
    FOVCircle.NumSides = 64
    FOVCircle.Filled = false
    FOVCircle.Transparency = Settings.FOV.Transparency
    FOVCircle.Visible = Settings.FOV.Visible
    FOVCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
end

-- Função para criar ESP
local function CreateESP(player)
    if player == LocalPlayer or not IsDrawingSupported then return end
    
    if ESPObjects[player] then
        for _, obj in pairs(ESPObjects[player]) do
            pcall(function() obj:Remove() end)
        end
    end
    
    local esp = {}
    
    pcall(function()
        esp.Box = Drawing.new("Square")
        esp.Box.Visible = false
        esp.Box.Color = Settings.ESP.Color
        esp.Box.Thickness = 2
        esp.Box.Filled = false
    end)
    
    pcall(function()
        esp.Name = Drawing.new("Text")
        esp.Name.Visible = false
        esp.Name.Color = Settings.ESP.Color
        esp.Name.Size = 16
        esp.Name.Center = true
        esp.Name.Outline = true
        esp.Name.OutlineColor = Settings.ESP.OutlineColor
    end)
    
    pcall(function()
        esp.DistanceText = Drawing.new("Text")
        esp.DistanceText.Visible = false
        esp.DistanceText.Color = Settings.ESP.Color
        esp.DistanceText.Size = 14
        esp.DistanceText.Center = true
        esp.DistanceText.Outline = true
        esp.DistanceText.OutlineColor = Settings.ESP.OutlineColor
    end)
    
    pcall(function()
        esp.HealthBar = Drawing.new("Square")
        esp.HealthBar.Visible = false
        esp.HealthBar.Color = Color3.fromRGB(0, 255, 0)
        esp.HealthBar.Thickness = 1
        esp.HealthBar.Filled = true
    end)
    
    pcall(function()
        esp.HealthBarBg = Drawing.new("Square")
        esp.HealthBarBg.Visible = false
        esp.HealthBarBg.Color = Color3.fromRGB(50, 50, 50)
        esp.HealthBarBg.Thickness = 1
        esp.HealthBarBg.Filled = true
        esp.HealthBarBg.Transparency = 0.3
    end)
    
    pcall(function()
        esp.Tracer = Drawing.new("Line")
        esp.Tracer.Visible = false
        esp.Tracer.Color = Settings.ESP.Color
        esp.Tracer.Thickness = 1
    end)
    
    pcall(function()
        esp.HeadDot = Drawing.new("Circle")
        esp.HeadDot.Visible = false
        esp.HeadDot.Color = Settings.ESP.Color
        esp.HeadDot.Thickness = 1
        esp.HeadDot.Filled = true
        esp.HeadDot.Transparency = 0.5
        esp.HeadDot.Radius = 3
        esp.HeadDot.NumSides = 16
    end)
    
    ESPObjects[player] = esp
end

-- Função para atualizar ESP
local function UpdateESP(player)
    if not Settings.ESP.Enabled or not ESPObjects[player] or not IsDrawingSupported then return end
    
    local esp = ESPObjects[player]
    local character = player.Character
    if not character then
        for _, obj in pairs(esp) do
            pcall(function() if obj then obj.Visible = false end end)
        end
        return
    end
    
    local humanoid = character:FindFirstChild("Humanoid")
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    local head = character:FindFirstChild("Head")
    
    if not humanoid or humanoid.Health <= 0 or not rootPart or not head then
        for _, obj in pairs(esp) do
            pcall(function() if obj then obj.Visible = false end end)
        end
        return
    end
    
    Camera = Workspace.CurrentCamera or Camera
    if not Camera then return end
    
    local headPos, headOnScreen = Camera:WorldToViewportPoint(head.Position)
    local rootPos, rootOnScreen = Camera:WorldToViewportPoint(rootPart.Position)
    
    if not headOnScreen and not rootOnScreen then
        for _, obj in pairs(esp) do
            pcall(function() if obj then obj.Visible = false end end)
        end
        return
    end
    
    local distance = (Camera.CFrame.Position - rootPart.Position).Magnitude
    local scale = 500 / math.max(distance, 1)
    local boxHeight = math.clamp(5 * scale, 30, 150)
    local boxWidth = boxHeight * 0.6
    local boxPos = Vector2.new(rootPos.X - boxWidth / 2, rootPos.Y - boxHeight / 2)
    
    if esp.Box then
        pcall(function()
            esp.Box.Visible = Settings.ESP.Boxes
            if Settings.ESP.Boxes then
                esp.Box.Position = boxPos
                esp.Box.Size = Vector2.new(boxWidth, boxHeight)
                esp.Box.Color = Settings.ESP.Color
            end
        end)
    end
    
    if esp.Name then
        pcall(function()
            esp.Name.Visible = Settings.ESP.Names
            if Settings.ESP.Names then
                esp.Name.Position = Vector2.new(rootPos.X, boxPos.Y - 20)
                esp.Name.Text = player.Name
                esp.Name.Color = Settings.ESP.Color
            end
        end)
    end
    
    if esp.DistanceText then
        pcall(function()
            esp.DistanceText.Visible = Settings.ESP.Distance
            if Settings.ESP.Distance then
                esp.DistanceText.Position = Vector2.new(rootPos.X, boxPos.Y + boxHeight + 5)
                esp.DistanceText.Text = math.floor(distance + 0.5) .. " studs"
                esp.DistanceText.Color = Settings.ESP.Color
            end
        end)
    end
    
    if esp.HealthBar and esp.HealthBarBg and Settings.ESP.Health then
        pcall(function()
            local healthPercent = humanoid.Health / humanoid.MaxHealth
            
            esp.HealthBarBg.Visible = true
            esp.HealthBarBg.Position = Vector2.new(boxPos.X - 8, boxPos.Y)
            esp.HealthBarBg.Size = Vector2.new(4, boxHeight)
            
            esp.HealthBar.Visible = true
            esp.HealthBar.Position = Vector2.new(boxPos.X - 8, boxPos.Y + boxHeight * (1 - healthPercent))
            esp.HealthBar.Size = Vector2.new(4, boxHeight * healthPercent)
            
            if healthPercent > 0.6 then
                esp.HealthBar.Color = Color3.fromRGB(0, 255, 0)
            elseif healthPercent > 0.3 then
                esp.HealthBar.Color = Color3.fromRGB(255, 255, 0)
            else
                esp.HealthBar.Color = Color3.fromRGB(255, 0, 0)
            end
        end)
    elseif esp.HealthBar and esp.HealthBarBg then
        pcall(function()
            esp.HealthBar.Visible = false
            esp.HealthBarBg.Visible = false
        end)
    end
    
    if esp.Tracer then
        pcall(function()
            esp.Tracer.Visible = Settings.ESP.Tracer
            if Settings.ESP.Tracer then
                esp.Tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                esp.Tracer.To = Vector2.new(rootPos.X, rootPos.Y)
                esp.Tracer.Color = Settings.ESP.Color
            end
        end)
    end
    
    if esp.HeadDot then
        pcall(function()
            esp.HeadDot.Visible = true
            esp.HeadDot.Position = Vector2.new(headPos.X, headPos.Y)
            esp.HeadDot.Color = Settings.ESP.Color
        end)
    end
end

-- Funções do Aimbot
local function IsValidTarget(player)
    if not player or player == LocalPlayer then return false end
    local character = player.Character
    if not character then return false end
    local humanoid = character:FindFirstChild("Humanoid")
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    return humanoid and rootPart and humanoid.Health > 0
end

local function HasObstacle(targetPart)
    if not targetPart or not Settings.Aim.CheckWalls then return false end
    Camera = Workspace.CurrentCamera or Camera
    if not Camera then return false end
    
    local cameraPosition = Camera.CFrame.Position
    local targetPosition = targetPart.Position
    local direction = (targetPosition - cameraPosition).Unit
    local distance = (targetPosition - cameraPosition).Magnitude
    
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Blacklist
    params.FilterDescendantsInstances = {LocalPlayer.Character, targetPart.Parent}
    
    local result = Workspace:Raycast(cameraPosition, direction * distance, params)
    return result ~= nil
end

local function FindBestTarget()
    if not Settings.Enabled then return nil end
    Camera = Workspace.CurrentCamera or Camera
    if not Camera then return nil end
    
    local bestTarget = nil
    local bestDistance = Settings.FOV.Radius + 1
    local centerScreen = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    
    for _, player in ipairs(Players:GetPlayers()) do
        if IsValidTarget(player) then
            local character = player.Character
            local targetPart = character:FindFirstChild(Settings.Aim.Part) or character:FindFirstChild("HumanoidRootPart")
            
            if targetPart and not HasObstacle(targetPart) then
                local targetScreenPosition, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
                
                if onScreen then
                    local screenPoint = Vector2.new(targetScreenPosition.X, targetScreenPosition.Y)
                    local distance = (screenPoint - centerScreen).Magnitude
                    
                    if distance <= Settings.FOV.Radius and distance < bestDistance then
                        bestDistance = distance
                        bestTarget = player
                    end
                end
            end
        end
    end
    
    return bestTarget
end

-- Função do Noclip
local function ToggleNoclip()
    Settings.Noclip.Enabled = not Settings.Noclip.Enabled
    
    if Settings.Noclip.Enabled then
        NoclipConnection = RunService.Stepped:Connect(function()
            if LocalPlayer.Character then
                for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then
                        part.CanCollide = false
                    end
                end
            end
        end)
    else
        if NoclipConnection then
            NoclipConnection:Disconnect()
            NoclipConnection = nil
        end
    end
end

-- Função principal de update
local function Update()
    Camera = Workspace.CurrentCamera or Camera
    if not Camera then return end
    
    if FOVCircle and IsDrawingSupported then
        pcall(function()
            FOVCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
            FOVCircle.Radius = Settings.FOV.Radius
            FOVCircle.Color = Settings.FOV.Color
            FOVCircle.Visible = Settings.FOV.Visible
        end)
    end
    
    if IsDrawingSupported then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                if not ESPObjects[player] then
                    CreateESP(player)
                end
                UpdateESP(player)
            end
        end
        
        for player, _ in pairs(ESPObjects) do
            if not Players:FindFirstChild(player.Name) then
                pcall(function()
                    for _, obj in pairs(ESPObjects[player]) do
                        if obj then obj:Remove() end
                    end
                end)
                ESPObjects[player] = nil
            end
        end
    end
    
    if Settings.Enabled then
        local newTarget = FindBestTarget()
        
        if CurrentTarget and IsValidTarget(CurrentTarget) then
            local targetPart = CurrentTarget.Character:FindFirstChild(Settings.Aim.Part) or CurrentTarget.Character:FindFirstChild("HumanoidRootPart")
            if targetPart then
                local targetScreenPosition, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
                
                if onScreen then
                    local screenPoint = Vector2.new(targetScreenPosition.X, targetScreenPosition.Y)
                    local centerScreen = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
                    local distance = (screenPoint - centerScreen).Magnitude
                    
                    if distance > Settings.FOV.Radius or HasObstacle(targetPart) then
                        CurrentTarget = nil
                    end
                else
                    CurrentTarget = nil
                end
            else
                CurrentTarget = nil
            end
        else
            CurrentTarget = nil
        end
        
        if not CurrentTarget and newTarget then
            CurrentTarget = newTarget
        end
        
        if CurrentTarget then
            local character = CurrentTarget.Character
            local targetPart = character:FindFirstChild(Settings.Aim.Part) or character:FindFirstChild("HumanoidRootPart")
            
            if targetPart then
                local cameraPosition = Camera.CFrame.Position
                local direction = (targetPart.Position - cameraPosition).Unit
                local targetCFrame = CFrame.lookAt(cameraPosition, cameraPosition + direction)
                
                if Settings.Aim.Smoothness > 0 then
                    Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, 1 - Settings.Aim.Smoothness)
                else
                    Camera.CFrame = targetCFrame
                end
            end
        end
    end
end

-- Criar GUI com Noclip - VERSÃO MOBILE (PAINEL GRANDE)
local function CreateGUI()
    local playerGui = LocalPlayer:FindFirstChild("PlayerGui") or Instance.new("PlayerGui")
    if not playerGui.Parent then
        playerGui.Parent = LocalPlayer
    end
    
    ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "AimbotGUI"
    ScreenGui.Parent = playerGui
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    
    -- PAINEL GRANDE PARA MOBILE (250x180)
    local main = Instance.new("Frame")
    main.Size = UDim2.new(0, 250, 0, 180)
    main.Position = UDim2.new(0, 10, 0, 10)
    main.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    main.BackgroundTransparency = 0.1
    main.BorderSizePixel = 0
    main.Active = true
    main.Draggable = true
    main.Parent = ScreenGui
    
    -- Título
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 30)
    title.Text = "🎯 Aimbot Mobile + Noclip"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 14
    title.Parent = main
    
    -- Botão Aimbot (linha 1)
    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(0.9, 0, 0, 35)
    toggleBtn.Position = UDim2.new(0.05, 0, 0.22, 0)
    toggleBtn.Text = "🔫 Aimbot: ON"
    toggleBtn.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
    toggleBtn.Font = Enum.Font.GothamBold
    toggleBtn.TextSize = 14
    toggleBtn.Parent = main
    
    toggleBtn.MouseButton1Click:Connect(function()
        Settings.Enabled = not Settings.Enabled
        toggleBtn.Text = Settings.Enabled and "🔫 Aimbot: ON" or "🔫 Aimbot: OFF"
        toggleBtn.BackgroundColor3 = Settings.Enabled and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
    end)
    
    -- Botão ESP (linha 2)
    local espBtn = Instance.new("TextButton")
    espBtn.Size = UDim2.new(0.9, 0, 0, 35)
    espBtn.Position = UDim2.new(0.05, 0, 0.44, 0)
    espBtn.Text = "👁️ ESP: ON"
    espBtn.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
    espBtn.Font = Enum.Font.GothamBold
    espBtn.TextSize = 14
    espBtn.Parent = main
    
    espBtn.MouseButton1Click:Connect(function()
        Settings.ESP.Enabled = not Settings.ESP.Enabled
        espBtn.Text = Settings.ESP.Enabled and "👁️ ESP: ON" or "👁️ ESP: OFF"
        espBtn.BackgroundColor3 = Settings.ESP.Enabled and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
    end)
    
    -- Botão NOCLIP (linha 3) - AGORA VISÍVEL!
    local noclipBtn = Instance.new("TextButton")
    noclipBtn.Size = UDim2.new(0.9, 0, 0, 35)
    noclipBtn.Position = UDim2.new(0.05, 0, 0.66, 0)
    noclipBtn.Text = "👻 Noclip: OFF"
    noclipBtn.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
    noclipBtn.Font = Enum.Font.GothamBold
    noclipBtn.TextSize = 14
    noclipBtn.Parent = main
    
    noclipBtn.MouseButton1Click:Connect(function()
        ToggleNoclip()
        noclipBtn.Text = Settings.Noclip.Enabled and "👻 Noclip: ON" or "👻 Noclip: OFF"
        noclipBtn.BackgroundColor3 = Settings.Noclip.Enabled and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
    end)
    
    -- Instrução (linha 4)
    local info = Instance.new("TextLabel")
    info.Size = UDim2.new(1, 0, 0, 20)
    info.Position = UDim2.new(0, 0, 0.88, 0)
    info.Text = "👇 Toque nos botões"
    info.TextColor3 = Color3.fromRGB(200, 200, 200)
    info.BackgroundTransparency = 1
    info.Font = Enum.Font.Gotham
    info.TextSize = 12
    info.Parent = main
end

-- Inicialização
local function Initialize()
    CreateGUI()
    
    if IsDrawingSupported then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                task.wait()
                CreateESP(player)
            end
        end
    end
    
    Players.PlayerAdded:Connect(function(player)
        if player ~= LocalPlayer and IsDrawingSupported then
            player.CharacterAdded:Connect(function()
                task.wait(0.5)
                CreateESP(player)
            end)
        end
    end)
    
    RunService.RenderStepped:Connect(Update)
    
    UserInputService.InputBegan:Connect(function(input)
        if input.KeyCode == Enum.KeyCode.F then
            Settings.Enabled = not Settings.Enabled
        elseif input.KeyCode == Enum.KeyCode.G then
            Settings.ESP.Enabled = not Settings.ESP.Enabled
        elseif input.KeyCode == Enum.KeyCode.H then
            ToggleNoclip()
        end
    end)
    
    StarterGui:SetCore("SendNotification", {
        Title = "Aimbot Mobile + Noclip",
        Text = "Botões na tela | H=Noclip",
        Duration = 4
    })
end

task.spawn(Initialize)
]])()
