
-- BROOKHAVEN COMPLETE FOOTBALL HUB
-- RAZ ROCKET + AIM ASSIST + BALL TRACKER
-- Delta Executor Mobile / PC

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local UIS = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer

pcall(function()
    local old = CoreGui:FindFirstChild("RazRocketHub")
    if old then old:Destroy() end
end)

local role = "GK"
local holding = false
local shot = false
local opened = true

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "RazRocketHub"
gui.ResetOnSpawn = false
gui.Parent = CoreGui

local function round(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
end

local function makeButton(parent, name, text, size, pos, color)
    local b = Instance.new("TextButton")
    b.Name = name
    b.Text = text
    b.Size = size
    b.Position = pos
    b.BackgroundColor3 = color
    b.TextColor3 = Color3.new(1,1,1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.Parent = parent
    round(b, 8)
    return b
end

-- DRAG
local function draggable(frame, handle)
    local active = false
    local start, original

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            active = true
            start = input.Position
            original = frame.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    active = false
                end
            end)
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if active and (
            input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseMovement
        ) then
            local d = input.Position - start
            frame.Position = UDim2.new(
                original.X.Scale, original.X.Offset+d.X,
                original.Y.Scale, original.Y.Offset+d.Y
            )
        end
    end)
end

-- FLOATING TOGGLE
local toggle = makeButton(
    gui, "Toggle", "R",
    UDim2.new(0,52,0,52),
    UDim2.new(0,15,0.45,0),
    Color3.fromRGB(0,130,255)
)
toggle.TextSize = 22
round(toggle, 100)
draggable(toggle, toggle)

-- PANEL
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0,320,0,345)
panel.Position = UDim2.new(0.5,-160,0.2,0)
panel.BackgroundColor3 = Color3.fromRGB(23,25,31)
panel.Parent = gui
round(panel, 12)

local header = Instance.new("Frame")
header.Size = UDim2.new(1,0,0,42)
header.BackgroundColor3 = Color3.fromRGB(0,105,205)
header.Parent = panel
round(header, 12)
draggable(panel, header)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,-50,1,0)
title.Position = UDim2.new(0,12,0,0)
title.BackgroundTransparency = 1
title.Text = "RAZ ROCKET FOOTBALL HUB"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local close = makeButton(
    header, "Close", "×",
    UDim2.new(0,34,0,30),
    UDim2.new(1,-39,0,6),
    Color3.fromRGB(175,40,45)
)

local function setOpen(state)
    opened = state
    panel.Visible = state
    toggle.Text = state and "×" or "R"
end

toggle.MouseButton1Click:Connect(function()
    setOpen(not opened)
end)

close.MouseButton1Click:Connect(function()
    setOpen(false)
end)

-- ROLE
local roleLabel = Instance.new("TextLabel")
roleLabel.Size = UDim2.new(1,-20,0,22)
roleLabel.Position = UDim2.new(0,10,0,48)
roleLabel.BackgroundTransparency = 1
roleLabel.Text = "SELECT ROLE"
roleLabel.TextColor3 = Color3.new(1,1,1)
roleLabel.Font = Enum.Font.GothamBold
roleLabel.TextSize = 12
roleLabel.TextXAlignment = Enum.TextXAlignment.Left
roleLabel.Parent = panel

local roles = {"GK","BACK","CM","ST"}
local roleButtons = {}

for i,r in ipairs(roles) do
    local b = makeButton(
        panel,r,r,
        UDim2.new(0,70,0,35),
        UDim2.new(0,10+(i-1)*77,0,73),
        Color3.fromRGB(45,48,57)
    )

    roleButtons[r] = b

    b.MouseButton1Click:Connect(function()
        role = r
        for name,btn in pairs(roleButtons) do
            btn.BackgroundColor3 =
                name == role and Color3.fromRGB(0,155,90)
                or Color3.fromRGB(45,48,57)
        end
    end)
end

