-- ZENXHUB
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local CoreGui = game:GetService("CoreGui")

local FirebaseUrl = "https://zenxhub-chat-default-rtdb.asia-southeast1.firebasedatabase.app"
local ConfigFileName = "ZENXHUB_Config.json"

local Player = Players.LocalPlayer or Players.PlayerAdded:Wait()
local playerGui = Player:WaitForChild("PlayerGui")

local function getUiParent()
	local target
	pcall(function()
		if CoreGui then
			local test = Instance.new("Frame")
			test.Parent = CoreGui
			test:Destroy()
			target = CoreGui
		end
	end)
	return target or playerGui
end

local uiParent = getUiParent()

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

local SmoothTpSpeed = 250
local ActiveTween
local TweenCancelled = false

local AutoSummitEnabled = false
local AutoSummitThread
local StepDelay = 1.5
local LastCpIndex = 0

local AutoFishEnabled = false
local AutoFishDelay = 0.5
local AutoFishThread
local CachedTapButton
local SavedFishingSpot
local AutoGoSpotEnabled = false
local AutoGoSpotThread

local AutoLoadConfigEnabled = true
local IsApplyingConfig = false

local PlayerEspEnabled = false
local EspHolderName = "ZENXHUB_ESP"
local EspConn
local EspPlayerAddedConn
local EspPlayerRemovingConn

local ServerHopBusy = false

local RawSummitComponents = {
	{-10751.810546875,-381.1889953613281,-2363.719970703125,-1,0,0,0,1,0,0,0,-1},
	{-10026.8564453125,-383.39385986328127,-2353.100830078125,0.13892562687397004,1.3112108732116213e-8,-0.9903028011322022,-1.523758452748325e-9,1,1.3026742351485155e-8,0.9903028011322022,-3.0076610646467829e-10,0.13892562687397004},
	{-9308.2265625,-248.2129669189453,-2449.400634765625,0.999998152256012,0.00011035411444026977,-0.0019233813509345055,0.000007988138349901419,0.9981120228767395,0.06141989678144455,0.0019265280570834876,-0.06141979992389679,0.9981101751327515},
	{-8968.0859375,-248.18212890625,-2717.676025390625,0.16620691120624543,0.045184895396232608,-0.985055148601532,-0.0000027932783268624918,0.9989496469497681,0.045821771025657657,0.986090898513794,-0.007613143417984247,0.16603244841098786},
	{-9122.2216796875,-148.67897033691407,-3096.388427734375,0.9991152286529541,0.002827280666679144,-0.04196104034781456,-0.00001983197216759436,0.997769296169281,0.06675619632005692,0.04205617681145668,-0.06669630110263825,0.9968866109848023},
	{-9130.3515625,-57.34694290161133,-3911.577880859375,0.9965543746948242,-0.005916863214224577,0.0827309712767601,-0.000022435118808061817,0.9974330067634583,0.07160598039627075,-0.08294227719306946,-0.07136110961437226,0.9939960837364197},
	{-9115.412109375,-11.606184959411621,-4462.564453125,0.9953189492225647,-0.0036074016243219377,0.09657706320285797,-0.000009591884918336291,0.9992994070053101,0.03742525726556778,-0.09664441645145416,-0.03725099191069603,0.9946216344833374},
	{-8772.7021484375,36.98530578613281,-4878.1787109375,0.1347116082906723,0.03802277892827988,-0.990155041217804,-0.0000017616787317820127,0.9992635250091553,0.03837231174111366,0.9908848404884338,-0.005167451687157154,0.13461247086524964},
	{-8034.8037109375,122.58358001708985,-4894.35693359375,0.2913154363632202,4.7443695194715477e-8,-0.9566270709037781,-6.713911915312565e-8,1,2.9149328284461263e-8,0.9566270709037781,5.573544825665522e-8,0.2913154363632202},
	{-7434.05322265625,235.7564697265625,-4893.31982421875,0.109367236495018,0.06194544956088066,-0.9920693635940552,0.0000023041693566483447,0.9980562329292297,0.06231952831149101,0.9940013885498047,-0.006818000227212906,0.10915450751781464},
	{-6641.7822265625,403.8472900390625,-4878.052734375,0.18209542334079743,0.09567467868328095,-0.9786151647567749,-0.00000432341403211467,0.9952550530433655,0.09730067849159241,0.9832808375358582,-0.017713777720928193,0.1812317967414856},
	{-6317.65771484375,302.5039978027344,-5385.2177734375,0.9993636608123779,0.0020858391653746368,-0.035607773810625079,-0.00000832961541163968,0.9983023405075073,0.0582449696958065,0.035668812692165378,-0.05820760875940323,0.9976670742034912},
	{-6204.30322265625,311.5136413574219,-5656.8701171875,0.9934560060501099,0.009493828751146794,-0.11382008343935013,0.000008522506504959893,0.996533215045929,0.08319605886936188,0.11421533674001694,-0.08265259861946106,0.9900118112564087},
	{-6197.68359375,438.58203125,-6325.22509765625,0.9993659257888794,-0.00175121717620641,0.035561829805374148,-0.000008112888281175401,0.9987784624099731,0.04941213130950928,-0.035604920238256457,-0.04938109219074249,0.9981451630592346},
	{-6125.71484375,526.0111083984375,-6734.1708984375,0.14459668099880219,0.044209711253643039,-0.988502562046051,0.000006594535534532042,0.9990013241767883,0.04468022286891937,0.9894906878471375,-0.006467130966484547,0.14445199072360993},
	{-5393.33642578125,624.3870849609375,-6665.1875,0.018579894676804544,0.047845881432294849,-0.998681902885437,0.000006506085810542572,0.9988543391227722,0.047854263335466388,0.9998273849487305,-0.0008956246892921627,0.01855829730629921},
	{-4750.18408203125,884.9237670898438,-6740.998046875,0.9999522566795349,0.0006958511658012867,-0.009744152426719666,-0.0000010577139164524852,0.997467577457428,0.07112278789281845,0.00976896658539772,-0.07111938297748566,0.9974199533462524},
	{-4713.2490234375,909.9970092773438,-7437.17431640625,0.9975919127464294,-0.00270255608484149,0.06930453330278397,0.0000026709080884756988,0.9992420673370361,0.03892736881971359,-0.06935720890760422,-0.03883344307541847,0.9968357682228088},
	{-4670.80615234375,866.0335693359375,-8636.3798828125,0.9993465542793274,-9.383408183794018e-8,-0.036144498735666278,9.266841516364366e-8,1,-3.392535319335366e-8,0.036144498735666278,3.0553731988902658e-8,0.9993465542793274},
	{-4704.15087890625,965.7195434570313,-8744.7509765625,0.9763426184654236,-0.01229326706379652,0.2158794403076172,-0.000006069984465284506,0.9983810186386108,0.056880317628383639,-0.2162291705608368,-0.05553598701953888,0.9747618436813355},
	{-4708.44921875,1056.473388671875,-8888.83984375,0.9911429286003113,-0.007484413683414459,0.13258832693099976,-0.000001093112473427027,0.9984101057052612,0.0563669353723526,-0.1327994018793106,-0.05586783215403557,0.9895671010017395},
	{-4695.3232421875,1155.3970947265626,-9342.9970703125,0.9998540282249451,0,0.01708734780550003,0,1,0,-0.01708734780550003,0,0.9998540282249451},
	{-4901.8583984375,1227.758056640625,-9599.3447265625,0.05271616578102112,-0.05849171057343483,0.9968950152397156,0.000006316471626632847,0.9982831478118897,0.05857282131910324,-0.9986095428466797,-0.003081437898799777,0.052626028656959537},
	{-5071.591796875,1219.81884765625,-9601.1123046875,0.01374118309468031,-0.05263602361083031,0.998519241809845,-0.000017811045836424456,0.9986134767532349,0.052641239017248157,-0.9999055862426758,-0.000741137599106878,0.013721193186938763},
	{-5893.96240234375,1211.05078125,-9716.4287109375,-0.10553610324859619,-0.07439769804477692,0.9916285276412964,0.000011946506674576085,0.9971972703933716,0.07481677085161209,-0.9944154620170593,0.007907717488706112,-0.10523942857980728},
	{-6361.1904296875,1281.240478515625,-9690.0068359375,-0.03619753569364548,-0.12032441794872284,0.9920744895935059,0.000018073671526508407,0.9927249550819397,0.12040397524833679,-0.9993446469306946,0.00437625776976347,-0.0359320230782032},
	{-6468,1283,-9740,1,0,0,0,1,0,0,0,1},
}

local function getSummitButtonText(index)
	if index == 26 then
		return "summit"
	elseif index == 27 then
		return "reset"
	end
	return "CP " .. tostring(index) .. "/25"
end

local function getSummitNotifText(index)
	if index == 26 then
		return "summit"
	elseif index == 27 then
		return "reset"
	end
	return "CP " .. tostring(index) .. "/25"
end

local DefaultSummitWaypoints = {}
for _, comps in ipairs(RawSummitComponents) do
	table.insert(DefaultSummitWaypoints, CFrame.new(unpack(comps)))
end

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

local ChatUiClosed = false
local SeenMessageIds = {}
local HubTagAttr = "ZenxHubUser"

for _, container in ipairs({ playerGui, CoreGui }) do
	pcall(function()
		local old = container and container:FindFirstChild("ZENXHUB")
		if old then old:Destroy() end
	end)
end

