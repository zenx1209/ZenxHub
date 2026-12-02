-- ZENXHUB

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer or Players.PlayerAdded:Wait()
local playerGui = Player:WaitForChild("PlayerGui")

local FlyEnabled = false
local FlySpeed = 50
local Connection
local BV, BG

local WalkSpeedEnabled = false
local WalkSpeedValue = 16
local DefaultWalkSpeed = 16
local WalkSpeedConn

local InfJumpEnabled = false
local InfJumpConn

local NoclipEnabled = false
local NoclipConn
local SavedCanCollide = {}

local AntiAfkEnabled = false
local AntiAfkConn
local AntiAfkThread

local FpsBoostEnabled = false
local SavedState = {
	Lighting = {},
	Terrain = {},
	Objects = {},
	QualityLevel = nil
}

local oldGui = playerGui:FindFirstChild("ZENXHUB")
if oldGui then
	pcall(function() oldGui:Destroy() end)
end

local GUI = Instance.new("ScreenGui")
GUI.Name = "ZENXHUB"
GUI.ResetOnSpawn = false
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
GUI.DisplayOrder = 9999
pcall(function() GUI.Parent = playerGui end)

local function corner(obj, radius)
	pcall(function()
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, radius)
		c.Parent = obj
	end)
end

local function outline(obj)
	pcall(function()
		local s = Instance.new("UIStroke")
		s.Color = Color3.fromRGB(160, 100, 255)
		s.Thickness = 1.5
		s.Parent = obj
	end)
end

-- NOTIFIKASI
local NotifHolder = Instance.new("Frame")
NotifHolder.Name = "NotifHolder"
NotifHolder.Size = UDim2.fromOffset(220, 120)
NotifHolder.Position = UDim2.new(1, -235, 1, -135)
NotifHolder.BackgroundTransparency = 1
NotifHolder.Parent = GUI

local NotifLayout = Instance.new("UIListLayout")
NotifLayout.Padding = UDim.new(0, 6)
NotifLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
NotifLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
NotifLayout.Parent = NotifHolder

local function notify(text, accentColor)
	pcall(function()
		local card = Instance.new("Frame")
		card.Size = UDim2.fromOffset(210, 34)
		card.BackgroundColor3 = Color3.fromRGB(18, 14, 28)
		card.BackgroundTransparency = 1
		card.Parent = NotifHolder
		corner(card, 8)

		local stroke = Instance.new("UIStroke")
		stroke.Color = accentColor or Color3.fromRGB(160, 100, 255)
		stroke.Thickness = 1.4
		stroke.Transparency = 1
		stroke.Parent = card

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -14, 1, 0)
		label.Position = UDim2.fromOffset(7, 0)
		label.BackgroundTransparency = 1
		label.Text = text
		label.TextColor3 = Color3.new(1, 1, 1)
		label.TextTransparency = 1
		label.Font = Enum.Font.GothamBold
		label.TextSize = 13
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Parent = card

		local tweenInfoIn = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(card, tweenInfoIn, { BackgroundTransparency = 0.08 }):Play()
		TweenService:Create(stroke, tweenInfoIn, { Transparency = 0 }):Play()
		TweenService:Create(label, tweenInfoIn, { TextTransparency = 0 }):Play()

		task.delay(2.2, function()
			if not card.Parent then return end
			local tweenInfoOut = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			local t1 = TweenService:Create(card, tweenInfoOut, { BackgroundTransparency = 1 })
			local t2 = TweenService:Create(stroke, tweenInfoOut, { Transparency = 1 })
			local t3 = TweenService:Create(label, tweenInfoOut, { TextTransparency = 1 })
			t1:Play()
			t2:Play()
			t3:Play()
			t1.Completed:Wait()
			if card.Parent then
				card:Destroy()
			end
		end)
	end)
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

	UserInputService.InputChanged:Connect(function(input)
		if active and (
			input.UserInputType == Enum.UserInputType.Touch
			or input.UserInputType == Enum.UserInputType.MouseMovement
		) then
			local d = input.Position - start
			obj.Position = UDim2.new(
				original.X.Scale, original.X.Offset + d.X,
				original.Y.Scale, original.Y.Offset + d.Y
			)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch
		or input.UserInputType == Enum.UserInputType.MouseButton1 then
			active = false
		end
	end)
