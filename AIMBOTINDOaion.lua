-- INDOAION MOBILE HUB
-- Dibuat khusus untuk perangkat mobile
-- Fitur: Aimbot + ESP Box + Tracer

-- Layanan yang digunakan
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- Pengaturan Awal
local Config = {
    Aimbot = {
        Enabled = false,
        FOV = 200,
        Smoothing = 0.8,
        TeamCheck = true,
        TargetPart = "Head"
    },
    ESP = {
        Enabled = false,
        Box = true,
        Tracer = true,
        TeamCheck = true,
        MaxDistance = 1000
    }
}

-- Variabel Global
local ESPObjects = {}
local isMenuOpen = true

-- Membuat tombol sederhana untuk antarmuka
local function CreateButton(parent, text, position, size, callback)
    local button = Instance.new("TextButton")
    button.Name = text
    button.Size = size
    button.Position = position
    button.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    button.Text = text
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 14
    button.BorderSizePixel = 0
    button.Parent = parent
    
    -- Efek visual saat tombol ditekan
    button.MouseButton1Down:Connect(function()
        button.BackgroundColor3 = Color3.fromRGB(65, 65, 65)
    end)
    
    button.MouseButton1Up:Connect(function()
        button.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
        callback()
    end)
    
    return button
end

-- Membuat Antarmuka Pengguna
local function CreateUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "IndoaionMobile"
    screenGui.ResetOnSpawn = false
    
    -- Bingkai Utama
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0.8, 0, 0.6, 0)
    mainFrame.Position = UDim2.new(0.1, 0, 0.2, 0)
    mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    mainFrame.BorderSizePixel = 2
    mainFrame.BorderColor3 = Color3.fromRGB(60, 60, 60)
    mainFrame.Parent = screenGui
    
    -- Bilang Judul
    local titleBar = Instance.new("TextLabel")
    titleBar.Name = "TitleBar"
    titleBar.Size = UDim2.new(1, 0, 0, 40)
    titleBar.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    titleBar.BorderSizePixel = 0
    titleBar.Text = "INDOAION MOBILE"
    titleBar.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleBar.Font = Enum.Font.GothamBold
    titleBar.TextSize = 16
    titleBar.Parent = mainFrame
    
    -- Close Button
    local closeButton = Instance.new("TextButton")
    closeButton.Name = "CloseButton"
    closeButton.Size = UDim2.new(0, 40, 0, 40)
    closeButton.Position = UDim2.new(1, -40, 0, 0)
    closeButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    closeButton.Text = "X"
    closeButton.TextColor3 = Color3.new(1, 1, 1)
    closeButton.Font = Enum.Font.GothamBold
    closeButton.TextSize = 16
    closeButton.BorderSizePixel = 0
    closeButton.Parent = titleBar
    
    -- Area Konten
    local contentFrame = Instance.new("Frame")
    contentFrame.Name = "ContentFrame"
    contentFrame.Size = UDim2.new(1, 0, 1, -40)
    contentFrame.Position = UDim2.new(0, 0, 0, 40)
    contentFrame.BackgroundTransparency = 1
    contentFrame.Parent = mainFrame
    
    -- Tombol Aimbot
    local aimbotButton = CreateButton(
        contentFrame,
        "Aimbot: OFF",
        UDim2.new(0.1, 0, 0.1, 0),
        UDim2.new(0.8, 0, 0.15, 0),
        function()
            Config.Aimbot.Enabled = not Config.Aimbot.Enabled
            aimbotButton.Text = "Aimbot: " .. (Config.Aimbot.Enabled and "ON" or "OFF")
            aimbotButton.BackgroundColor3 = Config.Aimbot.Enabled and 
                Color3.fromRGB(50, 200, 100) or 
                Color3.fromRGB(45, 45, 45)
        end
    )
    
    -- Tombol ESP
    local espButton = CreateButton(
        contentFrame,
        "ESP: OFF",
        UDim2.new(0.1, 0, 0.3, 0),
        UDim2.new(0.8, 0, 0.15, 0),
        function()
            Config.ESP.Enabled = not Config.ESP.Enabled
            espButton.Text = "ESP: " .. (Config.ESP.Enabled and "ON" or "OFF")
            espButton.BackgroundColor3 = Config.ESP.Enabled and 
                Color3.fromRGB(50, 200, 100) or 
                Color3.fromRGB(45, 45, 45)
            UpdateESP()
        end
    )
    
    -- Tombol Kotak ESP
    local boxButton = CreateButton(
        contentFrame,
        "Box: ON",
        UDim2.new(0.1, 0, 0.5, 0),
        UDim2.new(0.38, 0, 0.15, 0),
        function()
            Config.ESP.Box = not Config.ESP.Box
            boxButton.Text = "Box: " .. (Config.ESP.Box and "ON" or "OFF")
            boxButton.BackgroundColor3 = Config.ESP.Box and 
                Color3.fromRGB(50, 200, 100) or 
                Color3.fromRGB(45, 45, 45)
            UpdateESP()
        end
    )
    
    -- Tombol Garis Penunjuk
    local tracerButton = CreateButton(
        contentFrame,
        "Tracer: ON",
        UDim2.new(0.52, 0, 0.5, 0),
        UDim2.new(0.38, 0, 0.15, 0),
        function()
            Config.ESP.Tracer = not Config.ESP.Tracer
            tracerButton.Text = "Tracer: " .. (Config.ESP.Tracer and "ON" or "OFF")
            tracerButton.BackgroundColor3 = Config.ESP.Tracer and 
                Color3.fromRGB(50, 200, 100) or 
                Color3.fromRGB(45, 45, 45)
            UpdateESP()
        end
    )
    
    -- Fungsi Tombol Tutup
    closeButton.MouseButton1Click:Connect(function()
        isMenuOpen = not isMenuOpen
        mainFrame.Visible = isMenuOpen
    end)
    
    -- Tombol Tampil/Sembunyikan Menu (Mengambang)
    local toggleButton = Instance.new("TextButton")
    toggleButton.Name = "ToggleButton"
    toggleButton.Size = UDim2.new(0, 60, 0, 60)
    toggleButton.Position = UDim2.new(0.9, 0, 0.8, 0)
    toggleButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    toggleButton.BorderSizePixel = 0
    toggleButton.Text = "≡"
    toggleButton.TextColor3 = Color3.new(1, 1, 1)
    toggleButton.Font = Enum.Font.GothamBold
    toggleButton.TextSize = 24
    toggleButton.Parent = screenGui
    
    -- Membuat tombol menjadi bulat
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0.5, 0)
    corner.Parent = toggleButton
    
    -- Mengatur tampilan menu
    toggleButton.MouseButton1Click:Connect(function()
        isMenuOpen = not isMenuOpen
        mainFrame.Visible = isMenuOpen
    end)
    
    -- Membuat jendela bisa digeser
    local dragging
    local dragInput
    local dragStart
    local startPos

    local function update(input)
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(
            startPos.X.Scale, 
            startPos.X.Offset + delta.X, 
            startPos.Y.Scale, 
            startPos.Y.Offset + delta.Y
        )
    end

    titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or 
           input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = mainFrame.Position
            
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if (input.UserInputType == Enum.UserInputType.Touch or 
            input.UserInputType == Enum.UserInputType.MouseMovement) and dragging then
            update(input)
        end
    end)
    
    return screenGui
