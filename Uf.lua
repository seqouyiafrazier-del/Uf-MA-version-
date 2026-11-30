
-- MA LOGO INFINITY X
-- Single LocalScript starter
-- StarterPlayer > StarterPlayerScripts

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "MALogoInfinity"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local BLUE = Color3.fromRGB(25, 145, 255)
local DARK = Color3.fromRGB(5, 10, 24)

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(330, 480)
main.Position = UDim2.new(0.5, -165, 0.5, -240)
main.BackgroundColor3 = DARK
main.BorderSizePixel = 0
main.Parent = gui

Instance.new("UICorner", main).CornerRadius = UDim.new(0, 15)

local stroke = Instance.new("UIStroke")
stroke.Color = BLUE
stroke.Thickness = 2
stroke.Parent = main

local header = Instance.new("TextLabel")
header.Size = UDim2.new(1, 0, 0, 90)
header.BackgroundColor3 = Color3.fromRGB(9, 26, 48)
header.Text = "⚡ MA LOGO ⚡\nINFINITY X"
header.TextColor3 = Color3.new(1, 1, 1)
header.TextStrokeColor3 = BLUE
header.TextStrokeTransparency = 0.2
header.Font = Enum.Font.GothamBlack
header.TextSize = 25
header.Parent = main

Instance.new("UICorner", header).CornerRadius = UDim.new(0, 15)

local hide = Instance.new("TextButton")
hide.Size = UDim2.fromOffset(35, 30)
hide.Position = UDim2.new(1, -40, 0, 5)
hide.Text = "—"
hide.BackgroundColor3 = BLUE
hide.TextColor3 = Color3.new(1,1,1)
hide.Parent = main

local show = Instance.new("TextButton")
show.Size = UDim2.fromOffset(55, 55)
show.Position = UDim2.new(0, 15, 0.5, 0)
show.Text = "⚡"
show.TextSize = 27
show.BackgroundColor3 = DARK
show.TextColor3 = BLUE
show.Visible = false
show.Parent = gui
Instance.new("UICorner", show).CornerRadius = UDim.new(1,0)

hide.MouseButton1Click:Connect(function()
    main.Visible = false
    show.Visible = true
end)

show.MouseButton1Click:Connect(function()
    main.Visible = true
    show.Visible = false
end)

-- Dragging
local dragging = false
local dragStart
local startPos

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- Scrolling abilities
local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -20, 1, -115)
scroll.Position = UDim2.fromOffset(10, 100)
scroll.BackgroundTransparency = 1
scroll.ScrollBarThickness = 4
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.new(0,0,0,0)
scroll.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 7)
layout.Parent = scroll

local abilities = {
    "AUTO CATCH",
    "ANTI-TACKLE",
    "AUTO JUMP",
    "STICKY BOOST",
    "SUPER SPEED",
    "AUTO QB THROW",
    "AUTO TOUCHDOWN",
    "AUTO SCOREBOARD"
}

local states = {}

for _, name in ipairs(abilities) do
    states[name] = false

    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -5, 0, 42)
    button.BackgroundColor3 = Color3.fromRGB(12, 34, 60)
    button.TextColor3 = Color3.new(1,1,1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 13
    button.Text = name .. "  [OFF]"
    button.Parent = scroll

    Instance.new("UICorner", button).CornerRadius = UDim.new(0,8)

    local border = Instance.new("UIStroke")
    border.Color = BLUE
    border.Transparency = 0.4
    border.Parent = button

    button.Activated:Connect(function()
        states[name] = not states[name]
        button.Text = name .. (states[name] and "  [ON]" or "  [OFF]")

        TweenService:Create(
            button,
            TweenInfo.new(0.15),
            {
                BackgroundColor3 = states[name]
                    and Color3.fromRGB(10, 85, 155)
                    or Color3.fromRGB(12, 34, 60)
            }
        ):Play()
    end)
end

-- Speed controls
local speed = 24

local speedButton = Instance.new("TextButton")
speedButton.Size = UDim2.new(1, -5, 0, 42)
speedButton.BackgroundColor3 = Color3.fromRGB(10, 50, 90)
speedButton.TextColor3 = Color3.new(1,1,1)
speedButton.Text = "SPEED: 24  (+2)"
speedButton.Parent = scroll

Instance.new("UICorner", speedButton).CornerRadius = UDim.new(0,8)

speedButton.Activated:Connect(function()
    speed = speed >= 32 and 16 or speed + 2
    speedButton.Text = "SPEED: " .. speed .. "  (+2)"

    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")

    if humanoid then
        humanoid.WalkSpeed = speed
    end
end)

-- Reset local movement
local reset = Instance.new("TextButton")
reset.Size = UDim2.new(1, -5, 0, 42)
reset.BackgroundColor3 = Color3.fromRGB(65, 20, 30)
reset.TextColor3 = Color3.new(1,1,1)
reset.Text = "RESET SPEED"
reset.Parent = scroll

Instance.new("UICorner", reset).CornerRadius = UDim.new(0,8)

reset.Activated:Connect(function()
    speed = 16
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.WalkSpeed = 16
    end
    speedButton.Text = "SPEED: 16  (+2)"
end)

-- Blue animated glow
task.spawn(function()
    while gui.Parent do
        TweenService:Create(
            stroke,
            TweenInfo.new(0.8, Enum.EasingStyle.Sine),
            {Transparency = 0.45}
        ):Play()
        task.wait(0.8)

        TweenService:Create(
            stroke,
            TweenInfo.new(0.8, Enum.EasingStyle.Sine),
            {Transparency = 0}
        ):Play()
        task.wait(0.8)
    end
end)

print("MA LOGO INFINITY X EXECUTED SUCCESSFULLY!")