end

-- LOGO ZENXH
local Logo = Instance.new("TextButton")
Logo.Name = "Logo"
Logo.Size = UDim2.fromOffset(75, 75)
Logo.Position = UDim2.new(0, 20, 0.35, 0)
Logo.BackgroundColor3 = Color3.fromRGB(20, 12, 45)
Logo.Text = "ZenxH"
Logo.TextColor3 = Color3.fromRGB(190, 140, 255)
Logo.Font = Enum.Font.GothamBlack
Logo.TextSize = 19
Logo.TextStrokeTransparency = 0.2
Logo.Visible = true
Logo.Parent = GUI
corner(Logo, 18)
outline(Logo)
drag(Logo, Logo)

-- MENU
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(250, 290)
Main.Position = UDim2.new(0.5, -125, 0.18, 0)
Main.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
Main.Visible = true
Main.Parent = GUI
corner(Main, 12)
outline(Main)

local Header = Instance.new("TextLabel")
Header.Size = UDim2.new(1, 0, 0, 38)
Header.BackgroundColor3 = Color3.fromRGB(25, 20, 40)
Header.Text = "ZENXHUB"
Header.TextColor3 = Color3.fromRGB(190, 140, 255)
Header.Font = Enum.Font.GothamBold
Header.TextSize = 18
Header.Parent = Main
corner(Header, 10)
drag(Main, Header)

-- MINIMIZE / KELUAR MENU
local MinimizeButton = Instance.new("TextButton")
MinimizeButton.Name = "MinimizeButton"
MinimizeButton.Size = UDim2.fromOffset(30, 30)
MinimizeButton.Position = UDim2.new(1, -68, 0, 4)
MinimizeButton.BackgroundColor3 = Color3.fromRGB(55, 42, 85)
MinimizeButton.Text = "-"
MinimizeButton.TextColor3 = Color3.new(1, 1, 1)
MinimizeButton.Font = Enum.Font.GothamBlack
MinimizeButton.TextSize = 20
MinimizeButton.Parent = Main
corner(MinimizeButton, 8)

-- CLOSE BUTTON
local CloseButton = Instance.new("TextButton")
CloseButton.Name = "CloseButton"
CloseButton.Size = UDim2.fromOffset(30, 30)
CloseButton.Position = UDim2.new(1, -34, 0, 4)
CloseButton.BackgroundColor3 = Color3.fromRGB(210, 45, 65)
CloseButton.Text = "X"
CloseButton.TextColor3 = Color3.new(1, 1, 1)
CloseButton.Font = Enum.Font.GothamBlack
CloseButton.TextSize = 17
CloseButton.Parent = Main
corner(CloseButton, 8)

-- SCROLLABLE CONTENT HOLDER
local ScrollHolder = Instance.new("ScrollingFrame")
ScrollHolder.Name = "ScrollHolder"
ScrollHolder.Size = UDim2.new(1, -12, 1, -44)
ScrollHolder.Position = UDim2.fromOffset(6, 40)
ScrollHolder.BackgroundTransparency = 1
ScrollHolder.BorderSizePixel = 0
ScrollHolder.ScrollBarThickness = 5
ScrollHolder.ScrollBarImageColor3 = Color3.fromRGB(160, 100, 255)
ScrollHolder.CanvasSize = UDim2.fromOffset(0, 420)
ScrollHolder.ClipsDescendants = true
ScrollHolder.Parent = Main

local ScrollList = Instance.new("UIListLayout")
ScrollList.Padding = UDim.new(0, 6)
ScrollList.HorizontalAlignment = Enum.HorizontalAlignment.Center
ScrollList.SortOrder = Enum.SortOrder.LayoutOrder
ScrollList.Parent = ScrollHolder

local ScrollPadding = Instance.new("UIPadding")
ScrollPadding.PaddingTop = UDim.new(0, 2)
ScrollPadding.PaddingBottom = UDim.new(0, 10)
ScrollPadding.PaddingLeft = UDim.new(0, 2)
ScrollPadding.PaddingRight = UDim.new(0, 8)
ScrollPadding.Parent = ScrollHolder

local function refreshCanvas()
	pcall(function()
		local contentH = ScrollList.AbsoluteContentSize.Y + 18
		ScrollHolder.CanvasSize = UDim2.fromOffset(0, math.max(contentH, 240))
	end)