local GUI = Instance.new("ScreenGui")
GUI.Name = "ZENXHUB"
GUI.ResetOnSpawn = false
GUI.IgnoreGuiInset = true
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
GUI.DisplayOrder = 999999
GUI.Parent = uiParent

local function corner(obj, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = obj
end

local function outline(obj)
	local s = Instance.new("UIStroke")
	s.Color = Color3.fromRGB(160, 100, 255)
	s.Thickness = 1.5
	s.Parent = obj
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
Main.Size = UDim2.fromOffset(286, 330)
Main.Position = UDim2.new(0.5, -143, 0.16, 0)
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

-- FPS COUNTER BAR (TETAP TERLIHAT DI ATAS RAK)
local FpsLabel = Instance.new("TextLabel")
FpsLabel.Name = "FpsLabel"
FpsLabel.Size = UDim2.new(1, -16, 0, 22)
FpsLabel.Position = UDim2.fromOffset(8, 42)
FpsLabel.BackgroundColor3 = Color3.fromRGB(20, 16, 32)
FpsLabel.Text = "FPS : --"
FpsLabel.TextColor3 = Color3.fromRGB(120, 220, 140)
FpsLabel.Font = Enum.Font.GothamBold
FpsLabel.TextSize = 12
FpsLabel.Parent = Main
corner(FpsLabel, 6)

-- RAK SEPATU (6 KOMPARTEMEN TAB)
local RakBar = Instance.new("Frame")
RakBar.Name = "RakBar"
RakBar.Size = UDim2.new(1, -16, 0, 28)
RakBar.Position = UDim2.fromOffset(8, 68)
RakBar.BackgroundColor3 = Color3.fromRGB(16, 14, 24)
RakBar.Parent = Main
corner(RakBar, 8)

local RakList = Instance.new("UIListLayout")
RakList.FillDirection = Enum.FillDirection.Horizontal
RakList.Padding = UDim.new(0, 2)
RakList.HorizontalAlignment = Enum.HorizontalAlignment.Center
RakList.VerticalAlignment = Enum.VerticalAlignment.Center
RakList.Parent = RakBar

local function makeRakTab(name, text)
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.Size = UDim2.new(1 / 6, -2, 1, -4)
	btn.BackgroundColor3 = Color3.fromRGB(32, 28, 44)
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(185, 180, 205)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 7
	btn.TextWrapped = true
	btn.Parent = RakBar
	corner(btn, 6)
	return btn
end

local Rak1Button = makeRakTab("Rak1Button", "SUMMIT")
local Rak2Button = makeRakTab("Rak2Button", "FISHING")
local Rak3Button = makeRakTab("Rak3Button", "CHAT")
local Rak4Button = makeRakTab("Rak4Button", "SERVER")
local Rak5Button = makeRakTab("Rak5Button", "SETTING")
local Rak6Button = makeRakTab("Rak6Button", "SAVE CFG")

local function createRakHolder(name)
	local holder = Instance.new("ScrollingFrame")
	holder.Name = name
	holder.Size = UDim2.new(1, -12, 1, -104)
	holder.Position = UDim2.fromOffset(6, 100)
	holder.BackgroundTransparency = 1
	holder.BorderSizePixel = 0
	holder.ScrollBarThickness = 4
	holder.ScrollBarImageColor3 = Color3.fromRGB(160, 100, 255)
	holder.CanvasSize = UDim2.fromOffset(0, 240)
	holder.ClipsDescendants = true
	holder.Parent = Main

	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 6)
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = holder

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 2)
	pad.PaddingBottom = UDim.new(0, 8)
	pad.PaddingLeft = UDim.new(0, 2)
	pad.PaddingRight = UDim.new(0, 6)
	pad.Parent = holder

	local function refresh()
		pcall(function()
			local contentH = list.AbsoluteContentSize.Y + 14
			holder.CanvasSize = UDim2.fromOffset(0, math.max(contentH, 160))
		end)
	end

	list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(refresh)
	task.defer(refresh)
	return holder, refresh
end

local Rak1Holder, refreshRak1 = createRakHolder("Rak1Holder")
local Rak2Holder, refreshRak2 = createRakHolder("Rak2Holder")
local Rak3Holder, refreshRak3 = createRakHolder("Rak3Holder")
local Rak4Holder, refreshRak4 = createRakHolder("Rak4Holder")
local Rak5Holder, refreshRak5 = createRakHolder("Rak5Holder")
local Rak6Holder, refreshRak6 = createRakHolder("Rak6Holder")

local function styleRakTab(btn, active)
	btn.BackgroundColor3 = active and Color3.fromRGB(95, 55, 175) or Color3.fromRGB(32, 28, 44)
	btn.TextColor3 = active and Color3.new(1, 1, 1) or Color3.fromRGB(185, 180, 205)
end

local function switchRak(activeRak)
	Rak1Holder.Visible = (activeRak == 1)
	Rak2Holder.Visible = (activeRak == 2)
	Rak3Holder.Visible = (activeRak == 3)
	Rak4Holder.Visible = (activeRak == 4)
	Rak5Holder.Visible = (activeRak == 5)
	Rak6Holder.Visible = (activeRak == 6)
	styleRakTab(Rak1Button, activeRak == 1)
	styleRakTab(Rak2Button, activeRak == 2)
	styleRakTab(Rak3Button, activeRak == 3)
	styleRakTab(Rak4Button, activeRak == 4)
	styleRakTab(Rak5Button, activeRak == 5)
	styleRakTab(Rak6Button, activeRak == 6)
	if activeRak == 1 then
		refreshRak1()
	elseif activeRak == 2 then
		refreshRak2()
	elseif activeRak == 3 then
		refreshRak3()
	elseif activeRak == 4 then
		refreshRak4()
	elseif activeRak == 5 then
		refreshRak5()
	elseif activeRak == 6 then
		refreshRak6()
	end
end

Rak1Button.Activated:Connect(function() switchRak(1) end)
Rak2Button.Activated:Connect(function() switchRak(2) end)
Rak3Button.Activated:Connect(function() switchRak(3) end)
Rak4Button.Activated:Connect(function() switchRak(4) end)
Rak5Button.Activated:Connect(function() switchRak(5) end)
Rak6Button.Activated:Connect(function() switchRak(6) end)

local function makeButton(parentHolder, order, text, textSize)
	local b = Instance.new("TextButton")
	b.LayoutOrder = order
	b.Size = UDim2.new(1, -8, 0, 31)
	b.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
	b.Text = text
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = textSize or 12
	b.Parent = parentHolder
	corner(b, 7)
	return b
end

local function makeBox(parentHolder, order, text, placeholder)
	local box = Instance.new("TextBox")
	box.LayoutOrder = order
	box.Size = UDim2.new(1, -8, 0, 31)
	box.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
	box.Text = text
	box.PlaceholderText = placeholder
	box.TextColor3 = Color3.new(1, 1, 1)
	box.Font = Enum.Font.GothamBold
	box.TextSize = 12
	box.Parent = parentHolder
	corner(box, 7)
	return box
end

-- ISI RAK 1 (SUMMIT) : SUMMIT (WITH INTEGRATED SMOOTH TP 250), ESP & TELEPORT PLAYER
local AutoSummitButton = makeButton(Rak1Holder, 1, "AUTO CP -> SUMMIT : OFF", 12)
local DelayBox = makeBox(Rak1Holder, 2, "1.5", "Jeda CP (detik)")
local PlayerEspButton = makeButton(Rak1Holder, 3, "PLAYER ESP : OFF", 12)
local TargetUsernameBox = makeBox(Rak1Holder, 4, "", "Target Username")
local TpPlayerButton = makeButton(Rak1Holder, 5, "TP TO PLAYER", 12)

-- ISI RAK 2 (FISHING) : AUTO PEGANG PANCING + AUTO MANCING (DELAY 0.5S), SAVE SPOT & AUTO KE SPOT
local AutoFishButton = makeButton(Rak2Holder, 1, "AUTO MANCING (0.5s) : OFF", 11)
local SaveSpotButton = makeButton(Rak2Holder, 2, "SAVE SPOT", 11)
local TpSpotButton = makeButton(Rak2Holder, 3, "TP TO SPOT (KOSONG)", 11)
local AutoGoSpotButton = makeButton(Rak2Holder, 4, "AUTO KE SPOT : OFF", 11)

-- ISI RAK 3 (CHAT) : JUMLAH USER AKTIF & CHAT LINTAS SERVER
local OnlineUsersLabel = Instance.new("TextLabel")
OnlineUsersLabel.Name = "OnlineUsersLabel"
OnlineUsersLabel.LayoutOrder = 1
OnlineUsersLabel.Size = UDim2.new(1, -8, 0, 30)
OnlineUsersLabel.BackgroundColor3 = Color3.fromRGB(22, 18, 36)
OnlineUsersLabel.Text = "[ZENXHUB] User Online : 1"
OnlineUsersLabel.TextColor3 = Color3.fromRGB(120, 220, 140)
OnlineUsersLabel.Font = Enum.Font.GothamBold
OnlineUsersLabel.TextSize = 11
OnlineUsersLabel.TextWrapped = true
OnlineUsersLabel.Parent = Rak3Holder
corner(OnlineUsersLabel, 7)

local ChatFeedFrame = Instance.new("ScrollingFrame")
ChatFeedFrame.Name = "ChatFeedFrame"
ChatFeedFrame.LayoutOrder = 2
ChatFeedFrame.Size = UDim2.new(1, -8, 0, 108)
ChatFeedFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
ChatFeedFrame.BorderSizePixel = 0
ChatFeedFrame.ScrollBarThickness = 3
ChatFeedFrame.ScrollBarImageColor3 = Color3.fromRGB(160, 100, 255)
ChatFeedFrame.CanvasSize = UDim2.fromOffset(0, 108)
ChatFeedFrame.Parent = Rak3Holder
corner(ChatFeedFrame, 7)

