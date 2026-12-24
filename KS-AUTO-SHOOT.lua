local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer

local Radius = 10
local AutoShoot = false

-- GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AutoShootGUI"
ScreenGui.ResetOnSpawn = false

ScreenGui.Parent = game:GetService("CoreGui")

local Button = Instance.new("TextButton")
Button.Size = UDim2.new(0, 150, 0, 45)
Button.Position = UDim2.new(0.5, -75, 0.5, 0)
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

    if AutoShoot then
        Button.Text = "AUTO SHOOT : ON"
        Button.BackgroundColor3 = Color3.fromRGB(40, 170, 70)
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

-- Deteksi bola
RunService.Heartbeat:Connect(function()
    if not AutoShoot then return end

    local Character = Player.Character
    local Root = Character and Character:FindFirstChild("HumanoidRootPart")
    local Ball = GetBall()

    if not Root or not Ball then return end

    local Distance = (Root.Position - Ball.Position).Magnitude

    if Distance <= Radius then
        print("BALL IN RANGE - READY TO SHOOT")
    end
end)