end

ScrollList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(refreshCanvas)

-- FPS COUNTER LABEL
local FpsLabel = Instance.new("TextLabel")
FpsLabel.Name = "FpsLabel"
FpsLabel.LayoutOrder = 1
FpsLabel.Size = UDim2.new(1, -8, 0, 24)
FpsLabel.BackgroundColor3 = Color3.fromRGB(20, 16, 32)
FpsLabel.Text = "FPS : --"
FpsLabel.TextColor3 = Color3.fromRGB(120, 220, 140)
FpsLabel.Font = Enum.Font.GothamBold
FpsLabel.TextSize = 13
FpsLabel.Parent = ScrollHolder
corner(FpsLabel, 6)

-- FLY BUTTON
local FlyButton = Instance.new("TextButton")
FlyButton.LayoutOrder = 2
FlyButton.Size = UDim2.new(1, -8, 0, 32)
FlyButton.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
FlyButton.Text = "FLY : OFF"
FlyButton.TextColor3 = Color3.new(1, 1, 1)
FlyButton.Font = Enum.Font.GothamBold
FlyButton.TextSize = 13
FlyButton.Parent = ScrollHolder
corner(FlyButton, 7)

-- FLY SPEED
local SpeedBox = Instance.new("TextBox")
SpeedBox.LayoutOrder = 3
SpeedBox.Size = UDim2.new(1, -8, 0, 32)
SpeedBox.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
SpeedBox.Text = "50"
SpeedBox.PlaceholderText = "Fly Speed"
SpeedBox.TextColor3 = Color3.new(1, 1, 1)
SpeedBox.Font = Enum.Font.GothamBold
SpeedBox.TextSize = 13
SpeedBox.Parent = ScrollHolder
corner(SpeedBox, 7)

-- WALK SPEED BUTTON
local WalkSpeedButton = Instance.new("TextButton")
WalkSpeedButton.LayoutOrder = 4
WalkSpeedButton.Size = UDim2.new(1, -8, 0, 32)
WalkSpeedButton.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
WalkSpeedButton.Text = "WALK SPEED : OFF"
WalkSpeedButton.TextColor3 = Color3.new(1, 1, 1)
WalkSpeedButton.Font = Enum.Font.GothamBold
WalkSpeedButton.TextSize = 13
WalkSpeedButton.Parent = ScrollHolder
corner(WalkSpeedButton, 7)

-- WALK SPEED BOX
local WalkSpeedBox = Instance.new("TextBox")
WalkSpeedBox.LayoutOrder = 5
WalkSpeedBox.Size = UDim2.new(1, -8, 0, 32)
WalkSpeedBox.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
WalkSpeedBox.Text = "16"
WalkSpeedBox.PlaceholderText = "Walk Speed"
WalkSpeedBox.TextColor3 = Color3.new(1, 1, 1)
WalkSpeedBox.Font = Enum.Font.GothamBold
WalkSpeedBox.TextSize = 13
WalkSpeedBox.Parent = ScrollHolder
corner(WalkSpeedBox, 7)

-- INFINITE JUMP BUTTON
local InfJumpButton = Instance.new("TextButton")
InfJumpButton.LayoutOrder = 6
InfJumpButton.Size = UDim2.new(1, -8, 0, 32)
InfJumpButton.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
InfJumpButton.Text = "INF JUMP : OFF"
InfJumpButton.TextColor3 = Color3.new(1, 1, 1)
InfJumpButton.Font = Enum.Font.GothamBold
InfJumpButton.TextSize = 13
InfJumpButton.Parent = ScrollHolder
corner(InfJumpButton, 7)

-- NOCLIP BUTTON
local NoclipButton = Instance.new("TextButton")
NoclipButton.LayoutOrder = 7
NoclipButton.Size = UDim2.new(1, -8, 0, 32)
NoclipButton.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
NoclipButton.Text = "NOCLIP : OFF"
NoclipButton.TextColor3 = Color3.new(1, 1, 1)
NoclipButton.Font = Enum.Font.GothamBold
NoclipButton.TextSize = 13
NoclipButton.Parent = ScrollHolder
corner(NoclipButton, 7)