end

-- Fungsi-fungsi ESP
local function CreateESP(player)
    if player == LocalPlayer then return end
    
    local esp = {
        Box = Drawing.new("Square"),
        Tracer = Drawing.new("Line")
    }
    
    -- Box
    esp.Box.Visible = false
    esp.Box.Thickness = 1
    esp.Box.Filled = false
    esp.Box.Color = Color3.fromRGB(0, 200, 255)
    
    -- Tracer
    esp.Tracer.Visible = false
    esp.Tracer.Thickness = 1
    esp.Tracer.Color = Color3.fromRGB(255, 255, 255)
    
    ESPObjects[player] = esp
end

local function RemoveESP(player)
    local esp = ESPObjects[player]
    if esp then
        for _, drawing in pairs(esp) do
            drawing:Remove()
        end
        ESPObjects[player] = nil
    end
end

function UpdateESP()
    for player, esp in pairs(ESPObjects) do
        if player and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local rootPart = player.Character.HumanoidRootPart
            local head = player.Character:FindFirstChild("Head")
            local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
            
            if rootPart and head and humanoid and humanoid.Health > 0 then
                local position, onScreen = Camera:WorldToViewportPoint(rootPart.Position)
                
                if onScreen then
                    local scale = 1 / (position.Z * math.tan(math.rad(Camera.FieldOfView / 2)) * 2) * 1000
                    local width = 4 * scale
                    local height = 5 * scale
                    
                    -- Box
                    esp.Box.Size = Vector2.new(width, height)
                    esp.Box.Position = Vector2.new(position.X - width / 2, position.Y - height / 2)
                    esp.Box.Visible = Config.ESP.Enabled and Config.ESP.Box
                    
                    -- Tracer
                    esp.Tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                    esp.Tracer.To = Vector2.new(position.X, position.Y + height / 2)
                    esp.Tracer.Visible = Config.ESP.Enabled and Config.ESP.Tracer
                else
                    esp.Box.Visible = false
                    esp.Tracer.Visible = false
                end
            else
                esp.Box.Visible = false
                esp.Tracer.Visible = false
            end
        else
            if esp then
                esp.Box.Visible = false
                esp.Tracer.Visible = false
        end
    end
