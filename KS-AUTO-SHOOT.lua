local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local Player = Players.LocalPlayer

local Enabled = true
local MinDistance = 2
local MaxDistance = 6
local Cooldown = 0.5
local LastShoot = 0

local function GetBall()
    local Character = Player.Character
    if not Character then return nil end

    local HRP = Character:FindFirstChild("HumanoidRootPart")
    if not HRP then return nil end

    local NearestBall = nil
    local NearestDistance = MaxDistance

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            local Name = obj.Name:lower()

            if Name:find("ball") or Name:find("soccer") then
                local Distance = (obj.Position - HRP.Position).Magnitude

                if Distance <= NearestDistance
                and Distance >= MinDistance then
                    NearestBall = obj
                    NearestDistance = Distance
                end
            end
        end
    end

    return NearestBall
end

RunService.Heartbeat:Connect(function()
    if not Enabled then return end
    if tick() - LastShoot < Cooldown then return end

    local Ball = GetBall()

    if Ball then
        LastShoot = tick()

        VirtualInputManager:SendMouseButtonEvent(
            500, 500, 0, true, game, 0
        )

        task.wait(0.05)

        VirtualInputManager:SendMouseButtonEvent(
            500, 500, 0, false, game, 0
        )
    end
end)
