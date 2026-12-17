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

local function scaleColor(color, factor)
	return Color3.new(
		math.clamp(color.R * factor, 0, 1),
		math.clamp(color.G * factor, 0, 1),
		math.clamp(color.B * factor, 0, 1)
	)
end

local function lightenColor(color, amount)
	return Color3.new(
		math.clamp(color.R + (1 - color.R) * amount, 0, 1),
		math.clamp(color.G + (1 - color.G) * amount, 0, 1),
		math.clamp(color.B + (1 - color.B) * amount, 0, 1)
	)
end

local function colorToTable(c)
	if typeof(c) == "Color3" then
		return { r = c.R, g = c.G, b = c.B }
	elseif type(c) == "table" then
		return {
			r = tonumber(c.r or c.R or c[1]) or 1,
			g = tonumber(c.g or c.G or c[2]) or 1,
			b = tonumber(c.b or c.B or c[3]) or 1,
		}
	end
	return { r = 1, g = 1, b = 1 }
end

local function tableToColor(t, fallback)
	if typeof(t) == "Color3" then return t end
	if type(t) == "table" then
		local r = tonumber(t.r or t.R or t[1])
		local g = tonumber(t.g or t.G or t[2])
		local b = tonumber(t.b or t.B or t[3])
		if r and g and b then
			return Color3.new(math.clamp(r, 0, 1), math.clamp(g, 0, 1), math.clamp(b, 0, 1))
		end
	end
	return fallback or Color3.fromRGB(88, 138, 255)
end

local function roundStep(val, step, minVal, maxVal)
	local num = tonumber(val) or minVal
	local inc = (type(step) == "number" and step > 0) and step or 1
	local snapped = minVal + math.floor(((num - minVal) / inc) + 0.5) * inc
	local sStr = tostring(inc)
	local dotPos = string.find(sStr, "%.")
	if dotPos then
		local decimals = math.clamp(#sStr - dotPos, 0, 4)
		local mult = 10 ^ decimals
		snapped = math.floor(snapped * mult + 0.5) / mult
	else
		snapped = math.floor(snapped + 0.5)
	end
	return math.clamp(snapped, minVal, maxVal)
end

local function attachButtonBounce(btn, opts)
	if not btn or not btn:IsA("GuiButton") then return end
	opts = opts or {}
	local mult = opts.ScaleMultiplier or 0.85
	local downColor = opts.DownColor or Color3.fromRGB(42, 46, 62)
	local getReleaseColor = opts.GetReleaseColor or function() return btn.BackgroundColor3 end
	local lipInst = opts.Lip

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
			{ Size = pressedSize, BackgroundColor3 = downColor }
		):Play()
		if lipInst and lipInst.Parent then
			TweenService:Create(
				lipInst,
				TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ BackgroundTransparency = 0.7 }
			):Play()
		end
	end)

	local function releaseBounce()
		if not isPressed then return end
		isPressed = false
		if not btn.Parent then return end
		TweenService:Create(
			btn,
			TweenInfo.new(0.35, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out),
			{ Size = origSize, BackgroundColor3 = getReleaseColor() or Color3.fromRGB(28, 30, 40) }
		):Play()
		if lipInst and lipInst.Parent then
			TweenService:Create(
				lipInst,
				TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ BackgroundTransparency = 0.15 }
			):Play()
		end
	end

	btn.MouseButton1Up:Connect(releaseBounce)
	btn.MouseLeave:Connect(releaseBounce)
end

local function bounceButton(btn, downScale, lipInst)
	if not btn or not btn.Parent then return end
	local scaleInst = btn:FindFirstChildOfClass("UIScale")
	if not scaleInst then
		scaleInst = Instance.new("UIScale")
		scaleInst.Scale = 1
		scaleInst.Parent = btn
	end
	scaleInst.Scale = downScale or 0.85
	tween(scaleInst, { Scale = 1 }, 0.35, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out)
	if lipInst and lipInst.Parent then
		tween(lipInst, { BackgroundTransparency = 0.7 }, 0.08)
		task.delay(0.1, function()
			if lipInst and lipInst.Parent then
				tween(lipInst, { BackgroundTransparency = 0.15 }, 0.2)
			end
		end)
	end
end

local function formatDuration(sec)
	local s = math.max(0, math.floor(sec))
	return ("%02d:%02d"):format(math.floor(s / 60), s % 60)
end

