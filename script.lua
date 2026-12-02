-- ZENXHUB

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")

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

local AutoSummitEnabled = false
local AutoSummitThread
local StepDelay = 1.5
local SavedWaypoints = {}

local RawSummitComponents = {
	{-10751.810546875,-381.1889953613281,-2363.719970703125,-1,0,0,0,1,0,0,0,-1},
	{-10026.8564453125,-383.39385986328127,-2353.100830078125,0.13892562687397004,1.3112108732116213e-8,-0.9903028011322022,-1.523758452748325e-9,1,1.3026742351485155e-8,0.9903028011322022,-3.0076610646467829e-10,0.13892562687397004},
	{-9308.2265625,-248.2129669189453,-2449.400634765625,0.999998152256012,0.00011035411444026977,-0.0019233813509345055,0.000007988138349901419,0.9981120228767395,0.06141989678144455,0.0019265280570834876,-0.06141979992389679,0.9981101751327515},
	{-8968.0859375,-248.18212890625,-2717.676025390625,0.16620691120624543,0.045184895396232608,-0.985055148601532,-0.0000027932783268624918,0.9989496469497681,0.045821771025657657,0.986090898513794,-0.007613143417984247,0.16603244841098786},
	{-9122.2216796875,-148.67897033691407,-3096.388427734375,0.9991152286529541,0.002827280666679144,-0.04196104034781456,-0.00001983197216759436,0.997769296169281,0.06675619632005692,0.04205617681145668,-0.06669630110263825,0.9968866109848023},
	{-9130.3515625,-57.34694290161133,-3911.577880859375,0.9965543746948242,-0.005916863214224577,0.0827309712767601,-0.000022435118808061817,0.9974330067634583,0.07160598039627075,-0.08294227719306946,-0.07136110961437226,0.9939960837364197},
	{-9115.412109375,-11.606184959411621,-4462.564453125,0.9953189492225647,-0.0036074016243219377,0.09657706320285797,-0.000009591884918336291,0.9992994070053101,0.03742525726556778,-0.09664441645145416,-0.03725099191069603,0.9946216344833374},
	{-8772.7021484375,36.98530578613281,-4878.1787109375,0.1347116082906723,0.03802277892827988,-0.990155041217804,-0.0000017616787317820127,0.9992635250091553,0.03837231174111366,0.9908848404884338,-0.005167451687157154,0.13461247086524964},
	{-8036.34521484375,123.4423828125,-4893.65380859375,0.049294035881757739,0.02987944521009922,-0.9983372688293457,-0.0000015029610267447425,0.9995524287223816,0.029915740713477136,0.9987843036651611,-0.0014731670962646604,0.04927201569080353},
	{-7434.05322265625,235.7564697265625,-4893.31982421875,0.109367236495018,0.06194544956088066,-0.9920693635940552,0.0000023041693566483447,0.9980562329292297,0.06231952831149101,0.9940013885498047,-0.006818000227212906,0.10915450751781464},
	{-6641.7822265625,403.8472900390625,-4878.052734375,0.18209542334079743,0.09567467868328095,-0.9786151647567749,-0.00000432341403211467,0.9952550530433655,0.09730067849159241,0.9832808375358582,-0.017713777720928193,0.1812317967414856},
	{-6317.65771484375,302.5039978027344,-5385.2177734375,0.9993636608123779,0.0020858391653746368,-0.035607773810625079,-0.00000832961541163968,0.9983023405075073,0.0582449696958065,0.035668812692165378,-0.05820760875940323,0.9976670742034912},
	{-6204.30322265625,311.5136413574219,-5656.8701171875,0.9934560060501099,0.009493828751146794,-0.11382008343935013,0.000008522506504959893,0.996533215045929,0.08319605886936188,0.11421533674001694,-0.08265259861946106,0.9900118112564087},
	{-6197.68359375,438.58203125,-6325.22509765625,0.9993659257888794,-0.00175121717620641,0.035561829805374148,-0.000008112888281175401,0.9987784624099731,0.04941213130950928,-0.035604920238256457,-0.04938109219074249,0.9981451630592346},
	{-6125.71484375,526.0111083984375,-6734.1708984375,0.14459668099880219,0.044209711253643039,-0.988502562046051,0.000006594535534532042,0.9990013241767883,0.04468022286891937,0.9894906878471375,-0.006467130966484547,0.14445199072360993},
	{-5393.33642578125,624.3870849609375,-6665.1875,0.018579894676804544,0.047845881432294849,-0.998681902885437,0.000006506085810542572,0.9988543391227722,0.047854263335466388,0.9998273849487305,-0.0008956246892921627,0.01855829730629921},
	{-4750.18408203125,884.9237670898438,-6740.998046875,0.9999522566795349,0.0006958511658012867,-0.009744152426719666,-0.0000010577139164524852,0.997467577457428,0.07112278789281845,0.00976896658539772,-0.07111938297748566,0.9974199533462524},
	{-4713.2490234375,909.9970092773438,-7437.17431640625,0.9975919127464294,-0.00270255608484149,0.06930453330278397,0.0000026709080884756988,0.9992420673370361,0.03892736881971359,-0.06935720890760422,-0.03883344307541847,0.9968357682228088},
	{-4669.8896484375,868.1318359375,-8635.08984375,0.9870198965072632,3.729690445375411e-10,0.16059818863868714,-8.696700998234164e-11,1,-1.7878836189311187e-9,-0.16059818863868714,1.7507099103752922e-9,0.9870198965072632},
	{-4704.15087890625,965.7195434570313,-8744.7509765625,0.9763426184654236,-0.01229326706379652,0.2158794403076172,-0.000006069984465284506,0.9983810186386108,0.056880317628383639,-0.2162291705608368,-0.05553598701953888,0.9747618436813355},
	{-4708.44921875,1056.473388671875,-8888.83984375,0.9911429286003113,-0.007484413683414459,0.13258832693099976,-0.000001093112473427027,0.9984101057052612,0.0563669353723526,-0.1327994018793106,-0.05586783215403557,0.9895671010017395},
	{-4695.48876953125,1156.395751953125,-9341.705078125,0.9996252059936523,0.0010619492968544365,-0.027356164529919626,-0.000005844249699293869,0.9992556571960449,0.03857692703604698,0.027376769110560418,-0.03856230899691582,0.9988811016082764},
	{-4901.8583984375,1227.758056640625,-9599.3447265625,0.05271616578102112,-0.05849171057343483,0.9968950152397156,0.000006316471626632847,0.9982831478118897,0.05857282131910324,-0.9986095428466797,-0.003081437898799777,0.052626028656959537},
	{-5071.591796875,1219.81884765625,-9601.1123046875,0.01374118309468031,-0.05263602361083031,0.998519241809845,-0.000017811045836424456,0.9986134767532349,0.052641239017248157,-0.9999055862426758,-0.000741137599106878,0.013721193186938763},
	{-5893.96240234375,1211.05078125,-9716.4287109375,-0.10553610324859619,-0.07439769804477692,0.9916285276412964,0.000011946506674576085,0.9971972703933716,0.07481677085161209,-0.9944154620170593,0.007907717488706112,-0.10523942857980728},
	{-6365.00634765625,1280.745361328125,-9694.939453125,-0.07814424484968186,-0.021239828318357469,0.996715784072876,0.0000010219314390269574,0.9997730255126953,0.021305058151483537,-0.9969420433044434,0.0016658862587064505,-0.07812649011611939},
}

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

