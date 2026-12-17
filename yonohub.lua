local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")
local CoreGui = game:GetService("CoreGui")

local YonohubGui = {}
YonohubGui.__index = YonohubGui

local DefaultTheme = {
	PanelBg = Color3.fromRGB(18, 20, 26),
	HeaderBg = Color3.fromRGB(25, 28, 36),
	RowBg = Color3.fromRGB(27, 31, 40),
	Shadow = Color3.fromRGB(12, 13, 17),
	Stroke = Color3.fromRGB(76, 88, 114),
	TextMain = Color3.fromRGB(240, 244, 250),
	TextMuted = Color3.fromRGB(150, 160, 178),
	OffBg = Color3.fromRGB(36, 40, 52),
	OffStroke = Color3.fromRGB(98, 110, 138),
	Accent = Color3.fromRGB(88, 138, 255),
}

local ColorThemes = {
	Default = {
		Accent = Color3.fromRGB(88, 138, 255),
		PanelBg = Color3.fromRGB(18, 20, 26),
		HeaderBg = Color3.fromRGB(25, 28, 36),
		RowBg = Color3.fromRGB(27, 31, 40),
		Stroke = Color3.fromRGB(76, 88, 114),
	},
	Aurora = {
		Accent = Color3.fromRGB(16, 185, 129),
		PanelBg = Color3.fromRGB(16, 24, 28),
		HeaderBg = Color3.fromRGB(21, 32, 37),
		RowBg = Color3.fromRGB(24, 37, 43),
		Stroke = Color3.fromRGB(68, 108, 124),
	},
	Senja = {
		Accent = Color3.fromRGB(249, 115, 22),
		PanelBg = Color3.fromRGB(28, 19, 24),
		HeaderBg = Color3.fromRGB(36, 24, 30),
		RowBg = Color3.fromRGB(42, 28, 35),
		Stroke = Color3.fromRGB(124, 78, 96),
	},
	Lautan = {
		Accent = Color3.fromRGB(34, 211, 238),
		PanelBg = Color3.fromRGB(15, 23, 36),
		HeaderBg = Color3.fromRGB(20, 31, 48),
		RowBg = Color3.fromRGB(24, 37, 56),
		Stroke = Color3.fromRGB(70, 104, 148),
	},
	Neon = {
		Accent = Color3.fromRGB(170, 100, 255),
		PanelBg = Color3.fromRGB(22, 18, 32),
		HeaderBg = Color3.fromRGB(29, 24, 42),
		RowBg = Color3.fromRGB(34, 28, 49),
		Stroke = Color3.fromRGB(104, 86, 148),
	},
}

local ThemeOrder = { "Default", "Aurora", "Senja", "Lautan", "Neon" }

local function safeCall(fn, ...)
	if type(fn) ~= "function" then return end
	local ok, err = pcall(fn, ...)
	if not ok then
		warn("[YonohubGui Callback Error]:", tostring(err))
	end
end