-- ANTI AFK BUTTON
local AntiAfkButton = Instance.new("TextButton")
AntiAfkButton.LayoutOrder = 8
AntiAfkButton.Size = UDim2.new(1, -8, 0, 32)
AntiAfkButton.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
AntiAfkButton.Text = "ANTI AFK : OFF"
AntiAfkButton.TextColor3 = Color3.new(1, 1, 1)
AntiAfkButton.Font = Enum.Font.GothamBold
AntiAfkButton.TextSize = 13
AntiAfkButton.Parent = ScrollHolder
corner(AntiAfkButton, 7)

-- FPS BOOSTER + BURIK BUTTON
local FpsButton = Instance.new("TextButton")
FpsButton.LayoutOrder = 9
FpsButton.Size = UDim2.new(1, -8, 0, 32)
FpsButton.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
FpsButton.Text = "FPS BOOST : OFF"
FpsButton.TextColor3 = Color3.new(1, 1, 1)
FpsButton.Font = Enum.Font.GothamBold
FpsButton.TextSize = 13
FpsButton.Parent = ScrollHolder
corner(FpsButton, 7)

task.defer(refreshCanvas)

-- REAL-TIME FPS COUNTER
local frameCount = 0
local lastFpsUpdate = os.clock()

local FpsConn = RunService.RenderStepped:Connect(function()
	if not GUI or not GUI.Parent then return end
	frameCount += 1
	local now = os.clock()
	local elapsed = now - lastFpsUpdate

	if elapsed >= 0.5 then
		local fps = math.round(frameCount / elapsed)
		frameCount = 0
		lastFpsUpdate = now

		FpsLabel.Text = "FPS : " .. tostring(fps)
		if fps >= 50 then
			FpsLabel.TextColor3 = Color3.fromRGB(120, 220, 140)
		elseif fps >= 30 then
			FpsLabel.TextColor3 = Color3.fromRGB(250, 200, 90)
		else
			FpsLabel.TextColor3 = Color3.fromRGB(220, 80, 100)
		end
	end
end)

-- FLY SYSTEM (IKUT ARAH KAMERA)
local function stopFly(silent)
	local wasEnabled = FlyEnabled
	FlyEnabled = false

	if Connection then
		Connection:Disconnect()
		Connection = nil
	end

	if BV then pcall(function() BV:Destroy() end) BV = nil end
	if BG then pcall(function() BG:Destroy() end) BG = nil end

	FlyButton.Text = "FLY : OFF"

	if wasEnabled and not silent then
		notify("ZENXHUB : FLY OFF", Color3.fromRGB(220, 80, 100))
	end
end

local function startFly()
	local char = Player.Character
	if not char then return end

	local root = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")

	if not root or not hum then return end

	stopFly(true)
	FlyEnabled = true

	BV = Instance.new("BodyVelocity")
	BV.MaxForce = Vector3.new(1e9, 1e9, 1e9)
	BV.Velocity = Vector3.zero
	BV.Parent = root

	BG = Instance.new("BodyGyro")
	BG.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
	BG.P = 10000
	BG.Parent = root

	FlyButton.Text = "FLY : ON"
	notify("ZENXHUB : FLY ON", Color3.fromRGB(120, 220, 140))

	Connection = RunService.Heartbeat:Connect(function()
		if not root.Parent then
			stopFly(true)
			return
		end

		local cam = workspace.CurrentCamera
		local move = hum.MoveDirection

		if cam and move.Magnitude > 0 then
			local verticalSpeed = cam.CFrame.LookVector.Y * FlySpeed
			BV.Velocity = Vector3.new(
				move.X * FlySpeed,
				verticalSpeed,
				move.Z * FlySpeed
			)
		else
			BV.Velocity = Vector3.zero
		end

		if cam then
			BG.CFrame = cam.CFrame
		end
	end)
end

FlyButton.Activated:Connect(function()
	if FlyEnabled then
		stopFly(false)
	else
		startFly()
	end
end)

-- FLY SPEED CONTROL
SpeedBox.FocusLost:Connect(function()
	local value = tonumber(SpeedBox.Text)
	if value then
		FlySpeed = math.clamp(value, 1, 300)
	end
	SpeedBox.Text = tostring(FlySpeed)
end)