local ChatFeedLayout = Instance.new("UIListLayout")
ChatFeedLayout.Padding = UDim.new(0, 4)
ChatFeedLayout.SortOrder = Enum.SortOrder.LayoutOrder
ChatFeedLayout.Parent = ChatFeedFrame

local ChatFeedPad = Instance.new("UIPadding")
ChatFeedPad.PaddingTop = UDim.new(0, 4)
ChatFeedPad.PaddingBottom = UDim.new(0, 4)
ChatFeedPad.PaddingLeft = UDim.new(0, 6)
ChatFeedPad.PaddingRight = UDim.new(0, 6)
ChatFeedPad.Parent = ChatFeedFrame

local ChatInputBox = makeBox(Rak3Holder, 3, "", "Tulis pesan global...")
local SendChatButton = makeButton(Rak3Holder, 4, "KIRIM PESAN GLOBAL", 12)

-- ISI RAK 4 (SERVER) : INFO SERVER, REJOIN & SERVER HOP
local ServerInfoLabel = Instance.new("TextLabel")
ServerInfoLabel.Name = "ServerInfoLabel"
ServerInfoLabel.LayoutOrder = 1
ServerInfoLabel.Size = UDim2.new(1, -8, 0, 36)
ServerInfoLabel.BackgroundColor3 = Color3.fromRGB(22, 18, 36)
ServerInfoLabel.Text = "PLAYERS : " .. tostring(#Players:GetPlayers()) .. "/" .. tostring(Players.MaxPlayers) .. "\nJOB : " .. string.sub(tostring(game.JobId), 1, 10)
ServerInfoLabel.TextColor3 = Color3.fromRGB(190, 165, 255)
ServerInfoLabel.Font = Enum.Font.GothamBold
ServerInfoLabel.TextSize = 10
ServerInfoLabel.TextWrapped = true
ServerInfoLabel.Parent = Rak4Holder
corner(ServerInfoLabel, 7)

local RejoinButton = makeButton(Rak4Holder, 2, "REJOIN SERVER", 12)
local ServerHopRandomButton = makeButton(Rak4Holder, 3, "SERVER HOP (RANDOM)", 12)
local ServerHopLowestButton = makeButton(Rak4Holder, 4, "SERVER HOP (LOWEST)", 12)

-- ISI RAK 5 (SETTING) : GERAK, ANTI AFK & FPS BOOST
local FlyButton = makeButton(Rak5Holder, 1, "FLY : OFF", 12)
local SpeedBox = makeBox(Rak5Holder, 2, "50", "Fly Speed")
local WalkSpeedButton = makeButton(Rak5Holder, 3, "WALK SPEED : OFF", 12)
local WalkSpeedBox = makeBox(Rak5Holder, 4, "16", "Walk Speed")
local InfJumpButton = makeButton(Rak5Holder, 5, "INF JUMP : OFF", 12)
local NoclipButton = makeButton(Rak5Holder, 6, "NOCLIP : OFF", 12)
local AntiAfkButton = makeButton(Rak5Holder, 7, "ANTI AFK : ON", 12)
local FpsButton = makeButton(Rak5Holder, 8, "FPS BOOST : OFF", 12)

-- ISI RAK 6 (SAVE CFG) : SAVE CONFIG, UPLOAD CONFIG, AUTOLOAD CONFIG & DELETE CONFIG
local ConfigStatusLabel = Instance.new("TextLabel")
ConfigStatusLabel.Name = "ConfigStatusLabel"
ConfigStatusLabel.LayoutOrder = 1
ConfigStatusLabel.Size = UDim2.new(1, -8, 0, 34)
ConfigStatusLabel.BackgroundColor3 = Color3.fromRGB(22, 18, 36)
ConfigStatusLabel.Text = "CONFIG : SIAP\nFILE : " .. ConfigFileName
ConfigStatusLabel.TextColor3 = Color3.fromRGB(190, 165, 255)
ConfigStatusLabel.Font = Enum.Font.GothamBold
ConfigStatusLabel.TextSize = 10
ConfigStatusLabel.TextWrapped = true
ConfigStatusLabel.Parent = Rak6Holder
corner(ConfigStatusLabel, 7)

local SaveConfigButton = makeButton(Rak6Holder, 2, "SAVE CONFIG SCRIPT", 11)
local UploadConfigButton = makeButton(Rak6Holder, 3, "UPLOAD CONFIG", 11)
local AutoLoadConfigButton = makeButton(Rak6Holder, 4, "AUTOLOAD CONFIG : ON", 11)
local DeleteConfigButton = makeButton(Rak6Holder, 5, "DELETE CONFIG", 11)
DeleteConfigButton.BackgroundColor3 = Color3.fromRGB(130, 35, 50)

switchRak(1)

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

-- INTEGRATED SMOOTH TELEPORT HELPER (SPEED 250)
local function cancelActiveTween()
	TweenCancelled = true
	if ActiveTween then
		pcall(function() ActiveTween:Cancel() end)
		ActiveTween = nil
	end
	local char = Player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root then
		pcall(function() root.Anchored = false end)
	end
end

-- AUTO CP -> SUMMIT SYSTEM (TERINTEGRASI SMOOTH TP 250 & AUTO LOOP AFK)
local function collectMountainTargets()
	return DefaultSummitWaypoints
end

local function getAvatarRoot()
	local char = Player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if root and hum and hum.Health > 0 then
		return root, hum
	end
	return nil, nil
end

local function findClosestWaypointIndex(targets)
	local root = getAvatarRoot()
	if not root or #targets == 0 then
		return nil
	end
	local avatarPos = root.Position
	local closestIdx = 1
	local bestDist = math.huge
	for i, cf in ipairs(targets) do
		local dist = (cf.Position - avatarPos).Magnitude
		if dist < bestDist then
			bestDist = dist
			closestIdx = i
		end
	end
	return closestIdx, bestDist
end

local function syncLastCpToAvatar(targets)
	local closestIdx = findClosestWaypointIndex(targets)
	if closestIdx then
		LastCpIndex = closestIdx
	end
	return closestIdx
end

local function teleportToCFrame(targetCf, useSmooth)
	local root, hum = getAvatarRoot()
	if not root or not hum then return false end
	if not useSmooth then
		pcall(function()
			hum.Sit = false
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			root.CFrame = targetCf
		end)
		return true
	end
	cancelActiveTween()
	TweenCancelled = false
	local distance = (targetCf.Position - root.Position).Magnitude
	if distance <= 2 then
		pcall(function()
			hum.Sit = false
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			root.CFrame = targetCf
		end)
		return true
	end
	local duration = math.clamp(distance / math.max(SmoothTpSpeed, 15), 0.08, 25)
	local info = TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
	pcall(function()
		hum.Sit = false
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		root.Anchored = true
	end)
	local tween = TweenService:Create(root, info, { CFrame = targetCf })
	ActiveTween = tween
	tween:Play()
	while tween.PlaybackState == Enum.PlaybackState.Playing do
		if TweenCancelled or not root.Parent or hum.Health <= 0 then
			pcall(function() tween:Cancel() end)
			break
		end
		RunService.Heartbeat:Wait()
	end
	if ActiveTween == tween then
		ActiveTween = nil
	end
	pcall(function()
		if root and root.Parent then
			root.Anchored = false
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			if not TweenCancelled then
				root.CFrame = targetCf
			end
		end
	end)
	return not TweenCancelled
end

local function stopAutoSummit(silent)
	local wasEnabled = AutoSummitEnabled
	AutoSummitEnabled = false
	AutoSummitThread = nil
	cancelActiveTween()
	local targets = collectMountainTargets()
	syncLastCpToAvatar(targets)
	AutoSummitButton.Text = "AUTO CP -> SUMMIT : OFF"
	if wasEnabled and not silent then
		notify("ZENXHUB : AUTO CP OFF (" .. getSummitNotifText(LastCpIndex) .. ")", Color3.fromRGB(220, 80, 100))
	end
end

local function startAutoSummit()
	stopAutoSummit(true)
	local targets = collectMountainTargets()
	if #targets == 0 then
		notify("ZENXHUB : CP TIDAK DITEMUKAN", Color3.fromRGB(220, 80, 100))
		return
	end
	local closestIdx = syncLastCpToAvatar(targets)
	local startIndex = 1
	if closestIdx then
		if closestIdx >= #targets then
			LastCpIndex = 0
			startIndex = 1
		else
			local root = getAvatarRoot()
			local distToClosest = root and (targets[closestIdx].Position - root.Position).Magnitude or math.huge
			if distToClosest <= 18 then
				startIndex = math.clamp(closestIdx + 1, 1, #targets)
			else
				startIndex = math.clamp(closestIdx, 1, #targets)
			end
		end
	elseif LastCpIndex > 0 and LastCpIndex < #targets then
		startIndex = LastCpIndex + 1
	end
	AutoSummitEnabled = true
	AutoSummitButton.Text = "AUTO CP -> SUMMIT : ON"
	notify("ZENXHUB : AUTO SUMMIT ON (" .. getSummitNotifText(startIndex) .. ")", Color3.fromRGB(120, 220, 140))
	local currentThread = coroutine.running()
	AutoSummitThread = currentThread
	task.spawn(function()
		local i = startIndex
		while AutoSummitEnabled and AutoSummitThread == currentThread do
			while i <= #targets and AutoSummitEnabled and AutoSummitThread == currentThread do
				local root = getAvatarRoot()
				if root then
					LastCpIndex = i
					AutoSummitButton.Text = getSummitButtonText(i)
					local ok = teleportToCFrame(targets[i], true)
					if not ok or not AutoSummitEnabled or AutoSummitThread ~= currentThread then
						break
					end
					if i < #targets then
						task.wait(StepDelay)
					end
					i += 1
				else
					task.wait(0.4)
				end
			end
			if AutoSummitEnabled and AutoSummitThread == currentThread then
				LastCpIndex = 0
				i = 1
				AutoSummitButton.Text = "CP 1/25 (5s)"
				notify("ZENXHUB : SUMMIT TERCAPAI - 5s KE CP 1", Color3.fromRGB(120, 220, 140))
				task.wait(5)
				if AutoSummitEnabled and AutoSummitThread == currentThread then
					local root = getAvatarRoot()
					if root and targets[1] then
						teleportToCFrame(targets[1], false)
					end
				end
			end
		end
	end)
end

AutoSummitButton.Activated:Connect(function()
	if AutoSummitEnabled then stopAutoSummit(false) else startAutoSummit() end
end)

DelayBox.FocusLost:Connect(function()
	local val = tonumber(DelayBox.Text)
	if val then StepDelay = math.clamp(val, 0.2, 15) end
	DelayBox.Text = tostring(StepDelay)
end)

-- AUTO MANCING + AUTO PEGANG PANCING, SAVE SPOT & AUTO KE SPOT SYSTEM
local function isFishingRodTool(tool)
	if not tool or not tool:IsA("Tool") then return false end
	local nameLower = string.lower(tool.Name or "")
	if string.find(nameLower, "rod", 1, true)
		or string.find(nameLower, "fish", 1, true)
		or string.find(nameLower, "pancing", 1, true)
		or string.find(nameLower, "pole", 1, true)
		or string.find(nameLower, "joran", 1, true) then
		return true
	end
	for _, desc in ipairs(tool:GetDescendants()) do
		local dName = string.lower(desc.Name or "")
		if string.find(dName, "bobber", 1, true)
			or string.find(dName, "hook", 1, true)
			or string.find(dName, "reel", 1, true)
			or string.find(dName, "line", 1, true) then
			return true
		end
	end
	return false
end

local function findFishingRodInBackpack()
	local backpack = Player:FindFirstChildOfClass("Backpack")
	if not backpack then return nil end
	for _, item in ipairs(backpack:GetChildren()) do
		if isFishingRodTool(item) then
			return item
		end
	end
	return nil
end

local function ensureFishingRodEquipped()
	local char = Player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not char or not hum or hum.Health <= 0 then return nil end
	for _, child in ipairs(char:GetChildren()) do
		if isFishingRodTool(child) then
			return child
		end
	end
	local rod = findFishingRodInBackpack()
	if rod then
		pcall(function()
			hum:EquipTool(rod)
		end)
		return rod
	end
	return nil
end

local function isGuiVisibleTree(inst)
	local curr = inst
	while curr do
		if curr:IsA("ScreenGui") then
			return curr.Enabled
		elseif curr:IsA("GuiObject") then
			if not curr.Visible then return false end
		end
		curr = curr.Parent
	end
	return true
end

local function hasTapKeyword(inst)
	if not inst then return false end
	local nameLower = string.lower(inst.Name or "")
	if string.find(nameLower, "tap", 1, true)
		or string.find(nameLower, "reel", 1, true)
		or string.find(nameLower, "cast", 1, true)
		or string.find(nameLower, "fish", 1, true)
		or string.find(nameLower, "mancing", 1, true) then
		return true
	end
	if inst:IsA("TextLabel") or inst:IsA("TextButton") then
		local txt = string.lower(string.match(inst.Text or "", "^%s*(.-)%s*$") or "")
		if txt == "tap" or txt == "reel" or txt == "cast" or txt == "pull" or txt == "catch" then
			return true
		end
	end
	return false
end

local function findNearestGuiButton(inst)
	if not inst then return nil end
	if inst:IsA("GuiButton") then return inst end
	local parent = inst.Parent
	while parent and not parent:IsA("ScreenGui") do
		if parent:IsA("GuiButton") then
			return parent
		end
		parent = parent.Parent
	end
	if inst:IsA("GuiObject") then
		local childBtn = inst:FindFirstChildWhichIsA("GuiButton", true)
		if childBtn then return childBtn end
	end
	return nil
end

local function findFishingTapButton()
	if CachedTapButton and CachedTapButton.Parent and isGuiVisibleTree(CachedTapButton) then
		return CachedTapButton
	end
	CachedTapButton = nil
	local bestBtn
	local bestScore = -1
	local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	for _, rootContainer in ipairs({ playerGui, CoreGui }) do
		if rootContainer then
			for _, desc in ipairs(rootContainer:GetDescendants()) do
				if not desc:IsDescendantOf(GUI) and isGuiVisibleTree(desc) and hasTapKeyword(desc) then
					local btn = findNearestGuiButton(desc)
					if btn and isGuiVisibleTree(btn) then
						local score = 10
						local pos = btn.AbsolutePosition
						if pos.X > viewport.X * 0.55 and pos.Y > viewport.Y * 0.35 then
							score += 10
						end
						for _, sub in ipairs(btn:GetDescendants()) do
							if (sub:IsA("TextLabel") or sub:IsA("TextButton")) and string.upper(string.match(sub.Text or "", "^%s*(.-)%s*$") or "") == "TAP" then
								score += 20
							end
						end
						if score > bestScore then
							bestScore = score
							bestBtn = btn
						end
					end
				end
			end
		end
	end
	if bestBtn then
		CachedTapButton = bestBtn
	end
	return bestBtn
end

local function fireGuiButtonTap(btn)
	if not btn or not btn.Parent then return end
	if type(firesignal) == "function" then
		pcall(function() firesignal(btn.Activated) end)
		pcall(function() firesignal(btn.MouseButton1Click) end)
		pcall(function() firesignal(btn.MouseButton1Down) end)
		pcall(function() firesignal(btn.MouseButton1Up) end)
	end
end

local function triggerFishingCycleOnce()
	local equippedRod = ensureFishingRodEquipped()
	local tapBtn = findFishingTapButton()
	if tapBtn then
		fireGuiButtonTap(tapBtn)
		return
	end
	if equippedRod then
		pcall(function() equippedRod:Activate() end)
		return
	end
	local char = Player.Character
	if char then
		local tool = char:FindFirstChildOfClass("Tool")
		if tool then
			pcall(function() tool:Activate() end)
		end
	end
end

local function stopAutoFish(silent)
	local wasEnabled = AutoFishEnabled
	AutoFishEnabled = false
	AutoFishThread = nil
	CachedTapButton = nil
	AutoFishButton.Text = "AUTO MANCING (0.5s) : OFF"
	if wasEnabled and not silent then
		notify("ZENXHUB : AUTO MANCING OFF", Color3.fromRGB(220, 80, 100))
	end
end

local function startAutoFish()
	stopAutoFish(true)
	AutoFishEnabled = true
	AutoFishButton.Text = "AUTO MANCING (0.5s) : ON"
	notify("ZENXHUB : AUTO MANCING ON (0.5s)", Color3.fromRGB(120, 220, 140))
	pcall(ensureFishingRodEquipped)
	local currentThread = coroutine.running()
	AutoFishThread = currentThread
	task.spawn(function()
		while AutoFishEnabled and AutoFishThread == currentThread do
			pcall(triggerFishingCycleOnce)
			task.wait(AutoFishDelay)
		end
	end)
end

AutoFishButton.Activated:Connect(function()
	if AutoFishEnabled then stopAutoFish(false) else startAutoFish() end
end)

local function saveCurrentFishingSpot()
	local root = getAvatarRoot()
	if not root then
		notify("ZENXHUB : KARAKTER BELUM SIAP", Color3.fromRGB(220, 80, 100))
		return
	end
	SavedFishingSpot = root.CFrame
	TpSpotButton.Text = "TP TO SPOT (TERSIMPAN)"
	notify("ZENXHUB : SPOT MANCING DISIMPAN", Color3.fromRGB(120, 220, 140))
end

local function teleportToSavedFishingSpot()
	if not SavedFishingSpot then
		notify("ZENXHUB : BELUM ADA SPOT TERSIMPAN", Color3.fromRGB(220, 80, 100))
		return
	end
	local ok = teleportToCFrame(SavedFishingSpot, false)
	if ok then
		notify("ZENXHUB : TP KE SPOT MANCING", Color3.fromRGB(120, 220, 140))
	else
		notify("ZENXHUB : GAGAL TP KE SPOT", Color3.fromRGB(220, 80, 100))
	end
end

local function stopAutoGoSpot(silent)
	local wasEnabled = AutoGoSpotEnabled
	AutoGoSpotEnabled = false
	AutoGoSpotThread = nil
	AutoGoSpotButton.Text = "AUTO KE SPOT : OFF"
	if wasEnabled and not silent then
		notify("ZENXHUB : AUTO KE SPOT OFF", Color3.fromRGB(220, 80, 100))
	end
end

local function startAutoGoSpot()
	if not SavedFishingSpot then
		notify("ZENXHUB : SAVE SPOT DULU", Color3.fromRGB(220, 80, 100))
		return
	end
	stopAutoGoSpot(true)
	AutoGoSpotEnabled = true
	AutoGoSpotButton.Text = "AUTO KE SPOT : ON"
	notify("ZENXHUB : AUTO KE SPOT ON", Color3.fromRGB(120, 220, 140))
	local currentThread = coroutine.running()
	AutoGoSpotThread = currentThread
	task.spawn(function()
		while AutoGoSpotEnabled and AutoGoSpotThread == currentThread do
			local root = getAvatarRoot()
			if root and SavedFishingSpot then
				local dist = (SavedFishingSpot.Position - root.Position).Magnitude
				if dist > 4 then
					pcall(function()
						teleportToCFrame(SavedFishingSpot, false)
					end)
				end
			end
			task.wait(1.2)
		end
	end)
end

SaveSpotButton.Activated:Connect(function()
	saveCurrentFishingSpot()
end)

TpSpotButton.Activated:Connect(function()
	teleportToSavedFishingSpot()
end)

AutoGoSpotButton.Activated:Connect(function()
	if AutoGoSpotEnabled then stopAutoGoSpot(false) else startAutoGoSpot() end
end)

-- PLAYER ESP SYSTEM
local function clearPlayerEspVisuals(targetPlayer)
	if not uiParent then return end
	if targetPlayer then
		local existing = uiParent:FindFirstChild(EspHolderName .. "_" .. tostring(targetPlayer.UserId))
		if existing then pcall(function() existing:Destroy() end) end
	else
		for _, child in ipairs(uiParent:GetChildren()) do
			if string.sub(child.Name, 1, #EspHolderName + 1) == EspHolderName .. "_" then
				pcall(function() child:Destroy() end)
			end
		end
	end
end

local function ensurePlayerEsp(targetPlayer)
	if not PlayerEspEnabled or not targetPlayer or targetPlayer == Player then return end
	local char = targetPlayer.Character
	local head = char and (char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart"))
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not char or not head or not root then
		clearPlayerEspVisuals(targetPlayer)
		return
	end
	local folderName = EspHolderName .. "_" .. tostring(targetPlayer.UserId)
	local folder = uiParent:FindFirstChild(folderName)
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = folderName
		folder.Parent = uiParent
	end
	local highlight = folder:FindFirstChildOfClass("Highlight")
	if not highlight then
		highlight = Instance.new("Highlight")
		highlight.Name = "EspHighlight"
		highlight.FillColor = Color3.fromRGB(160, 100, 255)
		highlight.OutlineColor = Color3.fromRGB(220, 190, 255)
		highlight.FillTransparency = 0.72
		highlight.OutlineTransparency = 0.1
		highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		highlight.Parent = folder
	end
	if highlight.Adornee ~= char then
		highlight.Adornee = char
	end
	local billboard = folder:FindFirstChildOfClass("BillboardGui")
	if not billboard then
		billboard = Instance.new("BillboardGui")
		billboard.Name = "EspTag"
		billboard.Size = UDim2.fromOffset(160, 34)
		billboard.StudsOffset = Vector3.new(0, 2.4, 0)
		billboard.AlwaysOnTop = true
		billboard.MaxDistance = 2500
		billboard.Parent = folder

		local bg = Instance.new("Frame")
		bg.Name = "Bg"
		bg.Size = UDim2.fromScale(1, 1)
		bg.BackgroundColor3 = Color3.fromRGB(16, 12, 26)
		bg.BackgroundTransparency = 0.25
		bg.Parent = billboard
		corner(bg, 6)

		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(160, 100, 255)
		stroke.Thickness = 1.2
		stroke.Parent = bg

		local label = Instance.new("TextLabel")
		label.Name = "Info"
		label.Size = UDim2.new(1, -6, 1, 0)
		label.Position = UDim2.fromOffset(3, 0)
		label.BackgroundTransparency = 1
		label.TextColor3 = Color3.new(1, 1, 1)
		label.Font = Enum.Font.GothamBold
		label.TextSize = 11
		label.TextWrapped = true
		label.Parent = bg
	end
	if billboard.Adornee ~= head then
		billboard.Adornee = head
	end
	local myRoot = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
	local distText = ""
	if myRoot then
		local dist = math.round((root.Position - myRoot.Position).Magnitude)
		distText = " [" .. tostring(dist) .. "m]"
	end
	local label = billboard:FindFirstChild("Bg") and billboard.Bg:FindFirstChild("Info")
	if label then
		local hubBadge = targetPlayer:GetAttribute(HubTagAttr) and " [ZENX]" or ""
		label.Text = targetPlayer.Name .. hubBadge .. distText
	end
end

local function updateAllPlayerEsp()
	if not PlayerEspEnabled then return end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= Player then
			pcall(function() ensurePlayerEsp(plr) end)
		end
	end
end

local function stopPlayerEsp(silent)
	local wasEnabled = PlayerEspEnabled
	PlayerEspEnabled = false
	if EspConn then pcall(function() EspConn:Disconnect() end) EspConn = nil end
	if EspPlayerAddedConn then pcall(function() EspPlayerAddedConn:Disconnect() end) EspPlayerAddedConn = nil end
	if EspPlayerRemovingConn then pcall(function() EspPlayerRemovingConn:Disconnect() end) EspPlayerRemovingConn = nil end
	clearPlayerEspVisuals()
	PlayerEspButton.Text = "PLAYER ESP : OFF"
	if wasEnabled and not silent then
		notify("ZENXHUB : PLAYER ESP OFF", Color3.fromRGB(220, 80, 100))
	end
end

local function startPlayerEsp()
	stopPlayerEsp(true)
	PlayerEspEnabled = true
	PlayerEspButton.Text = "PLAYER ESP : ON"
	notify("ZENXHUB : PLAYER ESP ON", Color3.fromRGB(120, 220, 140))
	updateAllPlayerEsp()
	EspPlayerAddedConn = Players.PlayerAdded:Connect(function(plr)
		if PlayerEspEnabled then
			task.delay(0.5, function()
				if PlayerEspEnabled then ensurePlayerEsp(plr) end
			end)
		end
	end)
	EspPlayerRemovingConn = Players.PlayerRemoving:Connect(function(plr)
		clearPlayerEspVisuals(plr)
	end)
	local lastEspTick = 0
	EspConn = RunService.Heartbeat:Connect(function()
		if not PlayerEspEnabled then return end
		local now = os.clock()
		if now - lastEspTick >= 0.25 then
			lastEspTick = now
			updateAllPlayerEsp()
		end
	end)
end

PlayerEspButton.Activated:Connect(function()
	if PlayerEspEnabled then stopPlayerEsp(false) else startPlayerEsp() end
end)

-- TELEPORT TO PLAYER BY USERNAME
local function findPlayerByQuery(query)
	local cleaned = string.match(tostring(query or ""), "^%s*(.-)%s*$")
	if cleaned == "" then return nil end
	local lowerQuery = string.lower(cleaned)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= Player and string.lower(plr.Name) == lowerQuery then
			return plr
		end
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= Player and string.find(string.lower(plr.Name), lowerQuery, 1, true) then
			return plr
		end
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= Player and string.find(string.lower(plr.DisplayName or ""), lowerQuery, 1, true) then
			return plr
		end
	end
	return nil
end

local function teleportToTargetPlayer()
	local targetPlr = findPlayerByQuery(TargetUsernameBox.Text)
	if not targetPlr then
		notify("ZENXHUB : PLAYER TIDAK DITEMUKAN", Color3.fromRGB(220, 80, 100))
		return
	end
	local targetRoot = targetPlr.Character and targetPlr.Character:FindFirstChild("HumanoidRootPart")
	if not targetRoot then
		notify("ZENXHUB : KARAKTER TARGET BELUM SIAP", Color3.fromRGB(220, 80, 100))
		return
	end
	local ok = teleportToCFrame(targetRoot.CFrame * CFrame.new(0, 0, -3), false)
	if ok then
		notify("ZENXHUB : TP -> " .. targetPlr.Name, Color3.fromRGB(120, 220, 140))
	else
		notify("ZENXHUB : GAGAL TP", Color3.fromRGB(220, 80, 100))
	end
end

TpPlayerButton.Activated:Connect(function()
	teleportToTargetPlayer()
end)

TargetUsernameBox.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		teleportToTargetPlayer()
	end
end)

-- CHAT GLOBAL & JUMLAH PENGGUNA AKTIF (FIREBASE REALTIME DATABASE)
local chatMsgOrder = 0

local function getExecutorHttpRequest()
	if type(request) == "function" then return request end
	if type(http_request) == "function" then return http_request end
	if type(syn) == "table" and type(syn.request) == "function" then return syn.request end
	if type(http) == "table" and type(http.request) == "function" then return http.request end
	return nil
end

local HttpReq = getExecutorHttpRequest()

local function isFirebaseConfigured()
	return type(FirebaseUrl) == "string"
		and FirebaseUrl ~= ""
		and not string.find(FirebaseUrl, "ISI-URL-FIREBASE-KAMU", 1, true)
		and HttpReq ~= nil
end

local function dbRequest(method, path, payloadTable)
	if not isFirebaseConfigured() then return nil end
	local cleanBase = string.gsub(FirebaseUrl, "/+$", "")
	local url = cleanBase .. path .. ".json"
	local reqData = {
		Url = url,
		Method = method,
		Headers = { ["Content-Type"] = "application/json" }
	}
	if payloadTable ~= nil then
		reqData.Body = HttpService:JSONEncode(payloadTable)
	end
	local ok, res = pcall(function()
		return HttpReq(reqData)
	end)
	if not ok or type(res) ~= "table" then return nil end
	local code = res.StatusCode or res.status_code or 200
	if code < 200 or code >= 300 then return nil end
	if type(res.Body) == "string" and #res.Body > 0 and res.Body ~= "null" then
		local decOk, decoded = pcall(function()
			return HttpService:JSONDecode(res.Body)
		end)
		if decOk then return decoded end
	end
	return nil
end

local function appendChatLine(senderName, messageText, isSelf)
	if ChatUiClosed or not ChatFeedFrame or not ChatFeedFrame.Parent then return end
	chatMsgOrder += 1
	local line = Instance.new("TextLabel")
	line.Name = "Msg_" .. tostring(chatMsgOrder)
	line.LayoutOrder = chatMsgOrder
	line.Size = UDim2.new(1, -4, 0, 16)
	line.AutomaticSize = Enum.AutomaticSize.Y
	line.BackgroundTransparency = 1
	line.TextWrapped = true
	line.TextXAlignment = Enum.TextXAlignment.Left
	line.Font = Enum.Font.GothamBold
	line.TextSize = 11
	line.TextColor3 = isSelf and Color3.fromRGB(210, 180, 255) or Color3.new(1, 1, 1)
	line.Text = "[ZENXHUB] " .. tostring(senderName) .. ": " .. tostring(messageText)
	line.Parent = ChatFeedFrame
	task.defer(function()
		pcall(function()
			local h = ChatFeedLayout.AbsoluteContentSize.Y + 8
			ChatFeedFrame.CanvasSize = UDim2.fromOffset(0, math.max(h, 108))
			ChatFeedFrame.CanvasPosition = Vector2.new(0, math.max(0, h - ChatFeedFrame.AbsoluteSize.Y))
		end)
	end)
end

local function updateGlobalPresenceAndFetch()
	if ChatUiClosed then return end
	local nowUnix = os.time()
	if not isFirebaseConfigured() then
		OnlineUsersLabel.Text = "[ZENXHUB] User Online : 1"
		return
	end
	dbRequest("PUT", "/zenxhub_online/" .. tostring(Player.UserId), {
		name = Player.Name,
		ts = nowUnix
	})
	local onlineData = dbRequest("GET", "/zenxhub_online")
	local activeCount = 0
	if type(onlineData) == "table" then
		for uid, info in pairs(onlineData) do
			if type(info) == "table" then
				local lastSeen = tonumber(info.ts) or 0
				if (nowUnix - lastSeen) <= 25 then
					activeCount += 1
				elseif tostring(uid) ~= tostring(Player.UserId) and (nowUnix - lastSeen) > 60 then
					dbRequest("DELETE", "/zenxhub_online/" .. tostring(uid))
				end
			end
		end
	end
	if activeCount < 1 then
		activeCount = 1
	end
	OnlineUsersLabel.Text = "[ZENXHUB] User Online : " .. tostring(activeCount)

	local msgData = dbRequest("GET", "/zenxhub_messages")
	if type(msgData) == "table" then
		local batch = {}
		for key, item in pairs(msgData) do
			if type(item) == "table" and type(item.name) == "string" and type(item.text) == "string" then
				table.insert(batch, {
					id = tostring(key),
					name = item.name,
					text = item.text,
					ts = tonumber(item.ts) or 0
				})
			end
		end
		table.sort(batch, function(a, b)
			if a.ts == b.ts then return a.id < b.id end
			return a.ts < b.ts
		end)
		local startIdx = math.max(1, #batch - 24)
		for i = startIdx, #batch do
			local m = batch[i]
			if not SeenMessageIds[m.id] then
				SeenMessageIds[m.id] = true
				appendChatLine(m.name, m.text, m.name == Player.Name)
			end
		end
	end
end

local function sendGlobalChatMessage()
	if ChatUiClosed then return end
	local raw = tostring(ChatInputBox.Text or "")
	local trimmed = string.match(raw, "^%s*(.-)%s*$")
	if trimmed == "" then return end
	if #trimmed > 160 then
		trimmed = string.sub(trimmed, 1, 160)
	end
	ChatInputBox.Text = ""
	if not isFirebaseConfigured() then
		appendChatLine(Player.Name, trimmed, true)
		notify("ZENXHUB : HTTP EXECUTOR TIDAK TERSEDIA", Color3.fromRGB(250, 200, 90))
		return
	end
	local msgId = tostring(os.time()) .. "_" .. tostring(Player.UserId) .. "_" .. tostring(math.random(1000, 9999))
	SeenMessageIds[msgId] = true
	appendChatLine(Player.Name, trimmed, true)
	task.spawn(function()
		dbRequest("PUT", "/zenxhub_messages/" .. msgId, {
			name = Player.Name,
			text = trimmed,
			ts = os.time()
		})
	end)
end

SendChatButton.Activated:Connect(function()
	sendGlobalChatMessage()
end)

ChatInputBox.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		sendGlobalChatMessage()
	end
end)

pcall(function()
	Player:SetAttribute(HubTagAttr, true)
end)

if not isFirebaseConfigured() then
	appendChatLine("SYSTEM", "Executor tidak mendukung fungsi request HTTP eksternal.", false)
else
	appendChatLine("SYSTEM", "Terhubung ke Global Chat ZENXHUB!", false)
end

task.spawn(function()
	while not ChatUiClosed and GUI and GUI.Parent do
		pcall(updateGlobalPresenceAndFetch)
		task.wait(3)
	end
end)

-- SERVER HOP & REJOIN SYSTEM (RAK 4 : SERVER)
local function refreshServerInfo()
	pcall(function()
		local jobShort = #tostring(game.JobId) > 0 and string.sub(tostring(game.JobId), 1, 10) or "STUDIO"
		ServerInfoLabel.Text = "PLAYERS : " .. tostring(#Players:GetPlayers()) .. "/" .. tostring(Players.MaxPlayers) .. "\nJOB : " .. jobShort
	end)
end

Players.PlayerAdded:Connect(refreshServerInfo)
Players.PlayerRemoving:Connect(refreshServerInfo)
refreshServerInfo()

local function rejoinCurrentServer()
	if ServerHopBusy then return end
	ServerHopBusy = true
	notify("ZENXHUB : REJOINING SERVER...", Color3.fromRGB(160, 100, 255))
	task.spawn(function()
		local ok = pcall(function()
			if game.JobId and #tostring(game.JobId) > 0 then
				TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, Player)
			else
				TeleportService:Teleport(game.PlaceId, Player)
			end
		end)
		if not ok then
			ServerHopBusy = false
			notify("ZENXHUB : REJOIN GAGAL", Color3.fromRGB(220, 80, 100))
		else
			task.wait(4)
			ServerHopBusy = false
		end
	end)
end

local function fetchAvailableServers(preferLowest)
	if not HttpReq then return nil end
	local candidates = {}
	local cursor = ""
	for _ = 1, 3 do
		local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100"
		if cursor ~= "" then
			url = url .. "&cursor=" .. HttpService:UrlEncode(cursor)
		end
		local ok, res = pcall(function()
			return HttpReq({ Url = url, Method = "GET" })
		end)
		if not ok or type(res) ~= "table" or type(res.Body) ~= "string" then break end
		local decOk, body = pcall(function()
			return HttpService:JSONDecode(res.Body)
		end)
		if not decOk or type(body) ~= "table" or type(body.data) ~= "table" then break end
		for _, srv in ipairs(body.data) do
			local srvId = tostring(srv.id or "")
			local playing = tonumber(srv.playing) or 0
			local maxPlr = tonumber(srv.maxPlayers) or Players.MaxPlayers
			if srvId ~= "" and srvId ~= tostring(game.JobId) and playing < maxPlr then
				table.insert(candidates, { id = srvId, playing = playing })
			end
		end
		if type(body.nextPageCursor) == "string" and body.nextPageCursor ~= "" then
			cursor = body.nextPageCursor
		else
			break
		end
	end
	if #candidates == 0 then return nil end
	if preferLowest then
		table.sort(candidates, function(a, b)
			if a.playing == b.playing then return a.id < b.id end
			return a.playing < b.playing
		end)
		return candidates[1].id
	else
		return candidates[math.random(1, #candidates)].id
	end
end

local function hopServer(preferLowest)
	if ServerHopBusy then return end
	ServerHopBusy = true
	notify(preferLowest and "ZENXHUB : CARI SERVER SEPI..." or "ZENXHUB : SERVER HOP...", Color3.fromRGB(160, 100, 255))
	task.spawn(function()
		local targetJobId = fetchAvailableServers(preferLowest)
		local ok = false
		if targetJobId then
			ok = pcall(function()
				TeleportService:TeleportToPlaceInstance(game.PlaceId, targetJobId, Player)
			end)
		else
			ok = pcall(function()
				TeleportService:Teleport(game.PlaceId, Player)
			end)
		end
		if not ok then
			ServerHopBusy = false
			notify("ZENXHUB : HOP GAGAL", Color3.fromRGB(220, 80, 100))
		else
			task.wait(4)
			ServerHopBusy = false
		end
	end)
end

RejoinButton.Activated:Connect(function()
	rejoinCurrentServer()
end)

ServerHopRandomButton.Activated:Connect(function()
	hopServer(false)
end)

ServerHopLowestButton.Activated:Connect(function()
	hopServer(true)
end)

-- FLY SYSTEM
local function stopFly(silent)
	local wasEnabled = FlyEnabled
	FlyEnabled = false
	if Connection then Connection:Disconnect() Connection = nil end
	if BV then pcall(function() BV:Destroy() end) BV = nil end
	if BG then pcall(function() BG:Destroy() end) BG = nil end
	FlyButton.Text = "FLY : OFF"
	if wasEnabled and not silent then
		notify("ZENXHUB : FLY OFF", Color3.fromRGB(220, 80, 100))
	end
end

local function startFly()
	local char = Player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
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
		if not root.Parent then stopFly(true) return end
		local cam = workspace.CurrentCamera
		local move = hum.MoveDirection
		if cam and move.Magnitude > 0 then
			BV.Velocity = Vector3.new(move.X * FlySpeed, cam.CFrame.LookVector.Y * FlySpeed, move.Z * FlySpeed)
		else
			BV.Velocity = Vector3.zero
		end
		if cam then BG.CFrame = cam.CFrame end
	end)
end

FlyButton.Activated:Connect(function()
	if FlyEnabled then stopFly(false) else startFly() end
end)

SpeedBox.FocusLost:Connect(function()
	local value = tonumber(SpeedBox.Text)
	if value then FlySpeed = math.clamp(value, 1, 300) end
	SpeedBox.Text = tostring(FlySpeed)
end)

-- WALK SPEED SYSTEM
local function applyWalkSpeedToChar(char)
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	if WalkSpeedConn then pcall(function() WalkSpeedConn:Disconnect() end) WalkSpeedConn = nil end
	if WalkSpeedEnabled then
		pcall(function()
			if hum.WalkSpeed > 0 and hum.WalkSpeed ~= WalkSpeedValue then DefaultWalkSpeed = hum.WalkSpeed end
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
	if WalkSpeedConn then pcall(function() WalkSpeedConn:Disconnect() end) WalkSpeedConn = nil end
	local hum = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
	if hum then pcall(function() hum.WalkSpeed = DefaultWalkSpeed end) end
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
	local hum = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
	if hum and hum.WalkSpeed > 0 then DefaultWalkSpeed = hum.WalkSpeed end
	applyWalkSpeedToChar(Player.Character)
end

WalkSpeedButton.Activated:Connect(function()
	if WalkSpeedEnabled then stopWalkSpeed(false) else startWalkSpeed() end
end)

WalkSpeedBox.FocusLost:Connect(function()
	local value = tonumber(WalkSpeedBox.Text)
	if value then WalkSpeedValue = math.clamp(value, 1, 300) end
	WalkSpeedBox.Text = tostring(WalkSpeedValue)
	if WalkSpeedEnabled then applyWalkSpeedToChar(Player.Character) end
end)

-- INFINITE JUMP SYSTEM
local function stopInfJump(silent)
	local wasEnabled = InfJumpEnabled
	InfJumpEnabled = false
	if InfJumpConn then pcall(function() InfJumpConn:Disconnect() end) InfJumpConn = nil end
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
		local hum = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
		if hum and hum.Parent then pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end) end
	end)
end

InfJumpButton.Activated:Connect(function()
	if InfJumpEnabled then stopInfJump(false) else startInfJump() end
end)

-- NOCLIP SYSTEM
local function restoreNoclipParts()
	for part, oldCollide in pairs(SavedCanCollide) do
		if part and part.Parent then pcall(function() part.CanCollide = oldCollide end) end
	end
	SavedCanCollide = {}
end

local function stopNoclip(silent)
	local wasEnabled = NoclipEnabled
	NoclipEnabled = false
	if NoclipConn then pcall(function() NoclipConn:Disconnect() end) NoclipConn = nil end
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
				if SavedCanCollide[obj] == nil then SavedCanCollide[obj] = obj.CanCollide end
				if obj.CanCollide then pcall(function() obj.CanCollide = false end) end
			end
		end
	end)
end

NoclipButton.Activated:Connect(function()
	if NoclipEnabled then stopNoclip(false) else startNoclip() end
end)

-- ANTI AFK SYSTEM
local function triggerAntiAfk()
	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new())
	end)
end

local function smoothCamStep(yawDeg, steps, delaySec)
	local perStep = math.rad(yawDeg / steps)
	for _ = 1, steps do
		if not AntiAfkEnabled then return end
		local cam = workspace.CurrentCamera
		if cam then pcall(function() cam.CFrame = cam.CFrame * CFrame.Angles(0, perStep, 0) end) end
		task.wait(delaySec)
	end
end

local function stopAntiAfk(silent)
	local wasEnabled = AntiAfkEnabled
	AntiAfkEnabled = false
	if AntiAfkConn then AntiAfkConn:Disconnect() AntiAfkConn = nil end
	AntiAfkThread = nil
	AntiAfkButton.Text = "ANTI AFK : OFF"
	if wasEnabled and not silent then
		notify("ZENXHUB : ANTI AFK OFF", Color3.fromRGB(220, 80, 100))
	end
end

local function startAntiAfk(silent)
	stopAntiAfk(true)
	AntiAfkEnabled = true
	AntiAfkButton.Text = "ANTI AFK : ON"
	if not silent then
		notify("ZENXHUB : ANTI AFK ON", Color3.fromRGB(120, 220, 140))
	end
	triggerAntiAfk()
	AntiAfkConn = Player.Idled:Connect(function()
		if AntiAfkEnabled then triggerAntiAfk() end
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
	if AntiAfkEnabled then stopAntiAfk(false) else startAntiAfk(false) end
end)

-- FPS BOOSTER + BURIK
local function stopFpsBoost(silent)
	local wasEnabled = FpsBoostEnabled
	FpsBoostEnabled = false
	SavedState.Objects = SavedState.Objects or {}
	for prop, val in pairs(SavedState.Lighting) do pcall(function() Lighting[prop] = val end) end
	SavedState.Lighting = {}
	local terrain = workspace:FindFirstChildOfClass("Terrain")
	if terrain then
		for prop, val in pairs(SavedState.Terrain) do pcall(function() terrain[prop] = val end) end
	end
	SavedState.Terrain = {}
	for obj, props in pairs(SavedState.Objects) do
		if obj and obj.Parent then
			for prop, val in pairs(props) do pcall(function() obj[prop] = val end) end
		end
	end
	SavedState.Objects = {}
	if SavedState.QualityLevel ~= nil then
		pcall(function() UserSettings().GameSettings.SavedQualityLevel = SavedState.QualityLevel end)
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
		SavedState.Lighting.EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale
		Lighting.EnvironmentSpecularScale = 0
		SavedState.Lighting.EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale
		Lighting.EnvironmentDiffuseScale = 0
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
			pcall(function() SavedState.Terrain[prop] = terrain[prop] end)
		end
		pcall(function()
			terrain.Decoration = false
			terrain.WaterWaveSize = 0
			terrain.WaterWaveSpeed = 0
			terrain.WaterReflectance = 0
			terrain.WaterTransparency = 0.4
		end)
	end
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart") then
			local saved = {}
			if obj:IsA("MeshPart") then
				pcall(function() saved.TextureID = obj.TextureID obj.TextureID = "" end)
			end
			pcall(function()
				saved.Material = obj.Material
				obj.Material = Enum.Material.SmoothPlastic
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
	if FpsBoostEnabled then stopFpsBoost(false) else startFpsBoost() end
end)

-- SAVE CONFIG, UPLOAD CONFIG, AUTOLOAD & DELETE CONFIG SYSTEM (RAK 6 : SAVE CFG)
local function serializeCFrame(cf)
	if typeof(cf) ~= "CFrame" then return nil end
	return { cf:GetComponents() }
end

local function deserializeCFrame(comps)
	if type(comps) ~= "table" or #comps < 12 then return nil end
	local ok, cf = pcall(function()
		return CFrame.new(unpack(comps))
	end)
	if ok and typeof(cf) == "CFrame" then
		return cf
	end
	return nil
end

local function buildConfigPayload()
	return {
		autoLoad = AutoLoadConfigEnabled,
		stepDelay = StepDelay,
		flySpeed = FlySpeed,
		walkSpeedValue = WalkSpeedValue,
		fishingSpot = serializeCFrame(SavedFishingSpot),
		states = {
			autoSummit = AutoSummitEnabled,
			autoFish = AutoFishEnabled,
			autoGoSpot = AutoGoSpotEnabled,
			playerEsp = PlayerEspEnabled,
			fly = FlyEnabled,
			walkSpeed = WalkSpeedEnabled,
			infJump = InfJumpEnabled,
			noclip = NoclipEnabled,
			antiAfk = AntiAfkEnabled,
			fpsBoost = FpsBoostEnabled,
		}
	}
end

local function applyConfigPayload(cfg, silent)
	if type(cfg) ~= "table" then return false end
	IsApplyingConfig = true
	pcall(function()
		if type(cfg.autoLoad) == "boolean" then
			AutoLoadConfigEnabled = cfg.autoLoad
			AutoLoadConfigButton.Text = "AUTOLOAD CONFIG : " .. (AutoLoadConfigEnabled and "ON" or "OFF")
		end
		if tonumber(cfg.stepDelay) then
			StepDelay = math.clamp(tonumber(cfg.stepDelay), 0.2, 15)
			DelayBox.Text = tostring(StepDelay)
		end
		if tonumber(cfg.flySpeed) then
			FlySpeed = math.clamp(tonumber(cfg.flySpeed), 1, 300)
			SpeedBox.Text = tostring(FlySpeed)
		end
		if tonumber(cfg.walkSpeedValue) then
			WalkSpeedValue = math.clamp(tonumber(cfg.walkSpeedValue), 1, 300)
			WalkSpeedBox.Text = tostring(WalkSpeedValue)
		end
		if cfg.fishingSpot ~= nil then
			local spotCf = deserializeCFrame(cfg.fishingSpot)
			if spotCf then
				SavedFishingSpot = spotCf
				TpSpotButton.Text = "TP TO SPOT (TERSIMPAN)"
			end
		end
		local st = type(cfg.states) == "table" and cfg.states or {}
		if st.antiAfk == true then
			startAntiAfk(true)
		elseif st.antiAfk == false then
			stopAntiAfk(true)
		end
		if st.fpsBoost == true then
			startFpsBoost()
		elseif st.fpsBoost == false then
			stopFpsBoost(true)
		end
		if st.playerEsp == true then
			startPlayerEsp()
		elseif st.playerEsp == false then
			stopPlayerEsp(true)
		end
		if st.walkSpeed == true then
			startWalkSpeed()
		elseif st.walkSpeed == false then
			stopWalkSpeed(true)
		end
		if st.infJump == true then
			startInfJump()
		elseif st.infJump == false then
			stopInfJump(true)
		end
		if st.noclip == true then
			startNoclip()
		elseif st.noclip == false then
			stopNoclip(true)
		end
		if st.fly == true then
			startFly()
		elseif st.fly == false then
			stopFly(true)
		end
		if st.autoGoSpot == true and SavedFishingSpot then
			startAutoGoSpot()
		elseif st.autoGoSpot == false then
			stopAutoGoSpot(true)
		end
		if st.autoFish == true then
			startAutoFish()
		elseif st.autoFish == false then
			stopAutoFish(true)
		end
		if st.autoSummit == true then
			startAutoSummit()
		elseif st.autoSummit == false then
			stopAutoSummit(true)
		end
	end)
	IsApplyingConfig = false
	if not silent then
		notify("ZENXHUB : CONFIG DIMUAT", Color3.fromRGB(120, 220, 140))
	end
	return true
end

local function writeLocalConfig(jsonText)
	if type(writefile) == "function" then
		local ok = pcall(function()
			writefile(ConfigFileName, jsonText)
		end)
		if ok then return true end
	end
	return false
end

local function readLocalConfig()
	if type(isfile) == "function" and type(readfile) == "function" then
		local exists = false
		pcall(function() exists = isfile(ConfigFileName) end)
		if exists then
			local ok, content = pcall(function() return readfile(ConfigFileName) end)
			if ok and type(content) == "string" and #content > 0 then
				return content
			end
		end
	end
	return nil
end

local function deleteLocalConfig()
	local removed = false
	if type(isfile) == "function" and type(delfile) == "function" then
		local exists = false
		pcall(function() exists = isfile(ConfigFileName) end)
		if exists then
			local ok = pcall(function() delfile(ConfigFileName) end)
			if ok then removed = true end
		end
	end
	if not removed and type(writefile) == "function" then
		pcall(function() writefile(ConfigFileName, "") end)
	end
	return removed
end

local function saveConfigScript(silent)
	local payload = buildConfigPayload()
	local okEnc, encoded = pcall(function()
		return HttpService:JSONEncode(payload)
	end)
	if not okEnc or type(encoded) ~= "string" then
		if not silent then
			notify("ZENXHUB : GAGAL ENCODE CONFIG", Color3.fromRGB(220, 80, 100))
		end
		return false
	end
	local wroteLocal = writeLocalConfig(encoded)
	local uploadedCloud = false
	if isFirebaseConfigured() then
		local res = dbRequest("PUT", "/zenxhub_configs/" .. tostring(Player.UserId), payload)
		if res ~= nil then
			uploadedCloud = true
		end
	end
	if wroteLocal or uploadedCloud then
		ConfigStatusLabel.Text = "CONFIG : TERSIMPAN\nFILE : " .. ConfigFileName
		if not silent then
			notify("ZENXHUB : CONFIG DISIMPAN", Color3.fromRGB(120, 220, 140))
		end
		return true
	end
	ConfigStatusLabel.Text = "CONFIG : GAGAL SIMPAN\nFILE : " .. ConfigFileName
	if not silent then
		notify("ZENXHUB : FILE SAVE TIDAK SUPPORT", Color3.fromRGB(220, 80, 100))
	end
	return false
end

local function uploadConfigData(silent)
	local rawLocal = readLocalConfig()
	if rawLocal then
		local decOk, decoded = pcall(function()
			return HttpService:JSONDecode(rawLocal)
		end)
		if decOk and type(decoded) == "table" then
			if isFirebaseConfigured() then
				pcall(function()
					dbRequest("PUT", "/zenxhub_configs/" .. tostring(Player.UserId), decoded)
				end)
			end
			applyConfigPayload(decoded, silent)
			ConfigStatusLabel.Text = "CONFIG : UPLOAD & LOAD OK\nFILE : " .. ConfigFileName
			return true
		end
	end
	if isFirebaseConfigured() then
		local cloudData = dbRequest("GET", "/zenxhub_configs/" .. tostring(Player.UserId))
		if type(cloudData) == "table" then
			local okEnc, encoded = pcall(function()
				return HttpService:JSONEncode(cloudData)
			end)
			if okEnc then
				writeLocalConfig(encoded)
			end
			applyConfigPayload(cloudData, silent)
			ConfigStatusLabel.Text = "CONFIG : CLOUD LOAD OK\nFILE : " .. ConfigFileName
			return true
		end
	end
	ConfigStatusLabel.Text = "CONFIG : BELUM ADA DATA\nFILE : " .. ConfigFileName
	if not silent then
		notify("ZENXHUB : CONFIG TIDAK DITEMUKAN", Color3.fromRGB(220, 80, 100))
	end
	return false
end

local function deleteConfigData()
	local deletedLocal = deleteLocalConfig()
	if isFirebaseConfigured() then
		task.spawn(function()
			dbRequest("DELETE", "/zenxhub_configs/" .. tostring(Player.UserId))
		end)
	end
	SavedFishingSpot = nil
	TpSpotButton.Text = "TP TO SPOT (KOSONG)"
	stopAutoGoSpot(true)
	ConfigStatusLabel.Text = "CONFIG : TERHAPUS\nFILE : " .. ConfigFileName
	if deletedLocal or isFirebaseConfigured() then
		notify("ZENXHUB : CONFIG DIHAPUS", Color3.fromRGB(220, 80, 100))
	else
		notify("ZENXHUB : DATA CONFIG DIBERSIHKAN", Color3.fromRGB(250, 200, 90))
	end
end

SaveConfigButton.Activated:Connect(function()
	saveConfigScript(false)
end)

UploadConfigButton.Activated:Connect(function()
	uploadConfigData(false)
end)

AutoLoadConfigButton.Activated:Connect(function()
	AutoLoadConfigEnabled = not AutoLoadConfigEnabled
	AutoLoadConfigButton.Text = "AUTOLOAD CONFIG : " .. (AutoLoadConfigEnabled and "ON" or "OFF")
	notify("ZENXHUB : AUTOLOAD " .. (AutoLoadConfigEnabled and "ON" or "OFF"), Color3.fromRGB(120, 220, 140))
	if not IsApplyingConfig then
		saveConfigScript(true)
	end
end)

DeleteConfigButton.Activated:Connect(function()
	deleteConfigData()
end)

-- AUTO-LOAD CONFIG & AUTO-ENABLE ANTI AFK ON SCRIPT START
task.defer(function()
	if not GUI or not GUI.Parent then return end
	local loaded = false
	if AutoLoadConfigEnabled then
		loaded = uploadConfigData(true)
	end
	if not loaded and not AntiAfkEnabled then
		startAntiAfk(true)
	end
end)

MinimizeButton.Activated:Connect(function() Main.Visible = false end)
Logo.Activated:Connect(function() Main.Visible = not Main.Visible end)

CloseButton.Activated:Connect(function()
	ChatUiClosed = true
	pcall(function() Player:SetAttribute(HubTagAttr, nil) end)
	task.spawn(function()
		dbRequest("DELETE", "/zenxhub_online/" .. tostring(Player.UserId))
	end)
	if FpsConn then pcall(function() FpsConn:Disconnect() end) FpsConn = nil end
	stopPlayerEsp(true)
	stopAutoGoSpot(true)
	stopAutoFish(true)
	stopAutoSummit(true)
	stopFly(true)
	stopWalkSpeed(true)
	stopInfJump(true)
	stopNoclip(true)
	stopAntiAfk(true)
	stopFpsBoost(true)
	pcall(function() GUI:Destroy() end)
end)

Player.CharacterAdded:Connect(function(char)
	cancelActiveTween()
	CachedTapButton = nil
	stopFly(true)
	SavedCanCollide = {}
	pcall(function()
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and hum.WalkSpeed > 0 then DefaultWalkSpeed = hum.WalkSpeed end
		if WalkSpeedEnabled then applyWalkSpeedToChar(char) end
	end)
	if AutoFishEnabled then
		task.delay(0.5, function()
			if AutoFishEnabled then ensureFishingRodEquipped() end
		end)
	end
	if AutoGoSpotEnabled and SavedFishingSpot then
		task.delay(0.6, function()
			if AutoGoSpotEnabled and SavedFishingSpot then
				teleportToCFrame(SavedFishingSpot, false)
			end
		end)
	end
end)

print("[ZENXHUB] Loaded (" .. tostring(#DefaultSummitWaypoints) .. " default CPs)!")