end

-- Memeriksa apakah ada dinding antara pemain dengan target
local function IsVisible(targetPart)
    if not targetPart then return false end
    
    -- Membuat garis dari kamera ke target
    local origin = Camera.CFrame.Position
    local direction = (targetPart.Position - origin).Unit
    local ray = Ray.new(origin, direction * 1000)
    
    -- Mengabaikan bagian tertentu untuk menghindari kesalahan deteksi
    local ignoreList = {LocalPlayer.Character, targetPart.Parent}
    local hit, position = workspace:FindPartOnRayWithIgnoreList(ray, ignoreList)
    
    -- Jika mengenai sesuatu, periksa apakah itu target
    if hit then
        -- Jika mengenai target atau bagian dari model target, berarti terlihat
        local targetModel = targetPart:FindFirstAncestorOfClass("Model")
        if hit:IsDescendantOf(targetModel) then
            return true
        end
        return false
    end
    
    return true
end

-- Fungsi-fungsi Aimbot
local function GetClosestPlayer()
    local closestPlayer = nil
    local shortestDistance = math.huge
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local humanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")
            local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
            
            if humanoidRootPart and humanoid and humanoid.Health > 0 then
                -- Check if target is visible (not behind wall)
                if not IsVisible(humanoidRootPart) then
                    continue
                end
                
                local screenPoint = Camera:WorldToViewportPoint(humanoidRootPart.Position)
                
                -- Check if target is on screen
                if screenPoint.Z > 0 then
                    local distance = (Vector2.new(screenPoint.X, screenPoint.Y) - 
                                   Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)).Magnitude
                    
                    if distance < Config.Aimbot.FOV and distance < shortestDistance then
                        closestPlayer = player
                        shortestDistance = distance
                    end
                end
            end
        end
    end
    
    return closestPlayer
end

local function AimAt(target)
    if not target or not target.Character then return end
    
    local targetPart = target.Character:FindFirstChild(Config.Aimbot.TargetPart) or 
                      target.Character:FindFirstChild("HumanoidRootPart")
    if not targetPart then return end
    
    local targetPosition = targetPart.Position
    
    -- Menambahkan prediksi pergerakan
    local velocity = targetPart.Velocity
    targetPosition = targetPosition + (velocity * 0.1) -- Simple prediction
    
    -- Memperhalus pergerakan aim
    local direction = (targetPosition - Camera.CFrame.Position).Unit
    local currentLook = Camera.CFrame.LookVector
    local newLook = currentLook:Lerp(direction, 1 - Config.Aimbot.Smoothing)
    
    -- Mengatur kamera untuk melihat ke arah target
    Camera.CFrame = CFrame.new(Camera.CFrame.Position, Camera.CFrame.Position + newLook)
end

-- Perulangan Utama
local function MainLoop()
    -- Aimbot
    if Config.Aimbot.Enabled then
        local target = GetClosestPlayer()
        if target then
            AimAt(target)
        end
    end
    
    -- Update ESP
    if Config.ESP.Enabled then
        UpdateESP()
    end
end

-- Initialize
local function Init()
    -- Create UI
    local ui = CreateUI()
    ui.Parent = game:GetService("CoreGui")
    
    -- Inisialisasi ESP untuk pemain yang sudah ada
    for _, player in ipairs(Players:GetPlayers()) do
        CreateESP(player)
    end
    
    -- Mengatur event untuk pemain yang bergabung/keluar
    Players.PlayerAdded:Connect(CreateESP)
    Players.PlayerRemoving:Connect(RemoveESP)
    
    -- Start main loop
    RunService.RenderStepped:Connect(MainLoop)
    
    -- Tampilkan pesan selamat datang
    print("INDOAION MOBILE HUB loaded! Tap the ≡ button to open menu")
end

-- Jalankan inisialisasi
Init()