-- WALK SPEED SYSTEM
local function applyWalkSpeedToChar(char)
	if not char then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then return end

	if WalkSpeedConn then
		pcall(function() WalkSpeedConn:Disconnect() end)
		WalkSpeedConn = nil
	end

	if WalkSpeedEnabled then
		pcall(function()
			if hum.WalkSpeed > 0 and hum.WalkSpeed ~= WalkSpeedValue then
				DefaultWalkSpeed = hum.WalkSpeed
			end
			hum.WalkSpeed = WalkSpeedValue
		end)
		pcall(function()
			WalkSpeedConn = hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
				if WalkSpeedEnabled and hum and hum.Parent and hum.WalkSpeed ~= WalkSpeedValue then
					pcall(function() hum.WalkSpeed = WalkSpeedValue end)
				end
			end)
		end)
	else
		pcall(function() hum.WalkSpeed = DefaultWalkSpeed end)
	end
end

local function stopWalkSpeed(silent)
	local wasEnabled = WalkSpeedEnabled
	WalkSpeedEnabled = false

	if WalkSpeedConn then
		pcall(function() WalkSpeedConn:Disconnect() end)
		WalkSpeedConn = nil
	end

	local char = Player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		pcall(function() hum.WalkSpeed = DefaultWalkSpeed end)
	end

	WalkSpeedButton.Text = "WALK SPEED : OFF"

	if wasEnabled and not silent then
		notify("ZENXHUB : WALK SPEED OFF", Color3.fromRGB(220, 80, 100))
	end
end

local function startWalkSpeed()
	stopWalkSpeed(true)
	WalkSpeedEnabled = true
	WalkSpeedButton.Text = "WALK SPEED : ON"
	notify("ZENXHUB : WALK SPEED ON", Color3.fromRGB(120, 220, 140))

	local char = Player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		pcall(function()
			if hum.WalkSpeed > 0 then
				DefaultWalkSpeed = hum.WalkSpeed
			end
		end)
	end

	applyWalkSpeedToChar(char)
end

WalkSpeedButton.Activated:Connect(function()
	if WalkSpeedEnabled then
		stopWalkSpeed(false)
	else
		startWalkSpeed()
	end
end)

WalkSpeedBox.FocusLost:Connect(function()
	local value = tonumber(WalkSpeedBox.Text)
	if value then
		WalkSpeedValue = math.clamp(value, 1, 300)
	end
	WalkSpeedBox.Text = tostring(WalkSpeedValue)

	if WalkSpeedEnabled then
		applyWalkSpeedToChar(Player.Character)
	end
end)

-- INFINITE JUMP SYSTEM
local function stopInfJump(silent)
	local wasEnabled = InfJumpEnabled
	InfJumpEnabled = false

	if InfJumpConn then
		pcall(function() InfJumpConn:Disconnect() end)
		InfJumpConn = nil
	end

	InfJumpButton.Text = "INF JUMP : OFF"

	if wasEnabled and not silent then
		notify("ZENXHUB : INF JUMP OFF", Color3.fromRGB(220, 80, 100))
	end
end

local function startInfJump()
	stopInfJump(true)
	InfJumpEnabled = true
	InfJumpButton.Text = "INF JUMP : ON"
	notify("ZENXHUB : INF JUMP ON", Color3.fromRGB(120, 220, 140))

	InfJumpConn = UserInputService.JumpRequest:Connect(function()
		if not InfJumpEnabled then return end
		local char = Player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and hum.Parent then
			pcall(function()
				hum:ChangeState(Enum.HumanoidStateType.Jumping)
			end)
		end
	end)
end

InfJumpButton.Activated:Connect(function()
	if InfJumpEnabled then
		stopInfJump(false)
	else
		startInfJump()
	end
end)

-- NOCLIP SYSTEM
local function restoreNoclipParts()
	for part, oldCollide in pairs(SavedCanCollide) do
		if part and part.Parent then
			pcall(function()
				part.CanCollide = oldCollide
			end)
		end
	end
	SavedCanCollide = {}
end

local function stopNoclip(silent)
	local wasEnabled = NoclipEnabled
	NoclipEnabled = false

	if NoclipConn then
		pcall(function() NoclipConn:Disconnect() end)
		NoclipConn = nil
	end

	restoreNoclipParts()
	NoclipButton.Text = "NOCLIP : OFF"

	if wasEnabled and not silent then
		notify("ZENXHUB : NOCLIP OFF", Color3.fromRGB(220, 80, 100))
	end
