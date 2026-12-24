
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local Radius = 10
local AutoShoot = true

local function GetBall()
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart")
        and obj.Name:lower():find("ball") then
            return obj
        end
    end
end

RunService.Heartbeat:Connect(function()
    if not AutoShoot then return end

    local Character = Player.Character
    local Root = Character and Character:FindFirstChild("HumanoidRootPart")
    local Ball = GetBall()

    if not Root or not Ball then return end

    local Distance = (Root.Position - Ball.Position).Magnitude

    if Distance <= Radius then
        print("BALL IN RANGE - READY TO SHOOT")
        -- Pemicu Shoot perlu disesuaikan
        -- dengan mekanisme Brookhaven.
    end
end)
