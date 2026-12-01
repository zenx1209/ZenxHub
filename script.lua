-- ZENXHUB

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local FlyEnabled = false
local FlySpeed = 50
local Vertical = 0
local Connection
local BV, BG

local GUI = Instance.new("ScreenGui")
GUI.Name = "ZENXHUB"
GUI.ResetOnSpawn = false
GUI.Parent = Player:WaitForChild("PlayerGui")

local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0,radius)
    c.Parent = obj
end

local function outline(obj)
    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(160,100,255)
    s.Thickness = 1.5
    s.Parent = obj
end

-- DRAG
local function drag(obj, handle)
    local active, start, original

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            active = true
            start = input.Position
            original = obj.Position
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if active and (
            input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseMovement
        ) then
            local d = input.Position - start
            obj.Position = UDim2.new(
                original.X.Scale, original.X.Offset+d.X,
                original.Y.Scale, original.Y.Offset+d.Y
            )
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            active = false
        end
    end)
end

-- LOGO ZENXH
local Logo = Instance.new("TextButton")
Logo.Name = "Logo"
Logo.Size = UDim2.fromOffset(75,75)
Logo.Position = UDim2.new(0,20,0.4,0)
Logo.BackgroundColor3 = Color3.fromRGB(20,12,45)
Logo.Text = "ZenxH"
Logo.TextColor3 = Color3.fromRGB(190,140,255)
Logo.Font = Enum.Font.GothamBlack
Logo.TextSize = 19
Logo.TextStrokeTransparency = 0.2
Logo.Parent = GUI
corner(Logo,18)
outline(Logo)
drag(Logo,Logo)

-- MENU
local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(250,180)
Main.Position = UDim2.new(0.5,-125,0.35,0)
Main.BackgroundColor3 = Color3.fromRGB(8,8,8)
Main.Parent = GUI
corner(Main,12)
outline(Main)

local Header = Instance.new("TextLabel")
Header.Size = UDim2.new(1,0,0,42)
Header.BackgroundColor3 = Color3.fromRGB(25,20,40)
Header.Text = "ZENXHUB"
Header.TextColor3 = Color3.fromRGB(190,140,255)
Header.Font = Enum.Font.GothamBold
Header.TextSize = 18
Header.Parent = Main
corner(Header,10)
drag(Main,Header)

-- CLOSE BUTTON
local CloseButton = Instance.new("TextButton")
CloseButton.Name = "CloseButton"
CloseButton.Size = UDim2.fromOffset(32,32)
CloseButton.Position = UDim2.new(1,-38,0,5)
CloseButton.BackgroundColor3 = Color3.fromRGB(210,45,65)
CloseButton.Text = "X"
CloseButton.TextColor3 = Color3.new(1,1,1)
CloseButton.Font = Enum.Font.GothamBlack
CloseButton.TextSize = 18
CloseButton.Parent = Main
corner(CloseButton,8)

-- FLY BUTTON
local FlyButton = Instance.new("TextButton")
FlyButton.Size = UDim2.new(1,-30,0,36)
FlyButton.Position = UDim2.fromOffset(15,55)
FlyButton.BackgroundColor3 = Color3.fromRGB(35,35,35)
FlyButton.Text = "FLY : OFF"
FlyButton.TextColor3 = Color3.new(1,1,1)
FlyButton.Font = Enum.Font.GothamBold
FlyButton.Parent = Main
corner(FlyButton,7)

-- SPEED
local SpeedBox = Instance.new("TextBox")
SpeedBox.Size = UDim2.new(1,-30,0,36)
SpeedBox.Position = UDim2.fromOffset(15,105)
SpeedBox.BackgroundColor3 = Color3.fromRGB(35,35,35)
SpeedBox.Text = "50"
SpeedBox.PlaceholderText = "Fly Speed"
SpeedBox.TextColor3 = Color3.new(1,1,1)
SpeedBox.Font = Enum.Font.GothamBold
SpeedBox.Parent = Main
corner(SpeedBox,7)