-- PENYIMPANAN PERMANEN CP (EXECUTOR FILE)
local CpFileName = "ZENXHUB_CP_" .. tostring(game.PlaceId) .. ".json"

local function canUseFileApi()
	return type(isfile) == "function" and type(readfile) == "function" and type(writefile) == "function"
end

local function saveWaypointsToFile()
	if not canUseFileApi() then return false end
	local serialized = {}
	for _, cf in ipairs(SavedWaypoints) do
		table.insert(serialized, { cf:GetComponents() })
	end
	local ok = pcall(function()
		writefile(CpFileName, HttpService:JSONEncode(serialized))
	end)
	return ok
end

local function loadWaypointsFromFile()
	if not canUseFileApi() then return 0 end
	local exists = false
	pcall(function()
		exists = isfile(CpFileName)
	end)
	if not exists then return 0 end

	local loaded = {}
	local ok = pcall(function()
		local raw = readfile(CpFileName)
		if type(raw) == "string" and #raw > 0 then
			local decoded = HttpService:JSONDecode(raw)
			if type(decoded) == "table" then
				for _, comps in ipairs(decoded) do
					if type(comps) == "table" and #comps == 12 then
						table.insert(loaded, CFrame.new(unpack(comps)))
					end
				end
			end
		end
	end)

	if ok and #loaded > 0 then
		SavedWaypoints = loaded
	end
	return #SavedWaypoints
