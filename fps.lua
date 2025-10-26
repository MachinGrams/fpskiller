local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local backpack = player:WaitForChild("Backpack")

-- Quitar solo accesorios a todos los jugadores al inicio
for _, plr in ipairs(Players:GetPlayers()) do
    local char = plr.Character
    if char then
        for _, acc in ipairs(char:GetChildren()) do
            if acc:IsA("Accessory") then
                acc:Destroy()
            end
        end
    end
end

-- Lista completa de herramientas
local tools = {
    "Dark Matter Slap",
    "Flame Slap",
    "Nuclear Slap",
    "Galaxy Slap",
    "Splatter Slap",
    "Ruby Slap",
    "Emerald Slap",
    "Diamond Slap",
    "Gold Slap",
    "Iron Slap",
    "Slap"
}

-- 🔹 Empieza desactivado hasta que se cargue el inventario
local activo = false

-- Función para equipar todas las Slaps
local function equipTools()
    if not activo then return end
    for _, toolName in ipairs(tools) do
        local tool = backpack:FindFirstChild(toolName) or character:FindFirstChild(toolName)
        if tool and tool.Parent ~= character then
            tool.Parent = character
        end
    end
    local glitchedTool = backpack:FindFirstChild("Glitched Slap") or character:FindFirstChild("Glitched Slap")
    if glitchedTool and glitchedTool.Parent ~= character then
        glitchedTool.Parent = character
    end
end

-- Función para desequipar todas las Slaps
local function unequipTools()
    for _, toolName in ipairs(tools) do
        local tool = character:FindFirstChild(toolName)
        if tool then
            tool.Parent = backpack
        end
    end
    local glitchedTool = character:FindFirstChild("Glitched Slap")
    if glitchedTool then
        glitchedTool.Parent = backpack
    end
end

-- === UI ===
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PortSniffUI"
ScreenGui.Parent = player:WaitForChild("PlayerGui")

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 300, 0, 150)
Frame.Position = UDim2.new(0.5, -150, 0.3, 0)
Frame.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
Frame.BorderSizePixel = 0
Frame.AnchorPoint = Vector2.new(0.5,0)
Frame.Parent = ScreenGui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 15)
Corner.Parent = Frame

-- Título
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -20, 0, 40)
Title.Position = UDim2.new(0, 10, 0, 10)
Title.BackgroundTransparency = 1
Title.Text = "! PortSniff DEVOURER [PUBLIC]"
Title.TextColor3 = Color3.fromRGB(0, 255, 255)
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.Parent = Frame

-- Botón gris dentro de la UI
local Button = Instance.new("TextButton")
Button.Size = UDim2.new(0, 200, 0, 50)
Button.Position = UDim2.new(0.5, -100, 0, 60)
Button.BackgroundColor3 = Color3.fromRGB(120, 120, 120)
Button.TextColor3 = Color3.fromRGB(255, 255, 255)
Button.Font = Enum.Font.GothamBold
Button.TextScaled = true
Button.Text = "⏳ Cargando..."
Button.Parent = Frame

local ButtonCorner = Instance.new("UICorner")
ButtonCorner.CornerRadius = UDim.new(0, 12)
ButtonCorner.Parent = Button

-- Función para alternar el estado
local function toggleActive()
    activo = not activo
    if activo then
        Button.Text = "🟢 stop"
        equipTools()
    else
        Button.Text = "🔴 start"
        unequipTools()
    end
end

-- 🔹 Esperar a que se cargue el inventario antes de activarse
task.spawn(function()
    local timeout = 10
    local loaded = false
    local startTime = tick()

    while tick() - startTime < timeout do
        local allLoaded = true
        for _, toolName in ipairs(tools) do
            if not backpack:FindFirstChild(toolName) then
                allLoaded = false
                break
            end
        end
        if allLoaded then
            loaded = true
            break
        end
        task.wait(0.5)
    end

    if loaded then
        activo = true
        Button.Text = "🟢 stop"
        equipTools()
    else
        Button.Text = "⚠️ No se detectaron todas las Slaps"
    end
end)

-- Click del botón
Button.MouseButton1Click:Connect(toggleActive)

-- Tecla C para activar/desactivar
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed and input.KeyCode == Enum.KeyCode.C then
        toggleActive()
    end
end)

-- Loop para reequipar automáticamente las Slaps mientras activo
RunService.RenderStepped:Connect(function()
    if activo and character and character:FindFirstChildOfClass("Humanoid") then
        equipTools()
    end