end

local function startNoclip()
	stopNoclip(true)
	NoclipEnabled = true
	NoclipButton.Text = "NOCLIP : ON"
	notify("ZENXHUB : NOCLIP ON", Color3.fromRGB(120, 220, 140))

	NoclipConn = RunService.Stepped:Connect(function()
		if not NoclipEnabled then return end
		local char = Player.Character
		if not char then return end

		for _, obj in ipairs(char:GetDescendants()) do
			if obj:IsA("BasePart") then
				if SavedCanCollide[obj] == nil then
					SavedCanCollide[obj] = obj.CanCollide
				end
				if obj.CanCollide then
					pcall(function()
						obj.CanCollide = false
					end)
				end
			end
		end
	end)
end

NoclipButton.Activated:Connect(function()
	if NoclipEnabled then
		stopNoclip(false)
	else
		startNoclip()
	end
end)

-- ANTI AFK SYSTEM (VIRTUAL USER + GERAKAN KAMERA HALUS)
local function triggerAntiAfk()
	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new())
	end)
end

local function smoothCamStep(yawDeg, steps, delaySec)
	local cam = workspace.CurrentCamera
	if not cam then return end
	local perStep = math.rad(yawDeg / steps)
	for _ = 1, steps do
		if not AntiAfkEnabled then return end
		cam = workspace.CurrentCamera
		if cam then
			pcall(function()
				cam.CFrame = cam.CFrame * CFrame.Angles(0, perStep, 0)
			end)
		end
		task.wait(delaySec)
	end
end

local function stopAntiAfk(silent)
	local wasEnabled = AntiAfkEnabled
	AntiAfkEnabled = false

	if AntiAfkConn then
		AntiAfkConn:Disconnect()
		AntiAfkConn = nil
	end

	AntiAfkThread = nil
	AntiAfkButton.Text = "ANTI AFK : OFF"

	if wasEnabled and not silent then
		notify("ZENXHUB : ANTI AFK OFF", Color3.fromRGB(220, 80, 100))
	end
end

local function startAntiAfk()
	stopAntiAfk(true)
	AntiAfkEnabled = true
	AntiAfkButton.Text = "ANTI AFK : ON"
	notify("ZENXHUB : ANTI AFK ON", Color3.fromRGB(120, 220, 140))
	triggerAntiAfk()

	AntiAfkConn = Player.Idled:Connect(function()
		if AntiAfkEnabled then
			triggerAntiAfk()
		end
	end)

	local currentThread = coroutine.running()
	AntiAfkThread = currentThread

	task.spawn(function()
		while AntiAfkEnabled and AntiAfkThread == currentThread do
			task.wait(120)
			if not (AntiAfkEnabled and AntiAfkThread == currentThread) then break end
			smoothCamStep(3, 15, 0.03)
			if not (AntiAfkEnabled and AntiAfkThread == currentThread) then break end
			smoothCamStep(-3, 15, 0.03)
			triggerAntiAfk()
		end
	end)
end

AntiAfkButton.Activated:Connect(function()
	if AntiAfkEnabled then
		stopAntiAfk(false)
	else
		startAntiAfk()
	end
end)

-- FPS BOOSTER + EFEK AGAK BURIK (SMOOTH & POTATO/RETRO)
local function stopFpsBoost(silent)
	local wasEnabled = FpsBoostEnabled
	FpsBoostEnabled = false
	SavedState.Objects = SavedState.Objects or {}

	for prop, val in pairs(SavedState.Lighting) do
		pcall(function() Lighting[prop] = val end)
	end
	SavedState.Lighting = {}

	local terrain = workspace:FindFirstChildOfClass("Terrain")
	if terrain then
		for prop, val in pairs(SavedState.Terrain) do
			pcall(function() terrain[prop] = val end)
		end
	end
	SavedState.Terrain = {}

	for obj, props in pairs(SavedState.Objects) do
		if obj and obj.Parent then
			for prop, val in pairs(props) do
				pcall(function() obj[prop] = val end)
			end
		end
	end
	SavedState.Objects = {}

	if SavedState.QualityLevel ~= nil then
		pcall(function()
			UserSettings().GameSettings.SavedQualityLevel = SavedState.QualityLevel
		end)
		SavedState.QualityLevel = nil
	end

	FpsButton.Text = "FPS BOOST : OFF"

	if wasEnabled and not silent then
		notify("ZENXHUB : FPS BOOST OFF", Color3.fromRGB(220, 80, 100))
	end