local function getPingMs()
	local ok, pingVal = pcall(function()
		local netItem = Stats and Stats.Network and Stats.Network.ServerStatsItem and Stats.Network.ServerStatsItem["Data Ping"]
		if netItem and type(netItem.GetValue) == "function" then
			return netItem:GetValue()
		end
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
		local ok = pcall(function() return CoreGui.Name end)
		if ok then return CoreGui end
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
	if CoreGui then table.insert(targets, CoreGui) end
	if type(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and typeof(hui) == "Instance" and not table.find(targets, hui) then
			table.insert(targets, hui)
		end
	end
	for _, parentObj in ipairs(targets) do
		local ok, found = pcall(function() return parentObj:FindFirstChild(guiName) end)
		if ok and found then
			pcall(function() found:Destroy() end)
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
				local okDecode, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
				if okDecode and type(decoded) == "table" then return decoded end
			end
		end
	end
	local env = getEnvTable()
	if env and type(env._YonohubGuiSaved) == "table" then
		return env._YonohubGuiSaved[saveKey]
	end
	return nil
end

local function persistSavedSettings(saveKey, data)
	local filePath = "YonohubGui_" .. tostring(saveKey) .. ".json"
	local okEncode, encoded = pcall(function() return HttpService:JSONEncode(data) end)
	if okEncode and type(writefile) == "function" then
		pcall(writefile, filePath, encoded)
	end
	local env = getEnvTable()
	if env then
		env._YonohubGuiSaved = env._YonohubGuiSaved or {}
		env._YonohubGuiSaved[saveKey] = data
	end
end

local function loadSavedKey(saveKey)
	local filePath = "YonohubKey_" .. tostring(saveKey) .. ".txt"
	if type(isfile) == "function" and type(readfile) == "function" then
		local okExists, exists = pcall(isfile, filePath)
		if okExists and exists then
			local okRead, raw = pcall(readfile, filePath)
			if okRead and type(raw) == "string" then return raw end
		end
	end
	local env = getEnvTable()
	return env and env._YonohubSavedKeys and env._YonohubSavedKeys[saveKey] or nil
end

local function persistSavedKey(saveKey, keyVal)
	local filePath = "YonohubKey_" .. tostring(saveKey) .. ".txt"
	if type(writefile) == "function" then
		pcall(writefile, filePath, tostring(keyVal or ""))
	end
	local env = getEnvTable()
	if env then
		env._YonohubSavedKeys = env._YonohubSavedKeys or {}
		env._YonohubSavedKeys[saveKey] = tostring(keyVal or "")
	end
end

local function computeDevicePanelSize(vp, scaleVal, minW, maxW, minH, maxH)
	local s = (scaleVal and scaleVal > 0) and scaleVal or 1
	local usableW = (vp.X - 24) / s
	local usableH = (vp.Y - 36) / s
	local isSmallScreen = vp.X < 760 or vp.Y < 500
	local baseW = isSmallScreen and math.min(264, usableW * 0.8) or math.min(300, usableW * 0.44)
	local baseH = isSmallScreen and math.min(260, usableH * 0.74) or math.min(330, usableH * 0.68)
	return math.clamp(math.floor(baseW + 0.5), minW, math.max(minW, math.min(maxW, usableW))),
		math.clamp(math.floor(baseH + 0.5), minH, math.max(minH, math.min(maxH, usableH)))
end

local function createRippleClip(parent)
	local clip = Instance.new("Frame")
	clip.Name = "RippleClip"
	clip.Size = UDim2.fromScale(1, 1)
	clip.BackgroundTransparency = 1
	clip.BorderSizePixel = 0
	clip.ClipsDescendants = true
	clip.ZIndex = 3
	clip.Parent = parent
	addCorner(clip, 9)
	return clip
end

local function createSlim3DToggleButton(parent, width, height, pos)
	local lip = Instance.new("Frame")
	lip.Name = "Button3DLip"
	lip.Size = UDim2.fromOffset(width, height)
	lip.Position = UDim2.new(pos.X.Scale, pos.X.Offset, pos.Y.Scale, pos.Y.Offset + 3)
	lip.BackgroundColor3 = scaleColor(DefaultTheme.Accent, 0.45)
	lip.BackgroundTransparency = 0.15
	lip.BorderSizePixel = 0
	lip.ZIndex = 5
	lip.Parent = parent
	addCorner(lip, 7)

	local btn = Instance.new("TextButton")
	btn.Name = "ToggleButton3D"
	btn.Size = UDim2.fromOffset(width, height)
	btn.Position = pos
	btn.BorderSizePixel = 0
	btn.TextColor3 = DefaultTheme.TextMain
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	btn.AutoButtonColor = false
	btn.ZIndex = 7
	btn.Parent = parent
	addCorner(btn, 7)
	local stroke = addStroke(btn, lightenColor(DefaultTheme.OffStroke, 0.35), 1.4)

	local topHighlight = Instance.new("Frame")
	topHighlight.Name = "TopBevel"
	topHighlight.Size = UDim2.new(1, -8, 0, 2)
	topHighlight.Position = UDim2.fromOffset(4, 2)
	topHighlight.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	topHighlight.BackgroundTransparency = 0.88
	topHighlight.BorderSizePixel = 0
	topHighlight.ZIndex = 6
	topHighlight.Parent = btn
	addCorner(topHighlight, 2)

	return btn, stroke, lip
end

local function runKeySystemGate(gui, options)
	local ks = options.KeySystem
	if type(ks) ~= "table" or ks.Enabled == false then return true end

	local validKeys = {}
	if type(ks.Keys) == "table" then
		for _, k in ipairs(ks.Keys) do validKeys[tostring(k)] = true end
	elseif type(ks.Key) == "string" then
		validKeys[ks.Key] = true
	end

	local keySaveKey = tostring(ks.SaveKey or options.SaveKey or game.PlaceId)
	local shouldSaveKey = ks.SaveKey ~= false
	if shouldSaveKey then
		local savedK = loadSavedKey(keySaveKey)
		if savedK and validKeys[savedK] then
			if type(ks.OnSuccess) == "function" then pcall(ks.OnSuccess, savedK) end
			return true
		end
	end

	local done, unlocked = false, false
	local overlay = Instance.new("Frame")
	overlay.Name = "KeySystemOverlay"
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.BackgroundColor3 = Color3.fromRGB(10, 12, 16)
	overlay.BackgroundTransparency = 0.25
	overlay.ZIndex = 200
	overlay.Parent = gui

	local box = Instance.new("Frame")
	box.Size = UDim2.fromOffset(290, 178)
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.Position = UDim2.fromScale(0.5, 0.5)
	box.BackgroundColor3 = DefaultTheme.PanelBg
	box.BorderSizePixel = 0
	box.ZIndex = 201
	box.Parent = overlay
	addCorner(box, 12)
	addStroke(box, DefaultTheme.Accent, 1.5)

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -20, 0, 20)
	titleLbl.Position = UDim2.fromOffset(10, 10)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = tostring(ks.Title or (options.Title or "YONOHUB") .. " Key System")
	titleLbl.TextColor3 = DefaultTheme.TextMain
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.TextSize = 13
	titleLbl.ZIndex = 202
	titleLbl.Parent = box

	local noteLbl = Instance.new("TextLabel")
	noteLbl.Size = UDim2.new(1, -20, 0, 28)
	noteLbl.Position = UDim2.fromOffset(10, 30)
	noteLbl.BackgroundTransparency = 1
	noteLbl.Text = tostring(ks.Note or "Masukkan key untuk membuka menu.")
	noteLbl.TextColor3 = DefaultTheme.TextMuted
	noteLbl.TextWrapped = true
	noteLbl.TextXAlignment = Enum.TextXAlignment.Left
	noteLbl.Font = Enum.Font.Gotham
	noteLbl.TextSize = 10
	noteLbl.ZIndex = 202
	noteLbl.Parent = box

	local inputBox = Instance.new("TextBox")
	inputBox.Size = UDim2.new(1, -20, 0, 32)
	inputBox.Position = UDim2.fromOffset(10, 66)
	inputBox.BackgroundColor3 = DefaultTheme.RowBg
	inputBox.Text = ""
	inputBox.PlaceholderText = tostring(ks.Placeholder or "Paste key di sini...")
	inputBox.PlaceholderColor3 = DefaultTheme.TextMuted
	inputBox.TextColor3 = DefaultTheme.TextMain
	inputBox.ClearTextOnFocus = false
	inputBox.Font = Enum.Font.GothamSemibold
	inputBox.TextSize = 11
	inputBox.BorderSizePixel = 0
	inputBox.ZIndex = 202
	inputBox.Parent = box
	addCorner(inputBox, 7)
	addStroke(inputBox, DefaultTheme.Stroke, 1.2)

	local statusLbl = Instance.new("TextLabel")
	statusLbl.Size = UDim2.new(1, -20, 0, 16)
	statusLbl.Position = UDim2.fromOffset(10, 102)
	statusLbl.BackgroundTransparency = 1
	statusLbl.Text = ""
	statusLbl.TextColor3 = Color3.fromRGB(248, 113, 113)
	statusLbl.TextXAlignment = Enum.TextXAlignment.Left
	statusLbl.Font = Enum.Font.GothamBold
	statusLbl.TextSize = 10
	statusLbl.ZIndex = 202
	statusLbl.Parent = box

	local checkBtn = Instance.new("TextButton")
	checkBtn.Size = UDim2.new(0.5, -14, 0, 30)
	checkBtn.Position = UDim2.fromOffset(10, 134)
	checkBtn.BackgroundColor3 = DefaultTheme.Accent
	checkBtn.Text = "Verify Key"
	checkBtn.TextColor3 = DefaultTheme.TextMain
	checkBtn.Font = Enum.Font.GothamBold
	checkBtn.TextSize = 11
	checkBtn.BorderSizePixel = 0
	checkBtn.AutoButtonColor = false
	checkBtn.ZIndex = 202
	checkBtn.Parent = box
	addCorner(checkBtn, 7)

	local copyBtn = Instance.new("TextButton")
	copyBtn.Size = UDim2.new(0.5, -14, 0, 30)
	copyBtn.Position = UDim2.new(0.5, 4, 0, 134)
	copyBtn.BackgroundColor3 = DefaultTheme.RowBg
	copyBtn.Text = "Get Key Link"
	copyBtn.TextColor3 = DefaultTheme.TextMain
	copyBtn.Font = Enum.Font.GothamBold
	copyBtn.TextSize = 11
	copyBtn.BorderSizePixel = 0
	copyBtn.AutoButtonColor = false
	copyBtn.ZIndex = 202
	copyBtn.Parent = box
	addCorner(copyBtn, 7)
	addStroke(copyBtn, DefaultTheme.Stroke, 1.2)

	copyBtn.MouseButton1Click:Connect(function()
		local linkStr = tostring(ks.KeyLink or "")
		if linkStr ~= "" and type(setclipboard) == "function" then
			pcall(setclipboard, linkStr)
			statusLbl.TextColor3 = Color3.fromRGB(52, 211, 153)
			statusLbl.Text = "Key link disalin ke clipboard!"
		else
			statusLbl.TextColor3 = DefaultTheme.TextMuted
			statusLbl.Text = linkStr ~= "" and ("Link: " .. linkStr) or "Key link belum diatur."
		end
	end)

	checkBtn.MouseButton1Click:Connect(function()
		local entered = string.gsub(tostring(inputBox.Text or ""), "^%s*(.-)%s*$", "%1")
		if validKeys[entered] then
			if shouldSaveKey then persistSavedKey(keySaveKey, entered) end
			unlocked, done = true, true
			if type(ks.OnSuccess) == "function" then pcall(ks.OnSuccess, entered) end
			overlay:Destroy()
		else
			statusLbl.TextColor3 = Color3.fromRGB(248, 113, 113)
			statusLbl.Text = "Key tidak valid!"
			if type(ks.OnFail) == "function" then pcall(ks.OnFail, entered) end
		end
	end)

	while not done and gui.Parent do
		task.wait(0.05)
	end
	return unlocked
end

-- Helper terpisah untuk resize agar scope luar tidak penuh variabel lokal
local function createResizeController(ctx)
	local drag = {
		panel = nil,
		handle = nil,
		startInputPos = nil,
		startW = 240,
		startH = 260,
		startRootPos = nil,
	}

	local function beginResize(mode, input)
		if ctx.state.isMinimized then return end
		ctx.state.manualResizeActive = true
		drag.panel = mode
		drag.handle = input
		drag.startInputPos = input.Position
		drag.startW = ctx.state.panelWidth
		drag.startH = ctx.state.currentExpandedHeight
		drag.startRootPos = ctx.refs.root.Position
	end

	local function handleInputChanged(input)
		if not drag.panel or not drag.handle then return false end
		local sameInput = (input == drag.handle)
			or (drag.handle.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
		if not sameInput then return true end

		local scaleVal = ctx.refs.uiScale.Scale > 0 and ctx.refs.uiScale.Scale or 1
		local delta = (input.Position - drag.startInputPos) / scaleVal

		if drag.panel == "right" then
			ctx.state.panelWidth = math.clamp(drag.startW + delta.X, ctx.state.minWidth, ctx.state.maxWidth)
			ctx.refs.root.Size = UDim2.fromOffset(ctx.state.panelWidth, ctx.state.currentExpandedHeight)
		elseif drag.panel == "bottom" then
			ctx.state.currentExpandedHeight = math.clamp(drag.startH + delta.Y, ctx.state.minExpandedHeight, ctx.state.maxExpandedHeight)
			ctx.refs.root.Size = UDim2.fromOffset(ctx.state.panelWidth, ctx.state.currentExpandedHeight)
		elseif drag.panel == "top" then
			local rawHeight = drag.startH - delta.Y
			local clampedHeight = math.clamp(rawHeight, ctx.state.minExpandedHeight, ctx.state.maxExpandedHeight)
			local appliedDeltaY = drag.startH - clampedHeight
			ctx.state.currentExpandedHeight = clampedHeight
			ctx.refs.root.Size = UDim2.fromOffset(ctx.state.panelWidth, ctx.state.currentExpandedHeight)
			ctx.refs.root.Position = UDim2.new(
				drag.startRootPos.X.Scale,
				drag.startRootPos.X.Offset,
				drag.startRootPos.Y.Scale,
				drag.startRootPos.Y.Offset + appliedDeltaY * scaleVal
			)
		end

		ctx.enforceDeviceBounds()
		return true
	end

	local function handleInputEnded(input)
		if drag.handle == input then
			drag.panel = nil
			drag.handle = nil
			return true
		end
		return false
	end

	return {
		beginResize = beginResize,
		handleInputChanged = handleInputChanged,
		handleInputEnded = handleInputEnded,
	}
end

function YonohubGui.new(options)
	options = options or {}

	local player = options.Player or Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")
	local saveKey = options.SaveKey or tostring(game.PlaceId)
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
			pcall(function() prevCtrl:Destroy() end)
		end
		env._YonohubGuiInstances[saveKey] = nil
		cleanupExistingGuis("YonohubGui", playerGui)
	end

	local saveThemeEnabled = (options.SaveTheme ~= false) and (options.SaveConfig ~= false)
	local saveFlagsEnabled = (options.SaveFlags ~= false) and (options.SaveConfig ~= false)
	local savePositionEnabled = options.SavePosition ~= false
	local savedData = (saveThemeEnabled or saveFlagsEnabled or savePositionEnabled) and loadSavedSettings(saveKey) or nil
	local savedFlags = (saveFlagsEnabled and savedData and type(savedData.Flags) == "table") and savedData.Flags or {}

	local gui = Instance.new("ScreenGui")
	gui.Name = "YonohubGui"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	applyGuiProtection(gui)
	gui.Parent = resolveGuiParent(playerGui)

	if not runKeySystemGate(gui, options) then
		gui:Destroy()
		return nil
	end

	local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	local initialScale = math.clamp(math.min(1, (viewport.Y - 60) / 260), 0.75, 1.05)
	local deviceW, deviceH = computeDevicePanelSize(
		viewport,
		initialScale,
		220,
		600,
		options.MinHeight or 150,
		options.MaxHeight or 680
	)

	local cfg = {
		titleText = options.Title or "YONOHUB",
		idleSubtitle = options.Subtitle or "Ready",
		activeSubtitle = options.ActiveSubtitle or "Active",
		initialState = options.InitialActive == true,
		onToggleCallback = options.OnToggle,
		showToast = (savedData and type(savedData.ShowToast) == "boolean") and savedData.ShowToast or (options.ShowToast ~= false),
		showFloatingButton = (savedData and type(savedData.ShowFloatingButton) == "boolean") and savedData.ShowFloatingButton or (options.ShowFloatingButton ~= false),
		showProfile = options.ShowProfile ~= false,
		showLiveStats = (savedData and type(savedData.ShowLiveStats) == "boolean") and savedData.ShowLiveStats or (options.ShowLiveStats ~= false),
		footerText = options.FooterText or "Yonohub",
		rightFooterText = options.RightFooterText or "UI Ready",
		showFooter = options.ShowFooter ~= false,
		mainTabName = options.MainTabName or "Main",
		settingTabName = options.SettingTabName or options.ThemeTabName or "Setting",
		mainTabIcon = options.MainTabIcon,
		settingTabIcon = options.SettingTabIcon,
		toggleKey = options.ToggleKey or Enum.KeyCode.RightShift,
		saveThemeEnabled = saveThemeEnabled,
		saveFlagsEnabled = saveFlagsEnabled,
		savePositionEnabled = savePositionEnabled,
		saveKey = saveKey,
		autoFitHeight = options.AutoFitHeight == true,
		sideLightsEnabled = (savedData and type(savedData.SideLights) == "boolean") and savedData.SideLights or (options.SideLights ~= false),
		centerOnStart = options.CenterOnStart ~= false,
	}

	local state = {
		isDestroyed = false,
		startClock = os.clock(),
		minWidth = 220,
		maxWidth = 600,
		minExpandedHeight = options.MinHeight or 150,
		maxExpandedHeight = options.MaxHeight or 680,
		panelWidth = options.Width and math.clamp(options.Width, 220, 600) or deviceW,
		currentExpandedHeight = options.Height and math.clamp(options.Height, options.MinHeight or 150, options.MaxHeight or 680) or deviceH,
		headerHeight = 42,
		tabBarHeight = 28,
		liveBarHeight = 20,
		footerHeight = cfg.showFooter and 18 or 0,
		contentPadTop = 8,
		contentPadBottom = 8,
		profileHeight = cfg.showProfile and 46 or 0,
		baseMinHeight = 42,
		activeTabIndex = 1,
		manualResizeActive = false,
		isMinimized = false,
		minimizeToken = 0,
		hubActive = cfg.initialState,
		customStatus = nil,
		themeName = "Default",
		accentColor = DefaultTheme.Accent,
		strokeColor = DefaultTheme.Stroke,
		rowBgColor = DefaultTheme.RowBg,
		headerBgColor = DefaultTheme.HeaderBg,
		transparencyPercent = 0,
		initialScale = initialScale,
	}

	local refs = {
		gui = gui,
		player = player,
		root = nil,
		uiScale = nil,
		frame = nil,
		panelStroke = nil,
		borderLightGrad = nil,
		leftSideLight = nil,
		rightSideLight = nil,
		headerBar = nil,
		headerFix = nil,
		accentBar = nil,
		titleLabel = nil,
		statusLabel = nil,
		liveBadge = nil,
		liveBadgeStroke = nil,
		liveDot = nil,
		liveBadgeText = nil,
		minimizeBtn = nil,
		minimizeBtnStroke = nil,
		content = nil,
		liveStatsBar = nil,
		liveStatsLabel = nil,
		tabScrollBar = nil,
		profileCard = nil,
		avatarStroke = nil,
		footerFrame = nil,
		footerLabel = nil,
		rightFooterLabel = nil,
		floatBtn = nil,
		rightHandle = nil,
		topHandle = nil,
		bottomHandle = nil,
		themeCard = nil,
		activeThemeBadge = nil,
		nextThemeBtn = nil,
		nextThemeBtnStroke = nil,
		opacityCard = nil,
		opacityLabel = nil,
		opacityTrack = nil,
		opacityFill = nil,
		miscCard = nil,
		extraSettingCard = nil,
		statsSettingCard = nil,
		resetAllCard = nil,
		toastToggleBtn = nil,
		floatToggleBtn = nil,
		sideLightToggleBtn = nil,
		resetSizeBtn = nil,
		liveStatsToggleBtn = nil,
		unloadUiBtn = nil,
		resetAllBtn = nil,
		resetAllStroke = nil,
	}

	local lists = {
		connections = {},
		shadows = {},
		tabs = {},
		tabByName = {},
		chipButtons = {},
		chipStrokes = {},
		rowStrokes = {},
		settingUtilityButtons = {},
		settingUtilityStrokes = {},
		toggleStyleEntries = {},
		activeGlowStrips = {},
		sliderFills = {},
		sliderRows = {},
		sliderResetters = {},
		extraSliderSetters = {},
		sliderValues = {},
		extraToggleRows = {},
		extraToggleStates = {},
		extraToggleSetters = {},
		extraToggleResetters = {},
		extraActionRows = {},
		extraActionButtons = {},
		extraActionStrokes = {},
		extraOnceResetters = {},
		extraLabels = {},
		extraLabelSetters = {},
		extraSections = {},
		extraInputBoxes = {},
		extraInputSetters = {},
		extraInputResetters = {},
		extraParagraphs = {},
		extraColorPickers = {},
		extraColorSetters = {},
		extraColorResetters = {},
		extraDropdowns = {},
		extraDropdownValues = {},
		extraDropdownBtns = {},
		extraDropdownStrokes = {},
		extraDropdownOptionSetters = {},
		extraDropdownResetters = {},
		extraMultiDropdowns = {},
		extraMultiDropdownValues = {},
		extraMultiDropdownBtns = {},
		extraMultiDropdownStrokes = {},
		extraMultiDropdownRefreshers = {},
		extraMultiDropdownOptionSetters = {},
		extraMultiDropdownResetters = {},
		extraKeybinds = {},
		extraKeybindValues = {},
		extraKeybindBtns = {},
		extraKeybindStrokes = {},
		extraKeybindResetters = {},
		flagStore = {},
		flagSetters = {},
		toastStack = {},
	}

	local function track(conn)
		table.insert(lists.connections, conn)
		return conn
	end

	local function getLiveBarSpace()
		return cfg.showLiveStats and (state.liveBarHeight + 5) or 0
	end

	local function getFooterSpace()
		return cfg.showFooter and (state.footerHeight + 4) or 0
	end

	local function getPageBottomReserve()
		return (cfg.showProfile and (state.profileHeight + 4) or 0) + getFooterSpace()
	end

	local function writeFlagValue(flagName, val)
		if type(flagName) == "string" and flagName ~= "" then
			lists.flagStore[flagName] = val
		end
	end

	local function getSavedFlag(flagName)
		if not cfg.saveFlagsEnabled or type(flagName) ~= "string" or flagName == "" then
			return nil
		end
		local raw = savedFlags[flagName]
		if type(raw) == "table" and raw.__type == "Color3" then
			return tableToColor(raw.val)
		elseif type(raw) == "table" and raw.__type == "EnumItem" and raw.enumType and raw.name then
			local enumLib = Enum[raw.enumType]
			if enumLib and enumLib[raw.name] then return enumLib[raw.name] end
		end
		return raw
	end

	-- Root & Panel
	local defaultPos = options.Position or (cfg.centerOnStart and UDim2.new(0.5, 0, 0.5, 0) or UDim2.fromOffset(14, math.max(14, math.floor((viewport.Y - state.currentExpandedHeight * initialScale) * 0.2))))
	if not cfg.centerOnStart and cfg.savePositionEnabled and savedData and type(savedData.PosXScale) == "number" and type(savedData.PosXOffset) == "number" and type(savedData.PosYScale) == "number" and type(savedData.PosYOffset) == "number" then
		defaultPos = UDim2.new(savedData.PosXScale, savedData.PosXOffset, savedData.PosYScale, savedData.PosYOffset)
	end

	local defaultFloatPos = options.FloatingPosition or UDim2.new(1, -54, 0.42, 0)
	if cfg.savePositionEnabled and savedData and type(savedData.FloatXScale) == "number" and type(savedData.FloatXOffset) == "number" and type(savedData.FloatYScale) == "number" and type(savedData.FloatYOffset) == "number" then
		defaultFloatPos = UDim2.new(savedData.FloatXScale, savedData.FloatXOffset, savedData.FloatYScale, savedData.FloatYOffset)
	end

	local root = Instance.new("Frame")
	root.Name = "RootPanel"
	root.AnchorPoint = cfg.centerOnStart and Vector2.new(0.5, 0.5) or Vector2.new(0, 0)
	root.Size = UDim2.fromOffset(state.panelWidth, state.currentExpandedHeight)
	root.Position = defaultPos
	root.BackgroundTransparency = 1
	root.Parent = gui
	refs.root = root

	local uiScale = Instance.new("UIScale")
	uiScale.Scale = initialScale
	uiScale.Parent = root
	refs.uiScale = uiScale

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
		table.insert(lists.shadows, sh)
	end

	local frame = Instance.new("Frame")
	frame.Name = "MainPanel"
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = DefaultTheme.PanelBg
	frame.BorderSizePixel = 0
	frame.ClipsDescendants = true
	frame.ZIndex = 2
	frame.Parent = root
	addCorner(frame, 12)
	refs.frame = frame
	refs.panelStroke = addStroke(frame, DefaultTheme.Stroke, 1.4)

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
	borderLightGrad.Enabled = cfg.sideLightsEnabled
	borderLightGrad.Parent = refs.panelStroke
	refs.borderLightGrad = borderLightGrad

	local function makeSideLight(name, pos)
		local light = Instance.new("Frame")
		light.Name = name
		light.Size = UDim2.new(0, 3, 1, -24)
		light.Position = pos
		light.BackgroundColor3 = DefaultTheme.Accent
		light.BackgroundTransparency = 0.2
		light.BorderSizePixel = 0
		light.Visible = cfg.sideLightsEnabled
		light.ZIndex = 7
		light.Parent = frame
		addCorner(light, 2)
		return light
	end
	refs.leftSideLight = makeSideLight("LeftSideLight", UDim2.fromOffset(0, 12))
	refs.rightSideLight = makeSideLight("RightSideLight", UDim2.new(1, -3, 0, 12))

	-- Header
	local headerBar = Instance.new("Frame")
	headerBar.Name = "Header"
	headerBar.Size = UDim2.new(1, 0, 0, state.headerHeight)
	headerBar.BackgroundColor3 = DefaultTheme.HeaderBg
	headerBar.BorderSizePixel = 0
	headerBar.Active = true
	headerBar.ZIndex = 4
	headerBar.Parent = frame
	addCorner(headerBar, 12)
	refs.headerBar = headerBar

	local headerFix = Instance.new("Frame")
	headerFix.Size = UDim2.new(1, 0, 0, 12)
	headerFix.Position = UDim2.new(0, 0, 1, -12)
	headerFix.BackgroundColor3 = DefaultTheme.HeaderBg
	headerFix.BorderSizePixel = 0
	headerFix.ZIndex = 4
	headerFix.Parent = headerBar
	refs.headerFix = headerFix

	local accentBar = Instance.new("Frame")
	accentBar.Size = UDim2.fromOffset(4, 18)
	accentBar.Position = UDim2.fromOffset(12, 12)
	accentBar.BackgroundColor3 = DefaultTheme.Accent
	accentBar.BorderSizePixel = 0
	accentBar.ZIndex = 5
	accentBar.Parent = headerBar
	addCorner(accentBar, 2)
	refs.accentBar = accentBar

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Size = UDim2.new(1, -125, 0, 18)
	titleLabel.Position = UDim2.fromOffset(24, 5)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = cfg.titleText
	titleLabel.TextColor3 = DefaultTheme.TextMain
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.TextSize = 13
	titleLabel.ZIndex = 5
	titleLabel.Parent = headerBar
	refs.titleLabel = titleLabel

	local statusLabel = Instance.new("TextLabel")
	statusLabel.Size = UDim2.new(1, -125, 0, 12)
	statusLabel.Position = UDim2.fromOffset(24, 24)
	statusLabel.BackgroundTransparency = 1
	statusLabel.Text = cfg.initialState and cfg.activeSubtitle or cfg.idleSubtitle
	statusLabel.TextColor3 = DefaultTheme.TextMuted
	statusLabel.TextXAlignment = Enum.TextXAlignment.Left
	statusLabel.Font = Enum.Font.Gotham
	statusLabel.TextSize = 10
	statusLabel.ZIndex = 5
	statusLabel.Parent = headerBar
	refs.statusLabel = statusLabel

	local liveBadge = Instance.new("Frame")
	liveBadge.Name = "LiveBadge"
	liveBadge.Size = UDim2.fromOffset(42, 18)
	liveBadge.Position = UDim2.new(1, -83, 0.5, -9)
	liveBadge.BackgroundColor3 = cfg.initialState and DefaultTheme.Accent or DefaultTheme.RowBg
	liveBadge.BorderSizePixel = 0
	liveBadge.ZIndex = 6
	liveBadge.Parent = headerBar
	addCorner(liveBadge, 6)
	refs.liveBadge = liveBadge
	refs.liveBadgeStroke = addStroke(liveBadge, cfg.initialState and lightenColor(DefaultTheme.Accent, 0.35) or DefaultTheme.Stroke, 1.2)

	local liveDot = Instance.new("Frame")
	liveDot.Size = UDim2.fromOffset(6, 6)
	liveDot.Position = UDim2.fromOffset(6, 6)
	liveDot.BackgroundColor3 = cfg.initialState and lightenColor(DefaultTheme.Accent, 0.65) or DefaultTheme.TextMuted
	liveDot.BorderSizePixel = 0
	liveDot.ZIndex = 7
	liveDot.Parent = liveBadge
	addCorner(liveDot, 3)
	refs.liveDot = liveDot

	local liveBadgeText = Instance.new("TextLabel")
	liveBadgeText.Size = UDim2.new(1, -15, 1, 0)
	liveBadgeText.Position = UDim2.fromOffset(14, 0)
	liveBadgeText.BackgroundTransparency = 1
	liveBadgeText.Text = cfg.initialState and "LIVE" or "IDLE"
	liveBadgeText.TextColor3 = DefaultTheme.TextMain
	liveBadgeText.TextXAlignment = Enum.TextXAlignment.Left
	liveBadgeText.Font = Enum.Font.GothamBold
	liveBadgeText.TextSize = 8
	liveBadgeText.ZIndex = 7
	liveBadgeText.Parent = liveBadge
	refs.liveBadgeText = liveBadgeText

	local minimizeBtn = Instance.new("TextButton")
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
	refs.minimizeBtn = minimizeBtn
	refs.minimizeBtnStroke = addStroke(minimizeBtn, lightenColor(DefaultTheme.Stroke, 0.2), 1.3)

	attachButtonBounce(minimizeBtn, {
		ScaleMultiplier = 0.85,
		DownColor = Color3.fromRGB(42, 46, 62),
		GetReleaseColor = function() return minimizeBtn.BackgroundColor3 end,
	})
	minimizeBtn.MouseEnter:Connect(function() tween(refs.minimizeBtnStroke, { Color = accentBar.BackgroundColor3 }, 0.14) end)
	minimizeBtn.MouseLeave:Connect(function() tween(refs.minimizeBtnStroke, { Color = lightenColor(DefaultTheme.Stroke, 0.2) }, 0.14) end)

	-- Content & Live Stats & TabBar
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.Size = UDim2.new(1, 0, 1, -state.headerHeight)
	content.Position = UDim2.fromOffset(0, state.headerHeight)
	content.BackgroundTransparency = 1
	content.ClipsDescendants = true
	content.ZIndex = 3
	content.Parent = frame
	refs.content = content

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, state.contentPadTop)
	padding.PaddingBottom = UDim.new(0, state.contentPadBottom)
	padding.PaddingLeft = UDim.new(0, 10)
	padding.PaddingRight = UDim.new(0, 10)
	padding.Parent = content

	local liveStatsBar = Instance.new("Frame")
	liveStatsBar.Name = "LiveStatsBar"
	liveStatsBar.Size = UDim2.new(1, 0, 0, state.liveBarHeight)
	liveStatsBar.BackgroundColor3 = DefaultTheme.RowBg
	liveStatsBar.BorderSizePixel = 0
	liveStatsBar.Visible = cfg.showLiveStats
	liveStatsBar.ZIndex = 4
	liveStatsBar.Parent = content
	addCorner(liveStatsBar, 6)
	addStroke(liveStatsBar, DefaultTheme.Stroke, 1.2)
	refs.liveStatsBar = liveStatsBar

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
	refs.liveStatsLabel = liveStatsLabel

	local tabScrollBar = Instance.new("ScrollingFrame")
	tabScrollBar.Name = "TabBar"
	tabScrollBar.Size = UDim2.new(1, 0, 0, state.tabBarHeight)
	tabScrollBar.Position = UDim2.fromOffset(0, getLiveBarSpace())
	tabScrollBar.BackgroundTransparency = 1
	tabScrollBar.BorderSizePixel = 0
	tabScrollBar.ScrollBarThickness = 2
	tabScrollBar.CanvasSize = UDim2.new(0, 0, 0, 0)
	tabScrollBar.AutomaticCanvasSize = Enum.AutomaticSize.X
	tabScrollBar.ZIndex = 4
	tabScrollBar.Parent = content
	refs.tabScrollBar = tabScrollBar

	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.Padding = UDim.new(0, 6)
	tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tabLayout.Parent = tabScrollBar

	local function enforceDeviceBounds()
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local s = uiScale.Scale > 0 and uiScale.Scale or 1

		local maxFitW = math.max(140, (vp.X - 16) / s)
		local maxFitH = math.max(state.headerHeight + 20, (vp.Y - 16) / s)

		if state.panelWidth > maxFitW then state.panelWidth = math.floor(maxFitW) end
		if not state.isMinimized and state.currentExpandedHeight > maxFitH then
			state.currentExpandedHeight = math.floor(maxFitH)
		end

		local targetH = state.isMinimized and state.baseMinHeight or state.currentExpandedHeight
		root.Size = UDim2.fromOffset(state.panelWidth, targetH)
		if not state.isMinimized then frame.Size = UDim2.fromScale(1, 1) end

		local w = root.Size.X.Offset * s
		local h = root.Size.Y.Offset * s
		local ax = root.AnchorPoint.X * w
		local ay = root.AnchorPoint.Y * h
		local absX = root.Position.X.Scale * vp.X + root.Position.X.Offset
		local absY = root.Position.Y.Scale * vp.Y + root.Position.Y.Offset
		local clampedX = math.clamp(absX, 8 + ax, math.max(8 + ax, vp.X - w - 8 + ax))
		local clampedY = math.clamp(absY, 8 + ay, math.max(8 + ay, vp.Y - h - 8 + ay))
		if math.abs(clampedX - absX) > 0.5 or math.abs(clampedY - absY) > 0.5 then
			root.Position = UDim2.fromOffset(clampedX, clampedY)
		end
	end

	local function clampFloatToViewport()
		if not refs.floatBtn then return end
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local w = refs.floatBtn.AbsoluteSize.X > 0 and refs.floatBtn.AbsoluteSize.X or 42
		local h = refs.floatBtn.AbsoluteSize.Y > 0 and refs.floatBtn.AbsoluteSize.Y or 42
		local absX = refs.floatBtn.Position.X.Scale * vp.X + refs.floatBtn.Position.X.Offset
		local absY = refs.floatBtn.Position.Y.Scale * vp.Y + refs.floatBtn.Position.Y.Offset
		local clampedX = math.clamp(absX, 6, math.max(6, vp.X - w - 6))
		local clampedY = math.clamp(absY, 6, math.max(6, vp.Y - h - 6))
		if math.abs(clampedX - absX) > 0.5 or math.abs(clampedY - absY) > 0.5 then
			refs.floatBtn.Position = UDim2.fromOffset(clampedX, clampedY)
		end
	end

	local controller = {
		ScreenGui = gui,
		MainPanel = frame,
		RootPanel = root,
		ProfileCard = nil,
		FooterFrame = nil,
		FooterLabel = nil,
		RightFooterLabel = nil,
		Themes = ThemeOrder,
		Flags = lists.flagStore,
	}

	local function saveSettingsNow()
		if not cfg.saveThemeEnabled and not cfg.saveFlagsEnabled and not cfg.savePositionEnabled then return end
		local exportedFlags = {}
		if cfg.saveFlagsEnabled then
			for k, v in pairs(lists.flagStore) do
				if typeof(v) == "Color3" then
					exportedFlags[k] = { __type = "Color3", val = colorToTable(v) }
				elseif typeof(v) == "EnumItem" then
					exportedFlags[k] = { __type = "EnumItem", enumType = tostring(v.EnumType), name = v.Name }
				else
					exportedFlags[k] = v
				end
			end
		end
		persistSavedSettings(saveKey, {
			Theme = cfg.saveThemeEnabled and state.themeName or nil,
			Transparency = cfg.saveThemeEnabled and state.transparencyPercent or nil,
			ShowToast = cfg.showToast,
			ShowFloatingButton = cfg.showFloatingButton,
			SideLights = cfg.sideLightsEnabled,
			ShowLiveStats = cfg.showLiveStats,
			Flags = cfg.saveFlagsEnabled and exportedFlags or nil,
			PosXScale = cfg.savePositionEnabled and root.Position.X.Scale or nil,
			PosXOffset = cfg.savePositionEnabled and root.Position.X.Offset or nil,
			PosYScale = cfg.savePositionEnabled and root.Position.Y.Scale or nil,
			PosYOffset = cfg.savePositionEnabled and root.Position.Y.Offset or nil,
			FloatXScale = (cfg.savePositionEnabled and refs.floatBtn) and refs.floatBtn.Position.X.Scale or nil,
			FloatXOffset = (cfg.savePositionEnabled and refs.floatBtn) and refs.floatBtn.Position.X.Offset or nil,
			FloatYScale = (cfg.savePositionEnabled and refs.floatBtn) and refs.floatBtn.Position.Y.Scale or nil,
			FloatYOffset = (cfg.savePositionEnabled and refs.floatBtn) and refs.floatBtn.Position.Y.Offset or nil,
		})
	end

	local function layoutToastStack()
		local idx = 0
		for i = #lists.toastStack, 1, -1 do
			local tFrame = lists.toastStack[i]
			if tFrame and tFrame.Parent then
				idx += 1
				tween(tFrame, { Position = UDim2.new(1, -244, 1, -56 - ((idx - 1) * 52)) }, 0.18)
			else
				table.remove(lists.toastStack, i)
			end
		end
	end

	local function notify(msgOrOpts)
		if state.isDestroyed or not cfg.showToast or not gui.Parent then return end
		local nTitle, nContent, nDuration
		if type(msgOrOpts) == "table" then
			nTitle = msgOrOpts.Title
			nContent = tostring(msgOrOpts.Content or msgOrOpts.Text or msgOrOpts.Message or "")
			nDuration = tonumber(msgOrOpts.Duration) or 2.2
		else
			nTitle = nil
			nContent = tostring(msgOrOpts or "")
			nDuration = 1.8
		end

		local hasTitle = type(nTitle) == "string" and nTitle ~= ""
		local toast = Instance.new("Frame")
		toast.Name = "Toast"
		toast.Size = UDim2.fromOffset(230, hasTitle and 46 or 38)
		toast.Position = UDim2.new(1, 20, 1, -56)
		toast.BackgroundColor3 = frame.BackgroundColor3
		toast.BorderSizePixel = 0
		toast.ZIndex = 150
		toast.Parent = gui
		addCorner(toast, 8)
		addStroke(toast, accentBar.BackgroundColor3, 1.3)

		if hasTitle then
			local titleLbl = Instance.new("TextLabel")
			titleLbl.Size = UDim2.new(1, -18, 0, 16)
			titleLbl.Position = UDim2.fromOffset(10, 5)
			titleLbl.BackgroundTransparency = 1
			titleLbl.Text = tostring(nTitle)
			titleLbl.TextColor3 = lightenColor(state.accentColor, 0.35)
			titleLbl.TextXAlignment = Enum.TextXAlignment.Left
			titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
			titleLbl.Font = Enum.Font.GothamBold
			titleLbl.TextSize = 11
			titleLbl.ZIndex = 151
			titleLbl.Parent = toast

			local bodyLbl = Instance.new("TextLabel")
			bodyLbl.Size = UDim2.new(1, -18, 0, 18)
			bodyLbl.Position = UDim2.fromOffset(10, 22)
			bodyLbl.BackgroundTransparency = 1
			bodyLbl.Text = nContent
			bodyLbl.TextColor3 = DefaultTheme.TextMain
			bodyLbl.TextXAlignment = Enum.TextXAlignment.Left
			bodyLbl.TextTruncate = Enum.TextTruncate.AtEnd
			bodyLbl.Font = Enum.Font.Gotham
			bodyLbl.TextSize = 10
			bodyLbl.ZIndex = 151
			bodyLbl.Parent = toast
		else
			local tLabel = Instance.new("TextLabel")
			tLabel.Size = UDim2.new(1, -18, 1, 0)
			tLabel.Position = UDim2.fromOffset(10, 0)
			tLabel.BackgroundTransparency = 1
			tLabel.Text = nContent
			tLabel.TextColor3 = DefaultTheme.TextMain
			tLabel.TextXAlignment = Enum.TextXAlignment.Left
			tLabel.TextTruncate = Enum.TextTruncate.AtEnd
			tLabel.Font = Enum.Font.Gotham
			tLabel.TextSize = 12
			tLabel.ZIndex = 151
			tLabel.Parent = toast
		end

		table.insert(lists.toastStack, toast)
		if #lists.toastStack > 4 then
			local oldest = table.remove(lists.toastStack, 1)
			if oldest and oldest.Parent then oldest:Destroy() end
		end
		layoutToastStack()

		task.delay(nDuration, function()
			if not toast.Parent then return end
			local posIdx = table.find(lists.toastStack, toast)
			if posIdx then table.remove(lists.toastStack, posIdx) end
			local outTween = tween(toast, { Position = UDim2.new(1, 20, toast.Position.Y.Scale, toast.Position.Y.Offset) }, 0.2)
			outTween.Completed:Connect(function()
				if toast.Parent then toast:Destroy() end
				layoutToastStack()
			end)
		end)
	end

	local function computeFittedHeight()
		local activeTab = lists.tabs[state.activeTabIndex] or lists.tabs[1]
		local settingTab = lists.tabByName["setting"]
		local activePageH = activeTab and activeTab.ContentHeight or 24
		if settingTab and activeTab == settingTab then
			activePageH = math.max(304, activePageH)
		else
			activePageH = math.max(activePageH, 24)
		end
		local total = state.headerHeight
			+ state.contentPadTop
			+ getLiveBarSpace()
			+ state.tabBarHeight
			+ 8
			+ activePageH
			+ state.profileHeight
			+ getFooterSpace()
			+ state.contentPadBottom
		return math.clamp(total, state.minExpandedHeight, state.maxExpandedHeight)
	end

	local function refreshMinimizedSubtext()
		if not state.isMinimized then return end
		local baseSub = state.customStatus or (state.hubActive and cfg.activeSubtitle or cfg.idleSubtitle)
		statusLabel.Text = ("%s • %s"):format(baseSub, formatDuration(os.clock() - state.startClock))
	end

	local function applySideLightsVisibility()
		borderLightGrad.Enabled = cfg.sideLightsEnabled or state.isMinimized
		refs.panelStroke.Enabled = true
		refs.leftSideLight.Visible = cfg.sideLightsEnabled and (not state.isMinimized)
		refs.rightSideLight.Visible = cfg.sideLightsEnabled and (not state.isMinimized)
		if refs.sideLightToggleBtn then
			refs.sideLightToggleBtn.Text = "Side Light: " .. (cfg.sideLightsEnabled and "ON" or "OFF")
		end
	end

	local function applyMinimizeState(instant)
		state.minimizeToken += 1
		local myToken = state.minimizeToken
		minimizeBtn.Text = state.isMinimized and "+" or "-"
		uiScale.Scale = state.initialScale * 0.85

		if state.isMinimized then
			content.Visible = false
			headerFix.Visible = false
			if refs.rightHandle then refs.rightHandle.Visible = false end
			if refs.topHandle then refs.topHandle.Visible = false end
			if refs.bottomHandle then refs.bottomHandle.Visible = false end
			for _, sh in ipairs(lists.shadows) do sh.Visible = false end
			applySideLightsVisibility()
			refreshMinimizedSubtext()

			root.Size = UDim2.fromOffset(state.panelWidth, state.baseMinHeight)
			frame.Size = UDim2.fromOffset(state.panelWidth, state.baseMinHeight)
			enforceDeviceBounds()

			if instant then
				uiScale.Scale = state.initialScale
			else
				local t = TweenService:Create(uiScale, TweenInfo.new(0.35, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), { Scale = state.initialScale })
				t:Play()
				t.Completed:Connect(function()
					if state.minimizeToken == myToken and state.isMinimized then enforceDeviceBounds() end
				end)
			end
		else
			statusLabel.Text = state.customStatus or (state.hubActive and cfg.activeSubtitle or cfg.idleSubtitle)
			if cfg.autoFitHeight and not state.manualResizeActive then
				state.currentExpandedHeight = computeFittedHeight()
			end
			frame.Size = UDim2.fromScale(1, 1)
			root.Size = UDim2.fromOffset(state.panelWidth, state.currentExpandedHeight)
			content.Visible = true
			headerFix.Visible = true
			if refs.rightHandle then refs.rightHandle.Visible = true end
			if refs.topHandle then refs.topHandle.Visible = true end
			if refs.bottomHandle then refs.bottomHandle.Visible = true end
			for _, sh in ipairs(lists.shadows) do sh.Visible = true end
			applySideLightsVisibility()
			enforceDeviceBounds()

			if instant then
				uiScale.Scale = state.initialScale
			else
				local t = TweenService:Create(uiScale, TweenInfo.new(0.35, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), { Scale = state.initialScale })
				t:Play()
				t.Completed:Connect(function()
					if state.minimizeToken == myToken and not state.isMinimized then enforceDeviceBounds() end
				end)
			end
		end
	end

	local function syncPanelHeight(forceFit)
		if state.isMinimized then
			applyMinimizeState(true)
			return
		end
		if cfg.autoFitHeight and (forceFit or not state.manualResizeActive) then
			state.currentExpandedHeight = computeFittedHeight()
		end
		root.Size = UDim2.fromOffset(state.panelWidth, state.currentExpandedHeight)
		frame.Size = UDim2.fromScale(1, 1)
		enforceDeviceBounds()
	end

	local function refreshTabVisual()
		local activeTab = lists.tabs[state.activeTabIndex] or lists.tabs[1]
		for idx, tEntry in ipairs(lists.tabs) do
			local selected = activeTab and (idx == activeTab.Index)
			tEntry.Page.Visible = selected
			tEntry.Button.BackgroundColor3 = selected and accentBar.BackgroundColor3 or frame.BackgroundColor3
			tEntry.Button.TextColor3 = selected and DefaultTheme.TextMain or DefaultTheme.TextMuted
		end
		syncPanelHeight(false)
	end

	local function refreshChipVisual()
		local activeStroke = lightenColor(state.accentColor, 0.36)
		local idleStroke = lightenColor(state.strokeColor or DefaultTheme.Stroke, 0.25)
		for tName, cBtn in pairs(lists.chipButtons) do
			local selected = (tName == state.themeName)
			cBtn.BackgroundColor3 = selected and accentBar.BackgroundColor3 or (ColorThemes[state.themeName] and ColorThemes[state.themeName].RowBg or DefaultTheme.RowBg)
			cBtn.TextColor3 = selected and DefaultTheme.TextMain or DefaultTheme.TextMuted
			if lists.chipStrokes[tName] then
				lists.chipStrokes[tName].Color = selected and activeStroke or idleStroke
			end
		end
		if refs.activeThemeBadge then
			refs.activeThemeBadge.Text = "Active: " .. state.themeName
		end
	end

	local function refreshVisual()
		if state.isMinimized then
			refreshMinimizedSubtext()
		else
			statusLabel.Text = state.customStatus or (state.hubActive and cfg.activeSubtitle or cfg.idleSubtitle)
		end
		liveBadge.BackgroundColor3 = state.hubActive and state.accentColor or frame.BackgroundColor3
		refs.liveBadgeStroke.Color = state.hubActive and lightenColor(state.accentColor, 0.32) or (state.strokeColor or DefaultTheme.Stroke)
		liveDot.BackgroundColor3 = state.hubActive and lightenColor(state.accentColor, 0.65) or DefaultTheme.TextMuted
		liveBadgeText.Text = state.hubActive and "LIVE" or "IDLE"
	end

	local function styleToggleState(entry, isOn)
		local offBg = state.headerBgColor or DefaultTheme.OffBg
		local offStroke = lightenColor(state.strokeColor or DefaultTheme.OffStroke, 0.35)
		local onBg = state.accentColor
		local onStroke = lightenColor(state.accentColor, 0.36)

		entry.btn.Text = isOn and entry.onText or entry.offText
		entry.btn.TextColor3 = DefaultTheme.TextMain
		entry.btn.BackgroundColor3 = isOn and onBg or offBg
		entry.stroke.Color = isOn and onStroke or offStroke
		entry.lip.BackgroundColor3 = isOn and scaleColor(onBg, 0.45) or scaleColor(offBg, 0.5)
		entry.lip.BackgroundTransparency = isOn and 0.12 or 0.35

		if entry.rowStroke then
			entry.rowStroke.Color = isOn and onStroke or lightenColor(state.strokeColor or DefaultTheme.Stroke, 0.2)
		end
		if entry.glowStrip then
			entry.glowStrip.BackgroundColor3 = onStroke
			entry.glowStrip.BackgroundTransparency = isOn and 0.15 or 1
		end
	end

	local function refreshAllToggleThemes()
		for _, entry in ipairs(lists.toggleStyleEntries) do
			styleToggleState(entry, entry.getActive())
		end
	end

	local function refreshSideLightColors()
		borderLightGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, state.accentColor),
			ColorSequenceKeypoint.new(0.35, state.strokeColor),
			ColorSequenceKeypoint.new(0.7, state.accentColor),
			ColorSequenceKeypoint.new(1, state.strokeColor),
		})
		refs.leftSideLight.BackgroundColor3 = state.accentColor
		refs.rightSideLight.BackgroundColor3 = state.accentColor
		if refs.rightFooterLabel then
			refs.rightFooterLabel.TextColor3 = lightenColor(state.accentColor, 0.35)
		end
	end

	local function repositionTabItems(tabObj)
		if not tabObj then return end
		local nextY = 0
		for idx, item in ipairs(tabObj.Items) do
			if item.frame and item.frame.Parent then
				item.frame.Position = UDim2.fromOffset(0, nextY)
				local currentH = item.frame.Size.Y.Offset
				if currentH <= 0 then currentH = item.baseHeight or 0 end
				nextY = nextY + currentH + (idx < #tabObj.Items and 6 or 0)
			end
		end
		tabObj.ContentHeight = nextY
		if cfg.autoFitHeight and not state.manualResizeActive then
			syncPanelHeight(true)
		end
	end

	local function registerTabItem(tabObj, inst, baseHeight)
		if tabObj and inst and inst.Parent == tabObj.Page then
			table.insert(tabObj.Items, { frame = inst, baseHeight = baseHeight or 0 })
		end
	end

	local function resolveTargetTab(spec)
		if typeof(spec) == "Instance" and spec:IsA("ScrollingFrame") then
			for _, tEntry in ipairs(lists.tabs) do
				if tEntry.Page == spec then return tEntry end
			end
		elseif type(spec) == "table" and spec.Page then
			return spec
		elseif type(spec) == "number" then
			return lists.tabs[spec] or lists.tabs[1]
		elseif type(spec) == "string" then
			local low = string.lower(spec)
			if low == "setting" or low == "settings" or low == "theme" then
				return lists.tabByName["setting"] or lists.tabs[2] or lists.tabs[1]
			end
			return lists.tabByName[low] or lists.tabs[1]
		end
		return lists.tabs[1]
	end

	local function createTabInternal(tabName, order, iconText)
		local cleanName = tostring(tabName or ("Tab " .. tostring(order)))
		local displayTitle = (iconText and tostring(iconText) ~= "") and (tostring(iconText) .. " " .. cleanName) or cleanName

		local b = Instance.new("TextButton")
		b.Name = "Tab_" .. cleanName
		b.Text = displayTitle
		b.LayoutOrder = order
		b.Size = UDim2.new(0.5, -3, 1, 0)
		b.BackgroundColor3 = DefaultTheme.RowBg
		b.TextColor3 = DefaultTheme.TextMuted
		b.Font = Enum.Font.GothamBold
		b.TextSize = 11
		b.TextTruncate = Enum.TextTruncate.AtEnd
		b.BorderSizePixel = 0
		b.AutoButtonColor = false
		b.ZIndex = 5
		b.Parent = tabScrollBar
		addCorner(b, 7)
		addStroke(b, lightenColor(DefaultTheme.Stroke, 0.25), 1.3)
		attachButtonBounce(b, {
			ScaleMultiplier = 0.85,
			DownColor = Color3.fromRGB(42, 46, 62),
			GetReleaseColor = function() return b.BackgroundColor3 end,
		})

		local page = Instance.new("ScrollingFrame")
		page.Name = "Page_" .. cleanName
		page.Size = UDim2.new(1, 0, 1, -(getLiveBarSpace() + state.tabBarHeight + 8 + getPageBottomReserve()))
		page.Position = UDim2.fromOffset(0, getLiveBarSpace() + state.tabBarHeight + 8)
		page.BackgroundTransparency = 1
		page.BorderSizePixel = 0
		page.ScrollBarThickness = 3
		page.CanvasSize = UDim2.new(0, 0, 0, 0)
		page.AutomaticCanvasSize = Enum.AutomaticSize.Y
		page.Visible = (order == 1)
		page.ZIndex = 4
		page.Parent = content

		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, 2)
		pad.PaddingLeft = UDim.new(0, 2)
		pad.PaddingRight = UDim.new(0, 4)
		pad.PaddingBottom = UDim.new(0, 5)
		pad.Parent = page

		local tabObj = {
			Index = order,
			Name = cleanName,
			Button = b,
			Page = page,
			Items = {},
			ContentHeight = 0,
		}

		table.insert(lists.tabs, tabObj)
		lists.tabByName[string.lower(cleanName)] = tabObj

		local totalTabs = #lists.tabs
		local useScrollWidth = totalTabs > 3
		for idx, tEntry in ipairs(lists.tabs) do
			tEntry.Index = idx
			tEntry.Button.LayoutOrder = idx
			if useScrollWidth then
				tEntry.Button.Size = UDim2.fromOffset(math.max(76, math.floor((state.panelWidth - 20) / 3)), state.tabBarHeight)
			else
				tEntry.Button.Size = UDim2.new(1 / totalTabs, -math.floor((6 * (totalTabs - 1)) / totalTabs), 1, 0)
			end
		end

		b.MouseButton1Click:Connect(function()
			controller:SelectTab(tabObj.Index)
		end)

		return tabObj
	end

	local mainTabObj = createTabInternal(cfg.mainTabName, 1, cfg.mainTabIcon)
	local settingTabObj = createTabInternal(cfg.settingTabName, 2, cfg.settingTabIcon)
	controller.MainPage = mainTabObj.Page
	controller.SettingPage = settingTabObj.Page
	controller.ThemePage = settingTabObj.Page

	-- Build Setting Tab UI di fungsi terpisah
	local function buildSettingTabUI(settingPage)
		local function makeBtn(parent, name, size, pos, text, bgColor, strokeColor)
			local btn = Instance.new("TextButton")
			btn.Name = name
			btn.Size = size
			btn.Position = pos
			btn.BackgroundColor3 = bgColor
			btn.Text = text
			btn.TextColor3 = DefaultTheme.TextMain
			btn.Font = Enum.Font.GothamBold
			btn.TextSize = 10
			btn.BorderSizePixel = 0
			btn.AutoButtonColor = false
			btn.ZIndex = 5
			btn.Parent = parent
			addCorner(btn, 6)
			local st = addStroke(btn, strokeColor, 1.3)
			attachButtonBounce(btn, {
				ScaleMultiplier = 0.85,
				DownColor = Color3.fromRGB(42, 46, 62),
				GetReleaseColor = function() return btn.BackgroundColor3 end,
			})
			return btn, st
		end

		local function makeCard(name, order, h, yPos)
			local c = Instance.new("Frame")
			c.Name = name
			c.LayoutOrder = order
			c.Size = UDim2.new(1, -6, 0, h)
			c.Position = UDim2.fromOffset(0, yPos)
			c.BackgroundColor3 = DefaultTheme.RowBg
			c.BorderSizePixel = 0
			c.ZIndex = 4
			c.Parent = settingPage
			addCorner(c, 8)
			table.insert(lists.rowStrokes, addStroke(c, lightenColor(DefaultTheme.Stroke, 0.2), 1.2))
			return c
		end

		local themeCard = makeCard("ThemeCard", 1, 82, 0)
		addCorner(themeCard, 9)
		refs.themeCard = themeCard

		local tTitle = Instance.new("TextLabel")
		tTitle.Size = UDim2.new(1, -110, 0, 16)
		tTitle.Position = UDim2.fromOffset(10, 6)
		tTitle.BackgroundTransparency = 1
		tTitle.Text = "Color Theme"
		tTitle.TextColor3 = DefaultTheme.TextMain
		tTitle.TextXAlignment = Enum.TextXAlignment.Left
		tTitle.Font = Enum.Font.GothamBold
		tTitle.TextSize = 12
		tTitle.ZIndex = 5
		tTitle.Parent = themeCard

		local badge = Instance.new("TextLabel")
		badge.Size = UDim2.new(1, -110, 0, 14)
		badge.Position = UDim2.fromOffset(10, 21)
		badge.BackgroundTransparency = 1
		badge.Text = "Active: Default"
		badge.TextColor3 = DefaultTheme.TextMuted
		badge.TextXAlignment = Enum.TextXAlignment.Left
		badge.Font = Enum.Font.Gotham
		badge.TextSize = 10
		badge.ZIndex = 5
		badge.Parent = themeCard
		refs.activeThemeBadge = badge

		local nextBtn, nextStroke = makeBtn(themeCard, "NextThemeBtn", UDim2.fromOffset(86, 26), UDim2.new(1, -96, 0, 8), "Next Theme", DefaultTheme.Accent, lightenColor(DefaultTheme.Accent, 0.35))
		refs.nextThemeBtn = nextBtn
		refs.nextThemeBtnStroke = nextStroke
		nextBtn.MouseButton1Click:Connect(function() notify("Theme: " .. controller:NextTheme()) end)

		local chips = Instance.new("Frame")
		chips.Name = "ThemeChips"
		chips.Size = UDim2.new(1, -16, 0, 38)
		chips.Position = UDim2.fromOffset(8, 40)
		chips.BackgroundTransparency = 1
		chips.ZIndex = 5
		chips.Parent = themeCard

		local grid = Instance.new("UIGridLayout")
		grid.CellSize = UDim2.new(0.333, -4, 0, 17)
		grid.CellPadding = UDim2.fromOffset(6, 4)
		grid.FillDirectionMaxCells = 3
		grid.SortOrder = Enum.SortOrder.LayoutOrder
		grid.Parent = chips

		for idx, tName in ipairs(ThemeOrder) do
			local cBtn = makeBtn(chips, "Chip_" .. tName, UDim2.fromScale(1, 1), UDim2.new(), tName, DefaultTheme.HeaderBg, lightenColor(DefaultTheme.Stroke, 0.25))
			cBtn.LayoutOrder = idx
			cBtn.ZIndex = 6
			lists.chipButtons[tName] = cBtn
			lists.chipStrokes[tName] = cBtn:FindFirstChildOfClass("UIStroke")
			cBtn.MouseButton1Click:Connect(function()
				if controller:SetTheme(tName, true) then notify("Theme: " .. tName) end
			end)
		end

		local opCard = makeCard("OpacityCard", 2, 38, 88)
		refs.opacityCard = opCard
		local opLbl = Instance.new("TextLabel")
		opLbl.Size = UDim2.new(1, -16, 0, 15)
		opLbl.Position = UDim2.fromOffset(8, 3)
		opLbl.BackgroundTransparency = 1
		opLbl.Text = "Transparency: 0%"
		opLbl.TextColor3 = DefaultTheme.TextMain
		opLbl.TextXAlignment = Enum.TextXAlignment.Left
		opLbl.Font = Enum.Font.Gotham
		opLbl.TextSize = 10
		opLbl.ZIndex = 5
		opLbl.Parent = opCard
		refs.opacityLabel = opLbl

		local opTrack = Instance.new("Frame")
		opTrack.Size = UDim2.new(1, -16, 0, 5)
		opTrack.Position = UDim2.fromOffset(8, 25)
		opTrack.BackgroundColor3 = DefaultTheme.Stroke
		opTrack.BorderSizePixel = 0
		opTrack.ZIndex = 5
		opTrack.Parent = opCard
		addCorner(opTrack, 3)
		refs.opacityTrack = opTrack

		local opFill = Instance.new("Frame")
		opFill.Size = UDim2.fromScale(0, 1)
		opFill.BackgroundColor3 = DefaultTheme.Accent
		opFill.BorderSizePixel = 0
		opFill.ZIndex = 6
		opFill.Parent = opTrack
		addCorner(opFill, 3)
		refs.opacityFill = opFill

		local miscCard = makeCard("MiscCard", 3, 38, 132)
		refs.miscCard = miscCard
		local toastBtn, toastSt = makeBtn(miscCard, "ToastToggleBtn", UDim2.new(0.5, -11, 0, 24), UDim2.fromOffset(8, 7), "Toast: " .. (cfg.showToast and "ON" or "OFF"), DefaultTheme.HeaderBg, lightenColor(DefaultTheme.Stroke, 0.25))
		local floatBtn, floatSt = makeBtn(miscCard, "FloatToggleBtn", UDim2.new(0.5, -11, 0, 24), UDim2.new(0.5, 3, 0, 7), "Float Btn: " .. (cfg.showFloatingButton and "ON" or "OFF"), DefaultTheme.HeaderBg, lightenColor(DefaultTheme.Stroke, 0.25))
		refs.toastToggleBtn = toastBtn

		toastBtn.MouseButton1Click:Connect(function()
			cfg.showToast = not cfg.showToast
			toastBtn.Text = "Toast: " .. (cfg.showToast and "ON" or "OFF")
			saveSettingsNow()
			if cfg.showToast then notify("Toast diaktifkan") end
		end)
		floatBtn.MouseButton1Click:Connect(function()
			cfg.showFloatingButton = not cfg.showFloatingButton
			floatBtn.Text = "Float Btn: " .. (cfg.showFloatingButton and "ON" or "OFF")
			if refs.floatBtn then refs.floatBtn.Visible = cfg.showFloatingButton end
			saveSettingsNow()
		end)

		local extraCard = makeCard("ExtraSettingCard", 4, 32, 176)
		refs.extraSettingCard = extraCard
		local sideBtn, sideSt = makeBtn(extraCard, "SideLightToggleBtn", UDim2.new(0.5, -11, 0, 22), UDim2.fromOffset(8, 5), "Side Light: " .. (cfg.sideLightsEnabled and "ON" or "OFF"), DefaultTheme.HeaderBg, lightenColor(DefaultTheme.Stroke, 0.25))
		local sizeBtn, sizeSt = makeBtn(extraCard, "ResetSizeBtn", UDim2.new(0.5, -11, 0, 22), UDim2.new(0.5, 3, 0, 5), "Reset Size", DefaultTheme.HeaderBg, lightenColor(DefaultTheme.Stroke, 0.25))
		refs.sideLightToggleBtn = sideBtn

		sideBtn.MouseButton1Click:Connect(function()
			controller:SetSideLights(not cfg.sideLightsEnabled, true)
			notify("Side Light: " .. (cfg.sideLightsEnabled and "ON" or "OFF"))
		end)
		sizeBtn.MouseButton1Click:Connect(function()
			controller:FitToContent()
			notify("Ukuran disesuaikan dengan layar")
		end)

		local statsCard = makeCard("StatsSettingCard", 5, 32, 214)
		refs.statsSettingCard = statsCard
		local liveBtn, liveSt = makeBtn(statsCard, "LiveStatsToggleBtn", UDim2.new(0.5, -11, 0, 22), UDim2.fromOffset(8, 5), "Stats: " .. (cfg.showLiveStats and "ON" or "OFF"), DefaultTheme.HeaderBg, lightenColor(DefaultTheme.Stroke, 0.25))
		local unloadBtn, unloadSt = makeBtn(statsCard, "UnloadUiBtn", UDim2.new(0.5, -11, 0, 22), UDim2.new(0.5, 3, 0, 5), "Unload UI", DefaultTheme.OffBg, lightenColor(DefaultTheme.OffStroke, 0.25))
		refs.liveStatsToggleBtn = liveBtn

		liveBtn.MouseButton1Click:Connect(function()
			controller:SetLiveStats(not cfg.showLiveStats, true)
			notify("Stats: " .. (cfg.showLiveStats and "ON" or "OFF"))
		end)
		unloadBtn.MouseButton1Click:Connect(function()
			bounceButton(unloadBtn, 0.85)
			controller:Unload()
		end)

		local resetCard = makeCard("ResetAllCard", 6, 32, 252)
		refs.resetAllCard = resetCard
		local resetBtn, resetSt = makeBtn(resetCard, "ResetAllBtn", UDim2.new(1, -16, 0, 22), UDim2.fromOffset(8, 5), "Reset All Components", DefaultTheme.Accent, lightenColor(DefaultTheme.Accent, 0.35))
		refs.resetAllBtn = resetBtn
		refs.resetAllStroke = resetSt
		resetBtn.MouseButton1Click:Connect(function() controller:ResetAll(true) end)

		table.insert(lists.settingUtilityButtons, toastBtn)
		table.insert(lists.settingUtilityButtons, floatBtn)
		table.insert(lists.settingUtilityButtons, sideBtn)
		table.insert(lists.settingUtilityButtons, sizeBtn)
		table.insert(lists.settingUtilityButtons, liveBtn)

		table.insert(lists.settingUtilityStrokes, toastSt)
		table.insert(lists.settingUtilityStrokes, floatSt)
		table.insert(lists.settingUtilityStrokes, sideSt)
		table.insert(lists.settingUtilityStrokes, sizeSt)
		table.insert(lists.settingUtilityStrokes, liveSt)
		table.insert(lists.settingUtilityStrokes, unloadSt)
		table.insert(lists.settingUtilityStrokes, resetSt)
	end

	buildSettingTabUI(settingTabObj.Page)

	-- Profile & Footer
	if cfg.showProfile then
		local pCard = Instance.new("Frame")
		pCard.Name = "UserProfile"
		pCard.Size = UDim2.new(1, 0, 0, 40)
		pCard.Position = UDim2.new(0, 0, 1, -(40 + getFooterSpace()))
		pCard.BackgroundColor3 = DefaultTheme.RowBg
		pCard.BorderSizePixel = 0
		pCard.ZIndex = 4
		pCard.Parent = content
		addCorner(pCard, 8)
		table.insert(lists.rowStrokes, addStroke(pCard, lightenColor(DefaultTheme.Stroke, 0.2), 1.2))
		refs.profileCard = pCard
		controller.ProfileCard = pCard

		local avatar = Instance.new("ImageLabel")
		avatar.Name = "AvatarImage"
		avatar.Size = UDim2.fromOffset(28, 28)
		avatar.Position = UDim2.fromOffset(6, 6)
		avatar.BackgroundColor3 = DefaultTheme.HeaderBg
		avatar.BorderSizePixel = 0
		avatar.Image = ("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"):format(player.UserId)
		avatar.ZIndex = 5
		avatar.Parent = pCard
		addCorner(avatar, 14)
		refs.avatarStroke = addStroke(avatar, DefaultTheme.Accent, 1.4)

		local disp = Instance.new("TextLabel")
		disp.Size = UDim2.new(1, -42, 0, 15)
		disp.Position = UDim2.fromOffset(40, 5)
		disp.BackgroundTransparency = 1
		disp.Text = player.DisplayName
		disp.TextColor3 = DefaultTheme.TextMain
		disp.TextXAlignment = Enum.TextXAlignment.Left
		disp.TextTruncate = Enum.TextTruncate.AtEnd
		disp.Font = Enum.Font.GothamBold
		disp.TextSize = 11
		disp.ZIndex = 5
		disp.Parent = pCard

		local idLbl = Instance.new("TextLabel")
		idLbl.Size = UDim2.new(1, -42, 0, 13)
		idLbl.Position = UDim2.fromOffset(40, 21)
		idLbl.BackgroundTransparency = 1
		idLbl.Text = ("ID: %d (@%s)"):format(player.UserId, player.Name)
		idLbl.TextColor3 = DefaultTheme.TextMuted
		idLbl.TextXAlignment = Enum.TextXAlignment.Left
		idLbl.TextTruncate = Enum.TextTruncate.AtEnd
		idLbl.Font = Enum.Font.Gotham
		idLbl.TextSize = 10
		idLbl.ZIndex = 5
		idLbl.Parent = pCard
	end

	if cfg.showFooter then
		local fFrame = Instance.new("Frame")
		fFrame.Name = "FooterBar"
		fFrame.Size = UDim2.new(1, 0, 0, state.footerHeight)
		fFrame.Position = UDim2.new(0, 0, 1, -state.footerHeight)
		fFrame.BackgroundTransparency = 1
		fFrame.BorderSizePixel = 0
		fFrame.ZIndex = 5
		fFrame.Parent = content
		refs.footerFrame = fFrame
		controller.FooterFrame = fFrame

		local fLeft = Instance.new("TextLabel")
		fLeft.Size = UDim2.new(0.5, -4, 1, 0)
		fLeft.BackgroundTransparency = 1
		fLeft.Text = cfg.footerText
		fLeft.TextColor3 = DefaultTheme.TextMuted
		fLeft.TextXAlignment = Enum.TextXAlignment.Left
		fLeft.TextTruncate = Enum.TextTruncate.AtEnd
		fLeft.Font = Enum.Font.GothamMedium
		fLeft.TextSize = 9
		fLeft.ZIndex = 6
		fLeft.Parent = fFrame
		refs.footerLabel = fLeft
		controller.FooterLabel = fLeft

		local fRight = Instance.new("TextLabel")
		fRight.Size = UDim2.new(0.5, -4, 1, 0)
		fRight.Position = UDim2.new(0.5, 4, 0, 0)
		fRight.BackgroundTransparency = 1
		fRight.Text = cfg.rightFooterText
		fRight.TextColor3 = lightenColor(DefaultTheme.Accent, 0.35)
		fRight.TextXAlignment = Enum.TextXAlignment.Right
		fRight.TextTruncate = Enum.TextTruncate.AtEnd
		fRight.Font = Enum.Font.GothamBold
		fRight.TextSize = 9
		fRight.ZIndex = 6
		fRight.Parent = fFrame
		refs.rightFooterLabel = fRight
		controller.RightFooterLabel = fRight
	end

	-- Resize handles & controller
	local function makeResizeHandle(name, size, pos)
		local h = Instance.new("TextButton")
		h.Name = name
		h.Text = ""
		h.AutoButtonColor = false
		h.Size = size
		h.Position = pos
		h.BackgroundColor3 = DefaultTheme.Accent
		h.BackgroundTransparency = 1
		h.BorderSizePixel = 0
		h.ZIndex = 2
		h.Parent = frame
		h.MouseEnter:Connect(function()
			if not state.isMinimized then tween(h, { BackgroundTransparency = 0.55 }, 0.12) end
		end)
		h.MouseLeave:Connect(function()
			tween(h, { BackgroundTransparency = 1 }, 0.12)
		end)
		return h
	end

	refs.rightHandle = makeResizeHandle("ResizeRight", UDim2.new(0, 6, 1, -state.headerHeight - 10), UDim2.new(1, -6, 0, state.headerHeight + 4))
	refs.topHandle = makeResizeHandle("ResizeTop", UDim2.new(1, -50, 0, 4), UDim2.new(0, 10, 0, 0))
	refs.bottomHandle = makeResizeHandle("ResizeBottom", UDim2.new(1, -24, 0, 6), UDim2.new(0, 12, 1, -6))

	local resizeCtrl = createResizeController({
		state = state,
		refs = refs,
		enforceDeviceBounds = enforceDeviceBounds,
	})

	refs.rightHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			resizeCtrl.beginResize("right", input)
		end
	end)
	refs.topHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			resizeCtrl.beginResize("top", input)
		end
	end)
	refs.bottomHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			resizeCtrl.beginResize("bottom", input)
		end
	end)

	-- Controller Methods
	function controller:SelectTab(indexOrName)
		if type(indexOrName) == "number" then
			state.activeTabIndex = math.clamp(indexOrName, 1, #lists.tabs)
		elseif type(indexOrName) == "string" then
			local found = lists.tabByName[string.lower(indexOrName)]
			if found then state.activeTabIndex = found.Index end
		end
		refreshTabVisual()
	end

	local function buildTabApi(tabObj)
		local tabApi = { Name = tabObj.Name, Index = tabObj.Index, Page = tabObj.Page, Button = tabObj.Button }
		function tabApi:Select() controller:SelectTab(tabObj.Index) end
		function tabApi:CreateSection(o) local t = type(o) == "table" and o or { Title = tostring(o) }; t.Tab = tabObj; return controller:AddSection(t) end
		function tabApi:CreateParagraph(o) o = o or {}; o.Tab = tabObj; return controller:AddParagraph(o) end
		function tabApi:CreateLabel(o) local t = type(o) == "table" and o or { Text = tostring(o) }; t.Tab = tabObj; return controller:AddLabel(t) end
		function tabApi:CreateToggle(o) o = o or {}; o.Tab = tabObj; return controller:AddToggle(o) end
		function tabApi:CreateButton(o) o = o or {}; o.Tab = tabObj; return controller:AddButton(o) end
		function tabApi:CreateOnceButton(o) o = o or {}; o.Tab = tabObj; return controller:AddOnceButton(o) end
		function tabApi:CreateSlider(o) o = o or {}; o.Tab = tabObj; return controller:AddSlider(o) end
		function tabApi:CreateInput(o) o = o or {}; o.Tab = tabObj; return controller:AddInput(o) end
		function tabApi:CreateDropdown(o) o = o or {}; o.Tab = tabObj; return controller:AddDropdown(o) end
		function tabApi:CreateMultiDropdown(o) o = o or {}; o.Tab = tabObj; return controller:AddMultiDropdown(o) end
		function tabApi:CreateKeybind(o) o = o or {}; o.Tab = tabObj; return controller:AddKeybind(o) end
		function tabApi:CreateColorPicker(o) o = o or {}; o.Tab = tabObj; return controller:AddColorPicker(o) end
		tabApi.AddSection = tabApi.CreateSection
		tabApi.AddParagraph = tabApi.CreateParagraph
		tabApi.AddLabel = tabApi.CreateLabel
		tabApi.AddToggle = tabApi.CreateToggle
		tabApi.AddButton = tabApi.CreateButton
		tabApi.AddOnceButton = tabApi.CreateOnceButton
		tabApi.AddSlider = tabApi.CreateSlider
		tabApi.AddInput = tabApi.CreateInput
		tabApi.AddDropdown = tabApi.CreateDropdown
		tabApi.AddMultiDropdown = tabApi.CreateMultiDropdown
		tabApi.AddKeybind = tabApi.CreateKeybind
		tabApi.AddColorPicker = tabApi.CreateColorPicker
		return tabApi
	end

	function controller:AddTab(nameOrOpts, iconText)
		local tabName, iconStr = nameOrOpts, iconText
		if type(nameOrOpts) == "table" then
			tabName = nameOrOpts.Name or nameOrOpts.Title or nameOrOpts.Label or ("Tab " .. tostring(#lists.tabs + 1))
			iconStr = nameOrOpts.Icon
		end
		local insertOrder = #lists.tabs + 1
		if #lists.tabs >= 2 and lists.tabs[#lists.tabs] == settingTabObj then
			insertOrder = #lists.tabs
		end
		local tObj = createTabInternal(tabName, insertOrder, iconStr)
		refreshTabVisual()
		return buildTabApi(tObj)
	end
	controller.CreateTab = controller.AddTab

	function controller:GetActiveState() return state.hubActive end
	function controller:SetActiveState(newState, fireCallback)
		state.hubActive = newState == true
		refreshVisual()
		if fireCallback and type(cfg.onToggleCallback) == "function" then
			task.spawn(safeCall, cfg.onToggleCallback, state.hubActive)
		end
	end
	function controller:SetFooterText(t)
		cfg.footerText = tostring(t or "Yonohub")
		if refs.footerLabel then refs.footerLabel.Text = cfg.footerText ~= "" and cfg.footerText or "Yonohub" end
	end
	function controller:SetRightFooterText(t)
		if refs.rightFooterLabel then refs.rightFooterLabel.Text = tostring(t or "") end
	end
	function controller:SetStatus(t) state.customStatus = t; refreshVisual() end
	function controller:Notify(o) notify(o) end
	function controller:SetSideLights(en, shouldSave)
		cfg.sideLightsEnabled = en == true
		applySideLightsVisibility()
		if shouldSave ~= false then saveSettingsNow() end
	end
	function controller:SetLiveStats(en, shouldSave)
		cfg.showLiveStats = en == true
		liveStatsBar.Visible = cfg.showLiveStats
		if refs.liveStatsToggleBtn then refs.liveStatsToggleBtn.Text = "Stats: " .. (cfg.showLiveStats and "ON" or "OFF") end
		local topOff = getLiveBarSpace() + state.tabBarHeight + 8
		local botOff = topOff + getPageBottomReserve()
		tabScrollBar.Position = UDim2.fromOffset(0, getLiveBarSpace())
		for _, tEntry in ipairs(lists.tabs) do
			tEntry.Page.Position = UDim2.fromOffset(0, topOff)
			tEntry.Page.Size = UDim2.new(1, 0, 1, -botOff)
		end
		if not state.isMinimized and cfg.autoFitHeight and not state.manualResizeActive then syncPanelHeight(true) end
		if shouldSave ~= false then saveSettingsNow() end
	end
	function controller:SetSize(w, h, isManual)
		state.panelWidth = math.clamp(tonumber(w) or state.panelWidth, state.minWidth, state.maxWidth)
		if h then state.currentExpandedHeight = math.clamp(tonumber(h) or state.currentExpandedHeight, state.minExpandedHeight, state.maxExpandedHeight) end
		if isManual ~= false then state.manualResizeActive = true end
		enforceDeviceBounds()
	end
	function controller:FitToContent()
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local w, h = computeDevicePanelSize(vp, uiScale.Scale, state.minWidth, state.maxWidth, state.minExpandedHeight, state.maxExpandedHeight)
		state.panelWidth, state.currentExpandedHeight, state.manualResizeActive = w, h, false
		enforceDeviceBounds()
	end

	function controller:SetTheme(themeNameOrTable, shouldSave)
		local themeData = type(themeNameOrTable) == "table" and themeNameOrTable or ColorThemes[themeNameOrTable]
		if not themeData then return false end
		if type(themeNameOrTable) == "string" then state.themeName = themeNameOrTable end
		if themeData.Accent then
			state.accentColor = themeData.Accent
			accentBar.BackgroundColor3 = themeData.Accent
			if refs.nextThemeBtn then refs.nextThemeBtn.BackgroundColor3 = themeData.Accent end
			if refs.nextThemeBtnStroke then refs.nextThemeBtnStroke.Color = lightenColor(themeData.Accent, 0.35) end
			if refs.resetAllBtn then refs.resetAllBtn.BackgroundColor3 = themeData.Accent end
			if refs.resetAllStroke then refs.resetAllStroke.Color = lightenColor(themeData.Accent, 0.35) end
			if refs.opacityFill then refs.opacityFill.BackgroundColor3 = themeData.Accent end
			refs.rightHandle.BackgroundColor3 = themeData.Accent
			refs.topHandle.BackgroundColor3 = themeData.Accent
			refs.bottomHandle.BackgroundColor3 = themeData.Accent
			if refs.avatarStroke then refs.avatarStroke.Color = themeData.Accent end
			if refs.floatBtn then
				local fs = refs.floatBtn:FindFirstChildOfClass("UIStroke")
				if fs then fs.Color = themeData.Accent end
			end
			for _, f in ipairs(lists.sliderFills) do f.BackgroundColor3 = themeData.Accent end
			for i, b in ipairs(lists.extraActionButtons) do
				b.BackgroundColor3 = themeData.Accent
				if lists.extraActionStrokes[i] then lists.extraActionStrokes[i].Color = lightenColor(themeData.Accent, 0.35) end
			end
			for _, s in ipairs(lists.extraDropdownStrokes) do s.Color = lightenColor(themeData.Accent, 0.35) end
			for _, s in ipairs(lists.extraMultiDropdownStrokes) do s.Color = lightenColor(themeData.Accent, 0.35) end
			for _, s in ipairs(lists.extraKeybindStrokes) do s.Color = lightenColor(themeData.Accent, 0.35) end
		end
		if themeData.PanelBg then
			frame.BackgroundColor3 = themeData.PanelBg
			if refs.floatBtn then refs.floatBtn.BackgroundColor3 = themeData.PanelBg end
		end
		if themeData.HeaderBg then
			state.headerBgColor = themeData.HeaderBg
			headerBar.BackgroundColor3 = themeData.HeaderBg
			headerFix.BackgroundColor3 = themeData.HeaderBg
			for _, b in ipairs(lists.settingUtilityButtons) do b.BackgroundColor3 = themeData.HeaderBg end
			for _, b in ipairs(lists.extraDropdownBtns) do b.BackgroundColor3 = themeData.HeaderBg end
			for _, b in ipairs(lists.extraMultiDropdownBtns) do b.BackgroundColor3 = themeData.HeaderBg end
			for _, ib in ipairs(lists.extraInputBoxes) do if ib:IsA("TextBox") then ib.BackgroundColor3 = themeData.HeaderBg end end
			for _, b in ipairs(lists.extraKeybindBtns) do b.BackgroundColor3 = themeData.HeaderBg end
		end
		if themeData.RowBg then
			state.rowBgColor = themeData.RowBg
			if refs.themeCard then refs.themeCard.BackgroundColor3 = themeData.RowBg end
			if refs.opacityCard then refs.opacityCard.BackgroundColor3 = themeData.RowBg end
			if refs.miscCard then refs.miscCard.BackgroundColor3 = themeData.RowBg end
			if refs.extraSettingCard then refs.extraSettingCard.BackgroundColor3 = themeData.RowBg end
			if refs.statsSettingCard then refs.statsSettingCard.BackgroundColor3 = themeData.RowBg end
			if refs.resetAllCard then refs.resetAllCard.BackgroundColor3 = themeData.RowBg end
			liveStatsBar.BackgroundColor3 = themeData.RowBg
			minimizeBtn.BackgroundColor3 = themeData.RowBg
			if refs.profileCard then refs.profileCard.BackgroundColor3 = themeData.RowBg end
			for _, r in ipairs(lists.sliderRows) do r.BackgroundColor3 = themeData.RowBg end
			for _, r in ipairs(lists.extraToggleRows) do r.BackgroundColor3 = themeData.RowBg end
			for _, r in ipairs(lists.extraActionRows) do r.BackgroundColor3 = themeData.RowBg end
			for _, r in ipairs(lists.extraLabels) do r.BackgroundColor3 = themeData.RowBg end
			for _, r in ipairs(lists.extraSections) do r.BackgroundColor3 = themeData.RowBg end
			for _, r in ipairs(lists.extraParagraphs) do r.BackgroundColor3 = themeData.RowBg end
			for _, r in ipairs(lists.extraColorPickers) do r.BackgroundColor3 = themeData.RowBg end
			for _, r in ipairs(lists.extraDropdowns) do r.BackgroundColor3 = themeData.RowBg end
			for _, r in ipairs(lists.extraMultiDropdowns) do r.BackgroundColor3 = themeData.RowBg end
			for _, r in ipairs(lists.extraKeybinds) do r.BackgroundColor3 = themeData.RowBg end
		end
		if themeData.Stroke then
			state.strokeColor = themeData.Stroke
			refs.panelStroke.Color = themeData.Stroke
			refs.minimizeBtnStroke.Color = lightenColor(themeData.Stroke, 0.25)
			for _, st in ipairs(lists.rowStrokes) do if st and st.Parent then st.Color = lightenColor(themeData.Stroke, 0.2) end end
			for _, st in ipairs(lists.settingUtilityStrokes) do st.Color = lightenColor(themeData.Stroke, 0.25) end
			if refs.profileCard then
				local ps = refs.profileCard:FindFirstChildOfClass("UIStroke")
				if ps then ps.Color = lightenColor(themeData.Stroke, 0.2) end
			end
		end
		for _, fn in ipairs(lists.extraMultiDropdownRefreshers) do fn() end
		refreshSideLightColors()
		refreshAllToggleThemes()
		refreshVisual()
		refreshTabVisual()
		refreshChipVisual()
		if shouldSave ~= false then saveSettingsNow() end
		return true
	end

	function controller:GetTheme() return state.themeName end
	function controller:NextTheme()
		local idx = table.find(ThemeOrder, state.themeName) or 1
		local nextName = ThemeOrder[(idx % #ThemeOrder) + 1]
		self:SetTheme(nextName, true)
		return nextName
	end

	function controller:SetTransparency(percent, shouldSave)
		local pct = math.clamp(tonumber(percent) or 0, 0, 90)
		state.transparencyPercent = pct
		local p = pct / 100
		if refs.opacityFill then refs.opacityFill.Size = UDim2.fromScale(p / 0.9, 1) end
		if refs.opacityLabel then refs.opacityLabel.Text = ("Transparency: %d%%"):format(math.floor(pct + 0.5)) end

		frame.BackgroundTransparency = p
		headerBar.BackgroundTransparency = p
		headerFix.BackgroundTransparency = p
		liveStatsBar.BackgroundTransparency = math.max(p, liveStatsBar.BackgroundTransparency)
		if refs.themeCard then refs.themeCard.BackgroundTransparency = math.max(p, refs.themeCard.BackgroundTransparency) end
		if refs.opacityCard then refs.opacityCard.BackgroundTransparency = math.max(p, refs.opacityCard.BackgroundTransparency) end
		if refs.miscCard then refs.miscCard.BackgroundTransparency = math.max(p, refs.miscCard.BackgroundTransparency) end
		if refs.extraSettingCard then refs.extraSettingCard.BackgroundTransparency = math.max(p, refs.extraSettingCard.BackgroundTransparency) end
		if refs.statsSettingCard then refs.statsSettingCard.BackgroundTransparency = math.max(p, refs.statsSettingCard.BackgroundTransparency) end
		if refs.resetAllCard then refs.resetAllCard.BackgroundTransparency = math.max(p, refs.resetAllCard.BackgroundTransparency) end
		if refs.profileCard then refs.profileCard.BackgroundTransparency = math.max(p, refs.profileCard.BackgroundTransparency) end

		local rowsGroup = {
			lists.extraToggleRows, lists.extraActionRows, lists.extraLabels, lists.extraSections,
			lists.extraParagraphs, lists.extraColorPickers, lists.extraDropdowns, lists.extraMultiDropdowns, lists.extraKeybinds
		}
		for _, grp in ipairs(rowsGroup) do
			for _, r in ipairs(grp) do r.BackgroundTransparency = math.max(p, r.BackgroundTransparency) end
		end
		for idx, sh in ipairs(lists.shadows) do
			sh.BackgroundTransparency = math.clamp(0.3 + (idx - 1) * 0.16 + p * 0.5, 0, 1)
		end
		if shouldSave ~= false then saveSettingsNow() end
	end

	function controller:SetLabelText(idOrHandle, newText)
		if type(idOrHandle) == "table" and type(idOrHandle.SetText) == "function" then idOrHandle:SetText(newText); return true end
		if type(idOrHandle) == "string" and lists.extraLabelSetters[idOrHandle] then lists.extraLabelSetters[idOrHandle](tostring(newText)); return true end
		return false
	end
	function controller:SetToggleValue(k, v, fire) local fn = lists.extraToggleSetters[k] or lists.flagSetters[k]; if fn then fn(v == true, fire == true); return true end; return false end
	function controller:SetSliderValue(k, v, fire) local fn = lists.extraSliderSetters[k] or lists.flagSetters[k]; if fn then fn(v, fire == true); return true end; return false end
	function controller:SetInputValue(k, v, fire) local fn = lists.extraInputSetters[k] or lists.flagSetters[k]; if fn then fn(tostring(v or ""), fire == true); return true end; return false end
	function controller:SetColorValue(k, v, fire) local fn = lists.extraColorSetters[k] or lists.flagSetters[k]; if fn then fn(v, fire == true); return true end; return false end
	function controller:SetDropdownOptions(id, opts, def, fire) local fn = lists.extraDropdownOptionSetters[id]; if fn then fn(opts, def, fire == true); return true end; return false end
	function controller:SetMultiDropdownOptions(id, opts, defs, fire) local fn = lists.extraMultiDropdownOptionSetters[id]; if fn then fn(opts, defs, fire == true); return true end; return false end
	function controller:GetToggleValue(k) return lists.extraToggleStates[k] or lists.flagStore[k] end
	function controller:GetSliderValue(k) return lists.sliderValues[k] or lists.flagStore[k] end
	function controller:GetInputValue(k) return lists.flagStore[k] end
	function controller:GetColorValue(k) return lists.flagStore[k] end
	function controller:GetDropdownValue(k) return lists.extraDropdownValues[k] or lists.flagStore[k] end
	function controller:GetMultiDropdownValue(k) return lists.extraMultiDropdownValues[k] or lists.flagStore[k] end
	function controller:GetKeybindValue(k) return lists.extraKeybindValues[k] or lists.flagStore[k] end
	function controller:SetDropdownValue(id, v) if lists.extraDropdownValues[id] ~= nil then lists.extraDropdownValues[id] = v end end
	function controller:SetMultiDropdownValue(id, v) if lists.extraMultiDropdownValues[id] ~= nil and type(v) == "table" then lists.extraMultiDropdownValues[id] = v end end
	function controller:SetKeybindValue(id, v) if lists.extraKeybindValues[id] ~= nil then lists.extraKeybindValues[id] = v end end

	function controller:ResetAll(fireCallbacks)
		local shouldFire = fireCallbacks ~= false
		controller:SetActiveState(cfg.initialState, shouldFire)
		local resetGroups = {
			lists.extraToggleResetters, lists.extraInputResetters, lists.extraColorResetters,
			lists.extraDropdownResetters, lists.extraMultiDropdownResetters, lists.extraKeybindResetters, lists.sliderResetters
		}
		for _, grp in ipairs(resetGroups) do
			for _, fn in ipairs(grp) do fn(shouldFire) end
		end
		for _, fn in ipairs(lists.extraOnceResetters) do fn() end
		saveSettingsNow()
		notify("Semua komponen direset ke default")
	end

	-- Components
	function controller:AddSection(secOpts)
		secOpts = secOpts or {}
		local title = tostring(secOpts.Title or secOpts.Name or secOpts.Label or "Section")
		local targetTab = resolveTargetTab(secOpts.Tab)
		local rowHeight = 22

		local f = Instance.new("Frame")
		f.Name = "Section_" .. title
		f.Size = UDim2.new(1, -6, 0, rowHeight)
		f.BackgroundColor3 = state.rowBgColor
		f.BackgroundTransparency = 0.25
		f.BorderSizePixel = 0
		f.ZIndex = 4
		f.Parent = targetTab.Page
		addCorner(f, 6)
		table.insert(lists.rowStrokes, addStroke(f, lightenColor(state.strokeColor or DefaultTheme.Stroke, 0.15), 1))
		table.insert(lists.extraSections, f)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -14, 1, 0)
		lbl.Position = UDim2.fromOffset(8, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = string.upper(title)
		lbl.TextColor3 = lightenColor(state.accentColor, 0.35)
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 9
		lbl.ZIndex = 5
		lbl.Parent = f

		registerTabItem(targetTab, f, rowHeight)
		repositionTabItems(targetTab)
		return f
	end

	function controller:AddParagraph(paraOpts)
		paraOpts = paraOpts or {}
		local id = paraOpts.Id or ("Paragraph_" .. tostring(os.clock()))
		local pTitle = tostring(paraOpts.Title or paraOpts.Name or "Info")
		local pContent = tostring(paraOpts.Content or paraOpts.Text or "")
		local targetTab = resolveTargetTab(paraOpts.Tab)
		local rowHeight = math.clamp(24 + math.max(1, math.ceil(#pContent / 36)) * 13, 38, 120)

		local pRow = Instance.new("Frame")
		pRow.Name = "Paragraph_" .. id
		pRow.Size = UDim2.new(1, -6, 0, rowHeight)
		pRow.BackgroundColor3 = state.rowBgColor
		pRow.BorderSizePixel = 0
		pRow.ZIndex = 4
		pRow.Parent = targetTab.Page
		addCorner(pRow, 8)
		table.insert(lists.rowStrokes, addStroke(pRow, lightenColor(state.strokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(lists.extraParagraphs, pRow)

		local tLbl = Instance.new("TextLabel")
		tLbl.Size = UDim2.new(1, -18, 0, 15)
		tLbl.Position = UDim2.fromOffset(10, 5)
		tLbl.BackgroundTransparency = 1
		tLbl.Text = pTitle
		tLbl.TextColor3 = DefaultTheme.TextMain
		tLbl.TextXAlignment = Enum.TextXAlignment.Left
		tLbl.TextTruncate = Enum.TextTruncate.AtEnd
		tLbl.Font = Enum.Font.GothamBold
		tLbl.TextSize = 11
		tLbl.ZIndex = 5
		tLbl.Parent = pRow

		local cLbl = Instance.new("TextLabel")
		cLbl.Size = UDim2.new(1, -18, 1, -23)
		cLbl.Position = UDim2.fromOffset(10, 20)
		cLbl.BackgroundTransparency = 1
		cLbl.Text = pContent
		cLbl.TextColor3 = DefaultTheme.TextMuted
		cLbl.TextWrapped = true
		cLbl.TextXAlignment = Enum.TextXAlignment.Left
		cLbl.TextYAlignment = Enum.TextYAlignment.Top
		cLbl.Font = Enum.Font.Gotham
		cLbl.TextSize = 10
		cLbl.ZIndex = 5
		cLbl.Parent = pRow

		registerTabItem(targetTab, pRow, rowHeight)
		repositionTabItems(targetTab)
		return {
			Id = id,
			Set = function(_, newOpts)
				if type(newOpts) == "table" then
					if newOpts.Title then tLbl.Text = tostring(newOpts.Title) end
					if newOpts.Content then cLbl.Text = tostring(newOpts.Content) end
				else
					cLbl.Text = tostring(newOpts or "")
				end
			end,
		}
	end

	function controller:AddLabel(labelOpts)
		labelOpts = labelOpts or {}
		local id = labelOpts.Id or ("Label_" .. tostring(os.clock()))
		local text = labelOpts.Text or labelOpts.Name or "Info"
		local targetTab = resolveTargetTab(labelOpts.Tab)
		local rowHeight = 28

		local lRow = Instance.new("Frame")
		lRow.Name = "Label_" .. id
		lRow.Size = UDim2.new(1, -6, 0, rowHeight)
		lRow.BackgroundColor3 = state.rowBgColor
		lRow.BorderSizePixel = 0
		lRow.ZIndex = 4
		lRow.Parent = targetTab.Page
		addCorner(lRow, 8)
		table.insert(lists.rowStrokes, addStroke(lRow, lightenColor(state.strokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(lists.extraLabels, lRow)

		local lText = Instance.new("TextLabel")
		lText.Size = UDim2.new(1, -20, 1, 0)
		lText.Position = UDim2.fromOffset(10, 0)
		lText.BackgroundTransparency = 1
		lText.Text = text
		lText.TextColor3 = DefaultTheme.TextMuted
		lText.TextXAlignment = Enum.TextXAlignment.Left
		lText.TextTruncate = Enum.TextTruncate.AtEnd
		lText.Font = Enum.Font.GothamSemibold
		lText.TextSize = 11
		lText.ZIndex = 5
		lText.Parent = lRow

		local function setLabelTextInternal(newText) lText.Text = tostring(newText) end
		lists.extraLabelSetters[id] = setLabelTextInternal
		registerTabItem(targetTab, lRow, rowHeight)
		repositionTabItems(targetTab)
		return { Id = id, SetText = function(_, nt) setLabelTextInternal(nt) end }
	end

	function controller:AddToggle(toggleOpts)
		toggleOpts = toggleOpts or {}
		local id = toggleOpts.Id or ("Toggle_" .. tostring(os.clock()))
		local flag = toggleOpts.Flag or id
		local text = toggleOpts.Label or toggleOpts.Name or "Feature"
		local onText = toggleOpts.OnText or "ON"
		local offText = toggleOpts.OffText or "OFF"
		local defaultState = ((toggleOpts.Default ~= nil) and toggleOpts.Default or (toggleOpts.CurrentValue == true)) == true
		local savedVal = getSavedFlag(flag)
		local currentState = (type(savedVal) == "boolean") and savedVal or defaultState
		local onChanged = toggleOpts.OnChange or toggleOpts.Callback
		local targetTab = resolveTargetTab(toggleOpts.Tab)
		local rowHeight = 42

		local tRow = Instance.new("Frame")
		tRow.Name = "Toggle_" .. id
		tRow.Size = UDim2.new(1, -6, 0, rowHeight)
		tRow.BackgroundColor3 = state.rowBgColor
		tRow.BorderSizePixel = 0
		tRow.ZIndex = 4
		tRow.Parent = targetTab.Page
		addCorner(tRow, 9)
		local tRowStroke = addStroke(tRow, lightenColor(state.strokeColor or DefaultTheme.Stroke, 0.2), 1.2)
		table.insert(lists.rowStrokes, tRowStroke)
		table.insert(lists.extraToggleRows, tRow)
		local tRippleClip = createRippleClip(tRow)

		local tGlow = Instance.new("Frame")
		tGlow.Size = UDim2.new(0, 3, 1, -10)
		tGlow.Position = UDim2.fromOffset(4, 5)
		tGlow.BackgroundColor3 = lightenColor(state.accentColor, 0.32)
		tGlow.BackgroundTransparency = currentState and 0.15 or 1
		tGlow.BorderSizePixel = 0
		tGlow.ZIndex = 5
		tGlow.Parent = tRow
		addCorner(tGlow, 2)

		local tLabel = Instance.new("TextLabel")
		tLabel.Size = UDim2.new(1, -94, 1, 0)
		tLabel.Position = UDim2.fromOffset(13, 0)
		tLabel.BackgroundTransparency = 1
		tLabel.Text = text
		tLabel.TextColor3 = DefaultTheme.TextMain
		tLabel.TextXAlignment = Enum.TextXAlignment.Left
		tLabel.Font = Enum.Font.GothamSemibold
		tLabel.TextSize = 12
		tLabel.ZIndex = 5
		tLabel.Parent = tRow

		local tBtn, tStroke, tLip = createSlim3DToggleButton(tRow, 64, 24, UDim2.new(1, -74, 0.5, -13))
		local entry = {
			btn = tBtn, stroke = tStroke, lip = tLip, rowStroke = tRowStroke, glowStrip = tGlow,
			onText = onText, offText = offText, getActive = function() return currentState end,
		}
		table.insert(lists.toggleStyleEntries, entry)
		table.insert(lists.activeGlowStrips, { strip = tGlow, getActive = function() return currentState end })

		attachButtonBounce(tBtn, {
			ScaleMultiplier = 0.85, DownColor = Color3.fromRGB(42, 46, 62), Lip = tLip,
			GetReleaseColor = function() return currentState and state.accentColor or (state.headerBgColor or DefaultTheme.OffBg) end,
		})

		local function setToggleInternal(nextState, shouldNotify, shouldFire, shouldSave)
			currentState = nextState == true
			styleToggleState(entry, currentState)
			lists.extraToggleStates[id] = currentState
			writeFlagValue(flag, currentState)
			if shouldSave ~= false then saveSettingsNow() end
			if shouldNotify then notify(text .. (currentState and (" " .. onText) or (" " .. offText))) end
			if shouldFire and type(onChanged) == "function" then task.spawn(safeCall, onChanged, currentState) end
		end

		styleToggleState(entry, currentState)
		lists.extraToggleStates[id] = currentState
		writeFlagValue(flag, currentState)
		if type(onChanged) == "function" and currentState then task.defer(safeCall, onChanged, currentState) end

		local setterFn = function(nextState, shouldFire) setToggleInternal(nextState, false, shouldFire, true) end
		lists.extraToggleSetters[id] = setterFn
		lists.flagSetters[flag] = setterFn

		tBtn.MouseButton1Click:Connect(function()
			spawnRipple(tRippleClip, nil)
			setToggleInternal(not currentState, true, true, true)
		end)
		table.insert(lists.extraToggleResetters, function(shouldFire) setToggleInternal(defaultState, false, shouldFire, false) end)

		registerTabItem(targetTab, tRow, rowHeight)
		repositionTabItems(targetTab)
		return id
	end

	function controller:AddButton(btnOpts)
		btnOpts = btnOpts or {}
		local id = btnOpts.Id or ("Button_" .. tostring(os.clock()))
		local text = btnOpts.Label or btnOpts.Name or "Action"
		local btnText = btnOpts.ButtonText or "Run"
		local onClick = btnOpts.OnClick or btnOpts.Callback
		local targetTab = resolveTargetTab(btnOpts.Tab)
		local rowHeight = 38

		local aRow = Instance.new("Frame")
		aRow.Name = "Button_" .. id
		aRow.Size = UDim2.new(1, -6, 0, rowHeight)
		aRow.BackgroundColor3 = state.rowBgColor
		aRow.BorderSizePixel = 0
		aRow.ZIndex = 4
		aRow.Parent = targetTab.Page
		addCorner(aRow, 9)
		table.insert(lists.rowStrokes, addStroke(aRow, lightenColor(state.strokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(lists.extraActionRows, aRow)
		local aRippleClip = createRippleClip(aRow)

		local aLabel = Instance.new("TextLabel")
		aLabel.Size = UDim2.new(1, -92, 1, 0)
		aLabel.Position = UDim2.fromOffset(12, 0)
		aLabel.BackgroundTransparency = 1
		aLabel.Text = text
		aLabel.TextColor3 = DefaultTheme.TextMain
		aLabel.TextXAlignment = Enum.TextXAlignment.Left
		aLabel.Font = Enum.Font.GothamSemibold
		aLabel.TextSize = 12
		aLabel.ZIndex = 5
		aLabel.Parent = aRow

		local aBtn = Instance.new("TextButton")
		aBtn.Size = UDim2.fromOffset(70, 24)
		aBtn.Position = UDim2.new(1, -80, 0.5, -12)
		aBtn.BackgroundColor3 = state.accentColor
		aBtn.Text = btnText
		aBtn.TextColor3 = DefaultTheme.TextMain
		aBtn.Font = Enum.Font.GothamBold
		aBtn.TextSize = 10
		aBtn.BorderSizePixel = 0
		aBtn.AutoButtonColor = false
		aBtn.ZIndex = 6
		aBtn.Parent = aRow
		addCorner(aBtn, 6)
		local aStroke = addStroke(aBtn, lightenColor(state.accentColor, 0.35), 1.3)
		table.insert(lists.extraActionButtons, aBtn)
		table.insert(lists.extraActionStrokes, aStroke)

		attachButtonBounce(aBtn, {
			ScaleMultiplier = 0.85, DownColor = Color3.fromRGB(42, 46, 62),
			GetReleaseColor = function() return state.accentColor end,
		})
		aBtn.MouseButton1Click:Connect(function()
			spawnRipple(aRippleClip, nil)
			if type(onClick) == "function" then task.spawn(safeCall, onClick) end
		end)

		registerTabItem(targetTab, aRow, rowHeight)
		repositionTabItems(targetTab)
		return id
	end

	function controller:AddOnceButton(onceOpts)
		onceOpts = onceOpts or {}
		local id = onceOpts.Id or ("Once_" .. tostring(os.clock()))
		local text = onceOpts.Label or onceOpts.Name or "Run Once"
		local btnText = onceOpts.ButtonText or "Once"
		local doneText = onceOpts.DoneText or "Done"
		local lockAfterClick = onceOpts.LockAfterClick ~= false
		local onClick = onceOpts.OnClick or onceOpts.Callback
		local targetTab = resolveTargetTab(onceOpts.Tab)
		local rowHeight = 38
		local triggered = false

		local oRow = Instance.new("Frame")
		oRow.Name = "Once_" .. id
		oRow.Size = UDim2.new(1, -6, 0, rowHeight)
		oRow.BackgroundColor3 = state.rowBgColor
		oRow.BorderSizePixel = 0
		oRow.ZIndex = 4
		oRow.Parent = targetTab.Page
		addCorner(oRow, 9)
		table.insert(lists.rowStrokes, addStroke(oRow, lightenColor(state.strokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(lists.extraActionRows, oRow)
		local oRippleClip = createRippleClip(oRow)

		local oLabel = Instance.new("TextLabel")
		oLabel.Size = UDim2.new(1, -92, 1, 0)
		oLabel.Position = UDim2.fromOffset(12, 0)
		oLabel.BackgroundTransparency = 1
		oLabel.Text = text
		oLabel.TextColor3 = DefaultTheme.TextMain
		oLabel.TextXAlignment = Enum.TextXAlignment.Left
		oLabel.Font = Enum.Font.GothamSemibold
		oLabel.TextSize = 12
		oLabel.ZIndex = 5
		oLabel.Parent = oRow

		local oBtn = Instance.new("TextButton")
		oBtn.Size = UDim2.fromOffset(70, 24)
		oBtn.Position = UDim2.new(1, -80, 0.5, -12)
		oBtn.BackgroundColor3 = state.accentColor
		oBtn.Text = btnText
		oBtn.TextColor3 = DefaultTheme.TextMain
		oBtn.Font = Enum.Font.GothamBold
		oBtn.TextSize = 10
		oBtn.BorderSizePixel = 0
		oBtn.AutoButtonColor = false
		oBtn.ZIndex = 6
		oBtn.Parent = oRow
		addCorner(oBtn, 6)
		local oStroke = addStroke(oBtn, lightenColor(state.accentColor, 0.35), 1.3)
		table.insert(lists.extraActionButtons, oBtn)
		table.insert(lists.extraActionStrokes, oStroke)

		attachButtonBounce(oBtn, {
			ScaleMultiplier = 0.85, DownColor = Color3.fromRGB(42, 46, 62),
			GetReleaseColor = function() return triggered and (state.headerBgColor or DefaultTheme.OffBg) or state.accentColor end,
		})

		local function resetOnce()
			triggered = false
			oBtn.Text = btnText
			oBtn.BackgroundColor3 = state.accentColor
			oBtn.TextColor3 = DefaultTheme.TextMain
			oStroke.Color = lightenColor(state.accentColor, 0.35)
		end
		table.insert(lists.extraOnceResetters, resetOnce)

		oBtn.MouseButton1Click:Connect(function()
			if triggered and lockAfterClick then return end
			triggered = true
			spawnRipple(oRippleClip, nil)
			if lockAfterClick then
				oBtn.Text = doneText
				oBtn.BackgroundColor3 = state.headerBgColor or DefaultTheme.OffBg
				oBtn.TextColor3 = DefaultTheme.TextMuted
				oStroke.Color = lightenColor(state.strokeColor or DefaultTheme.Stroke, 0.2)
			end
			if type(onClick) == "function" then task.spawn(safeCall, onClick) end
		end)

		registerTabItem(targetTab, oRow, rowHeight)
		repositionTabItems(targetTab)
		return { Id = id, Reset = resetOnce }
	end

	function controller:AddInput(inputOpts)
		inputOpts = inputOpts or {}
		local id = inputOpts.Id or ("Input_" .. tostring(os.clock()))
		local flag = inputOpts.Flag or id
		local labelStr = inputOpts.Label or inputOpts.Name or "Input"
		local defaultStr = tostring(inputOpts.Default or inputOpts.CurrentValue or "")
		local savedVal = getSavedFlag(flag)
		local currentStr = (type(savedVal) == "string") and savedVal or defaultStr
		local placeholderStr = tostring(inputOpts.Placeholder or inputOpts.PlaceholderText or "Ketik di sini...")
		local numericOnly = inputOpts.NumericOnly == true
		local clearOnFocus = inputOpts.ClearOnFocus == true
		local onChanged = inputOpts.OnChange or inputOpts.Callback
		local targetTab = resolveTargetTab(inputOpts.Tab)
		local rowHeight = 38

		local iRow = Instance.new("Frame")
		iRow.Name = "Input_" .. id
		iRow.Size = UDim2.new(1, -6, 0, rowHeight)
		iRow.BackgroundColor3 = state.rowBgColor
		iRow.BorderSizePixel = 0
		iRow.ZIndex = 4
		iRow.Parent = targetTab.Page
		addCorner(iRow, 9)
		table.insert(lists.rowStrokes, addStroke(iRow, lightenColor(state.strokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(lists.extraActionRows, iRow)

		local iLabel = Instance.new("TextLabel")
		iLabel.Size = UDim2.new(0.45, -14, 1, 0)
		iLabel.Position = UDim2.fromOffset(12, 0)
		iLabel.BackgroundTransparency = 1
		iLabel.Text = labelStr
		iLabel.TextColor3 = DefaultTheme.TextMain
		iLabel.TextXAlignment = Enum.TextXAlignment.Left
		iLabel.TextTruncate = Enum.TextTruncate.AtEnd
		iLabel.Font = Enum.Font.GothamSemibold
		iLabel.TextSize = 11
		iLabel.ZIndex = 5
		iLabel.Parent = iRow

		local iBox = Instance.new("TextBox")
		iBox.Size = UDim2.new(0.52, -6, 0, 24)
		iBox.Position = UDim2.new(0.48, 0, 0.5, -12)
		iBox.BackgroundColor3 = state.headerBgColor or DefaultTheme.HeaderBg
		iBox.Text = currentStr
		iBox.PlaceholderText = placeholderStr
		iBox.PlaceholderColor3 = DefaultTheme.TextMuted
		iBox.TextColor3 = DefaultTheme.TextMain
		iBox.ClearTextOnFocus = clearOnFocus
		iBox.Font = Enum.Font.GothamSemibold
		iBox.TextSize = 10
		iBox.TextTruncate = Enum.TextTruncate.AtEnd
		iBox.BorderSizePixel = 0
		iBox.ZIndex = 6
		iBox.Parent = iRow
		addCorner(iBox, 6)
		addStroke(iBox, lightenColor(state.strokeColor or DefaultTheme.Stroke, 0.25), 1.2)
		table.insert(lists.extraInputBoxes, iBox)
		writeFlagValue(flag, currentStr)

		local function applyInputText(txt, shouldFire, shouldSave)
			local finalTxt = tostring(txt or "")
			if numericOnly then finalTxt = string.match(finalTxt, "%-?%d*%.?%d*") or "" end
			currentStr, iBox.Text = finalTxt, finalTxt
			writeFlagValue(flag, finalTxt)
			if shouldSave ~= false then saveSettingsNow() end
			if shouldFire and type(onChanged) == "function" then task.spawn(safeCall, onChanged, finalTxt) end
		end

		iBox.FocusLost:Connect(function() applyInputText(iBox.Text, true, true) end)
		local setterFn = function(nt, fire) applyInputText(nt, fire, true) end
		lists.extraInputSetters[id] = setterFn
		lists.flagSetters[flag] = setterFn
		table.insert(lists.extraInputResetters, function(fire) applyInputText(defaultStr, fire, false) end)

		registerTabItem(targetTab, iRow, rowHeight)
		repositionTabItems(targetTab)
		return id
	end

	function controller:AddColorPicker(cpOpts)
		cpOpts = cpOpts or {}
		local id = cpOpts.Id or ("ColorPicker_" .. tostring(os.clock()))
		local flag = cpOpts.Flag or id
		local labelStr = cpOpts.Label or cpOpts.Name or "Color"
		local defaultColor = tableToColor(cpOpts.Default or cpOpts.Color, state.accentColor)
		local savedColor = getSavedFlag(flag)
		local currentColor = typeof(savedColor) == "Color3" and savedColor or defaultColor
		local onChanged = cpOpts.OnChange or cpOpts.Callback
		local targetTab = resolveTargetTab(cpOpts.Tab)
		local closedH, openH, isOpen = 38, 74, false

		local cRow = Instance.new("Frame")
		cRow.Name = "ColorPicker_" .. id
		cRow.Size = UDim2.new(1, -6, 0, closedH)
		cRow.BackgroundColor3 = state.rowBgColor
		cRow.BorderSizePixel = 0
		cRow.ClipsDescendants = true
		cRow.ZIndex = 4
		cRow.Parent = targetTab.Page
		addCorner(cRow, 9)
		table.insert(lists.rowStrokes, addStroke(cRow, lightenColor(state.strokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(lists.extraColorPickers, cRow)

		local cLabel = Instance.new("TextLabel")
		cLabel.Size = UDim2.new(1, -106, 0, closedH)
		cLabel.Position = UDim2.fromOffset(12, 0)
		cLabel.BackgroundTransparency = 1
		cLabel.Text = labelStr
		cLabel.TextColor3 = DefaultTheme.TextMain
		cLabel.TextXAlignment = Enum.TextXAlignment.Left
		cLabel.TextTruncate = Enum.TextTruncate.AtEnd
		cLabel.Font = Enum.Font.GothamSemibold
		cLabel.TextSize = 11
		cLabel.ZIndex = 5
		cLabel.Parent = cRow

		local swatchBtn = Instance.new("TextButton")
		swatchBtn.Size = UDim2.fromOffset(78, 24)
		swatchBtn.Position = UDim2.new(1, -88, 0, 7)
		swatchBtn.BackgroundColor3 = currentColor
		swatchBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		swatchBtn.Font = Enum.Font.GothamBold
		swatchBtn.TextSize = 10
		swatchBtn.BorderSizePixel = 0
		swatchBtn.AutoButtonColor = false
		swatchBtn.ZIndex = 6
		swatchBtn.Parent = cRow
		addCorner(swatchBtn, 6)
		addStroke(swatchBtn, lightenColor(state.strokeColor or DefaultTheme.Stroke, 0.3), 1.2)

		local paletteHolder = Instance.new("Frame")
		paletteHolder.Size = UDim2.new(1, -16, 0, 26)
		paletteHolder.Position = UDim2.fromOffset(8, 42)
		paletteHolder.BackgroundTransparency = 1
		paletteHolder.ZIndex = 6
		paletteHolder.Parent = cRow

		local pLayout = Instance.new("UIListLayout")
		pLayout.FillDirection = Enum.FillDirection.Horizontal
		pLayout.Padding = UDim.new(0, 4)
		pLayout.SortOrder = Enum.SortOrder.LayoutOrder
		pLayout.Parent = paletteHolder

		local function setColorInternal(colVal, shouldFire, shouldSave)
			local c = tableToColor(colVal, defaultColor)
			currentColor = c
			swatchBtn.BackgroundColor3 = c
			swatchBtn.Text = ("#%02X%02X%02X"):format(
				math.floor(c.R * 255 + 0.5),
				math.floor(c.G * 255 + 0.5),
				math.floor(c.B * 255 + 0.5)
			)
			writeFlagValue(flag, c)
			if shouldSave ~= false then saveSettingsNow() end
			if shouldFire and type(onChanged) == "function" then task.spawn(safeCall, onChanged, c) end
		end

		local presets = {
			Color3.fromRGB(239, 68, 68), Color3.fromRGB(249, 115, 22), Color3.fromRGB(234, 179, 8),
			Color3.fromRGB(16, 185, 129), Color3.fromRGB(34, 211, 238), Color3.fromRGB(88, 138, 255),
			Color3.fromRGB(170, 100, 255), Color3.fromRGB(244, 114, 182), Color3.fromRGB(240, 244, 250),
			Color3.fromRGB(30, 34, 45),
		}
		for idx, pCol in ipairs(presets) do
			local pBtn = Instance.new("TextButton")
			pBtn.Name = "Preset_" .. tostring(idx)
			pBtn.LayoutOrder = idx
			pBtn.Size = UDim2.new(0.1, -4, 1, 0)
			pBtn.BackgroundColor3 = pCol
			pBtn.Text = ""
			pBtn.BorderSizePixel = 0
			pBtn.AutoButtonColor = false
			pBtn.ZIndex = 7
			pBtn.Parent = paletteHolder
			addCorner(pBtn, 4)
			addStroke(pBtn, Color3.fromRGB(255, 255, 255), 1)
			pBtn.MouseButton1Click:Connect(function() setColorInternal(pCol, true, true) end)
		end

		swatchBtn.MouseButton1Click:Connect(function()
			isOpen = not isOpen
			cRow.Size = UDim2.new(1, -6, 0, isOpen and openH or closedH)
			repositionTabItems(targetTab)
		end)

		setColorInternal(currentColor, false, false)
		if type(onChanged) == "function" then task.defer(safeCall, onChanged, currentColor) end

		local setterFn = function(nc, fire) setColorInternal(nc, fire, true) end
		lists.extraColorSetters[id] = setterFn
		lists.flagSetters[flag] = setterFn
		table.insert(lists.extraColorResetters, function(fire)
			isOpen = false
			cRow.Size = UDim2.new(1, -6, 0, closedH)
			setColorInternal(defaultColor, fire, false)
			repositionTabItems(targetTab)
		end)

		registerTabItem(targetTab, cRow, closedH)
		repositionTabItems(targetTab)
		return id
	end

	function controller:AddSlider(sliderOpts)
		sliderOpts = sliderOpts or {}
		local id = sliderOpts.Id or ("Slider_" .. tostring(os.clock()))
		local flag = sliderOpts.Flag or id
		local text = sliderOpts.Label or sliderOpts.Name or "Value"
		local minVal = tonumber(sliderOpts.Min) or 0
		local maxVal = tonumber(sliderOpts.Max) or 100
		local increment = tonumber(sliderOpts.Increment) or 1
		local rawDefault = (sliderOpts.Default ~= nil) and sliderOpts.Default or ((sliderOpts.CurrentValue ~= nil) and sliderOpts.CurrentValue or minVal)
		local defaultVal = roundStep(rawDefault, increment, minVal, maxVal)
		local savedVal = getSavedFlag(flag)
		local currentVal = (type(savedVal) == "number") and roundStep(savedVal, increment, minVal, maxVal) or defaultVal
		local suffix = sliderOpts.Suffix or ""
		local onChange = sliderOpts.OnChange or sliderOpts.Callback
		local targetTab = resolveTargetTab(sliderOpts.Tab)
		local rowHeight = 36

		lists.sliderValues[id] = currentVal
		writeFlagValue(flag, currentVal)

		local sRow = Instance.new("Frame")
		sRow.Name = "Slider_" .. id
		sRow.Size = UDim2.new(1, -6, 0, rowHeight)
		sRow.BackgroundColor3 = state.rowBgColor
		sRow.BorderSizePixel = 0
		sRow.ZIndex = 4
		sRow.Parent = targetTab.Page
		addCorner(sRow, 8)
		table.insert(lists.rowStrokes, addStroke(sRow, lightenColor(state.strokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(lists.sliderRows, sRow)

		local sLabel = Instance.new("TextLabel")
		sLabel.Size = UDim2.new(1, -16, 0, 16)
		sLabel.Position = UDim2.fromOffset(8, 2)
		sLabel.BackgroundTransparency = 1
		sLabel.Text = text .. ": " .. tostring(currentVal) .. suffix
		sLabel.TextColor3 = DefaultTheme.TextMain
		sLabel.TextXAlignment = Enum.TextXAlignment.Left
		sLabel.Font = Enum.Font.Gotham
		sLabel.TextSize = 11
		sLabel.ZIndex = 5
		sLabel.Parent = sRow

		local trackBar = Instance.new("Frame")
		trackBar.Size = UDim2.new(1, -16, 0, 5)
		trackBar.Position = UDim2.fromOffset(8, 23)
		trackBar.BackgroundColor3 = DefaultTheme.Stroke
		trackBar.BorderSizePixel = 0
		trackBar.ZIndex = 5
		trackBar.Parent = sRow
		addCorner(trackBar, 3)

		local fillBar = Instance.new("Frame")
		local ratio = (maxVal > minVal) and ((currentVal - minVal) / (maxVal - minVal)) or 0
		fillBar.Size = UDim2.fromScale(math.clamp(ratio, 0, 1), 1)
		fillBar.BackgroundColor3 = accentBar.BackgroundColor3
		fillBar.BorderSizePixel = 0
		fillBar.ZIndex = 6
		fillBar.Parent = trackBar
		addCorner(fillBar, 3)
		table.insert(lists.sliderFills, fillBar)

		local function setSliderVal(val, shouldFire, shouldSave)
			local snapped = roundStep(val, increment, minVal, maxVal)
			local r = (maxVal > minVal) and ((snapped - minVal) / (maxVal - minVal)) or 0
			fillBar.Size = UDim2.fromScale(math.clamp(r, 0, 1), 1)
			sLabel.Text = text .. ": " .. tostring(snapped) .. suffix
			currentVal = snapped
			lists.sliderValues[id] = snapped
			writeFlagValue(flag, snapped)
			if shouldSave ~= false then saveSettingsNow() end
			if shouldFire ~= false and type(onChange) == "function" then safeCall(onChange, snapped) end
		end

		if type(onChange) == "function" then task.defer(safeCall, onChange, currentVal) end
		local setterFn = function(v, fire) setSliderVal(v, fire, true) end
		lists.extraSliderSetters[id] = setterFn
		lists.flagSetters[flag] = setterFn
		table.insert(lists.sliderResetters, function(fire) setSliderVal(defaultVal, fire, false) end)

		local draggingSlider = nil
		local function applyX(xPos)
			local r = math.clamp((xPos - trackBar.AbsolutePosition.X) / math.max(trackBar.AbsoluteSize.X, 1), 0, 1)
			setSliderVal(minVal + (maxVal - minVal) * r, true, true)
		end

		sRow.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				draggingSlider = input
				applyX(input.Position.X)
			end
		end)
		track(UIS.InputChanged:Connect(function(input)
			if not draggingSlider then return end
			if input == draggingSlider or (draggingSlider.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
				applyX(input.Position.X)
			end
		end))
		track(UIS.InputEnded:Connect(function(input)
			if draggingSlider == input then draggingSlider = nil end
		end))

		registerTabItem(targetTab, sRow, rowHeight)
		repositionTabItems(targetTab)
		return id
	end

	function controller:AddDropdown(dropOpts)
		dropOpts = dropOpts or {}
		local id = dropOpts.Id or ("Dropdown_" .. tostring(os.clock()))
		local flag = dropOpts.Flag or id
		local labelStr = dropOpts.Label or dropOpts.Name or "Select"
		local initialOptions = type(dropOpts.Options) == "table" and dropOpts.Options or { "Option 1", "Option 2" }
		local optionsList = {}
		for _, v in ipairs(initialOptions) do table.insert(optionsList, v) end
		local defaultVal = dropOpts.Default or dropOpts.CurrentOption or optionsList[1] or "None"
		local savedVal = getSavedFlag(flag)
		local selectedVal = (savedVal ~= nil) and savedVal or defaultVal
		local searchable = dropOpts.Searchable ~= false
		local onChanged = dropOpts.OnChange or dropOpts.Callback
		local targetTab = resolveTargetTab(dropOpts.Tab)

		lists.extraDropdownValues[id] = selectedVal
		writeFlagValue(flag, selectedVal)

		local closedHeight, searchHeight, optionBtnHeight = 40, searchable and 24 or 0, 22
		local isOpen, filterQuery = false, ""

		local dContainer = Instance.new("Frame")
		dContainer.Name = "Dropdown_" .. id
		dContainer.Size = UDim2.new(1, -6, 0, closedHeight)
		dContainer.BackgroundColor3 = state.rowBgColor
		dContainer.BorderSizePixel = 0
		dContainer.ClipsDescendants = true
		dContainer.ZIndex = 4
		dContainer.Parent = targetTab.Page
		addCorner(dContainer, 9)
		table.insert(lists.rowStrokes, addStroke(dContainer, lightenColor(state.strokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(lists.extraDropdowns, dContainer)

		local dLabel = Instance.new("TextLabel")
		dLabel.Size = UDim2.new(0.45, -10, 0, closedHeight)
		dLabel.Position = UDim2.fromOffset(12, 0)
		dLabel.BackgroundTransparency = 1
		dLabel.Text = labelStr
		dLabel.TextColor3 = DefaultTheme.TextMain
		dLabel.TextXAlignment = Enum.TextXAlignment.Left
		dLabel.TextTruncate = Enum.TextTruncate.AtEnd
		dLabel.Font = Enum.Font.GothamSemibold
		dLabel.TextSize = 11
		dLabel.ZIndex = 5
		dLabel.Parent = dContainer

		local dBtn = Instance.new("TextButton")
		dBtn.Size = UDim2.new(0.52, -6, 0, 24)
		dBtn.Position = UDim2.new(0.48, 0, 0, 8)
		dBtn.BackgroundColor3 = state.headerBgColor or DefaultTheme.HeaderBg
		dBtn.Text = tostring(selectedVal) .. " ▾"
		dBtn.TextColor3 = DefaultTheme.TextMain
		dBtn.Font = Enum.Font.GothamBold
		dBtn.TextSize = 10
		dBtn.TextTruncate = Enum.TextTruncate.AtEnd
		dBtn.BorderSizePixel = 0
		dBtn.AutoButtonColor = false
		dBtn.ZIndex = 6
		dBtn.Parent = dContainer
		addCorner(dBtn, 6)
		local dStroke = addStroke(dBtn, lightenColor(state.accentColor, 0.35), 1.2)
		table.insert(lists.extraDropdownBtns, dBtn)
		table.insert(lists.extraDropdownStrokes, dStroke)
		attachButtonBounce(dBtn, { ScaleMultiplier = 0.85, DownColor = Color3.fromRGB(42, 46, 62), GetReleaseColor = function() return state.headerBgColor or DefaultTheme.HeaderBg end })

		local searchBox = nil
		if searchable then
			searchBox = Instance.new("TextBox")
			searchBox.Name = "SearchFilter"
			searchBox.Size = UDim2.new(1, -16, 0, 20)
			searchBox.Position = UDim2.fromOffset(8, closedHeight + 2)
			searchBox.BackgroundColor3 = state.headerBgColor or DefaultTheme.HeaderBg
			searchBox.Text = ""
			searchBox.PlaceholderText = "Filter opsi..."
			searchBox.PlaceholderColor3 = DefaultTheme.TextMuted
			searchBox.TextColor3 = DefaultTheme.TextMain
			searchBox.ClearTextOnFocus = false
			searchBox.Font = Enum.Font.Gotham
			searchBox.TextSize = 10
			searchBox.BorderSizePixel = 0
			searchBox.ZIndex = 22
			searchBox.Parent = dContainer
			addCorner(searchBox, 5)
			addStroke(searchBox, lightenColor(state.strokeColor or DefaultTheme.Stroke, 0.25), 1)
			table.insert(lists.extraInputBoxes, searchBox)
		end

		local listHolder = Instance.new("Frame")
		listHolder.Size = UDim2.new(1, -16, 0, #optionsList * (optionBtnHeight + 3))
		listHolder.Position = UDim2.fromOffset(8, closedHeight + searchHeight + 4)
		listHolder.BackgroundTransparency = 1
		listHolder.ZIndex = 21
		listHolder.Parent = dContainer

		local listLayout = Instance.new("UIListLayout")
		listLayout.FillDirection = Enum.FillDirection.Vertical
		listLayout.Padding = UDim.new(0, 3)
		listLayout.SortOrder = Enum.SortOrder.LayoutOrder
		listLayout.Parent = listHolder

		local optionEntries = {}

		local function applyDropdownOpenState()
			local q = string.lower(filterQuery or "")
			local visibleCount = 0
			for _, item in ipairs(optionEntries) do
				local matched = (q == "") or (string.find(string.lower(tostring(item.value)), q, 1, true) ~= nil)
				item.button.Visible = matched
				if matched then visibleCount += 1 end
			end
			local bodyH = isOpen and (searchHeight + (visibleCount * (optionBtnHeight + 3)) + 6) or 0
			dContainer.ZIndex = isOpen and 20 or 4
			listHolder.ZIndex = isOpen and 21 or 5
			if searchBox then searchBox.ZIndex = isOpen and 22 or 6 end
			listHolder.Size = UDim2.new(1, -16, 0, visibleCount * (optionBtnHeight + 3))
			dContainer.Size = UDim2.new(1, -6, 0, closedHeight + bodyH)
			dBtn.Text = tostring(lists.extraDropdownValues[id]) .. (isOpen and " ▴" or " ▾")
			repositionTabItems(targetTab)
		end

		local function selectOption(optVal, shouldNotify, shouldFire, shouldSave)
			lists.extraDropdownValues[id] = optVal
			writeFlagValue(flag, optVal)
			isOpen, filterQuery = false, ""
			if searchBox then searchBox.Text = "" end
			applyDropdownOpenState()
			if shouldSave ~= false then saveSettingsNow() end
			if shouldNotify ~= false then notify(labelStr .. ": " .. tostring(optVal)) end
			if shouldFire ~= false and type(onChanged) == "function" then task.spawn(safeCall, onChanged, optVal) end
		end

		local function rebuildDropdownOptions(newOpts, preferredVal, shouldFire)
			if type(newOpts) ~= "table" then return end
			for _, item in ipairs(optionEntries) do
				if item.button and item.button.Parent then item.button:Destroy() end
			end
			table.clear(optionEntries)
			table.clear(optionsList)
			for _, v in ipairs(newOpts) do table.insert(optionsList, v) end

			for idx, optVal in ipairs(optionsList) do
				local oItem = Instance.new("TextButton")
				oItem.Name = "Opt_" .. tostring(idx)
				oItem.LayoutOrder = idx
				oItem.Size = UDim2.new(1, 0, 0, optionBtnHeight)
				oItem.BackgroundColor3 = state.headerBgColor or DefaultTheme.HeaderBg
				oItem.Text = tostring(optVal)
				oItem.TextColor3 = DefaultTheme.TextMain
				oItem.Font = Enum.Font.GothamSemibold
				oItem.TextSize = 10
				oItem.BorderSizePixel = 0
				oItem.AutoButtonColor = false
				oItem.ZIndex = 22
				oItem.Parent = listHolder
				addCorner(oItem, 5)
				addStroke(oItem, lightenColor(state.strokeColor or DefaultTheme.Stroke, 0.2), 1)
				table.insert(lists.extraDropdownBtns, oItem)
				table.insert(optionEntries, { button = oItem, value = optVal })
				attachButtonBounce(oItem, { ScaleMultiplier = 0.85, DownColor = Color3.fromRGB(42, 46, 62), GetReleaseColor = function() return state.headerBgColor or DefaultTheme.HeaderBg end })
				oItem.MouseButton1Click:Connect(function() selectOption(optVal, true, true, true) end)
			end

			local existsPreferred = false
			for _, v in ipairs(optionsList) do
				if v == preferredVal then existsPreferred = true; break end
			end
			local nextSelected = existsPreferred and preferredVal or (optionsList[1] or "None")
			lists.extraDropdownValues[id] = nextSelected
			writeFlagValue(flag, nextSelected)
			applyDropdownOpenState()
			if shouldFire and type(onChanged) == "function" then task.spawn(safeCall, onChanged, nextSelected) end
		end

		lists.extraDropdownOptionSetters[id] = rebuildDropdownOptions
		if searchBox then
			searchBox:GetPropertyChangedSignal("Text"):Connect(function()
				filterQuery = searchBox.Text
				if isOpen then applyDropdownOpenState() end
			end)
		end

		rebuildDropdownOptions(optionsList, selectedVal, false)
		if type(onChanged) == "function" then task.defer(safeCall, onChanged, selectedVal) end

		dBtn.MouseButton1Click:Connect(function()
			isOpen = not isOpen
			if not isOpen then filterQuery = ""; if searchBox then searchBox.Text = "" end end
			applyDropdownOpenState()
		end)
		table.insert(lists.extraDropdownResetters, function(fire)
			rebuildDropdownOptions(initialOptions, defaultVal, false)
			selectOption(defaultVal, false, fire, false)
		end)

		registerTabItem(targetTab, dContainer, closedHeight)
		repositionTabItems(targetTab)
		return id
	end

	function controller:AddMultiDropdown(multiOpts)
		multiOpts = multiOpts or {}
		local id = multiOpts.Id or ("MultiDropdown_" .. tostring(os.clock()))
		local flag = multiOpts.Flag or id
		local labelStr = multiOpts.Label or multiOpts.Name or "Multi Select"
		local initialOptions = type(multiOpts.Options) == "table" and multiOpts.Options or { "Opt A", "Opt B", "Opt C" }
		local optionsList = {}
		for _, v in ipairs(initialOptions) do table.insert(optionsList, v) end
		local searchable = multiOpts.Searchable ~= false
		local onChanged = multiOpts.OnChange or multiOpts.Callback
		local targetTab = resolveTargetTab(multiOpts.Tab)

		local rawDefaultList = multiOpts.Default or multiOpts.CurrentOption
		local defaultMap, selectedMap = {}, {}
		if type(rawDefaultList) == "table" then
			for _, item in ipairs(rawDefaultList) do defaultMap[item] = true end
		end
		local savedList = getSavedFlag(flag)
		if type(savedList) == "table" then
			for _, item in ipairs(savedList) do selectedMap[item] = true end
		else
			for k, v in pairs(defaultMap) do selectedMap[k] = v end
		end

		local function getSelectedArray()
			local arr = {}
			for _, optVal in ipairs(optionsList) do
				if selectedMap[optVal] then table.insert(arr, optVal) end
			end
			return arr
		end

		lists.extraMultiDropdownValues[id] = getSelectedArray()
		writeFlagValue(flag, lists.extraMultiDropdownValues[id])

		local closedHeight, searchHeight, optionBtnHeight = 40, searchable and 24 or 0, 22
		local isOpen, filterQuery = false, ""

		local mdContainer = Instance.new("Frame")
		mdContainer.Name = "MultiDropdown_" .. id
		mdContainer.Size = UDim2.new(1, -6, 0, closedHeight)
		mdContainer.BackgroundColor3 = state.rowBgColor
		mdContainer.BorderSizePixel = 0
		mdContainer.ClipsDescendants = true
		mdContainer.ZIndex = 4
		mdContainer.Parent = targetTab.Page
		addCorner(mdContainer, 9)
		table.insert(lists.rowStrokes, addStroke(mdContainer, lightenColor(state.strokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(lists.extraMultiDropdowns, mdContainer)

		local mdLabel = Instance.new("TextLabel")
		mdLabel.Size = UDim2.new(0.42, -10, 0, closedHeight)
		mdLabel.Position = UDim2.fromOffset(12, 0)
		mdLabel.BackgroundTransparency = 1
		mdLabel.Text = labelStr
		mdLabel.TextColor3 = DefaultTheme.TextMain
		mdLabel.TextXAlignment = Enum.TextXAlignment.Left
		mdLabel.TextTruncate = Enum.TextTruncate.AtEnd
		mdLabel.Font = Enum.Font.GothamSemibold
		mdLabel.TextSize = 11
		mdLabel.ZIndex = 5
		mdLabel.Parent = mdContainer

		local mdBtn = Instance.new("TextButton")
		mdBtn.Size = UDim2.new(0.55, -6, 0, 24)
		mdBtn.Position = UDim2.new(0.45, 0, 0, 8)
		mdBtn.BackgroundColor3 = state.headerBgColor or DefaultTheme.HeaderBg
		mdBtn.Text = "None ▾"
		mdBtn.TextColor3 = DefaultTheme.TextMain
		mdBtn.Font = Enum.Font.GothamBold
		mdBtn.TextSize = 10
		mdBtn.TextTruncate = Enum.TextTruncate.AtEnd
		mdBtn.BorderSizePixel = 0
		mdBtn.AutoButtonColor = false
		mdBtn.ZIndex = 6
		mdBtn.Parent = mdContainer
		addCorner(mdBtn, 6)
		local mdStroke = addStroke(mdBtn, lightenColor(state.accentColor, 0.35), 1.2)
		table.insert(lists.extraMultiDropdownBtns, mdBtn)
		table.insert(lists.extraMultiDropdownStrokes, mdStroke)
		attachButtonBounce(mdBtn, { ScaleMultiplier = 0.85, DownColor = Color3.fromRGB(42, 46, 62), GetReleaseColor = function() return state.headerBgColor or DefaultTheme.HeaderBg end })

		local searchBox = nil
		if searchable then
			searchBox = Instance.new("TextBox")
			searchBox.Name = "SearchFilter"
			searchBox.Size = UDim2.new(1, -16, 0, 20)
			searchBox.Position = UDim2.fromOffset(8, closedHeight + 2)
			searchBox.BackgroundColor3 = state.headerBgColor or DefaultTheme.HeaderBg
			searchBox.Text = ""
			searchBox.PlaceholderText = "Filter opsi..."
			searchBox.PlaceholderColor3 = DefaultTheme.TextMuted
			searchBox.TextColor3 = DefaultTheme.TextMain
			searchBox.ClearTextOnFocus = false
			searchBox.Font = Enum.Font.Gotham
			searchBox.TextSize = 10
			searchBox.BorderSizePixel = 0
			searchBox.ZIndex = 22
			searchBox.Parent = mdContainer
			addCorner(searchBox, 5)
			addStroke(searchBox, lightenColor(state.strokeColor or DefaultTheme.Stroke, 0.25), 1)
			table.insert(lists.extraInputBoxes, searchBox)
		end

		local listHolder = Instance.new("Frame")
		listHolder.Size = UDim2.new(1, -16, 0, #optionsList * (optionBtnHeight + 3))
		listHolder.Position = UDim2.fromOffset(8, closedHeight + searchHeight + 4)
		listHolder.BackgroundTransparency = 1
		listHolder.ZIndex = 21
		listHolder.Parent = mdContainer

		local listLayout = Instance.new("UIListLayout")
		listLayout.FillDirection = Enum.FillDirection.Vertical
		listLayout.Padding = UDim.new(0, 3)
		listLayout.SortOrder = Enum.SortOrder.LayoutOrder
		listLayout.Parent = listHolder

		local itemButtons = {}

		local function refreshMultiVisual()
			local arr = getSelectedArray()
			lists.extraMultiDropdownValues[id] = arr
			writeFlagValue(flag, arr)
			local summary = (#arr == 0) and "None" or ((#arr <= 2) and table.concat(arr, ", ") or (tostring(#arr) .. " selected"))
			mdBtn.Text = summary .. (isOpen and " ▴" or " ▾")
			for optVal, oItem in pairs(itemButtons) do
				local active = selectedMap[optVal] == true
				oItem.Text = (active and "✓ " or "") .. tostring(optVal)
				oItem.BackgroundColor3 = active and state.accentColor or (state.headerBgColor or DefaultTheme.HeaderBg)
				oItem.TextColor3 = DefaultTheme.TextMain
			end
		end
		table.insert(lists.extraMultiDropdownRefreshers, refreshMultiVisual)

		local function applyMultiOpenState()
			local q = string.lower(filterQuery or "")
			local visibleCount = 0
			for _, optVal in ipairs(optionsList) do
				local oItem = itemButtons[optVal]
				if oItem then
					local matched = (q == "") or (string.find(string.lower(tostring(optVal)), q, 1, true) ~= nil)
					oItem.Visible = matched
					if matched then visibleCount += 1 end
				end
			end
			local bodyH = isOpen and (searchHeight + (visibleCount * (optionBtnHeight + 3)) + 6) or 0
			mdContainer.ZIndex = isOpen and 20 or 4
			listHolder.ZIndex = isOpen and 21 or 5
			if searchBox then searchBox.ZIndex = isOpen and 22 or 6 end
			listHolder.Size = UDim2.new(1, -16, 0, visibleCount * (optionBtnHeight + 3))
			mdContainer.Size = UDim2.new(1, -6, 0, closedHeight + bodyH)
			refreshMultiVisual()
			repositionTabItems(targetTab)
		end

		local function rebuildMultiOptions(newOpts, newDefaultList, shouldFire, shouldSave)
			if type(newOpts) ~= "table" then return end
			for _, oItem in pairs(itemButtons) do
				if oItem and oItem.Parent then oItem:Destroy() end
			end
			table.clear(itemButtons)
			table.clear(optionsList)
			for _, v in ipairs(newOpts) do table.insert(optionsList, v) end

			local nextMap = {}
			if type(newDefaultList) == "table" then
				for _, v in ipairs(newDefaultList) do nextMap[v] = true end
			else
				for _, v in ipairs(optionsList) do if selectedMap[v] then nextMap[v] = true end end
			end
			table.clear(selectedMap)
			for k, v in pairs(nextMap) do selectedMap[k] = v end

			for idx, optVal in ipairs(optionsList) do
				local oItem = Instance.new("TextButton")
				oItem.Name = "MultiOpt_" .. tostring(idx)
				oItem.LayoutOrder = idx
				oItem.Size = UDim2.new(1, 0, 0, optionBtnHeight)
				oItem.BackgroundColor3 = state.headerBgColor or DefaultTheme.HeaderBg
				oItem.Text = tostring(optVal)
				oItem.TextColor3 = DefaultTheme.TextMain
				oItem.Font = Enum.Font.GothamSemibold
				oItem.TextSize = 10
				oItem.BorderSizePixel = 0
				oItem.AutoButtonColor = false
				oItem.ZIndex = 22
				oItem.Parent = listHolder
				addCorner(oItem, 5)
				addStroke(oItem, lightenColor(state.strokeColor or DefaultTheme.Stroke, 0.2), 1)
				itemButtons[optVal] = oItem
				attachButtonBounce(oItem, {
					ScaleMultiplier = 0.85, DownColor = Color3.fromRGB(42, 46, 62),
					GetReleaseColor = function() return selectedMap[optVal] and state.accentColor or (state.headerBgColor or DefaultTheme.HeaderBg) end,
				})
				oItem.MouseButton1Click:Connect(function()
					selectedMap[optVal] = not selectedMap[optVal]
					refreshMultiVisual()
					saveSettingsNow()
					if type(onChanged) == "function" then task.spawn(safeCall, onChanged, getSelectedArray()) end
				end)
			end

			applyMultiOpenState()
			if shouldSave ~= false then saveSettingsNow() end
			if shouldFire and type(onChanged) == "function" then task.spawn(safeCall, onChanged, getSelectedArray()) end
		end

		lists.extraMultiDropdownOptionSetters[id] = function(opts, defs, fire) rebuildMultiOptions(opts, defs, fire, true) end
		if searchBox then
			searchBox:GetPropertyChangedSignal("Text"):Connect(function()
				filterQuery = searchBox.Text
				if isOpen then applyMultiOpenState() end
			end)
		end

		rebuildMultiOptions(optionsList, (type(savedList) == "table") and savedList or rawDefaultList, false, false)
		if type(onChanged) == "function" then task.defer(safeCall, onChanged, getSelectedArray()) end

		mdBtn.MouseButton1Click:Connect(function()
			isOpen = not isOpen
			if not isOpen then filterQuery = ""; if searchBox then searchBox.Text = "" end end
			applyMultiOpenState()
		end)
		table.insert(lists.extraMultiDropdownResetters, function(fire)
			local resetDefaults = {}
			for k, v in pairs(defaultMap) do if v then table.insert(resetDefaults, k) end end
			isOpen, filterQuery = false, ""
			if searchBox then searchBox.Text = "" end
			rebuildMultiOptions(initialOptions, resetDefaults, fire, false)
		end)

		registerTabItem(targetTab, mdContainer, closedHeight)
		repositionTabItems(targetTab)
		return id
	end

	function controller:AddKeybind(kbOpts)
		kbOpts = kbOpts or {}
		local id = kbOpts.Id or ("Keybind_" .. tostring(os.clock()))
		local flag = kbOpts.Flag or id
		local labelStr = kbOpts.Label or kbOpts.Name or "Keybind"
		local defaultKey = kbOpts.Default or kbOpts.CurrentKeybind or Enum.KeyCode.F
		local savedKey = getSavedFlag(flag)
		local currentKey = (typeof(savedKey) == "EnumItem") and savedKey or defaultKey
		local onChanged = kbOpts.OnChange or kbOpts.Callback
		local onPress = kbOpts.OnPress
		local targetTab = resolveTargetTab(kbOpts.Tab)

		lists.extraKeybindValues[id] = currentKey
		writeFlagValue(flag, currentKey)

		local rowHeight, listening = 38, false
		local kbRow = Instance.new("Frame")
		kbRow.Name = "Keybind_" .. id
		kbRow.Size = UDim2.new(1, -6, 0, rowHeight)
		kbRow.BackgroundColor3 = state.rowBgColor
		kbRow.BorderSizePixel = 0
		kbRow.ZIndex = 4
		kbRow.Parent = targetTab.Page
		addCorner(kbRow, 9)
		table.insert(lists.rowStrokes, addStroke(kbRow, lightenColor(state.strokeColor or DefaultTheme.Stroke, 0.2), 1.2))
		table.insert(lists.extraKeybinds, kbRow)

		local kbLabel = Instance.new("TextLabel")
		kbLabel.Size = UDim2.new(1, -108, 1, 0)
		kbLabel.Position = UDim2.fromOffset(12, 0)
		kbLabel.BackgroundTransparency = 1
		kbLabel.Text = labelStr
		kbLabel.TextColor3 = DefaultTheme.TextMain
		kbLabel.TextXAlignment = Enum.TextXAlignment.Left
		kbLabel.TextTruncate = Enum.TextTruncate.AtEnd
		kbLabel.Font = Enum.Font.GothamSemibold
		kbLabel.TextSize = 12
		kbLabel.ZIndex = 5
		kbLabel.Parent = kbRow

		local function keyToText(k)
			if typeof(k) == "EnumItem" then return (k == Enum.KeyCode.Unknown) and "None" or k.Name end
			return tostring(k or "None")
		end

		local kbBtn = Instance.new("TextButton")
		kbBtn.Size = UDim2.fromOffset(82, 24)
		kbBtn.Position = UDim2.new(1, -92, 0.5, -12)
		kbBtn.BackgroundColor3 = state.headerBgColor or DefaultTheme.HeaderBg
		kbBtn.Text = keyToText(currentKey)
		kbBtn.TextColor3 = DefaultTheme.TextMain
		kbBtn.Font = Enum.Font.GothamBold
		kbBtn.TextSize = 10
		kbBtn.TextTruncate = Enum.TextTruncate.AtEnd
		kbBtn.BorderSizePixel = 0
		kbBtn.AutoButtonColor = false
		kbBtn.ZIndex = 6
		kbBtn.Parent = kbRow
		addCorner(kbBtn, 6)
		local kbStroke = addStroke(kbBtn, lightenColor(state.accentColor, 0.35), 1.2)
		table.insert(lists.extraKeybindBtns, kbBtn)
		table.insert(lists.extraKeybindStrokes, kbStroke)
		attachButtonBounce(kbBtn, { ScaleMultiplier = 0.85, DownColor = Color3.fromRGB(42, 46, 62), GetReleaseColor = function() return listening and state.accentColor or (state.headerBgColor or DefaultTheme.HeaderBg) end })

		kbBtn.MouseButton1Click:Connect(function()
			listening = true
			kbBtn.Text = "..."
			kbBtn.BackgroundColor3 = state.accentColor
		end)
		table.insert(lists.extraKeybindResetters, function(fire)
			listening = false
			currentKey = defaultKey
			lists.extraKeybindValues[id] = currentKey
			writeFlagValue(flag, currentKey)
			kbBtn.Text = keyToText(currentKey)
			kbBtn.BackgroundColor3 = state.headerBgColor or DefaultTheme.HeaderBg
			if fire and type(onChanged) == "function" then task.spawn(safeCall, onChanged, currentKey) end
		end)

		track(UIS.InputBegan:Connect(function(input, processed)
			if state.isDestroyed then return end
			if listening then
				if input.UserInputType == Enum.UserInputType.Keyboard then
					listening = false
					if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
						currentKey = Enum.KeyCode.Unknown
						lists.extraKeybindValues[id] = currentKey
						writeFlagValue(flag, currentKey)
						kbBtn.Text = "None"
						kbBtn.BackgroundColor3 = state.headerBgColor or DefaultTheme.HeaderBg
						saveSettingsNow()
						if type(onChanged) == "function" then task.spawn(safeCall, onChanged, currentKey) end
					elseif input.KeyCode ~= Enum.KeyCode.Unknown then
						currentKey = input.KeyCode
						lists.extraKeybindValues[id] = currentKey
						writeFlagValue(flag, currentKey)
						kbBtn.Text = keyToText(currentKey)
						kbBtn.BackgroundColor3 = state.headerBgColor or DefaultTheme.HeaderBg
						saveSettingsNow()
						notify(labelStr .. " -> " .. keyToText(currentKey))
						if type(onChanged) == "function" then task.spawn(safeCall, onChanged, currentKey) end
					end
				end
				return
			end
			if not processed and input.UserInputType == Enum.UserInputType.Keyboard then
				if typeof(currentKey) == "EnumItem" and currentKey ~= Enum.KeyCode.Unknown and input.KeyCode == currentKey then
					if type(onPress) == "function" then task.spawn(safeCall, onPress, currentKey) end
				end
			end
		end))

		registerTabItem(targetTab, kbRow, rowHeight)
		repositionTabItems(targetTab)
		return id
	end

	function controller:SetVisible(visible)
		if state.isDestroyed then return end
		if visible == true then
			enforceDeviceBounds()
			root.Visible = true
			uiScale.Scale = state.initialScale * 0.85
			tween(uiScale, { Scale = state.initialScale }, 0.35, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out)
		else
			local t = tween(uiScale, { Scale = state.initialScale * 0.85 }, 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			t.Completed:Connect(function()
				if state.isDestroyed or root.Visible == false then return end
				root.Visible = false
				uiScale.Scale = state.initialScale
			end)
		end
	end

	function controller:Destroy()
		if state.isDestroyed then return end
		state.isDestroyed = true
		if env and env._YonohubGuiInstances and env._YonohubGuiInstances[saveKey] == controller then
			env._YonohubGuiInstances[saveKey] = nil
		end
		for _, conn in ipairs(lists.connections) do pcall(function() conn:Disconnect() end) end
		table.clear(lists.connections)
		if gui and gui.Parent then gui:Destroy() end
	end
	function controller:Unload() self:Destroy() end

	-- Opacity drag & Header drag & Float button
	local draggingOpacity = nil
	if refs.opacityCard and refs.opacityTrack then
		refs.opacityCard.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				draggingOpacity = input
				local r = math.clamp((input.Position.X - refs.opacityTrack.AbsolutePosition.X) / math.max(refs.opacityTrack.AbsoluteSize.X, 1), 0, 1)
				controller:SetTransparency(r * 90, true)
			end
		end)
	end

	local draggingHeader, dragStart, startPos = nil, nil, nil
	headerBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingHeader, dragStart, startPos = input, input.Position, root.Position
		end
	end)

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
	floatBtn.Visible = cfg.showFloatingButton
	floatBtn.Parent = gui
	addCorner(floatBtn, 21)
	addStroke(floatBtn, DefaultTheme.Accent, 1.5)
	refs.floatBtn = floatBtn
	attachButtonBounce(floatBtn, { ScaleMultiplier = 0.85, DownColor = Color3.fromRGB(42, 46, 62), GetReleaseColor = function() return frame.BackgroundColor3 end })

	local floatDrag, floatStart, floatPos, floatMoved = nil, nil, nil, false
	floatBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			floatDrag, floatStart, floatPos, floatMoved = input, input.Position, floatBtn.Position, false
		end
	end)

	track(UIS.InputChanged:Connect(function(input)
		if draggingOpacity and refs.opacityTrack then
			if input == draggingOpacity or (draggingOpacity.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
				local r = math.clamp((input.Position.X - refs.opacityTrack.AbsolutePosition.X) / math.max(refs.opacityTrack.AbsoluteSize.X, 1), 0, 1)
				controller:SetTransparency(r * 90, true)
			end
			return
		end
		if floatDrag then
			if input == floatDrag or (floatDrag.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
				local delta = input.Position - floatStart
				if delta.Magnitude > 6 then floatMoved = true end
				floatBtn.Position = UDim2.new(floatPos.X.Scale, floatPos.X.Offset + delta.X, floatPos.Y.Scale, floatPos.Y.Offset + delta.Y)
			end
			return
		end
		if resizeCtrl.handleInputChanged(input) then return end
		if draggingHeader then
			if input == draggingHeader or (draggingHeader.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
				local delta = input.Position - dragStart
				root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
			end
		end
	end))

	track(UIS.InputEnded:Connect(function(input)
		local shouldSave = false
		if draggingOpacity == input then draggingOpacity = nil end
		if draggingHeader == input then draggingHeader = nil; shouldSave = true end
		if resizeCtrl.handleInputEnded(input) then shouldSave = true end
		if floatDrag == input then
			local wasTap = not floatMoved
			floatDrag, floatStart, floatPos, floatMoved = nil, nil, nil, false
			clampFloatToViewport()
			shouldSave = true
			if wasTap then
				bounceButton(floatBtn, 0.85)
				controller:SetVisible(not root.Visible)
			end
		end
		if shouldSave then
			enforceDeviceBounds()
			saveSettingsNow()
		end
	end))

	minimizeBtn.MouseButton1Click:Connect(function()
		state.isMinimized = not state.isMinimized
		applyMinimizeState(false)
	end)

	-- Render loop
	local lightPhase, statsAccum, frameCount = 0, 0, 0
	track(RunService.RenderStepped:Connect(function(dt)
		if state.isDestroyed or not gui.Parent then return end
		statsAccum += dt
		frameCount += 1
		if statsAccum >= 0.5 then
			local fps = math.clamp(math.floor((frameCount / statsAccum) + 0.5), 1, 999)
			local ping = getPingMs()
			liveStatsLabel.Text = ("FPS: %d | Ping: %s | %s"):format(fps, ping and (tostring(ping) .. "ms") or "--ms", formatDuration(os.clock() - state.startClock))
			refreshMinimizedSubtext()
			statsAccum, frameCount = 0, 0
		end
		if not root.Visible then return end

		local wave = (math.sin(os.clock() * 3.4) + 1) * 0.5
		liveDot.BackgroundTransparency = state.hubActive and (0.1 + wave * 0.65) or (0.25 + wave * 0.35)

		if state.isMinimized then
			lightPhase = (lightPhase + dt * 110) % 360
			borderLightGrad.Rotation = lightPhase
			accentBar.BackgroundColor3 = state.hubActive and lightenColor(state.accentColor, 0.32) or state.accentColor
			accentBar.BackgroundTransparency = 0.1 + wave * 0.35
			statusLabel.TextColor3 = state.hubActive and lightenColor(state.accentColor, 0.32) or DefaultTheme.TextMuted
			return
		end

		accentBar.BackgroundColor3 = state.accentColor
		for _, entry in ipairs(lists.activeGlowStrips) do
			if entry.strip and entry.strip.Parent then
				entry.strip.BackgroundTransparency = entry.getActive() and (0.08 + wave * 0.42) or 1
			end
		end
		if cfg.sideLightsEnabled then
			lightPhase = (lightPhase + dt * 95) % 360
			borderLightGrad.Rotation = lightPhase
			refs.leftSideLight.BackgroundTransparency = 0.65 - wave * 0.52
			refs.rightSideLight.BackgroundTransparency = 0.25 + wave * 0.52
			accentBar.BackgroundTransparency = 0.25 - wave * 0.25
		end
	end))

	local initialTheme = (cfg.saveThemeEnabled and savedData and savedData.Theme) or options.Theme
	if initialTheme then controller:SetTheme(initialTheme, false) end
	if cfg.saveThemeEnabled and savedData and type(savedData.Transparency) == "number" then
		controller:SetTransparency(savedData.Transparency, false)
	end

	refreshVisual()
	refreshTabVisual()
	refreshChipVisual()
	applySideLightsVisibility()
	enforceDeviceBounds()
	clampFloatToViewport()

	uiScale.Scale = initialScale * 0.85
	tween(uiScale, { Scale = initialScale }, 0.35, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out)

	local camObj = workspace.CurrentCamera
	if camObj then
		track(camObj:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			if state.isDestroyed then return end
			enforceDeviceBounds()
			clampFloatToViewport()
		end))
	end

	track(UIS.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == cfg.toggleKey then
			controller:SetVisible(not root.Visible)
		end
	end))

	gui.Destroying:Connect(function()
		state.isDestroyed = true
		if env and env._YonohubGuiInstances and env._YonohubGuiInstances[saveKey] == controller then
			env._YonohubGuiInstances[saveKey] = nil
		end
		for _, conn in ipairs(lists.connections) do pcall(function() conn:Disconnect() end) end
		table.clear(lists.connections)
	end)

	env._YonohubGuiInstances[saveKey] = controller
	return controller
end

return YonohubGui
