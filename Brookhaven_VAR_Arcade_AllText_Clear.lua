-- Brookhaven VAR | Delta Executor | Client-side observer
-- Cyberpunk Arcade Edition | touch/mouse camera orbit, draggable panel, hide/show toggle.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local enabled = false
local ball = nil
local goal = nil
local ballCamera = false
local alarmEnabled = true
local lastGoalTime = 0
local yaw = 0
local pitch = -15
local distance = 16
local previousPosition = nil
local savedCameraType = camera.CameraType

local gui = Instance.new("ScreenGui")
gui.Name = "BrookhavenVAR_Cyberpunk"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Name = "MainPanel"
frame.Size = UDim2.fromOffset(300, 210)
frame.Position = UDim2.new(0, 15, 0.35, 0)
frame.BackgroundColor3 = Color3.fromRGB(5, 7, 18)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(0, 235, 255)
panelStroke.Thickness = 2.2
panelStroke.Transparency = 0.08
panelStroke.Parent = frame
local panelGradient = Instance.new("UIGradient")
panelGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(13, 18, 42)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(28, 8, 39))
})
panelGradient.Rotation = 28
panelGradient.Parent = frame

local header = Instance.new("TextLabel")
header.Name = "DragHeader"
header.Size = UDim2.new(1, -50, 0, 30)
header.Position = UDim2.fromOffset(10, 2)
header.BackgroundTransparency = 1
header.Text = "BROOKHAVEN // VAR"
header.TextColor3 = Color3.fromRGB(0, 240, 255)
header.TextSize = 16
header.Font = Enum.Font.Arcade
header.TextStrokeColor3 = Color3.fromRGB(255, 0, 170)
header.TextStrokeTransparency = 0.25
header.TextXAlignment = Enum.TextXAlignment.Left
header.Active = true
header.Parent = frame

local hideButton = Instance.new("TextButton")
hideButton.Name = "HideButton"
hideButton.Size = UDim2.fromOffset(28, 24)
hideButton.Position = UDim2.new(1, -34, 0, 3)
hideButton.BackgroundColor3 = Color3.fromRGB(55, 8, 52)
hideButton.TextColor3 = Color3.new(1, 1, 1)
hideButton.Text = "–"
hideButton.TextSize = 20
hideButton.Font = Enum.Font.Arcade
hideButton.Parent = frame
Instance.new("UICorner", hideButton).CornerRadius = UDim.new(0, 5)
local hideStroke = Instance.new("UIStroke")
hideStroke.Color = Color3.fromRGB(255, 0, 170)
hideStroke.Thickness = 1.2
hideStroke.Parent = hideButton

local reopenButton = Instance.new("TextButton")
reopenButton.Name = "ShowPanel"
reopenButton.Size = UDim2.fromOffset(72, 52)
reopenButton.Position = UDim2.new(0, 15, 0.35, 0)
reopenButton.BackgroundColor3 = Color3.fromRGB(8, 22, 48)
reopenButton.TextColor3 = Color3.fromRGB(57, 255, 20)
reopenButton.Text = "VAR"
reopenButton.TextSize = 25
reopenButton.Font = Enum.Font.Arcade
reopenButton.TextScaled = false
reopenButton.TextWrapped = false
reopenButton.TextStrokeColor3 = Color3.fromRGB(0, 65, 12)
reopenButton.TextStrokeTransparency = 0.1
reopenButton.Visible = false
reopenButton.Active = true
reopenButton.Parent = gui
Instance.new("UICorner", reopenButton).CornerRadius = UDim.new(0, 8)
local reopenStroke = Instance.new("UIStroke")
reopenStroke.Color = Color3.fromRGB(0, 255, 110)
reopenStroke.Thickness = 1.5
reopenStroke.Parent = reopenButton

hideButton.MouseButton1Click:Connect(function()
    frame.Visible = false
    reopenButton.Visible = true
end)

-- The floating VAR button can be moved independently while the panel is hidden.
local reopenDragging = false
local reopenMoved = false
local reopenInput = nil
local reopenStart = nil
local reopenInputStart = nil

reopenButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        reopenDragging = true
        reopenMoved = false
        reopenInput = input
        reopenStart = reopenButton.Position
        reopenInputStart = input.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if not reopenDragging then return end
    if input == reopenInput or input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - reopenInputStart
        if delta.Magnitude > 6 then reopenMoved = true end
        reopenButton.Position = UDim2.new(
            reopenStart.X.Scale, reopenStart.X.Offset + delta.X,
            reopenStart.Y.Scale, reopenStart.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if not reopenDragging then return end
    if input == reopenInput
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        if not reopenMoved then
            frame.Visible = true
            reopenButton.Visible = false
        end
        reopenDragging = false
        reopenInput = nil
    end
end)

