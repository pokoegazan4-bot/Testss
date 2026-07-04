--[[
    Touch Fling GUI
    Работает на большинстве экзекьюторов
]]

-- Получаем игрока и его персонажа
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

-- Переменные
local flingEnabled = false
local connection = nil
local target = nil

-- Функция для получения HumanoidRootPart
local function getRoot(character)
    return character and character:FindFirstChild("HumanoidRootPart")
end

-- Функция для получения Humanoid
local function getHumanoid(character)
    return character and character:FindFirstChildOfClass("Humanoid")
end

-- Функция Touch Fling'a
local function applyFling(victim)
    local victimRoot = getRoot(victim)
    local victimHumanoid = getHumanoid(victim)
    
    if not victimRoot or not victimHumanoid then
        return
    end
    
    -- Настройки флинга
    local flingPower = Vector3.new(99999, 99999, 99999)
    local flingUp = Vector3.new(0, 99999, 0)
    
    -- Применяем силу
    victimRoot.Velocity = flingPower
    victimRoot.RotVelocity = flingUp
    
    -- Дополнительный толчок через AssemblyLinearVelocity (более сильный)
    if victimRoot:FindFirstChild("AssemblyLinearVelocity") then
        victimRoot.AssemblyLinearVelocity.VectorVelocity = flingPower
    end
    
    -- Отключаем сидение чтобы игрок не застрял
    if victimHumanoid.SeatPart then
        victimHumanoid.Sit = false
    end
end

-- Основной цикл для постоянного флинга
local function startFlingLoop()
    if connection then
        connection:Disconnect()
    end
    
    connection = RunService.Heartbeat:Connect(function()
        if not flingEnabled or not target then
            return
        end
        
        if target.Parent and target.Parent:FindFirstChild("Humanoid") then
            applyFling(target.Parent)
        else
            target = nil
        end
    end)
end

-- Создаём GUI
local function createGUI()
    local gui = Instance.new("ScreenGui")
    gui.Name = "TouchFlingGUI"
    gui.Parent = game.CoreGui
    gui.ResetOnSpawn = false
    
    -- Главный фрейм
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, 250, 0, 180)
    mainFrame.Position = UDim2.new(0.5, -125, 0.3, 0)
    mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    mainFrame.BorderSizePixel = 0
    mainFrame.Active = true
    mainFrame.Draggable = true
    mainFrame.Parent = gui
    
    -- Закруглённые углы
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = mainFrame
    
    -- Заголовок
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 35)
    title.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    title.BorderSizePixel = 0
    title.Text = "Touch Fling"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 18
    title.Parent = mainFrame
    
    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 8)
    titleCorner.Parent = title
    
    -- Текст статуса
    local statusText = Instance.new("TextLabel")
    statusText.Size = UDim2.new(1, 0, 0, 30)
    statusText.Position = UDim2.new(0, 0, 0, 45)
    statusText.BackgroundTransparency = 1
    statusText.Text = "Статус: Неактивен"
    statusText.TextColor3 = Color3.fromRGB(255, 100, 100)
    statusText.Font = Enum.Font.Gotham
    statusText.TextSize = 14
    statusText.Parent = mainFrame
    
    -- Текст цели
    local targetText = Instance.new("TextLabel")
    targetText.Size = UDim2.new(1, 0, 0, 30)
    targetText.Position = UDim2.new(0, 0, 0, 75)
    targetText.BackgroundTransparency = 1
    targetText.Text = "Цель: Не выбрана"
    targetText.TextColor3 = Color3.fromRGB(200, 200, 200)
    targetText.Font = Enum.Font.Gotham
    targetText.TextSize = 14
    targetText.Parent = mainFrame
    
    -- Кнопка вкл/выкл
    local toggleButton = Instance.new("TextButton")
    toggleButton.Size = UDim2.new(0.8, 0, 0, 35)
    toggleButton.Position = UDim2.new(0.1, 0, 0, 115)
    toggleButton.BackgroundColor3 = Color3.fromRGB(50, 150, 50)
    toggleButton.BorderSizePixel = 0
    toggleButton.Text = "ВКЛЮЧИТЬ (T)"
    toggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggleButton.Font = Enum.Font.GothamBold
    toggleButton.TextSize = 14
    toggleButton.AutoButtonColor = false
    toggleButton.Parent = mainFrame
    
    local buttonCorner = Instance.new("UICorner")
    buttonCorner.CornerRadius = UDim.new(0, 6)
    buttonCorner.Parent = toggleButton
    
    -- Кнопка закрытия
    local closeButton = Instance.new("TextButton")
    closeButton.Size = UDim2.new(0, 25, 0, 25)
    closeButton.Position = UDim2.new(1, -30, 0, 5)
    closeButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    closeButton.BorderSizePixel = 0
    closeButton.Text = "X"
    closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeButton.Font = Enum.Font.GothamBold
    closeButton.TextSize = 14
    closeButton.Parent = mainFrame
    
    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0, 4)
    closeCorner.Parent = closeButton
    
    -- Функционал кнопки закрытия
    closeButton.MouseButton1Click:Connect(function()
        flingEnabled = false
        target = nil
        if connection then
            connection:Disconnect()
            connection = nil
        end
        gui:Destroy()
    end)
    
    -- Функционал кнопки вкл/выкл
    toggleButton.MouseButton1Click:Connect(function()
        flingEnabled = not flingEnabled
        
        if flingEnabled then
            toggleButton.Text = "ВЫКЛЮЧИТЬ (T)"
            toggleButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
            statusText.Text = "Статус: Ожидание цели..."
            statusText.TextColor3 = Color3.fromRGB(255, 255, 100)
            startFlingLoop()
        else
            toggleButton.Text = "ВКЛЮЧИТЬ (T)"
            toggleButton.BackgroundColor3 = Color3.fromRGB(50, 150, 50)
            statusText.Text = "Статус: Неактивен"
            statusText.TextColor3 = Color3.fromRGB(255, 100, 100)
            target = nil
            if connection then
                connection:Disconnect()
                connection = nil
            end
        end
    end)
    
    -- Обработчик нажатия мыши (выбор цели)
    UserInputService.InputBegan:Connect(function(input, processed)
        if processed then return end
        
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            if not flingEnabled then return end
            
            -- Получаем то, на что нажали
            local mousePos = UserInputService:GetMouseLocation()
            local camera = workspace.CurrentCamera
            local ray = camera:ViewportPointToRay(mousePos.X, mousePos.Y)
            
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Blacklist
            params.FilterDescendantsInstances = {LocalPlayer.Character}
            
            local result = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
            
            if result then
                local hitInstance = result.Instance
                local hitChar = hitInstance:FindFirstAncestorOfClass("Model")
                
                if hitChar and hitChar:FindFirstChild("Humanoid") and hitChar ~= LocalPlayer.Character then
                    target = hitChar
                    targetText.Text = "Цель: " .. hitChar.Name
                    
                    -- Применяем флинг сразу и обновляем GUI
                    applyFling(target)
                end
            end
        end
    end)
    
    -- Горячая клавиша T для переключения
    UserInputService.InputBegan:Connect(function(input, processed)
        if processed then return end
        if input.KeyCode == Enum.KeyCode.T then
            toggleButton.MouseButton1Click:Fire()
        end
    end)
    
    return gui
end

-- Запускаем GUI
local gui = createGUI()

-- Уведомление
game.StarterGui:SetCore("SendNotification", {
    Title = "Touch Fling",
    Text = "Нажми T чтобы включить, затем кликай по игрокам!",
    Duration = 5
})

print("Touch Fling загружен! Нажми T для включения, затем кликай по игрокам.")