end

local function clearWaypointsFile()
	if not canUseFileApi() then return end
	pcall(function()
		if isfile(CpFileName) then
			if type(delfile) == "function" then
				delfile(CpFileName)
			else
				writefile(CpFileName, "[]")
			end
		end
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
ScrollHolder.CanvasSize = UDim2.fromOffset(0, 560)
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

local function makeButton(order, text, textSize)
	local b = Instance.new("TextButton")
	b.LayoutOrder = order
	b.Size = UDim2.new(1, -8, 0, 32)
	b.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
	b.Text = text
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = textSize or 13
	b.Parent = ScrollHolder
	corner(b, 7)
	return b
end

local function makeBox(order, text, placeholder)
	local box = Instance.new("TextBox")
	box.LayoutOrder = order
	box.Size = UDim2.new(1, -8, 0, 32)
	box.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
	box.Text = text
	box.PlaceholderText = placeholder
	box.TextColor3 = Color3.new(1, 1, 1)
	box.Font = Enum.Font.GothamBold
	box.TextSize = 13
	box.Parent = ScrollHolder
	corner(box, 7)
	return box
end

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

local AutoSummitButton = makeButton(2, "AUTO CP -> SUMMIT : OFF", 12)
local DelayBox = makeBox(3, "1.5", "Jeda CP (detik)")
local SaveCpButton = makeButton(4, "SAVE CP POS (0)", 12)
local ClearCpButton = makeButton(5, "CLEAR SAVED CP", 12)
local FlyButton = makeButton(6, "FLY : OFF", 13)
local SpeedBox = makeBox(7, "50", "Fly Speed")
local WalkSpeedButton = makeButton(8, "WALK SPEED : OFF", 13)
local WalkSpeedBox = makeBox(9, "16", "Walk Speed")
local InfJumpButton = makeButton(10, "INF JUMP : OFF", 13)
local NoclipButton = makeButton(11, "NOCLIP : OFF", 13)
local AntiAfkButton = makeButton(12, "ANTI AFK : OFF", 13)
local FpsButton = makeButton(13, "FPS BOOST : OFF", 13)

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

-- AUTO CP -> SUMMIT SYSTEM
local function getPartCFrame(obj)
	if not obj or not obj.Parent then return nil end
	if obj:IsA("BasePart") then
		return obj.CFrame + Vector3.new(0, (obj.Size.Y * 0.5) + 3.5, 0)
	elseif obj:IsA("Model") then
		local primary = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
		if primary then
			return primary.CFrame + Vector3.new(0, (primary.Size.Y * 0.5) + 3.5, 0)
		end
	end
	return nil
end

local function extractOrderNumber(nameStr)
	local num = tonumber(string.match(nameStr, "%d+"))
	return num or math.huge
end

local function collectMountainTargets()
	if #SavedWaypoints > 0 then
		return SavedWaypoints
	end

	local cpList = {}
	local summitList = {}

	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart") or obj:IsA("Model") then
			local lower = string.lower(obj.Name)
			local cf = getPartCFrame(obj)
			if cf then
				if string.find(lower, "summit") or string.find(lower, "peak") or string.find(lower, "puncak") then
					table.insert(summitList, { cf = cf, order = extractOrderNumber(obj.Name), y = cf.Position.Y })
				elseif string.find(lower, "checkpoint") or string.match(lower, "^cp[%s_%-%d]*") or string.find(lower, "stage") then
					table.insert(cpList, { cf = cf, order = extractOrderNumber(obj.Name), y = cf.Position.Y })
				end
			end
		end
	end

	table.sort(cpList, function(a, b)
		if a.order ~= b.order then return a.order < b.order end
		return a.y < b.y
	end)
	table.sort(summitList, function(a, b) return a.y < b.y end)

	local targets = {}
	for _, item in ipairs(cpList) do table.insert(targets, item.cf) end
	for _, item in ipairs(summitList) do table.insert(targets, item.cf) end

	if #targets > 0 then
		return targets
	end

	return DefaultSummitWaypoints
end

local function teleportToCFrame(targetCf)
	local char = Player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not hum then return false end

	pcall(function()
		hum.Sit = false
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		root.CFrame = targetCf
	end)
	return true
end

local function updateSaveCpLabel()
	SaveCpButton.Text = "SAVE CP POS (" .. tostring(#SavedWaypoints) .. ")"
end

local function stopAutoSummit(silent)
	local wasEnabled = AutoSummitEnabled
	AutoSummitEnabled = false
	AutoSummitThread = nil
	AutoSummitButton.Text = "AUTO CP -> SUMMIT : OFF"
	if wasEnabled and not silent then
		notify("ZENXHUB : AUTO CP OFF", Color3.fromRGB(220, 80, 100))
	end
end

local function startAutoSummit()
	stopAutoSummit(true)
	local targets = collectMountainTargets()
	if #targets == 0 then
		notify("ZENXHUB : CP TIDAK DITEMUKAN", Color3.fromRGB(220, 80, 100))
		return
	end

	AutoSummitEnabled = true
	AutoSummitButton.Text = "AUTO CP -> SUMMIT : ON"
	notify("ZENXHUB : AUTO CP ON (" .. tostring(#targets) .. ")", Color3.fromRGB(120, 220, 140))

	local currentThread = coroutine.running()
	AutoSummitThread = currentThread

	task.spawn(function()
		for i, cf in ipairs(targets) do
			if not (AutoSummitEnabled and AutoSummitThread == currentThread) then break end
			teleportToCFrame(cf)
			AutoSummitButton.Text = "CP " .. tostring(i) .. "/" .. tostring(#targets) .. " (STOP)"
			task.wait(StepDelay)
		end
		if AutoSummitEnabled and AutoSummitThread == currentThread then
			notify("ZENXHUB : SUMMIT SELESAI", Color3.fromRGB(120, 220, 140))
			stopAutoSummit(true)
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

SaveCpButton.Activated:Connect(function()
	local char = Player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root then
		table.insert(SavedWaypoints, root.CFrame + Vector3.new(0, 2, 0))
		updateSaveCpLabel()
		if saveWaypointsToFile() then
			notify("ZENXHUB : CP #" .. tostring(#SavedWaypoints) .. " TERSIMPAN PERMANEN", Color3.fromRGB(120, 220, 140))
		else
			notify("ZENXHUB : CP #" .. tostring(#SavedWaypoints) .. " TERSIMPAN (SESI)", Color3.fromRGB(250, 200, 90))
		end
	end
end)

ClearCpButton.Activated:Connect(function()
	SavedWaypoints = {}
	clearWaypointsFile()
	updateSaveCpLabel()
	notify("ZENXHUB : SAVED CP DIHAPUS", Color3.fromRGB(220, 80, 100))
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

local function startAntiAfk()
	stopAntiAfk(true)
	AntiAfkEnabled = true
	AntiAfkButton.Text = "ANTI AFK : ON"
	notify("ZENXHUB : ANTI AFK ON", Color3.fromRGB(120, 220, 140))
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
	if AntiAfkEnabled then stopAntiAfk(false) else startAntiAfk() end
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

MinimizeButton.Activated:Connect(function() Main.Visible = false end)
Logo.Activated:Connect(function() Main.Visible = not Main.Visible end)

CloseButton.Activated:Connect(function()
	if FpsConn then pcall(function() FpsConn:Disconnect() end) FpsConn = nil end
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
	stopFly(true)
	SavedCanCollide = {}
	pcall(function()
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and hum.WalkSpeed > 0 then DefaultWalkSpeed = hum.WalkSpeed end
		if WalkSpeedEnabled then applyWalkSpeedToChar(char) end
	end)
end)

local loadedCount = loadWaypointsFromFile()
updateSaveCpLabel()
if loadedCount > 0 then
	task.defer(function()
		notify("ZENXHUB : " .. tostring(loadedCount) .. " CP TERMUAT", Color3.fromRGB(120, 220, 140))
	end)
end

print("[ZENXHUB] Loaded (" .. tostring(#DefaultSummitWaypoints) .. " default CPs)!")