local function label(text, y, height)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -16, 0, height or 22)
    l.Position = UDim2.fromOffset(8, y)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Color3.fromRGB(190, 250, 255)
    l.TextSize = 14
    l.Font = Enum.Font.Arcade
    l.TextStrokeColor3 = Color3.fromRGB(0, 35, 65)
    l.TextStrokeTransparency = 0.3
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextYAlignment = Enum.TextYAlignment.Center
    l.TextWrapped = false
    l.TextScaled = false
    l.Parent = frame
    return l
end

local function button(text, y, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -16, 0, 29)
    b.Position = UDim2.fromOffset(8, y)
    b.BackgroundColor3 = Color3.fromRGB(7, 24, 52)
    b.TextColor3 = Color3.fromRGB(0, 240, 255)
    b.Text = text
    b.TextSize = 13
    b.Font = Enum.Font.Arcade
    b.TextStrokeColor3 = Color3.fromRGB(255, 0, 170)
    b.TextStrokeTransparency = 0.3
    b.TextWrapped = false
    b.TextScaled = false
    b.TextYAlignment = Enum.TextYAlignment.Center
    b.Parent = frame
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    local buttonStroke = Instance.new("UIStroke")
    buttonStroke.Color = Color3.fromRGB(0, 190, 230)
    buttonStroke.Thickness = 1.5
    buttonStroke.Transparency = 0.12
    buttonStroke.Parent = b
    local buttonGradient = Instance.new("UIGradient")
    buttonGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 38, 76)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(57, 10, 62))
    })
    buttonGradient.Rotation = 18
    buttonGradient.Parent = b
    b.MouseButton1Click:Connect(callback)
    return b
end

local status = label("STATUS: SCANNING", 31, 20)
local ballInfo = label("BALL: NOT FOUND", 51, 20)
local goalInfo = label("GOAL: NOT FOUND", 71, 20)

local function isBall(obj)
    if not obj:IsA("BasePart") then return false end
    local n = obj.Name:lower()
    return n:find("ball") or n:find("soccer") or n:find("football")
end

local function isGoal(obj)
    if not obj:IsA("BasePart") then return false end
    local n = obj.Name:lower()
    return n:find("goal") or n:find("net")
end

local function scan()
    local balls, goals = {}, {}
    for _, obj in ipairs(workspace:GetDescendants()) do
        if isBall(obj) then
            table.insert(balls, obj)
        elseif isGoal(obj) then
            table.insert(goals, obj)
        end
    end

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if root and #balls > 0 then
        table.sort(balls, function(a, b)
            return (a.Position - root.Position).Magnitude <
                (b.Position - root.Position).Magnitude
        end)
    end

    ball = balls[1]
    goal = goals[1]
    ballInfo.Text = ball and ("BALL: " .. ball.Name) or "BALL: NOT FOUND"
    goalInfo.Text = goal and ("GOAL: " .. goal.Name) or "GOAL: NOT FOUND"
end

button("SCAN OBJECTS", 96, scan)

local cameraButton
cameraButton = button("BALL CAMERA: OFF", 130, function()
    ballCamera = not ballCamera
    cameraButton.Text = ballCamera and "BALL CAMERA: ON" or "BALL CAMERA: OFF"
    if ballCamera then
        savedCameraType = camera.CameraType
        camera.CameraType = Enum.CameraType.Scriptable
    else
        camera.CameraType = savedCameraType
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid then camera.CameraSubject = humanoid end
    end
end)

local monitorButton
monitorButton = button("VAR MONITOR: OFF", 164, function()
    enabled = not enabled
    monitorButton.Text = enabled and "VAR MONITOR: ON" or "VAR MONITOR: OFF"
    status.Text = enabled and "STATUS: ACTIVE" or "STATUS: PAUSED"
    if not enabled then previousPosition = nil end
end)

local function alarm()
    if not alarmEnabled then return end
    local sound = Instance.new("Sound")
    sound.SoundId = "rbxassetid://9118823105"
    sound.Volume = 1
    sound.Parent = SoundService
    sound:Play()
    sound.Ended:Connect(function() sound:Destroy() end)
end

local function insideGoal(part, position)
    local localPosition = part.CFrame:PointToObjectSpace(position)
    local half = part.Size / 2
    return math.abs(localPosition.X) <= half.X + 2
        and math.abs(localPosition.Y) <= half.Y + 2
        and math.abs(localPosition.Z) <= half.Z + 2
end

-- Drag panel using its title area. Works with mouse and touchscreen.
local panelDragging = false
local panelDragInput = nil
local panelStart = nil
local panelInputStart = nil

local function beginPanelDrag(input)
    panelDragging = true
    panelDragInput = input
    panelStart = frame.Position
    panelInputStart = input.Position
