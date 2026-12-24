-- Brookhaven Football Aim Assistant
-- Lua / Delta Executor

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "FootballAimAssistant"
gui.ResetOnSpawn = false
gui.Parent = game:GetService("CoreGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(245, 310)
frame.Position = UDim2.new(0, 20, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(20, 25, 35)
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 42)
title.BackgroundTransparency = 1
title.Text = "FOOTBALL AIM"
title.TextColor3 = Color3.new(1,1,1)
title.TextSize = 19
title.Parent = frame

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -10, 0, 45)
status.Position = UDim2.new(0, 5, 0, 255)
status.BackgroundTransparency = 1
status.TextColor3 = Color3.new(1,1,1)
status.TextSize = 13
status.Text = "Searching ball..."
status.Parent = frame

local selected = "CM"

local function makeButton(name, y)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.8, 0, 0, 38)
    b.Position = UDim2.new(0.1, 0, 0, y)
    b.Text = name
    b.TextSize = 16
    b.BackgroundColor3 = Color3.fromRGB(40,90,130)
    b.TextColor3 = Color3.new(1,1,1)
    b.Parent = frame
    Instance.new("UICorner", b).CornerRadius = UDim.new(0,7)

    b.MouseButton1Click:Connect(function()
        selected = name
        title.Text = "POSITION: " .. name
    end)
end

makeButton("GK",55)
makeButton("BACK",100)
makeButton("CM",145)
makeButton("ST",190)

-- Ground circle
local marker = Instance.new("Part")
marker.Name = "FootballGroundMarker"
marker.Shape = Enum.PartType.Cylinder
marker.Size = Vector3.new(0.12,5,5)
marker.Anchored = true
marker.CanCollide = false
marker.Material = Enum.Material.Neon
marker.Color = Color3.fromRGB(0,255,100)
marker.Transparency = 0.25
marker.Parent = Workspace

local ballNames = {
    ["soccerball"] = true,
    ["soccer ball"] = true,
    ["ball"] = true,
    ["football"] = true,
    ["soccer"] = true,
}

local function findBall()
    local bestBall
    local nearest = math.huge
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return nil end

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            local name = obj.Name:lower()
            if ballNames[name] or name:find("soccer") or name:find("football") then
                local distance = (obj.Position-root.Position).Magnitude
                if distance < nearest then
                    nearest = distance
                    bestBall = obj
                end
            end
        end
    end

    return bestBall
end

local function update()
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local ball = findBall()
    local target

    if ball then
        local velocity = ball.AssemblyLinearVelocity
        local speed = velocity.Magnitude
        local predictionTime = math.clamp(speed/35, 0.2, 2)
        target = ball.Position + velocity * predictionTime
        status.Text = "Ball: " .. ball.Name .. " | " .. math.floor(speed) .. " speed"
    else
        local distances = {GK=5, BACK=7, CM=12, ST=10}
        target = root.Position + root.CFrame.LookVector * distances[selected]
        status.Text = "Ball not found | " .. selected
    end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {character, marker}

    local result = Workspace:Raycast(
        target + Vector3.new(0,15,0),
        Vector3.new(0,-60,0),
        params
    )

    if result then
        marker.CFrame = CFrame.new(result.Position + Vector3.new(0,0.08,0))
            * CFrame.Angles(0,0,math.rad(90))
        marker.Transparency = 0.25
    else
        marker.Transparency = 1
    end
end

while task.wait(1) do
    update()
end