roleButtons.GK.BackgroundColor3 = Color3.fromRGB(0,155,90)

-- RAZ ROCKET
local raz = makeButton(
    panel,"RazRocket","HOLD RAZ ROCKET",
    UDim2.new(1,-20,0,44),
    UDim2.new(0,10,0,118),
    Color3.fromRGB(170,35,40)
)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1,-20,0,22)
status.Position = UDim2.new(0,10,0,166)
status.BackgroundTransparency = 1
status.Text = "RAZ: Ready"
status.TextColor3 = Color3.new(1,1,1)
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.Parent = panel

-- TRACKER INFO
local tracker = Instance.new("TextLabel")
tracker.Size = UDim2.new(1,-20,0,22)
tracker.Position = UDim2.new(0,10,0,192)
tracker.BackgroundTransparency = 1
tracker.Text = "BALL: Searching..."
tracker.TextColor3 = Color3.fromRGB(100,200,255)
tracker.Font = Enum.Font.Gotham
tracker.TextSize = 11
tracker.Parent = panel

local prediction = Instance.new("TextLabel")
prediction.Size = UDim2.new(1,-20,0,22)
prediction.Position = UDim2.new(0,10,0,218)
prediction.BackgroundTransparency = 1
prediction.Text = "PREDICTION: --"
prediction.TextColor3 = Color3.new(1,1,1)
prediction.Font = Enum.Font.Gotham
prediction.TextSize = 11
prediction.Parent = panel

local aimInfo = Instance.new("TextLabel")
aimInfo.Size = UDim2.new(1,-20,0,22)
aimInfo.Position = UDim2.new(0,10,0,244)
aimInfo.BackgroundTransparency = 1
aimInfo.Text = "AIM: Waiting..."
aimInfo.TextColor3 = Color3.fromRGB(0,255,130)
aimInfo.Font = Enum.Font.Gotham
aimInfo.TextSize = 11
aimInfo.Parent = panel

local help = Instance.new("TextLabel")
help.Size = UDim2.new(1,-20,0,40)
help.Position = UDim2.new(0,10,0,275)
help.BackgroundTransparency = 1
help.Text = "Green = recommended position\nYellow = predicted ball landing"
help.TextColor3 = Color3.fromRGB(180,180,180)
help.Font = Enum.Font.Gotham
help.TextSize = 10
help.Parent = panel

-- ROLE DISTANCES
local distances = {
    GK = 5,
    BACK = 7,
    CM = 12,
    ST = 10
}

-- FIND INVENTORY BALL
local function findBallTool()
    local character = player.Character
    local backpack = player:FindFirstChildOfClass("Backpack")

    local function check(container)
        if not container then return nil end
        for _,item in ipairs(container:GetChildren()) do
            if item:IsA("Tool") then
                local n = item.Name:lower()
                if n:find("ball") or n:find("soccer")
                or n:find("football") then
                    return item
                end
            end
        end
    end

    return check(character) or check(backpack)
end

-- RAZ HOLD
raz.InputBegan:Connect(function(input)
    if input.UserInputType ~= Enum.UserInputType.Touch
    and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
        return
    end

    if holding then return end
    holding = true
    shot = false

    task.spawn(function()
        while holding and not shot do
            local character = player.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local backpack = player:FindFirstChildOfClass("Backpack")
            local ball = findBallTool()

            if humanoid and ball then
                if ball.Parent == character then
                    status.Text = "RAZ: BALL HELD - SHOOT"
                    raz.Text = "SHOOT!"
                    ball:Activate()
                    shot = true
                elseif ball.Parent == backpack then
                    humanoid:EquipTool(ball)
                    status.Text = "RAZ: GRABBING BALL"
                end
            else
                status.Text = "RAZ: BALL NOT FOUND"
            end

            task.wait(0.05)
        end
    end)
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        holding = false
        raz.Text = "HOLD RAZ ROCKET"
        if not shot then status.Text = "RAZ: STOPPED" end
    end
end)