end

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        beginPanelDrag(input)
    end
end)

UIS.InputChanged:Connect(function(input)
    if panelDragging and (input == panelDragInput
        or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - panelInputStart
        frame.Position = UDim2.new(
            panelStart.X.Scale, panelStart.X.Offset + delta.X,
            panelStart.Y.Scale, panelStart.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input == panelDragInput
        or input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        panelDragging = false
        panelDragInput = nil
    end
end)

-- Orbit camera: right mouse drag on desktop, one-finger drag on phone.
-- Zoom: mouse wheel on desktop, two-finger pinch on touch devices.
local cameraDragging = false
local cameraDragInput = nil
local lastPointer = nil
local activeTouches = {}
local pinchDistance = nil
local pinchZoomSensitivity = 0.045

local function getTouchDistance()
    local points = {}
    for input, position in pairs(activeTouches) do
        if input and position then
            points[#points + 1] = position
        end
    end
    if #points >= 2 then
        return (points[1] - points[2]).Magnitude
    end
    return nil
end

UIS.InputBegan:Connect(function(input, gameProcessed)
    if input.UserInputType == Enum.UserInputType.Touch then
        activeTouches[input] = input.Position
        local p = input.Position
        local p0, p1 = frame.AbsolutePosition, frame.AbsolutePosition + frame.AbsoluteSize
        local r0, r1 = reopenButton.AbsolutePosition, reopenButton.AbsolutePosition + reopenButton.AbsoluteSize
        local inPanel = frame.Visible and p.X >= p0.X and p.X <= p1.X and p.Y >= p0.Y and p.Y <= p1.Y
        local inReopen = reopenButton.Visible and p.X >= r0.X and p.X <= r1.X and p.Y >= r0.Y and p.Y <= r1.Y
        if ballCamera and not gameProcessed and not inPanel and not inReopen then
            cameraDragging = true
            cameraDragInput = input
            lastPointer = p
        end
        local touchDistance = getTouchDistance()
        if touchDistance then
            pinchDistance = touchDistance
            cameraDragging = false
            cameraDragInput = nil
            lastPointer = nil
        end
        return
    end

    if gameProcessed or not ballCamera then return end
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        cameraDragging = true
        lastPointer = UIS:GetMouseLocation()
    end
end)

UIS.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch and activeTouches[input] then
        activeTouches[input] = input.Position
        local touchDistance = getTouchDistance()
        if ballCamera and touchDistance and pinchDistance then
            local change = touchDistance - pinchDistance
            distance = math.clamp(distance - change * pinchZoomSensitivity, 5, 60)
        end
        pinchDistance = touchDistance
    end

    if cameraDragging and ballCamera then
        local current
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            current = UIS:GetMouseLocation()
        elseif input.UserInputType == Enum.UserInputType.Touch
            and cameraDragInput and input == cameraDragInput then
            current = input.Position
        end
        if current and lastPointer then
            local delta = current - lastPointer
            lastPointer = current
            yaw = yaw - delta.X * 0.35
            pitch = math.clamp(pitch - delta.Y * 0.35, -80, 80)
        end
    end

    if ballCamera and input.UserInputType == Enum.UserInputType.MouseWheel then
        distance = math.clamp(distance - input.Position.Z * 2, 5, 60)
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        activeTouches[input] = nil
        local touchDistance = getTouchDistance()
        pinchDistance = touchDistance
        if not touchDistance then
            cameraDragging = false
            cameraDragInput = nil
            lastPointer = nil
        end
    end

    if input.UserInputType == Enum.UserInputType.MouseButton2
        or input == cameraDragInput then
        cameraDragging = false
        cameraDragInput = nil
        lastPointer = nil
    end
end)

RunService.RenderStepped:Connect(function()
    -- Camera orbit remains active even when VAR Monitor is paused.
    if ballCamera then
        if not ball or not ball.Parent then
            scan()
        end
        if ball and ball.Parent then
            local rotation = CFrame.Angles(0, math.rad(yaw), 0)
                * CFrame.Angles(math.rad(pitch), 0, 0)
            local offset = rotation.LookVector * -distance
            camera.CFrame = CFrame.lookAt(ball.Position + offset, ball.Position)
        end
    end

    if not enabled then return end

    if not ball or not ball.Parent then
        scan()
        previousPosition = nil
        return
    end

    local currentPosition = ball.Position
    if goal and goal.Parent and previousPosition then
        local wasInside = insideGoal(goal, previousPosition)
        local isInside = insideGoal(goal, currentPosition)
        if not wasInside and isInside and os.clock() - lastGoalTime > 3 then
            lastGoalTime = os.clock()
            status.Text = "⚽ GOAL DETECTED!"
            alarm()
        end
    end
    previousPosition = currentPosition
end)

scan()
