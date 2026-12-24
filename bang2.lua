
-- AXIOM ANIMATION HUB
-- Roblox Studio LocalScript
-- Non-sexual animation controller

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local FRONT_ID = "rbxassetid://FRONT_ID"
local BACK_ID = "rbxassetid://BACK_ID"

local old = playerGui:FindFirstChild("AxiomHub")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "AxiomHub"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(270, 300)
frame.Position = UDim2.new(0.5, -135, 0.5, -150)
frame.BackgroundColor3 = Color3.fromRGB(17, 18, 25)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = frame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(100, 100, 180)
stroke.Thickness = 1.5
stroke.Parent = frame

local function create(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local header = create("TextLabel", {
    Size = UDim2.new(1, -55, 0, 45),
    Position = UDim2.fromOffset(12, 0),
    BackgroundTransparency = 1,
    Text = "AXIOM HUB",
    TextColor3 = Color3.fromRGB(220, 220, 255),
    Font = Enum.Font.GothamBold,
    TextSize = 19,
    TextXAlignment = Enum.TextXAlignment.Left
}, frame)

local minimize = create("TextButton", {
    Size = UDim2.fromOffset(35, 30),
    Position = UDim2.new(1, -43, 0, 7),
    BackgroundColor3 = Color3.fromRGB(45, 45, 65),
    Text = "—",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 18
}, frame)

local status = create("TextLabel", {
    Size = UDim2.new(1, -24, 0, 25),
    Position = UDim2.fromOffset(12, 47),
    BackgroundTransparency = 1,
    Text = "Status: Idle",
    TextColor3 = Color3.fromRGB(160, 200, 160),
    Font = Enum.Font.Gotham,
    TextSize = 13,
    TextXAlignment = Enum.TextXAlignment.Left
}, frame)

local controls = create("Frame", {
    Size = UDim2.new(1, 0, 1, -80),
    Position = UDim2.fromOffset(0, 80),
    BackgroundTransparency = 1
}, frame)

local function button(text, y, callback)
    local b = create("TextButton", {
        Size = UDim2.new(1, -24, 0, 38),
        Position = UDim2.fromOffset(12, y),
        BackgroundColor3 = Color3.fromRGB(42, 43, 62),
        Text = text,
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        AutoButtonColor = true
    }, controls)

    create("UICorner", {
        CornerRadius = UDim.new(0, 8)
    }, b)

    b.MouseButton1Click:Connect(callback)
    return b
end

local currentTrack
local speed = 1

local function stop()
    if currentTrack then
        currentTrack:Stop()
        currentTrack:Destroy()
        currentTrack = nil
    end
    status.Text = "Status: Idle"
end

local function play(id, label)
    local character = player.Character
    if not character then return end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end

    local animator = humanoid:FindFirstChildOfClass("Animator")
    if not animator then return end

    stop()

    local animation = Instance.new("Animation")
    animation.AnimationId = id

    local success, track = pcall(function()
        return animator:LoadAnimation(animation)
    end)

    animation:Destroy()

    if not success or not track then
        status.Text = "Status: Animation failed"
        return
    end

    currentTrack = track
    track.Priority = Enum.AnimationPriority.Action
    track:Play()
    track:AdjustSpeed(speed)

    status.Text = "Status: Playing " .. label
end

button("FRONT ANIMATION", 0, function()
    play(FRONT_ID, "Front")
end)

button("BACK ANIMATION", 48, function()
    play(BACK_ID, "Back")
end)

button("STOP ANIMATION", 96, stop)

local speedLabel = create("TextLabel", {
    Size = UDim2.new(1, -24, 0, 25),
    Position = UDim2.fromOffset(12, 145),
    BackgroundTransparency = 1,
    Text = "Animation Speed: 1.0x",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.Gotham,
    TextSize = 13
}, controls)

local slider = create("TextButton", {
    Size = UDim2.new(1, -24, 0, 10),
    Position = UDim2.fromOffset(12, 178),
    BackgroundColor3 = Color3.fromRGB(55, 55, 75),
    Text = "",
    AutoButtonColor = false
}, controls)

create("UICorner", {
    CornerRadius = UDim.new(1, 0)
}, slider)

local fill = create("Frame", {
    Size = UDim2.new(0.5, 0, 1, 0),
    BackgroundColor3 = Color3.fromRGB(130, 110, 255),
    BorderSizePixel = 0
}, slider)

create("UICorner", {
    CornerRadius = UDim.new(1, 0)
}, fill)

slider.MouseButton1Click:Connect(function()
    speed = speed >= 2 and 0.5 or speed + 0.5
    speedLabel.Text = "Animation Speed: " .. speed .. "x"
    fill.Size = UDim2.new(speed / 2, 0, 1, 0)

    if currentTrack then
        currentTrack:AdjustSpeed(speed)
    end
end)

local minimized = false

minimize.MouseButton1Click:Connect(function()
    minimized = not minimized
    controls.Visible = not minimized
    status.Visible = not minimized

    TweenService:Create(frame, TweenInfo.new(0.2), {
        Size = minimized
            and UDim2.fromOffset(270, 45)
            or UDim2.fromOffset(270, 300)
    }):Play()

    minimize.Text = minimized and "+" or "—"
end)

player.CharacterAdded:Connect(function()
    currentTrack = nil
    status.Text = "Status: Idle"
end)