end

local function startFpsBoost()
	stopFpsBoost(true)
	FpsBoostEnabled = true
	FpsButton.Text = "FPS BOOST : ON"
	notify("ZENXHUB : FPS BOOST ON", Color3.fromRGB(120, 220, 140))

	pcall(function()
		local gs = UserSettings().GameSettings
		SavedState.QualityLevel = gs.SavedQualityLevel
		gs.SavedQualityLevel = Enum.SavedQualityLevel.QualityLevel1
	end)

	pcall(function()
		SavedState.Lighting.GlobalShadows = Lighting.GlobalShadows
		Lighting.GlobalShadows = false
	end)
	pcall(function()
		SavedState.Lighting.EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale
		Lighting.EnvironmentSpecularScale = 0
	end)
	pcall(function()
		SavedState.Lighting.EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale
		Lighting.EnvironmentDiffuseScale = 0
	end)
	pcall(function()
		SavedState.Lighting.Brightness = Lighting.Brightness
		Lighting.Brightness = math.max(Lighting.Brightness, 1.5)
	end)

	for _, child in ipairs(Lighting:GetChildren()) do
		if child:IsA("PostEffect") then
			SavedState.Objects[child] = { Enabled = child.Enabled }
			pcall(function() child.Enabled = false end)
		end
	end

	local terrain = workspace:FindFirstChildOfClass("Terrain")
	if terrain then
		for _, prop in ipairs({ "Decoration", "WaterWaveSize", "WaterWaveSpeed", "WaterReflectance", "WaterTransparency" }) do
			pcall(function()
				SavedState.Terrain[prop] = terrain[prop]
			end)
		end
		pcall(function() terrain.Decoration = false end)
		pcall(function() terrain.WaterWaveSize = 0 end)
		pcall(function() terrain.WaterWaveSpeed = 0 end)
		pcall(function() terrain.WaterReflectance = 0 end)
		pcall(function() terrain.WaterTransparency = 0.4 end)
	end

	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart") then
			local saved = {}
			if obj:IsA("MeshPart") then
				pcall(function()
					saved.TextureID = obj.TextureID
					obj.TextureID = ""
				end)
			end
			pcall(function()
				saved.Material = obj.Material
				obj.Material = Enum.Material.SmoothPlastic
			end)
			pcall(function()
				saved.CastShadow = obj.CastShadow
				obj.CastShadow = false
			end)
			SavedState.Objects[obj] = saved
		elseif obj:IsA("Decal") or obj:IsA("Texture") then
			pcall(function()
				SavedState.Objects[obj] = { Transparency = obj.Transparency }
				obj.Transparency = 1
			end)
		elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
			pcall(function()
				SavedState.Objects[obj] = { Enabled = obj.Enabled }
				obj.Enabled = false
			end)
		end
	end
end

FpsButton.Activated:Connect(function()
	if FpsBoostEnabled then
		stopFpsBoost(false)
	else
		startFpsBoost()
	end
end)

-- KELUAR MENU SAJA
MinimizeButton.Activated:Connect(function()
	Main.Visible = false
end)

-- OPEN / CLOSE MENU LEWAT LOGO
Logo.Activated:Connect(function()
	Main.Visible = not Main.Visible
end)

-- CLOSE TOTAL ZENXHUB
CloseButton.Activated:Connect(function()
	if FpsConn then
		pcall(function() FpsConn:Disconnect() end)
		FpsConn = nil
	end
	stopFly(true)
	stopWalkSpeed(true)
	stopInfJump(true)
	stopNoclip(true)
	stopAntiAfk(true)
	stopFpsBoost(true)
	pcall(function() GUI:Destroy() end)
end)

-- RESPAWN
Player.CharacterAdded:Connect(function(char)
	stopFly(true)
	SavedCanCollide = {}
	pcall(function()
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and hum.WalkSpeed > 0 then
			DefaultWalkSpeed = hum.WalkSpeed
		end
		if WalkSpeedEnabled then
			applyWalkSpeedToChar(char)
		end
	end)
end)

print("[ZENXHUB] Loaded!")