-- WORLD BALL TRACKER
local function findWorldBall(root)
    local best, bestDistance = nil, math.huge

    for _,obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            local n = obj.Name:lower()
            if n == "ball" or n:find("soccer") or n:find("football") then
                local d = (obj.Position-root.Position).Magnitude
                if d < bestDistance and d < 250 then
                    best = obj
                    bestDistance = d
                end
            end
        end
    end

    return best
end

-- GROUND MARKERS
local function makeMarker(name,color,size)
    local p = Instance.new("Part")
    p.Name = name
    p.Shape = Enum.PartType.Cylinder
    p.Size = Vector3.new(0.12,size,size)
    p.Material = Enum.Material.Neon
    p.Color = color
    p.Transparency = 0.2
    p.Anchored = true
    p.CanCollide = false
    p.Parent = Workspace
    return p
end

local positionMarker = makeMarker(
    "RecommendedPosition",
    Color3.fromRGB(0,255,100),5
)

local landingMarker = makeMarker(
    "BallLandingPosition",
    Color3.fromRGB(255,210,0),3
)

-- AIM DIRECTION LINE
local aimLine = Instance.new("Part")
aimLine.Name = "KickDirection"
aimLine.Anchored = true
aimLine.CanCollide = false
aimLine.Material = Enum.Material.Neon
aimLine.Color = Color3.fromRGB(0,170,255)
aimLine.Transparency = 0.15
aimLine.Size = Vector3.new(0.12,0.12,1)
aimLine.Parent = Workspace

local function groundPosition(position)
    local ray = Workspace:Raycast(
        position+Vector3.new(0,12,0),
        Vector3.new(0,-60,0)
    )
    return ray and ray.Position or position
end

-- UPDATE TRACKER AND AIM
task.spawn(function()
    while task.wait(1) do
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")

        if root then
            local ball = findWorldBall(root)

            local forward = root.CFrame.LookVector
            local aimDistance = distances[role] or 10
            local recommended = root.Position + forward*aimDistance

            local target = recommended
            local ballPosition = nil

            if ball then
                local velocity = ball.AssemblyLinearVelocity
                local speed = velocity.Magnitude
                local time = math.clamp(speed/35,0.2,2)

                ballPosition = ball.Position
                target = ball.Position + velocity*time

                tracker.Text = "BALL: " .. ball.Name
                prediction.Text =
                    "PREDICTION: X " ..
                    math.floor(target.X) ..
                    " / Z " .. math.floor(target.Z)
            else
                tracker.Text = "BALL: Not detected"
                prediction.Text = "PREDICTION: Waiting for ball"
            end

            -- Position recommendation
            local position = groundPosition(recommended)
            positionMarker.CFrame =
                CFrame.new(position+Vector3.new(0,0.08,0))
                * CFrame.Angles(0,0,math.rad(90))

            -- Predicted landing
            if ballPosition then
                local landing = groundPosition(target)
                landingMarker.CFrame =
                    CFrame.new(landing+Vector3.new(0,0.09,0))
                    * CFrame.Angles(0,0,math.rad(90))
            else
                landingMarker.Transparency = 1
            end

            -- Kick direction recommendation
            local aimTarget = ballPosition or
                (root.Position+forward*60)

            local flatStart = root.Position
            local flatEnd = Vector3.new(
                aimTarget.X,
                root.Position.Y,
                aimTarget.Z
            )

            local distance = (flatEnd-flatStart).Magnitude

            if distance > 0.1 then
                aimLine.Size = Vector3.new(0.12,0.12,distance)
                aimLine.CFrame = CFrame.lookAt(
                    (flatStart+flatEnd)/2,
                    flatEnd
                )
            end

            aimInfo.Text = "AIM: " .. role .. " direction"
        end
    end
end)

print("COMPLETE FOOTBALL HUB LOADED")
