local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local Player = Players.LocalPlayer

local Radius = 10
local AutoShoot = false
local IsTapping = false
local AlreadyShot = false

-- GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AutoShootGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game:GetService("CoreGui")

local Button = Instance.new("TextButton")
Button.Size = UDim2.new(0, 160, 0, 45)
Button.Position = UDim2.new(0, 20, 0, 150)
Button.BackgroundColor3 = Color3.fromRGB(170, 40, 40)
Button.TextColor3 = Color3.new(1, 1, 1)
Button.TextSize = 16
Button.Text = "AUTO SHOOT : OFF"
Button.Parent = ScreenGui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 10)
Corner.Parent = Button

-- ON / OFF
Button.MouseButton1Click:Connect(function()
    AutoShoot = not AutoShoot
    AlreadyShot = false

    if AutoShoot then
        Button.Text = "AUTO SHOOT : ON"
        Button.BackgroundColor3 = Color3.fromRGB(30, 170, 70)
    else
        Button.Text = "AUTO SHOOT : OFF"
        Button.BackgroundColor3 = Color3.fromRGB(170, 40, 40)
    end
end)

-- Cari bola
local function GetBall()
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart")
        and obj.Name:lower():find("ball") then
            return obj
        end
    end
    return nil
end

-- Tap layar
local function TapScreen()
    if IsTapping then return end
    IsTapping = true

    local Camera = workspace.CurrentCamera
    local Viewport = Camera.ViewportSize

    local X = Viewport.X / 2
    local Y = Viewport.Y / 2

    pcall(function()
        VirtualInputManager:SendMouseButtonEvent(
            X, Y, 0, true, game, 0
        )

        task.wait(0.05)

        VirtualInputManager:SendMouseButtonEvent(
            X, Y, 0, false, game, 0
        )
    end)

    IsTapping = false
end

-- Auto Shoot
RunService.Heartbeat:Connect(function()
    if not AutoShoot then return end

    local Character = Player.Character
    local Root = Character and Character:FindFirstChild("HumanoidRootPart")
    local Ball = GetBall()

    if not Root or not Ball then
        AlreadyShot = false
        return
    end

    local Distance = (Root.Position - Ball.Position).Magnitude

    if Distance <= Radius then
        if not AlreadyShot and not IsTapping then
            AlreadyShot = true
            task.spawn(TapScreen)
        end
    else
        AlreadyShot = false
    end
end)