local function addCorner(inst, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = inst
	return c
end

local function addStroke(inst, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness or 1.2
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

local function tween(inst, props, duration, style, dir)
	local t = TweenService:Create(
		inst,
		TweenInfo.new(
			duration or 0.18,
			style or Enum.EasingStyle.Quad,
			dir or Enum.EasingDirection.Out
		),
		props
	)
	t:Play()
	return t
end

local function lightenColor(color, amount)
	return Color3.new(
		math.clamp(color.R + (1 - color.R) * amount, 0, 1),
		math.clamp(color.G + (1 - color.G) * amount, 0, 1),
		math.clamp(color.B + (1 - color.B) * amount, 0, 1)
	)
end

local function attachButtonBounce(btn, opts)
	if not btn or not btn:IsA("GuiButton") then return end
	opts = opts or {}
	local mult = opts.ScaleMultiplier or 0.85
	local downColor = opts.DownColor or Color3.fromRGB(42, 46, 62)
	local getReleaseColor = opts.GetReleaseColor or function() return btn.BackgroundColor3 end

	local origSize = btn.Size
	local pressedSize = UDim2.new(
		origSize.X.Scale * mult,
		origSize.X.Offset * mult,
		origSize.Y.Scale * mult,
		origSize.Y.Offset * mult
	)

	local isPressed = false

	btn.MouseButton1Down:Connect(function()
		if not btn.Parent then return end
		isPressed = true
		TweenService:Create(
			btn,
			TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{
				Size = pressedSize,
				BackgroundColor3 = downColor,
			}
		):Play()
	end)

	local function releaseBounce()
		if not isPressed then return end
		isPressed = false
		if not btn.Parent then return end
		local targetColor = getReleaseColor() or Color3.fromRGB(28, 30, 40)
		TweenService:Create(
			btn,
			TweenInfo.new(0.35, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out),
			{
				Size = origSize,
				BackgroundColor3 = targetColor,
			}
		):Play()
	end

	btn.MouseButton1Up:Connect(releaseBounce)
	btn.MouseLeave:Connect(releaseBounce)
end

local function bounceButton(btn, downScale)
	if not btn or not btn.Parent then return end
	local scaleInst = btn:FindFirstChildOfClass("UIScale")
	if not scaleInst then
		scaleInst = Instance.new("UIScale")
		scaleInst.Scale = 1
		scaleInst.Parent = btn
	end
	scaleInst.Scale = downScale or 0.85
	tween(scaleInst, { Scale = 1 }, 0.35, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out)
end

local function formatDuration(sec)
	local s = math.max(0, math.floor(sec))
	local m = math.floor(s / 60)
	local r = s % 60
	return ("%02d:%02d"):format(m, r)
end

local function getPingMs()
	local ok, pingVal = pcall(function()
		local netItem = Stats and Stats.Network and Stats.Network.ServerStatsItem and Stats.Network.ServerStatsItem["Data Ping"]
		if netItem and type(netItem.GetValue) == "function" then
			return netItem:GetValue()
		end
		return nil
	end)
	if ok and type(pingVal) == "number" and pingVal > 0 then
		return math.floor(pingVal + 0.5)
	end
	return nil
end

local function getEnvTable()
	if type(getgenv) == "function" then
		local ok, env = pcall(getgenv)
		if ok and type(env) == "table" then
			return env
		end
	end
	return _G
end

local function resolveGuiParent(playerGui)
	if type(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and typeof(hui) == "Instance" then
			return hui
		end
	end
	if CoreGui then
		local ok = pcall(function()
			local _ = CoreGui.Name
		end)
		if ok then
			return CoreGui
		end
	end
	return playerGui
end

local function applyGuiProtection(screenGui)
	if syn and type(syn.protect_gui) == "function" then
		pcall(syn.protect_gui, screenGui)
	elseif type(protect_gui) == "function" then
		pcall(protect_gui, screenGui)
	end
end

local function cleanupExistingGuis(guiName, playerGui)
	local targets = { playerGui }
	if CoreGui then
		table.insert(targets, CoreGui)
	end
	if type(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and typeof(hui) == "Instance" and not table.find(targets, hui) then
			table.insert(targets, hui)
		end
	end

	for _, parentObj in ipairs(targets) do
		local ok, found = pcall(function()
			return parentObj:FindFirstChild(guiName)
		end)
		if ok and found then
			pcall(function()
				found:Destroy()
			end)
		end
	end
end

local function loadSavedSettings(saveKey)
	local filePath = "YonohubGui_" .. tostring(saveKey) .. ".json"
	if type(isfile) == "function" and type(readfile) == "function" then
		local okExists, exists = pcall(isfile, filePath)
		if okExists and exists then
			local okRead, raw = pcall(readfile, filePath)
			if okRead and type(raw) == "string" and raw ~= "" then
				local okDecode, decoded = pcall(function()
					return HttpService:JSONDecode(raw)
				end)
				if okDecode and type(decoded) == "table" then
					return decoded
				end
			end
		end
	end

	local env = getEnvTable()
	if env and type(env._YonohubGuiSaved) == "table" and type(env._YonohubGuiSaved[saveKey]) == "table" then
		return env._YonohubGuiSaved[saveKey]
	end
	return nil
end

local function persistSavedSettings(saveKey, data)
	local filePath = "YonohubGui_" .. tostring(saveKey) .. ".json"
	local okEncode, encoded = pcall(function()
		return HttpService:JSONEncode(data)
	end)
	if okEncode and type(writefile) == "function" then
		pcall(writefile, filePath, encoded)
	end

	local env = getEnvTable()
	if env then
		env._YonohubGuiSaved = env._YonohubGuiSaved or {}
		env._YonohubGuiSaved[saveKey] = data
	end
end

local function computeDevicePanelSize(vp, scaleVal, minW, maxW, minH, maxH)
	local s = (scaleVal and scaleVal > 0) and scaleVal or 1
	local usableW = (vp.X - 24) / s
	local usableH = (vp.Y - 36) / s

	local isSmallScreen = vp.X < 760 or vp.Y < 500
	local baseW = isSmallScreen and math.min(256, usableW * 0.78) or math.min(284, usableW * 0.42)
	local baseH = isSmallScreen and math.min(250, usableH * 0.72) or math.min(310, usableH * 0.65)

	local clampedMaxW = math.max(minW, math.min(maxW, usableW))
	local clampedMaxH = math.max(minH, math.min(maxH, usableH))

	local finalW = math.clamp(math.floor(baseW + 0.5), minW, clampedMaxW)
	local finalH = math.clamp(math.floor(baseH + 0.5), minH, clampedMaxH)
	return finalW, finalH
end

function YonohubGui.new(options)
	options = options or {}

	local player = options.Player or Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")
	local titleText = options.Title or "YONOHUB"
	local idleSubtitle = options.Subtitle or "Ready"
	local activeSubtitle = options.ActiveSubtitle or "Active"
	local initialState = options.InitialActive == true
	local onToggleCallback = options.OnToggle
	local showToast = options.ShowToast ~= false
	local showFloatingButton = options.ShowFloatingButton ~= false
	local showProfile = options.ShowProfile ~= false
	local showLiveStats = options.ShowLiveStats ~= false
	local footerText = options.FooterText or "Yonohub"
	local showFooter = options.ShowFooter ~= false
	local toggleKey = options.ToggleKey or Enum.KeyCode.RightShift
	local saveThemeEnabled = options.SaveTheme ~= false
	local savePositionEnabled = options.SavePosition ~= false
	local saveKey = options.SaveKey or tostring(game.PlaceId)
	local sideLightsEnabled = options.SideLights ~= false
	local centerOnStart = options.CenterOnStart ~= false
	local antiDuplicateMode = options.AntiDuplicate or "replace"

	local env = getEnvTable()
	env._YonohubGuiInstances = env._YonohubGuiInstances or {}

	if antiDuplicateMode == "skip" then
		local prevCtrl = env._YonohubGuiInstances[saveKey]
		if prevCtrl and prevCtrl.ScreenGui and prevCtrl.ScreenGui.Parent then
			prevCtrl:SetVisible(true)
			prevCtrl:Notify("YonohubGui sudah aktif")
			return prevCtrl
		end
	else
		local prevCtrl = env._YonohubGuiInstances[saveKey]
		if prevCtrl and type(prevCtrl.Destroy) == "function" then
			pcall(function()
				prevCtrl:Destroy()
			end)
		end
		env._YonohubGuiInstances[saveKey] = nil
		cleanupExistingGuis("YonohubGui", playerGui)
	end

	local savedData = saveThemeEnabled and loadSavedSettings(saveKey) or nil
	if savedData then
		if type(savedData.ShowToast) == "boolean" then
			showToast = savedData.ShowToast
		end
		if type(savedData.ShowFloatingButton) == "boolean" then
			showFloatingButton = savedData.ShowFloatingButton
		end
		if type(savedData.SideLights) == "boolean" then
			sideLightsEnabled = savedData.SideLights
		end
		if type(savedData.ShowLiveStats) == "boolean" then
			showLiveStats = savedData.ShowLiveStats
		end
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "YonohubGui"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	applyGuiProtection(gui)
	gui.Parent = resolveGuiParent(playerGui)

	local connections = {}
	local function track(conn)
		table.insert(connections, conn)
		return conn
	end

	local isDestroyed = false
	local startClock = os.clock()
	local minWidth = 220
	local maxWidth = 560
	local minExpandedHeight = options.MinHeight or 150
	local maxExpandedHeight = options.MaxHeight or 660

	local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	local initialScale = math.clamp(math.min(1, (viewport.Y - 60) / 260), 0.75, 1.05)
	local deviceW, deviceH = computeDevicePanelSize(viewport, initialScale, minWidth, maxWidth, minExpandedHeight, maxExpandedHeight)

	local panelWidth = options.Width and math.clamp(options.Width, minWidth, maxWidth) or deviceW
	local headerHeight = 42
	local liveBarHeight = 20
	local footerHeight = showFooter and 18 or 0
	local contentPadTop = 8
	local contentPadBottom = 8
	local profileHeight = showProfile and 46 or 0
	local baseMinHeight = headerHeight

	local function getLiveBarSpace()
		return showLiveStats and (liveBarHeight + 5) or 0
	end

	local function getFooterSpace()
		return showFooter and (footerHeight + 4) or 0
	end

	local currentExpandedHeight = options.Height and math.clamp(options.Height, minExpandedHeight, maxExpandedHeight) or deviceH
	local isMinimized = false
	local isSettingOpen = false

	local defaultPos = options.Position or (centerOnStart and UDim2.new(0.5, 0, 0.5, 0) or UDim2.fromOffset(14, math.max(14, math.floor((viewport.Y - currentExpandedHeight * initialScale) * 0.2))))
	if not centerOnStart and savePositionEnabled and savedData and type(savedData.PosXScale) == "number" and type(savedData.PosXOffset) == "number" and type(savedData.PosYScale) == "number" and type(savedData.PosYOffset) == "number" then
		defaultPos = UDim2.new(savedData.PosXScale, savedData.PosXOffset, savedData.PosYScale, savedData.PosYOffset)
	end

	local defaultFloatPos = options.FloatingPosition or UDim2.new(1, -54, 0.42, 0)
	if savePositionEnabled and savedData and type(savedData.FloatXScale) == "number" and type(savedData.FloatXOffset) == "number" and type(savedData.FloatYScale) == "number" and type(savedData.FloatYOffset) == "number" then
		defaultFloatPos = UDim2.new(savedData.FloatXScale, savedData.FloatXOffset, savedData.FloatYScale, savedData.FloatYOffset)
	end

	local root = Instance.new("Frame")
	root.Name = "RootPanel"
	root.AnchorPoint = centerOnStart and Vector2.new(0.5, 0.5) or Vector2.new(0, 0)
	root.Size = UDim2.fromOffset(panelWidth, currentExpandedHeight)
	root.Position = defaultPos
	root.BackgroundTransparency = 1
	root.Parent = gui

	local uiScale = Instance.new("UIScale")
	uiScale.Scale = initialScale
	uiScale.Parent = root

	local floatBtnRef = nil
	local frame = nil

	local function enforceDeviceBounds()
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local s = uiScale.Scale > 0 and uiScale.Scale or 1

		local maxFitW = math.max(140, (vp.X - 16) / s)
		local maxFitH = math.max(headerHeight + 20, (vp.Y - 16) / s)

		if panelWidth > maxFitW then
			panelWidth = math.floor(maxFitW)
		end
		if not isMinimized and currentExpandedHeight > maxFitH then
			currentExpandedHeight = math.floor(maxFitH)
		end

		local targetH = isMinimized and baseMinHeight or currentExpandedHeight
		root.Size = UDim2.fromOffset(panelWidth, targetH)
		if frame and not isMinimized then
			frame.Size = UDim2.fromScale(1, 1)
		end

		local w = root.Size.X.Offset * s
		local h = root.Size.Y.Offset * s
		local ax = root.AnchorPoint.X * w
		local ay = root.AnchorPoint.Y * h
		local absX = root.Position.X.Scale * vp.X + root.Position.X.Offset
		local absY = root.Position.Y.Scale * vp.Y + root.Position.Y.Offset
		local minX = 8 + ax
		local maxX = math.max(minX, vp.X - w - 8 + ax)
		local minY = 8 + ay
		local maxY = math.max(minY, vp.Y - h - 8 + ay)
		local clampedX = math.clamp(absX, minX, maxX)
		local clampedY = math.clamp(absY, minY, maxY)
		if math.abs(clampedX - absX) > 0.5 or math.abs(clampedY - absY) > 0.5 then
			root.Position = UDim2.fromOffset(clampedX, clampedY)
		end
	end

	local function clampRootToViewport()
		enforceDeviceBounds()
	end

	local function clampFloatToViewport()
		if not floatBtnRef then return end
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local w = floatBtnRef.AbsoluteSize.X > 0 and floatBtnRef.AbsoluteSize.X or 42
		local h = floatBtnRef.AbsoluteSize.Y > 0 and floatBtnRef.AbsoluteSize.Y or 42
		local absX = floatBtnRef.Position.X.Scale * vp.X + floatBtnRef.Position.X.Offset
		local absY = floatBtnRef.Position.Y.Scale * vp.Y + floatBtnRef.Position.Y.Offset
		local clampedX = math.clamp(absX, 6, math.max(6, vp.X - w - 6))
		local clampedY = math.clamp(absY, 6, math.max(6, vp.Y - h - 6))
		if math.abs(clampedX - absX) > 0.5 or math.abs(clampedY - absY) > 0.5 then
			floatBtnRef.Position = UDim2.fromOffset(clampedX, clampedY)
		end
	end

	local shadows = {}
	for i = 4, 1, -1 do
		local sh = Instance.new("Frame")
		sh.Name = "Shadow_" .. i
		sh.Size = UDim2.fromScale(1, 1)
		sh.Position = UDim2.fromOffset(i, i)
		sh.BackgroundColor3 = DefaultTheme.Shadow
		sh.BackgroundTransparency = 0.3 + (i - 1) * 0.16
		sh.BorderSizePixel = 0
		sh.ZIndex = 0
		sh.Parent = root
		addCorner(sh, 12)
		table.insert(shadows, sh)
	end

	frame = Instance.new("Frame")
	frame.Name = "MainPanel"
	frame.Size = UDim2.fromScale(1, 1)
	frame.Position = UDim2.new()
	frame.BackgroundColor3 = DefaultTheme.PanelBg
	frame.BorderSizePixel = 0
	frame.ClipsDescendants = true
	frame.ZIndex = 2
	frame.Parent = root
	addCorner(frame, 12)
	local panelStroke = addStroke(frame, DefaultTheme.Stroke, 1.4)

	local borderLightGrad = Instance.new("UIGradient")
	borderLightGrad.Name = "SideLightGradient"
	borderLightGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, DefaultTheme.Accent),
		ColorSequenceKeypoint.new(0.35, DefaultTheme.Stroke),
		ColorSequenceKeypoint.new(0.7, DefaultTheme.Accent),
		ColorSequenceKeypoint.new(1, DefaultTheme.Stroke),
	})
	borderLightGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.05),
		NumberSequenceKeypoint.new(0.35, 0.72),
		NumberSequenceKeypoint.new(0.7, 0.1),
		NumberSequenceKeypoint.new(1, 0.72),
	})
	borderLightGrad.Enabled = sideLightsEnabled
	borderLightGrad.Parent = panelStroke

	local leftSideLight = Instance.new("Frame")
	leftSideLight.Name = "LeftSideLight"
	leftSideLight.Size = UDim2.new(0, 3, 1, -24)
	leftSideLight.Position = UDim2.fromOffset(0, 12)
	leftSideLight.BackgroundColor3 = DefaultTheme.Accent
	leftSideLight.BackgroundTransparency = 0.2
	leftSideLight.BorderSizePixel = 0
	leftSideLight.Visible = sideLightsEnabled
	leftSideLight.ZIndex = 7
	leftSideLight.Parent = frame
	addCorner(leftSideLight, 2)

	local rightSideLight = Instance.new("Frame")
	rightSideLight.Name = "RightSideLight"
	rightSideLight.Size = UDim2.new(0, 3, 1, -24)
	rightSideLight.Position = UDim2.new(1, -3, 0, 12)
	rightSideLight.BackgroundColor3 = DefaultTheme.Accent
	rightSideLight.BackgroundTransparency = 0.65
	rightSideLight.BorderSizePixel = 0
	rightSideLight.Visible = sideLightsEnabled
	rightSideLight.ZIndex = 7
	rightSideLight.Parent = frame
	addCorner(rightSideLight, 2)

	-- === HEADER ===
	local headerBar = Instance.new("Frame")
	headerBar.Name = "Header"
	headerBar.Size = UDim2.new(1, 0, 0, headerHeight)
	headerBar.BackgroundColor3 = DefaultTheme.HeaderBg
	headerBar.BorderSizePixel = 0
	headerBar.Active = true
	headerBar.ZIndex = 4
	headerBar.Parent = frame
	addCorner(headerBar, 12)

	local headerFix = Instance.new("Frame")
	headerFix.Size = UDim2.new(1, 0, 0, 12)
	headerFix.Position = UDim2.new(0, 0, 1, -12)
	headerFix.BackgroundColor3 = DefaultTheme.HeaderBg
	headerFix.BorderSizePixel = 0
	headerFix.ZIndex = 4
	headerFix.Parent = headerBar

	local accentBar = Instance.new("Frame")
	accentBar.Size = UDim2.fromOffset(4, 18)
	accentBar.Position = UDim2.fromOffset(12, 12)
	accentBar.BackgroundColor3 = DefaultTheme.Accent
	accentBar.BorderSizePixel = 0
	accentBar.ZIndex = 5
	accentBar.Parent = headerBar
	addCorner(accentBar, 2)

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Size = UDim2.new(1, -154, 0, 18)
	titleLabel.Position = UDim2.fromOffset(24, 5)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = titleText
	titleLabel.TextColor3 = DefaultTheme.TextMain
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.TextSize = 13
	titleLabel.ZIndex = 5
	titleLabel.Parent = headerBar

	local statusLabel = Instance.new("TextLabel")
	statusLabel.Size = UDim2.new(1, -154, 0, 12)
	statusLabel.Position = UDim2.fromOffset(24, 24)
	statusLabel.BackgroundTransparency = 1
	statusLabel.Text = initialState and activeSubtitle or idleSubtitle
	statusLabel.TextColor3 = DefaultTheme.TextMuted
	statusLabel.TextXAlignment = Enum.TextXAlignment.Left
	statusLabel.Font = Enum.Font.Gotham
	statusLabel.TextSize = 10
	statusLabel.ZIndex = 5
	statusLabel.Parent = headerBar

	local liveBadge = Instance.new("Frame")
	liveBadge.Name = "LiveBadge"
	liveBadge.Size = UDim2.fromOffset(42, 18)
	liveBadge.Position = UDim2.new(1, -112, 0.5, -9)
	liveBadge.BackgroundColor3 = initialState and DefaultTheme.Accent or DefaultTheme.RowBg
	liveBadge.BorderSizePixel = 0
	liveBadge.ZIndex = 6
	liveBadge.Parent = headerBar
	addCorner(liveBadge, 6)
	local liveBadgeStroke = addStroke(liveBadge, initialState and lightenColor(DefaultTheme.Accent, 0.35) or DefaultTheme.Stroke, 1.2)

	local liveDot = Instance.new("Frame")
	liveDot.Size = UDim2.fromOffset(6, 6)
	liveDot.Position = UDim2.fromOffset(6, 6)
	liveDot.BackgroundColor3 = initialState and lightenColor(DefaultTheme.Accent, 0.65) or DefaultTheme.TextMuted
	liveDot.BorderSizePixel = 0
	liveDot.ZIndex = 7
	liveDot.Parent = liveBadge
	addCorner(liveDot, 3)

	local liveBadgeText = Instance.new("TextLabel")
	liveBadgeText.Size = UDim2.new(1, -15, 1, 0)
	liveBadgeText.Position = UDim2.fromOffset(14, 0)
	liveBadgeText.BackgroundTransparency = 1
	liveBadgeText.Text = initialState and "LIVE" or "IDLE"
	liveBadgeText.TextColor3 = DefaultTheme.TextMain
	liveBadgeText.TextXAlignment = Enum.TextXAlignment.Left
	liveBadgeText.Font = Enum.Font.GothamBold
	liveBadgeText.TextSize = 8
	liveBadgeText.ZIndex = 7
	liveBadgeText.Parent = liveBadge

	-- Tombol Setting di samping tombol Minimize
	local settingBtn = Instance.new("TextButton")
	settingBtn.Name = "SettingButton"
	settingBtn.Size = UDim2.fromOffset(26, 26)
	settingBtn.Position = UDim2.new(1, -64, 0.5, -13)
	settingBtn.BackgroundColor3 = DefaultTheme.RowBg
	settingBtn.Text = "⚙"
	settingBtn.TextColor3 = DefaultTheme.TextMain
	settingBtn.Font = Enum.Font.GothamBold
	settingBtn.TextSize = 14
	settingBtn.AutoButtonColor = false
	settingBtn.ZIndex = 6
	settingBtn.Parent = headerBar
	addCorner(settingBtn, 7)
	local settingBtnStroke = addStroke(settingBtn, lightenColor(DefaultTheme.Stroke, 0.2), 1.3)

	attachButtonBounce(settingBtn, {
		ScaleMultiplier = 0.85,
		DownColor = Color3.fromRGB(42, 46, 62),
		GetReleaseColor = function()
			return settingBtn.BackgroundColor3
		end,
	})

	settingBtn.MouseEnter:Connect(function()
		tween(settingBtnStroke, { Color = accentBar.BackgroundColor3 }, 0.14)
	end)
	settingBtn.MouseLeave:Connect(function()
		tween(settingBtnStroke, { Color = isSettingOpen and accentBar.BackgroundColor3 or lightenColor(DefaultTheme.Stroke, 0.2) }, 0.14)
	end)

	-- Tombol Minimize
	local minimizeBtn = Instance.new("TextButton")
	minimizeBtn.Name = "MinimizeButton"
	minimizeBtn.Size = UDim2.fromOffset(26, 26)
	minimizeBtn.Position = UDim2.new(1, -35, 0.5, -13)
	minimizeBtn.BackgroundColor3 = DefaultTheme.RowBg
	minimizeBtn.Text = "-"
	minimizeBtn.TextColor3 = DefaultTheme.TextMain
	minimizeBtn.Font = Enum.Font.GothamBold
	minimizeBtn.TextSize = 16
	minimizeBtn.AutoButtonColor = false
	minimizeBtn.ZIndex = 6
	minimizeBtn.Parent = headerBar
	addCorner(minimizeBtn, 7)
	local minimizeBtnStroke = addStroke(minimizeBtn, lightenColor(DefaultTheme.Stroke, 0.2), 1.3)

	attachButtonBounce(minimizeBtn, {
		ScaleMultiplier = 0.85,
		DownColor = Color3.fromRGB(42, 46, 62),
		GetReleaseColor = function()
			return minimizeBtn.BackgroundColor3
		end,
	})

	minimizeBtn.MouseEnter:Connect(function()
		tween(minimizeBtnStroke, { Color = accentBar.BackgroundColor3 }, 0.14)
	end)
	minimizeBtn.MouseLeave:Connect(function()
		tween(minimizeBtnStroke, { Color = lightenColor(DefaultTheme.Stroke, 0.2) }, 0.14)
	end)

	-- === CONTENT AREA (Siap diintegrasikan ke script baru) ===
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.Size = UDim2.new(1, 0, 1, -headerHeight)
	content.Position = UDim2.fromOffset(0, headerHeight)
	content.BackgroundTransparency = 1
	content.ClipsDescendants = true
	content.ZIndex = 3
	content.Parent = frame

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, contentPadTop)
	padding.PaddingBottom = UDim.new(0, contentPadBottom)
	padding.PaddingLeft = UDim.new(0, 10)
	padding.PaddingRight = UDim.new(0, 10)
	padding.Parent = content

	local liveStatsBar = Instance.new("Frame")
	liveStatsBar.Name = "LiveStatsBar"
	liveStatsBar.Size = UDim2.new(1, 0, 0, liveBarHeight)
	liveStatsBar.Position = UDim2.new()
	liveStatsBar.BackgroundColor3 = DefaultTheme.RowBg
	liveStatsBar.BorderSizePixel = 0
	liveStatsBar.Visible = showLiveStats
	liveStatsBar.ZIndex = 4
	liveStatsBar.Parent = content
	addCorner(liveStatsBar, 6)
	addStroke(liveStatsBar, DefaultTheme.Stroke, 1.2)

	local liveStatsLabel = Instance.new("TextLabel")
	liveStatsLabel.Size = UDim2.new(1, -14, 1, 0)
	liveStatsLabel.Position = UDim2.fromOffset(7, 0)
	liveStatsLabel.BackgroundTransparency = 1
	liveStatsLabel.Text = "FPS: 60 | Ping: --ms | 00:00"
	liveStatsLabel.TextColor3 = DefaultTheme.TextMuted
	liveStatsLabel.TextXAlignment = Enum.TextXAlignment.Left
	liveStatsLabel.TextTruncate = Enum.TextTruncate.AtEnd
	liveStatsLabel.Font = Enum.Font.GothamSemibold
	liveStatsLabel.TextSize = 9
	liveStatsLabel.ZIndex = 5
	liveStatsLabel.Parent = liveStatsBar

	local bodyTopOffset = getLiveBarSpace()
	local bodyBottomReserve = (showProfile and (profileHeight + 4) or 0) + getFooterSpace()
	local bodyOffsetBottom = bodyTopOffset + bodyBottomReserve

	local function applyPageStrokePadding(scrollFrame)
		local p = Instance.new("UIPadding")
		p.PaddingTop = UDim.new(0, 2)
		p.PaddingLeft = UDim.new(0, 2)
		p.PaddingRight = UDim.new(0, 4)
		p.PaddingBottom = UDim.new(0, 5)
		p.Parent = scrollFrame
	end

	-- Wadah kosong untuk script barumu nanti
	local scriptContainer = Instance.new("ScrollingFrame")
	scriptContainer.Name = "ScriptContainer"
	scriptContainer.Size = UDim2.new(1, 0, 1, -bodyOffsetBottom)
	scriptContainer.Position = UDim2.fromOffset(0, bodyTopOffset)
	scriptContainer.BackgroundTransparency = 1
	scriptContainer.BorderSizePixel = 0
	scriptContainer.ScrollBarThickness = 3
	scriptContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
	scriptContainer.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scriptContainer.ZIndex = 4
	scriptContainer.Parent = content
	applyPageStrokePadding(scriptContainer)

	-- === SELURUH ISI SETTING ===
	local settingPage = Instance.new("ScrollingFrame")
	settingPage.Name = "SettingPage"
	settingPage.Size = UDim2.new(1, 0, 1, -bodyOffsetBottom)
	settingPage.Position = UDim2.fromOffset(0, bodyTopOffset)
	settingPage.BackgroundTransparency = 1
	settingPage.BorderSizePixel = 0
	settingPage.ScrollBarThickness = 3
	settingPage.CanvasSize = UDim2.new(0, 0, 0, 0)
	settingPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
	settingPage.Visible = false
	settingPage.ZIndex = 12
	settingPage.Parent = content
	applyPageStrokePadding(settingPage)

	local currentThemeName = "Default"
	local currentAccentColor = DefaultTheme.Accent
	local currentStrokeColor = DefaultTheme.Stroke
	local currentHeaderBgColor = DefaultTheme.HeaderBg
	local currentTransparencyPercent = 0
	local rowStrokesList = {}

	local themeCard = Instance.new("Frame")
	themeCard.Name = "ThemeCard"
	themeCard.LayoutOrder = 1
	themeCard.Size = UDim2.new(1, -6, 0, 82)
	themeCard.Position = UDim2.fromOffset(0, 0)
	themeCard.BackgroundColor3 = DefaultTheme.RowBg
	themeCard.BorderSizePixel = 0
	themeCard.ZIndex = 13
	themeCard.Parent = settingPage
	addCorner(themeCard, 9)
	table.insert(rowStrokesList, addStroke(themeCard, lightenColor(DefaultTheme.Stroke, 0.2), 1.2))

	local themeTitle = Instance.new("TextLabel")
	themeTitle.Size = UDim2.new(1, -110, 0, 16)
	themeTitle.Position = UDim2.fromOffset(10, 6)
	themeTitle.BackgroundTransparency = 1
	themeTitle.Text = "Color Theme"
	themeTitle.TextColor3 = DefaultTheme.TextMain
	themeTitle.TextXAlignment = Enum.TextXAlignment.Left
	themeTitle.Font = Enum.Font.GothamBold
	themeTitle.TextSize = 12
	themeTitle.ZIndex = 14
	themeTitle.Parent = themeCard

	local activeThemeBadge = Instance.new("TextLabel")
	activeThemeBadge.Size = UDim2.new(1, -110, 0, 14)
	activeThemeBadge.Position = UDim2.fromOffset(10, 21)
	activeThemeBadge.BackgroundTransparency = 1
	activeThemeBadge.Text = "Active: Default"
	activeThemeBadge.TextColor3 = DefaultTheme.TextMuted
	activeThemeBadge.TextXAlignment = Enum.TextXAlignment.Left
	activeThemeBadge.Font = Enum.Font.Gotham
	activeThemeBadge.TextSize = 10
	activeThemeBadge.ZIndex = 14
	activeThemeBadge.Parent = themeCard

	local nextThemeBtn = Instance.new("TextButton")
	nextThemeBtn.Name = "NextThemeBtn"
	nextThemeBtn.Size = UDim2.fromOffset(86, 26)
	nextThemeBtn.Position = UDim2.new(1, -96, 0, 8)
	nextThemeBtn.BackgroundColor3 = DefaultTheme.Accent
	nextThemeBtn.Text = "Next Theme"
	nextThemeBtn.TextColor3 = DefaultTheme.TextMain
	nextThemeBtn.Font = Enum.Font.GothamBold
	nextThemeBtn.TextSize = 10
	nextThemeBtn.BorderSizePixel = 0
	nextThemeBtn.AutoButtonColor = false
	nextThemeBtn.ZIndex = 14
	nextThemeBtn.Parent = themeCard
	addCorner(nextThemeBtn, 6)
	local nextThemeBtnStroke = addStroke(nextThemeBtn, lightenColor(DefaultTheme.Accent, 0.35), 1.3)
	attachButtonBounce(nextThemeBtn, {
		ScaleMultiplier = 0.85,
		DownColor = Color3.fromRGB(42, 46, 62),
		GetReleaseColor = function()
			return currentAccentColor
		end,
	})

	local themeChips = Instance.new("Frame")
	themeChips.Name = "ThemeChips"
	themeChips.Size = UDim2.new(1, -16, 0, 38)
	themeChips.Position = UDim2.fromOffset(8, 40)
	themeChips.BackgroundTransparency = 1
	themeChips.ZIndex = 14
	themeChips.Parent = themeCard

	local chipGrid = Instance.new("UIGridLayout")
	chipGrid.CellSize = UDim2.new(0.333, -4, 0, 17)
	chipGrid.CellPadding = UDim2.fromOffset(6, 4)
	chipGrid.FillDirectionMaxCells = 3
	chipGrid.SortOrder = Enum.SortOrder.LayoutOrder
	chipGrid.Parent = themeChips

	local chipButtons = {}
	local chipStrokes = {}
	for idx, tName in ipairs(ThemeOrder) do
		local cBtn = Instance.new("TextButton")
		cBtn.Name = "Chip_" .. tName
		cBtn.LayoutOrder = idx
		cBtn.Text = tName
		cBtn.BackgroundColor3 = DefaultTheme.HeaderBg
		cBtn.TextColor3 = DefaultTheme.TextMain
		cBtn.Font = Enum.Font.GothamSemibold
		cBtn.TextSize = 10
		cBtn.BorderSizePixel = 0
		cBtn.AutoButtonColor = false
		cBtn.ZIndex = 15
		cBtn.Parent = themeChips
		addCorner(cBtn, 5)
		chipStrokes[tName] = addStroke(cBtn, lightenColor(DefaultTheme.Stroke, 0.25), 1.3)
		chipButtons[tName] = cBtn
		attachButtonBounce(cBtn, {
			ScaleMultiplier = 0.85,
			DownColor = Color3.fromRGB(42, 46, 62),
			GetReleaseColor = function()
				return cBtn.BackgroundColor3
			end,
		})
	end

	local opacityCard = Instance.new("Frame")
	opacityCard.Name = "OpacityCard"
	opacityCard.LayoutOrder = 2
	opacityCard.Size = UDim2.new(1, -6, 0, 38)
	opacityCard.Position = UDim2.fromOffset(0, 88)
	opacityCard.BackgroundColor3 = DefaultTheme.RowBg
	opacityCard.BorderSizePixel = 0
	opacityCard.ZIndex = 13
	opacityCard.Parent = settingPage
	addCorner(opacityCard, 8)
	table.insert(rowStrokesList, addStroke(opacityCard, lightenColor(DefaultTheme.Stroke, 0.2), 1.2))

	local opacityLabel = Instance.new("TextLabel")
	opacityLabel.Size = UDim2.new(1, -16, 0, 15)
	opacityLabel.Position = UDim2.fromOffset(8, 3)
	opacityLabel.BackgroundTransparency = 1
	opacityLabel.Text = "Transparency: 0%"
	opacityLabel.TextColor3 = DefaultTheme.TextMain
	opacityLabel.TextXAlignment = Enum.TextXAlignment.Left
	opacityLabel.Font = Enum.Font.Gotham
	opacityLabel.TextSize = 10
	opacityLabel.ZIndex = 14
	opacityLabel.Parent = opacityCard

	local opacityTrack = Instance.new("Frame")
	opacityTrack.Size = UDim2.new(1, -16, 0, 5)
	opacityTrack.Position = UDim2.fromOffset(8, 25)
	opacityTrack.BackgroundColor3 = DefaultTheme.Stroke
	opacityTrack.BorderSizePixel = 0
	opacityTrack.ZIndex = 14
	opacityTrack.Parent = opacityCard
	addCorner(opacityTrack, 3)

	local opacityFill = Instance.new("Frame")
	opacityFill.Size = UDim2.fromScale(0, 1)
	opacityFill.BackgroundColor3 = DefaultTheme.Accent
	opacityFill.BorderSizePixel = 0
	opacityFill.ZIndex = 15
	opacityFill.Parent = opacityTrack
	addCorner(opacityFill, 3)

	local miscCard = Instance.new("Frame")
	miscCard.Name = "MiscCard"
	miscCard.LayoutOrder = 3
	miscCard.Size = UDim2.new(1, -6, 0, 38)
	miscCard.Position = UDim2.fromOffset(0, 132)
	miscCard.BackgroundColor3 = DefaultTheme.RowBg
	miscCard.BorderSizePixel = 0
	miscCard.ZIndex = 13
	miscCard.Parent = settingPage
	addCorner(miscCard, 8)
	table.insert(rowStrokesList, addStroke(miscCard, lightenColor(DefaultTheme.Stroke, 0.2), 1.2))

	local function makeSettingActionBtn(parent, name, size, pos, text, bgColor, strokeColor)
		local b = Instance.new("TextButton")
		b.Name = name
		b.Size = size
		b.Position = pos
		b.BackgroundColor3 = bgColor
		b.Text = text
		b.TextColor3 = DefaultTheme.TextMain
		b.Font = Enum.Font.GothamBold
		b.TextSize = 10
		b.BorderSizePixel = 0
		b.AutoButtonColor = false
		b.ZIndex = 14
		b.Parent = parent
		addCorner(b, 6)
		local s = addStroke(b, strokeColor, 1.3)
		attachButtonBounce(b, {
			ScaleMultiplier = 0.85,
			DownColor = Color3.fromRGB(42, 46, 62),
			GetReleaseColor = function()
				return b.BackgroundColor3
			end,
		})
		return b, s
	end

	local toastToggleBtn, toastToggleStroke = makeSettingActionBtn(
		miscCard,
		"ToastToggleBtn",
		UDim2.new(0.5, -11, 0, 24),
		UDim2.fromOffset(8, 7),
		"Toast: " .. (showToast and "ON" or "OFF"),
		DefaultTheme.HeaderBg,
		lightenColor(DefaultTheme.Stroke, 0.25)
	)

	local floatToggleBtn, floatToggleStroke = makeSettingActionBtn(
		miscCard,
		"FloatToggleBtn",
		UDim2.new(0.5, -11, 0, 24),
		UDim2.new(0.5, 3, 0, 7),
		"Float Btn: " .. (showFloatingButton and "ON" or "OFF"),
		DefaultTheme.HeaderBg,
		lightenColor(DefaultTheme.Stroke, 0.25)
	)

	local extraSettingCard = Instance.new("Frame")
	extraSettingCard.Name = "ExtraSettingCard"
	extraSettingCard.LayoutOrder = 4
	extraSettingCard.Size = UDim2.new(1, -6, 0, 32)
	extraSettingCard.Position = UDim2.fromOffset(0, 176)
	extraSettingCard.BackgroundColor3 = DefaultTheme.RowBg
	extraSettingCard.BorderSizePixel = 0
	extraSettingCard.ZIndex = 13
	extraSettingCard.Parent = settingPage
	addCorner(extraSettingCard, 8)
	table.insert(rowStrokesList, addStroke(extraSettingCard, lightenColor(DefaultTheme.Stroke, 0.2), 1.2))

	local sideLightToggleBtn, sideLightToggleStroke = makeSettingActionBtn(
		extraSettingCard,
		"SideLightToggleBtn",
		UDim2.new(0.5, -11, 0, 22),
		UDim2.fromOffset(8, 5),
		"Side Light: " .. (sideLightsEnabled and "ON" or "OFF"),
		DefaultTheme.HeaderBg,
		lightenColor(DefaultTheme.Stroke, 0.25)
	)

	local resetSizeBtn, resetSizeStroke = makeSettingActionBtn(
		extraSettingCard,
		"ResetSizeBtn",
		UDim2.new(0.5, -11, 0, 22),
		UDim2.new(0.5, 3, 0, 5),
		"Reset Size",
		DefaultTheme.HeaderBg,
		lightenColor(DefaultTheme.Stroke, 0.25)
	)

	local statsSettingCard = Instance.new("Frame")
	statsSettingCard.Name = "StatsSettingCard"
	statsSettingCard.LayoutOrder = 5
	statsSettingCard.Size = UDim2.new(1, -6, 0, 32)
	statsSettingCard.Position = UDim2.fromOffset(0, 214)
	statsSettingCard.BackgroundColor3 = DefaultTheme.RowBg
	statsSettingCard.BorderSizePixel = 0
	statsSettingCard.ZIndex = 13
	statsSettingCard.Parent = settingPage
	addCorner(statsSettingCard, 8)
	table.insert(rowStrokesList, addStroke(statsSettingCard, lightenColor(DefaultTheme.Stroke, 0.2), 1.2))

	local liveStatsToggleBtn, liveStatsToggleStroke = makeSettingActionBtn(
		statsSettingCard,
		"LiveStatsToggleBtn",
		UDim2.new(0.5, -11, 0, 22),
		UDim2.fromOffset(8, 5),
		"Stats: " .. (showLiveStats and "ON" or "OFF"),
		DefaultTheme.HeaderBg,
		lightenColor(DefaultTheme.Stroke, 0.25)
	)

	local unloadUiBtn, unloadUiStroke = makeSettingActionBtn(
		statsSettingCard,
		"UnloadUiBtn",
		UDim2.new(0.5, -11, 0, 22),
		UDim2.new(0.5, 3, 0, 5),
		"Unload UI",
		DefaultTheme.OffBg,
		lightenColor(DefaultTheme.OffStroke, 0.25)
	)

	local resetAllCard = Instance.new("Frame")
	resetAllCard.Name = "ResetAllCard"
	resetAllCard.LayoutOrder = 6
	resetAllCard.Size = UDim2.new(1, -6, 0, 32)
	resetAllCard.Position = UDim2.fromOffset(0, 252)
	resetAllCard.BackgroundColor3 = DefaultTheme.RowBg
	resetAllCard.BorderSizePixel = 0
	resetAllCard.ZIndex = 13
	resetAllCard.Parent = settingPage
	addCorner(resetAllCard, 8)
	table.insert(rowStrokesList, addStroke(resetAllCard, lightenColor(DefaultTheme.Stroke, 0.2), 1.2))

	local resetAllBtn, resetAllStroke = makeSettingActionBtn(
		resetAllCard,
		"ResetAllBtn",
		UDim2.new(1, -16, 0, 22),
		UDim2.fromOffset(8, 5),
		"Reset Setting",
		DefaultTheme.Accent,
		lightenColor(DefaultTheme.Accent, 0.35)
	)

	local settingUtilityButtons = {
		toastToggleBtn,
		floatToggleBtn,
		sideLightToggleBtn,
		resetSizeBtn,
		liveStatsToggleBtn,
	}
	local settingUtilityStrokes = {
		toastToggleStroke,
		floatToggleStroke,
		sideLightToggleStroke,
		resetSizeStroke,
		liveStatsToggleStroke,
	}

	local profileCard, avatarImg, avatarStroke
	if showProfile then
		profileCard = Instance.new("Frame")
		profileCard.Name = "UserProfile"
		profileCard.Size = UDim2.new(1, 0, 0, 40)
		profileCard.Position = UDim2.new(0, 0, 1, -(40 + getFooterSpace()))
		profileCard.BackgroundColor3 = DefaultTheme.RowBg
		profileCard.BorderSizePixel = 0
		profileCard.ZIndex = 4
		profileCard.Parent = content
		addCorner(profileCard, 8)
		table.insert(rowStrokesList, addStroke(profileCard, lightenColor(DefaultTheme.Stroke, 0.2), 1.2))

		avatarImg = Instance.new("ImageLabel")
		avatarImg.Name = "AvatarImage"
		avatarImg.Size = UDim2.fromOffset(28, 28)
		avatarImg.Position = UDim2.fromOffset(6, 6)
		avatarImg.BackgroundColor3 = DefaultTheme.HeaderBg
		avatarImg.BorderSizePixel = 0
		avatarImg.Image = ("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"):format(player.UserId)
		avatarImg.ZIndex = 5
		avatarImg.Parent = profileCard
		addCorner(avatarImg, 14)
		avatarStroke = addStroke(avatarImg, DefaultTheme.Accent, 1.4)

		local dispName = Instance.new("TextLabel")
		dispName.Name = "DisplayNameLabel"
		dispName.Size = UDim2.new(1, -42, 0, 15)
		dispName.Position = UDim2.fromOffset(40, 5)
		dispName.BackgroundTransparency = 1
		dispName.Text = player.DisplayName
		dispName.TextColor3 = DefaultTheme.TextMain
		dispName.TextXAlignment = Enum.TextXAlignment.Left
		dispName.TextTruncate = Enum.TextTruncate.AtEnd
		dispName.Font = Enum.Font.GothamBold
		dispName.TextSize = 11
		dispName.ZIndex = 5
		dispName.Parent = profileCard

		local idLabel = Instance.new("TextLabel")
		idLabel.Name = "UserIdLabel"
		idLabel.Size = UDim2.new(1, -42, 0, 13)
		idLabel.Position = UDim2.fromOffset(40, 21)
		idLabel.BackgroundTransparency = 1
		idLabel.Text = ("ID: %d (@%s)"):format(player.UserId, player.Name)
		idLabel.TextColor3 = DefaultTheme.TextMuted
		idLabel.TextXAlignment = Enum.TextXAlignment.Left
		idLabel.TextTruncate = Enum.TextTruncate.AtEnd
		idLabel.Font = Enum.Font.Gotham
		idLabel.TextSize = 10
		idLabel.ZIndex = 5
		idLabel.Parent = profileCard
	end

	local footerFrame, footerLabel, rightFooterLabel
	if showFooter then
		footerFrame = Instance.new("Frame")
		footerFrame.Name = "FooterBar"
		footerFrame.Size = UDim2.new(1, 0, 0, footerHeight)
		footerFrame.Position = UDim2.new(0, 0, 1, -footerHeight)
		footerFrame.BackgroundTransparency = 1
		footerFrame.BorderSizePixel = 0
		footerFrame.ZIndex = 5
		footerFrame.Parent = content

		footerLabel = Instance.new("TextLabel")
		footerLabel.Name = "FooterWatermark"
		footerLabel.Size = UDim2.new(0.5, -4, 1, 0)
		footerLabel.Position = UDim2.fromOffset(0, 0)
		footerLabel.BackgroundTransparency = 1
		footerLabel.Text = footerText
		footerLabel.TextColor3 = DefaultTheme.TextMuted
		footerLabel.TextXAlignment = Enum.TextXAlignment.Left
		footerLabel.TextTruncate = Enum.TextTruncate.AtEnd
		footerLabel.Font = Enum.Font.GothamMedium
		footerLabel.TextSize = 9
		footerLabel.ZIndex = 6
		footerLabel.Parent = footerFrame

		rightFooterLabel = Instance.new("TextLabel")
		rightFooterLabel.Name = "FooterRightNote"
		rightFooterLabel.Size = UDim2.new(0.5, -4, 1, 0)
		rightFooterLabel.Position = UDim2.new(0.5, 4, 0, 0)
		rightFooterLabel.BackgroundTransparency = 1
		rightFooterLabel.Text = options.RightFooterText or "UI Ready"
		rightFooterLabel.TextColor3 = lightenColor(DefaultTheme.Accent, 0.35)
		rightFooterLabel.TextXAlignment = Enum.TextXAlignment.Right
		rightFooterLabel.TextTruncate = Enum.TextTruncate.AtEnd
		rightFooterLabel.Font = Enum.Font.GothamBold
		rightFooterLabel.TextSize = 9
		rightFooterLabel.ZIndex = 6
		rightFooterLabel.Parent = footerFrame
	end

	local minimizeToken = 0
	local hubActive = initialState
	local customStatus = nil

	local function refreshSideLightColors()
		borderLightGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, currentAccentColor),
			ColorSequenceKeypoint.new(0.35, currentStrokeColor),
			ColorSequenceKeypoint.new(0.7, currentAccentColor),
			ColorSequenceKeypoint.new(1, currentStrokeColor),
		})
		leftSideLight.BackgroundColor3 = currentAccentColor
		rightSideLight.BackgroundColor3 = currentAccentColor
		if rightFooterLabel then
			rightFooterLabel.TextColor3 = lightenColor(currentAccentColor, 0.35)
		end
	end

	local function applySideLightsVisibility()
		borderLightGrad.Enabled = sideLightsEnabled or isMinimized
		panelStroke.Enabled = true
		leftSideLight.Visible = sideLightsEnabled and (not isMinimized)
		rightSideLight.Visible = sideLightsEnabled and (not isMinimized)
		sideLightToggleBtn.Text = "Side Light: " .. (sideLightsEnabled and "ON" or "OFF")
	end

	local function refreshMinimizedSubtext()
		if not isMinimized then return end
		local baseSub = customStatus or (hubActive and activeSubtitle or idleSubtitle)
		statusLabel.Text = ("%s • %s"):format(baseSub, formatDuration(os.clock() - startClock))
	end

	local function refreshSettingDrawer()
		settingPage.Visible = isSettingOpen and (not isMinimized)
		scriptContainer.Visible = not isSettingOpen
		settingBtn.BackgroundColor3 = isSettingOpen and currentAccentColor or (currentHeaderBgColor or DefaultTheme.RowBg)
		settingBtnStroke.Color = isSettingOpen and lightenColor(currentAccentColor, 0.35) or lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.2)
	end

	local function applyMinimizeState(instant)
		minimizeToken += 1
		local myToken = minimizeToken
		minimizeBtn.Text = isMinimized and "+" or "-"

		local targetScale = initialScale
		uiScale.Scale = targetScale * 0.85

		if isMinimized then
			content.Visible = false
			headerFix.Visible = false
			for _, sh in ipairs(shadows) do
				sh.Visible = false
			end
			applySideLightsVisibility()
			refreshMinimizedSubtext()

			root.Size = UDim2.fromOffset(panelWidth, baseMinHeight)
			frame.Size = UDim2.fromOffset(panelWidth, baseMinHeight)
			clampRootToViewport()

			if instant then
				uiScale.Scale = targetScale
			else
				local t = TweenService:Create(
					uiScale,
					TweenInfo.new(0.35, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out),
					{ Scale = targetScale }
				)
				t:Play()
				t.Completed:Connect(function()
					if minimizeToken == myToken and isMinimized then
						clampRootToViewport()
					end
				end)
			end
		else
			statusLabel.Text = customStatus or (hubActive and activeSubtitle or idleSubtitle)
			frame.Size = UDim2.fromScale(1, 1)
			root.Size = UDim2.fromOffset(panelWidth, currentExpandedHeight)
			content.Visible = true
			headerFix.Visible = true
			refreshSettingDrawer()
			for _, sh in ipairs(shadows) do
				sh.Visible = true
			end
			applySideLightsVisibility()
			clampRootToViewport()

			if instant then
				uiScale.Scale = targetScale
			else
				local t = TweenService:Create(
					uiScale,
					TweenInfo.new(0.35, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out),
					{ Scale = targetScale }
				)
				t:Play()
				t.Completed:Connect(function()
					if minimizeToken == myToken and not isMinimized then
						clampRootToViewport()
					end
				end)
			end
		end
	end

	local function applyLiveStatsVisibility()
		liveStatsBar.Visible = showLiveStats
		liveStatsToggleBtn.Text = "Stats: " .. (showLiveStats and "ON" or "OFF")
		local topOff = getLiveBarSpace()
		local botOff = topOff + bodyBottomReserve
		scriptContainer.Position = UDim2.fromOffset(0, topOff)
		scriptContainer.Size = UDim2.new(1, 0, 1, -botOff)
		settingPage.Position = UDim2.fromOffset(0, topOff)
		settingPage.Size = UDim2.new(1, 0, 1, -botOff)
	end

	settingBtn.MouseButton1Click:Connect(function()
		if isMinimized then
			isMinimized = false
			isSettingOpen = true
			applyMinimizeState(false)
		else
			isSettingOpen = not isSettingOpen
			refreshSettingDrawer()
		end
	end)

	minimizeBtn.MouseButton1Click:Connect(function()
		isMinimized = not isMinimized
		applyMinimizeState(false)
	end)

	local activeToast = nil
	local function notify(msg)
		if isDestroyed or not showToast or not gui.Parent then return end
		if activeToast and activeToast.Parent then
			activeToast:Destroy()
		end
		local toast = Instance.new("Frame")
		toast.Name = "Toast"
		toast.Size = UDim2.fromOffset(220, 38)
		toast.Position = UDim2.new(1, 20, 1, -56)
		toast.BackgroundColor3 = frame.BackgroundColor3
		toast.BorderSizePixel = 0
		toast.Parent = gui
		activeToast = toast
		addCorner(toast, 8)
		addStroke(toast, accentBar.BackgroundColor3, 1.3)

		local tLabel = Instance.new("TextLabel")
		tLabel.Size = UDim2.new(1, -18, 1, 0)
		tLabel.Position = UDim2.fromOffset(10, 0)
		tLabel.BackgroundTransparency = 1
		tLabel.Text = tostring(msg)
		tLabel.TextColor3 = DefaultTheme.TextMain
		tLabel.TextXAlignment = Enum.TextXAlignment.Left
		tLabel.TextTruncate = Enum.TextTruncate.AtEnd
		tLabel.Font = Enum.Font.Gotham
		tLabel.TextSize = 12
		tLabel.Parent = toast

		tween(toast, { Position = UDim2.new(1, -234, 1, -56) }, 0.2)
		task.delay(1.8, function()
			if not toast.Parent then return end
			local outTween = tween(toast, { Position = UDim2.new(1, 20, 1, -56) }, 0.2)
			outTween.Completed:Connect(function()
				if toast.Parent then
					toast:Destroy()
				end
			end)
		end)
	end

	local function saveSettingsNow()
		if not saveThemeEnabled then return end
		persistSavedSettings(saveKey, {
			Theme = currentThemeName,
			Transparency = currentTransparencyPercent,
			ShowToast = showToast,
			ShowFloatingButton = showFloatingButton,
			SideLights = sideLightsEnabled,
			ShowLiveStats = showLiveStats,
			PosXScale = savePositionEnabled and root.Position.X.Scale or nil,
			PosXOffset = savePositionEnabled and root.Position.X.Offset or nil,
			PosYScale = savePositionEnabled and root.Position.Y.Scale or nil,
			PosYOffset = savePositionEnabled and root.Position.Y.Offset or nil,
			FloatXScale = (savePositionEnabled and floatBtnRef) and floatBtnRef.Position.X.Scale or nil,
			FloatXOffset = (savePositionEnabled and floatBtnRef) and floatBtnRef.Position.X.Offset or nil,
			FloatYScale = (savePositionEnabled and floatBtnRef) and floatBtnRef.Position.Y.Scale or nil,
			FloatYOffset = (savePositionEnabled and floatBtnRef) and floatBtnRef.Position.Y.Offset or nil,
		})
	end

	local function refreshChipVisual()
		local activeStroke = lightenColor(currentAccentColor, 0.36)
		local idleStroke = lightenColor(currentStrokeColor or DefaultTheme.Stroke, 0.25)
		for tName, cBtn in pairs(chipButtons) do
			local selected = (tName == currentThemeName)
			cBtn.BackgroundColor3 = selected and accentBar.BackgroundColor3 or (ColorThemes[currentThemeName] and ColorThemes[currentThemeName].RowBg or DefaultTheme.RowBg)
			cBtn.TextColor3 = selected and DefaultTheme.TextMain or DefaultTheme.TextMuted
			if chipStrokes[tName] then
				chipStrokes[tName].Color = selected and activeStroke or idleStroke
			end
		end
		activeThemeBadge.Text = "Active: " .. currentThemeName
	end

	local function refreshVisual()
		if isMinimized then
			refreshMinimizedSubtext()
		else
			statusLabel.Text = customStatus or (hubActive and activeSubtitle or idleSubtitle)
		end

		liveBadge.BackgroundColor3 = hubActive and currentAccentColor or frame.BackgroundColor3
		liveBadgeStroke.Color = hubActive and lightenColor(currentAccentColor, 0.32) or (currentStrokeColor or DefaultTheme.Stroke)
		liveDot.BackgroundColor3 = hubActive and lightenColor(currentAccentColor, 0.65) or DefaultTheme.TextMuted
		liveBadgeText.Text = hubActive and "LIVE" or "IDLE"
	end

	refreshVisual()
	refreshChipVisual()
	refreshSettingDrawer()
	applySideLightsVisibility()
	applyLiveStatsVisibility()

	local targetScale = uiScale.Scale
	uiScale.Scale = targetScale * 0.85
	tween(uiScale, { Scale = targetScale }, 0.35, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out)

	local controller = {
		ScreenGui = gui,
		MainPanel = frame,
		RootPanel = root,
		Header = headerBar,
		Content = content,
		ScriptContainer = scriptContainer,
		SettingPage = settingPage,
		ProfileCard = profileCard,
		FooterFrame = footerFrame,
		FooterLabel = footerLabel,
		RightFooterLabel = rightFooterLabel,
		Themes = ThemeOrder,
	}

	function controller:SetSettingOpen(open)
		isSettingOpen = open == true
		if isSettingOpen and isMinimized then
			isMinimized = false
			applyMinimizeState(false)
			return
		end
		refreshSettingDrawer()
	end

	function controller:IsSettingOpen()
		return isSettingOpen
	end

	function controller:GetActiveState()
		return hubActive
	end

	function controller:SetActiveState(newState, fireCallback)
		hubActive = newState == true
		refreshVisual()
		if fireCallback and type(onToggleCallback) == "function" then
			task.spawn(safeCall, onToggleCallback, hubActive)
		end
	end

	function controller:SetFooterText(newText)
		footerText = tostring(newText or "Yonohub")
		if footerLabel then
			footerLabel.Text = footerText ~= "" and footerText or "Yonohub"
		end
	end

	function controller:SetRightFooterText(newText)
		if rightFooterLabel then
			rightFooterLabel.Text = tostring(newText or "")
		end
	end

	function controller:SetStatus(text)
		customStatus = text
		refreshVisual()
	end

	function controller:Notify(text)
		notify(text)
	end

	function controller:SetSideLights(enabled, shouldSave)
		sideLightsEnabled = enabled == true
		applySideLightsVisibility()
		if shouldSave ~= false then
			saveSettingsNow()
		end
	end

	function controller:SetLiveStats(enabled, shouldSave)
		showLiveStats = enabled == true
		applyLiveStatsVisibility()
		if shouldSave ~= false then
			saveSettingsNow()
		end
	end

	function controller:SetSize(width, height)
		panelWidth = math.clamp(tonumber(width) or panelWidth, minWidth, maxWidth)
		if height then
			currentExpandedHeight = math.clamp(tonumber(height) or currentExpandedHeight, minExpandedHeight, maxExpandedHeight)
		end
		enforceDeviceBounds()
	end

	function controller:FitToContent()
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local w, h = computeDevicePanelSize(vp, uiScale.Scale, minWidth, maxWidth, minExpandedHeight, maxExpandedHeight)
		panelWidth = w
		currentExpandedHeight = h
		enforceDeviceBounds()
	end

	function controller:SetTheme(themeNameOrTable, shouldSave)
		local themeData = type(themeNameOrTable) == "table" and themeNameOrTable or ColorThemes[themeNameOrTable]
		if not themeData then return false end
		if type(themeNameOrTable) == "string" then
			currentThemeName = themeNameOrTable
		end
		if themeData.Accent then
			currentAccentColor = themeData.Accent
			accentBar.BackgroundColor3 = themeData.Accent
			nextThemeBtn.BackgroundColor3 = themeData.Accent
			nextThemeBtnStroke.Color = lightenColor(themeData.Accent, 0.35)
			resetAllBtn.BackgroundColor3 = themeData.Accent
			resetAllStroke.Color = lightenColor(themeData.Accent, 0.35)
			opacityFill.BackgroundColor3 = themeData.Accent
			if avatarStroke then avatarStroke.Color = themeData.Accent end
			if floatBtnRef then
				local fStroke = floatBtnRef:FindFirstChildOfClass("UIStroke")
				if fStroke then fStroke.Color = themeData.Accent end
			end
		end
		if themeData.PanelBg then
			frame.BackgroundColor3 = themeData.PanelBg
			if floatBtnRef then floatBtnRef.BackgroundColor3 = themeData.PanelBg end
		end
		if themeData.HeaderBg then
			currentHeaderBgColor = themeData.HeaderBg
			headerBar.BackgroundColor3 = themeData.HeaderBg
			headerFix.BackgroundColor3 = themeData.HeaderBg
			for _, uBtn in ipairs(settingUtilityButtons) do
				uBtn.BackgroundColor3 = themeData.HeaderBg
			end
		end
		if themeData.RowBg then
			themeCard.BackgroundColor3 = themeData.RowBg
			opacityCard.BackgroundColor3 = themeData.RowBg
			miscCard.BackgroundColor3 = themeData.RowBg
			extraSettingCard.BackgroundColor3 = themeData.RowBg
			statsSettingCard.BackgroundColor3 = themeData.RowBg
			resetAllCard.BackgroundColor3 = themeData.RowBg
			liveStatsBar.BackgroundColor3 = themeData.RowBg
			minimizeBtn.BackgroundColor3 = themeData.RowBg
			if not isSettingOpen then
				settingBtn.BackgroundColor3 = themeData.RowBg
			end
			if profileCard then profileCard.BackgroundColor3 = themeData.RowBg end
		end
		if themeData.Stroke then
			currentStrokeColor = themeData.Stroke
			panelStroke.Color = themeData.Stroke
			minimizeBtnStroke.Color = lightenColor(themeData.Stroke, 0.25)
			for _, rStroke in ipairs(rowStrokesList) do
				if rStroke and rStroke.Parent then
					rStroke.Color = lightenColor(themeData.Stroke, 0.2)
				end
			end
			for _, uStroke in ipairs(settingUtilityStrokes) do
				uStroke.Color = lightenColor(themeData.Stroke, 0.25)
			end
			if profileCard then
				local pStroke = profileCard:FindFirstChildOfClass("UIStroke")
				if pStroke then pStroke.Color = lightenColor(themeData.Stroke, 0.2) end
			end
		end
		refreshSideLightColors()
		refreshSettingDrawer()
		refreshVisual()
		refreshChipVisual()
		if shouldSave ~= false then
			saveSettingsNow()
		end
		return true
	end

	function controller:GetTheme()
		return currentThemeName
	end

	function controller:NextTheme()
		local idx = table.find(ThemeOrder, currentThemeName) or 1
		local nextName = ThemeOrder[(idx % #ThemeOrder) + 1]
		self:SetTheme(nextName, true)
		return nextName
	end

	function controller:SetTransparency(percent, shouldSave)
		local pct = math.clamp(tonumber(percent) or 0, 0, 90)
		currentTransparencyPercent = pct
		local p = pct / 100
		opacityFill.Size = UDim2.fromScale(p / 0.9, 1)
		opacityLabel.Text = ("Transparency: %d%%"):format(math.floor(pct + 0.5))

		frame.BackgroundTransparency = p
		headerBar.BackgroundTransparency = p
		headerFix.BackgroundTransparency = p
		themeCard.BackgroundTransparency = math.max(p, themeCard.BackgroundTransparency)
		opacityCard.BackgroundTransparency = math.max(p, opacityCard.BackgroundTransparency)
		miscCard.BackgroundTransparency = math.max(p, miscCard.BackgroundTransparency)
		extraSettingCard.BackgroundTransparency = math.max(p, extraSettingCard.BackgroundTransparency)
		statsSettingCard.BackgroundTransparency = math.max(p, statsSettingCard.BackgroundTransparency)
		resetAllCard.BackgroundTransparency = math.max(p, resetAllCard.BackgroundTransparency)
		liveStatsBar.BackgroundTransparency = math.max(p, liveStatsBar.BackgroundTransparency)
		if profileCard then
			profileCard.BackgroundTransparency = math.max(p, profileCard.BackgroundTransparency)
		end
		for idx, sh in ipairs(shadows) do
			sh.BackgroundTransparency = math.clamp(0.3 + (idx - 1) * 0.16 + p * 0.5, 0, 1)
		end
		if shouldSave ~= false then
			saveSettingsNow()
		end
	end

	function controller:ResetSetting()
		controller:SetActiveState(initialState, true)
		controller:SetTheme("Default", true)
		controller:SetTransparency(0, true)
		showToast = true
		toastToggleBtn.Text = "Toast: ON"
		showFloatingButton = true
		floatToggleBtn.Text = "Float Btn: ON"
		if floatBtnRef then floatBtnRef.Visible = true end
		controller:SetSideLights(true, true)
		controller:SetLiveStats(true, true)
		controller:FitToContent()
		saveSettingsNow()
		notify("Setting direset ke default")
	end

	function controller:SetVisible(visible)
		if isDestroyed then return end
		local show = visible == true
		if show then
			clampRootToViewport()
			root.Visible = true
			uiScale.Scale = targetScale * 0.85
			tween(uiScale, { Scale = targetScale }, 0.35, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out)
		else
			local t = tween(uiScale, { Scale = targetScale * 0.85 }, 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			t.Completed:Connect(function()
				if isDestroyed or root.Visible == false then return end
				root.Visible = false
				uiScale.Scale = targetScale
			end)
		end
	end

	function controller:Destroy()
		if isDestroyed then return end
		isDestroyed = true
		if env and env._YonohubGuiInstances and env._YonohubGuiInstances[saveKey] == controller then
			env._YonohubGuiInstances[saveKey] = nil
		end
		for _, conn in ipairs(connections) do
			pcall(function()
				conn:Disconnect()
			end)
		end
		table.clear(connections)
		if gui and gui.Parent then
			gui:Destroy()
		end
	end

	function controller:Unload()
		self:Destroy()
	end

	-- === EVENT SETTING ===
	local draggingOpacity = nil
	local function applyOpacityX(xPos)
		local r = math.clamp((xPos - opacityTrack.AbsolutePosition.X) / math.max(opacityTrack.AbsoluteSize.X, 1), 0, 1)
		controller:SetTransparency(r * 90, true)
	end
	opacityCard.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingOpacity = input
			applyOpacityX(input.Position.X)
		end
	end)
	track(UIS.InputChanged:Connect(function(input)
		if not draggingOpacity then return end
		if input == draggingOpacity or (draggingOpacity.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
			applyOpacityX(input.Position.X)
		end
	end))
	track(UIS.InputEnded:Connect(function(input)
		if draggingOpacity == input then
			draggingOpacity = nil
		end
	end))

	toastToggleBtn.MouseButton1Click:Connect(function()
		showToast = not showToast
		toastToggleBtn.Text = "Toast: " .. (showToast and "ON" or "OFF")
		saveSettingsNow()
		if showToast then
			notify("Toast diaktifkan")
		end
	end)

	floatToggleBtn.MouseButton1Click:Connect(function()
		showFloatingButton = not showFloatingButton
		floatToggleBtn.Text = "Float Btn: " .. (showFloatingButton and "ON" or "OFF")
		if floatBtnRef then
			floatBtnRef.Visible = showFloatingButton
		end
		saveSettingsNow()
	end)

	sideLightToggleBtn.MouseButton1Click:Connect(function()
		controller:SetSideLights(not sideLightsEnabled, true)
		notify("Side Light: " .. (sideLightsEnabled and "ON" or "OFF"))
	end)

	liveStatsToggleBtn.MouseButton1Click:Connect(function()
		controller:SetLiveStats(not showLiveStats, true)
		notify("Stats: " .. (showLiveStats and "ON" or "OFF"))
	end)

	unloadUiBtn.MouseButton1Click:Connect(function()
		bounceButton(unloadUiBtn, 0.85)
		controller:Unload()
	end)

	resetSizeBtn.MouseButton1Click:Connect(function()
		controller:FitToContent()
		notify("Ukuran disesuaikan dengan layar")
	end)

	resetAllBtn.MouseButton1Click:Connect(function()
		controller:ResetSetting()
	end)

	nextThemeBtn.MouseButton1Click:Connect(function()
		local picked = controller:NextTheme()
		notify("Theme: " .. picked)
	end)

	for tName, cBtn in pairs(chipButtons) do
		cBtn.MouseButton1Click:Connect(function()
			if controller:SetTheme(tName, true) then
				notify("Theme: " .. tName)
			end
		end)
	end

	-- === DRAG HEADER & FLOATING BUTTON ===
	local dragging, dragStart, startPos
	headerBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = input
			dragStart = input.Position
			startPos = root.Position
		end
	end)

	local floatDragInput = nil
	local floatDragStart = nil
	local floatStartPos = nil
	local floatMovedFar = false
	local FLOAT_DRAG_SLOP = 6

	track(UIS.InputEnded:Connect(function(input)
		local shouldSavePos = false
		if dragging == input then
			dragging = nil
			shouldSavePos = true
		end
		if floatDragInput == input then
			local wasTap = not floatMovedFar
			floatDragInput = nil
			floatDragStart = nil
			floatStartPos = nil
			floatMovedFar = false
			clampFloatToViewport()
			shouldSavePos = true
			if wasTap and floatBtnRef then
				bounceButton(floatBtnRef, 0.85)
				controller:SetVisible(not root.Visible)
			end
		end
		if shouldSavePos then
			clampRootToViewport()
			saveSettingsNow()
		end
	end))

	track(UIS.InputChanged:Connect(function(input)
		if floatDragInput and floatBtnRef then
			if input == floatDragInput or (floatDragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
				local delta = input.Position - floatDragStart
				if delta.Magnitude > FLOAT_DRAG_SLOP then
					floatMovedFar = true
				end
				floatBtnRef.Position = UDim2.new(
					floatStartPos.X.Scale,
					floatStartPos.X.Offset + delta.X,
					floatStartPos.Y.Scale,
					floatStartPos.Y.Offset + delta.Y
				)
			end
			return
		end

		if not dragging then return end
		if input == dragging or (dragging.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
			local delta = input.Position - dragStart
			root.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end))

	local lightPhase = 0
	local statsAccum = 0
	local frameCount = 0
	track(RunService.RenderStepped:Connect(function(dt)
		if isDestroyed or not gui.Parent then return end

		statsAccum += dt
		frameCount += 1
		if statsAccum >= 0.5 then
			local fps = math.clamp(math.floor((frameCount / statsAccum) + 0.5), 1, 999)
			local ping = getPingMs()
			local pingText = ping and (tostring(ping) .. "ms") or "--ms"
			liveStatsLabel.Text = ("FPS: %d | Ping: %s | %s"):format(fps, pingText, formatDuration(os.clock() - startClock))
			refreshMinimizedSubtext()
			statsAccum = 0
			frameCount = 0
		end

		if not root.Visible then return end

		local wave = (math.sin(os.clock() * 3.4) + 1) * 0.5

		if hubActive then
			liveDot.BackgroundTransparency = 0.1 + wave * 0.65
		else
			liveDot.BackgroundTransparency = 0.25 + wave * 0.35
		end

		if isMinimized then
			lightPhase = (lightPhase + dt * 110) % 360
			borderLightGrad.Rotation = lightPhase
			accentBar.BackgroundColor3 = hubActive and lightenColor(currentAccentColor, 0.32) or currentAccentColor
			accentBar.BackgroundTransparency = 0.1 + wave * 0.35
			statusLabel.TextColor3 = hubActive and lightenColor(currentAccentColor, 0.32) or DefaultTheme.TextMuted
			return
		end

		accentBar.BackgroundColor3 = currentAccentColor

		if sideLightsEnabled then
			lightPhase = (lightPhase + dt * 95) % 360
			borderLightGrad.Rotation = lightPhase
			leftSideLight.BackgroundTransparency = 0.65 - wave * 0.52
			rightSideLight.BackgroundTransparency = 0.25 + wave * 0.52
			accentBar.BackgroundTransparency = 0.25 - wave * 0.25
		end
	end))

	local initialTheme = (savedData and savedData.Theme) or options.Theme
	if initialTheme then
		controller:SetTheme(initialTheme, false)
	end
	if savedData and type(savedData.Transparency) == "number" then
		controller:SetTransparency(savedData.Transparency, false)
	end

	local floatBtn = Instance.new("TextButton")
	floatBtn.Name = "FloatingToggle"
	floatBtn.Text = "≡"
	floatBtn.Size = UDim2.fromOffset(42, 42)
	floatBtn.Position = defaultFloatPos
	floatBtn.BackgroundColor3 = DefaultTheme.PanelBg
	floatBtn.TextColor3 = DefaultTheme.TextMain
	floatBtn.TextSize = 22
	floatBtn.Font = Enum.Font.GothamBold
	floatBtn.BorderSizePixel = 0
	floatBtn.AutoButtonColor = false
	floatBtn.Active = true
	floatBtn.Visible = showFloatingButton
	floatBtn.Parent = gui
	addCorner(floatBtn, 21)
	addStroke(floatBtn, DefaultTheme.Accent, 1.5)
	floatBtnRef = floatBtn

	attachButtonBounce(floatBtn, {
		ScaleMultiplier = 0.85,
		DownColor = Color3.fromRGB(42, 46, 62),
		GetReleaseColor = function()
			return frame.BackgroundColor3
		end,
	})

	enforceDeviceBounds()
	clampFloatToViewport()

	local camObj = workspace.CurrentCamera
	if camObj then
		track(camObj:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			if isDestroyed then return end
			enforceDeviceBounds()
			clampFloatToViewport()
		end))
	end

	floatBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			floatDragInput = input
			floatDragStart = input.Position
			floatStartPos = floatBtn.Position
			floatMovedFar = false
		end
	end)

	track(UIS.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == toggleKey then
			controller:SetVisible(not root.Visible)
		end
	end))

	gui.Destroying:Connect(function()
		isDestroyed = true
		if env and env._YonohubGuiInstances and env._YonohubGuiInstances[saveKey] == controller then
			env._YonohubGuiInstances[saveKey] = nil
		end
		for _, conn in ipairs(connections) do
			pcall(function()
				conn:Disconnect()
			end)
		end
		table.clear(connections)
	end)

	env._YonohubGuiInstances[saveKey] = controller
	return controller
end

return YonohubGui