-- ANALOG
local Analog = Instance.new("Frame")
Analog.Name = "FlyAnalog"
Analog.Size = UDim2.fromOffset(110,110)
Analog.Position = UDim2.new(1,-145,1,-180)
Analog.BackgroundColor3 = Color3.fromRGB(20,20,20)
Analog.BackgroundTransparency = 0.2
Analog.Parent = GUI
corner(Analog,100)
outline(Analog)

local Knob = Instance.new("Frame")
Knob.Size = UDim2.fromOffset(46,46)
Knob.Position = UDim2.new(0.5,-23,0.5,-23)
Knob.BackgroundColor3 = Color3.fromRGB(190,140,255)
Knob.Parent = Analog
corner(Knob,100)

local Hint = Instance.new("TextLabel")
Hint.Size = UDim2.new(1,0,0,20)
Hint.Position = UDim2.new(0,0,0,-22)
Hint.BackgroundTransparency = 1
Hint.Text = "FLY UP / DOWN"
Hint.TextColor3 = Color3.new(1,1,1)
Hint.Font = Enum.Font.GothamBold
Hint.TextSize = 11
Hint.Parent = Analog

-- ANALOG INPUT
local activeTouch
local mouseActive = false
local radius = 32

local function updateAnalog(position)
    local center = Analog.AbsolutePosition + Analog.AbsoluteSize/2

    local delta = Vector2.new(
        position.X-center.X,
        position.Y-center.Y
    )

    if delta.Magnitude > radius then
        delta = delta.Unit * radius
    end

    Knob.Position = UDim2.new(
        0.5,delta.X-23,
        0.5,delta.Y-23
    )

    Vertical = math.clamp(-delta.Y/radius,-1,1)
end

Analog.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        activeTouch = input
        updateAnalog(input.Position)
    elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
        mouseActive = true
        updateAnalog(input.Position)
    end
end)

UIS.InputChanged:Connect(function(input)
    if activeTouch and input == activeTouch then
        updateAnalog(input.Position)
    elseif mouseActive and input.UserInputType == Enum.UserInputType.MouseMovement then
        updateAnalog(input.Position)
    end
end)

UIS.InputEnded:Connect(function(input)
    if input == activeTouch then
        activeTouch = nil
        Vertical = 0
    elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
        mouseActive = false
        Vertical = 0
    end

    if not activeTouch and not mouseActive then
        Knob.Position = UDim2.new(0.5,-23,0.5,-23)
    end
end)

-- FLY SYSTEM
local function stopFly()
    FlyEnabled = false

    if Connection then
        Connection:Disconnect()
        Connection = nil
    end

    if BV then BV:Destroy() BV = nil end
    if BG then BG:Destroy() BG = nil end

    FlyButton.Text = "FLY : OFF"
end

local function startFly()
    local char = Player.Character
    if not char then return end

    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")

    if not root or not hum then return end

    stopFly()
    FlyEnabled = true

    BV = Instance.new("BodyVelocity")
    BV.MaxForce = Vector3.new(1e9,1e9,1e9)
    BV.Velocity = Vector3.zero
    BV.Parent = root

    BG = Instance.new("BodyGyro")
    BG.MaxTorque = Vector3.new(1e9,1e9,1e9)
    BG.P = 10000
    BG.Parent = root

    FlyButton.Text = "FLY : ON"

    Connection = RunService.Heartbeat:Connect(function()
        if not root.Parent then
            stopFly()
            return
        end

        BV.Velocity =
            hum.MoveDirection * FlySpeed
            + Vector3.new(0,Vertical*FlySpeed,0)

        BG.CFrame = Camera.CFrame
    end)
end

FlyButton.Activated:Connect(function()
    if FlyEnabled then
        stopFly()
    else
        startFly()
    end
end)

-- SPEED CONTROL
SpeedBox.FocusLost:Connect(function()
    local value = tonumber(SpeedBox.Text)

    if value then
        FlySpeed = math.clamp(value,1,300)
    end

    SpeedBox.Text = tostring(FlySpeed)
end)

-- OPEN / CLOSE MENU
Logo.Activated:Connect(function()
    Main.Visible = not Main.Visible
end)

-- CLOSE TOTAL ZENXHUB
CloseButton.Activated:Connect(function()
    stopFly()
    GUI:Destroy()
end)

-- RESPAWN
Player.CharacterAdded:Connect(function()
    stopFly()
end)
