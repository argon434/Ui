local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")

local YonohubHeader = {}
YonohubHeader.__index = YonohubHeader

local Colors = {
	HeaderBg = Color3.fromRGB(30, 30, 36),
	PanelBg = Color3.fromRGB(25, 25, 31),
	RowBg = Color3.fromRGB(33, 33, 40),
	BtnBg = Color3.fromRGB(40, 40, 48),
	BtnHover = Color3.fromRGB(54, 54, 66),
	Divider = Color3.fromRGB(52, 52, 62),
	Accent = Color3.fromRGB(59, 130, 246),
	ActiveAccent = Color3.fromRGB(16, 185, 129),
	TextMain = Color3.fromRGB(242, 242, 247),
	TextMuted = Color3.fromRGB(155, 155, 168),
	CloseHover = Color3.fromRGB(220, 60, 60),
}

local function addCorner(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = inst
	return c
end

local function addStroke(inst, col, thick)
	local s = Instance.new("UIStroke")
	s.Color = col
	s.Thickness = thick or 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

local function tween(inst, props, dur)
	local t = TweenService:Create(
		inst,
		TweenInfo.new(dur or 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		props
	)
	t:Play()
	return t
end

--[[
	Options:
	- Parent (Instance): Parent frame/gui
	- DragTarget (Instance): Frame yang digeser saat header di-drag (default: Parent)
	- Title (string): Judul utama (default: "YONOHUB")
	- Subtitle (string): Subjudul / status (default: "Ready")
	- Height (number): Tinggi header (default: 44)
	- CornerRadius (number): Radius sudut (default: 10)
	- AccentColor (Color3): Warna aksen utama
	- OnSettingClick (function(isOpen)): Dipanggil saat tombol Setting diklik
	- OnMinimize (function(isMinimized)): Dipanggil saat tombol Minimize diklik
	- OnClose (function()): Dipanggil saat tombol Close diklik
	- OnToggleOption (function(key, val)): Dipanggil saat opsi cepat di popup Setting diubah
]]
function YonohubHeader.new(options)
	options = options or {}
	local parent = options.Parent
	assert(parent and typeof(parent) == "Instance", "[YonohubHeader]: 'Parent' diperlukan.")

	local dragTarget = options.DragTarget or parent
	local height = tonumber(options.Height) or 44
	local radius = tonumber(options.CornerRadius) or 10
	local accentColor = options.AccentColor or Colors.Accent

	local self = setmetatable({
		Parent = parent,
		DragTarget = dragTarget,
		Height = height,
		IsMinimized = false,
		IsSettingOpen = false,
		IsActive = false,
		Connections = {},
	}, YonohubHeader)

	local function track(c)
		table.insert(self.Connections, c)
		return c
	end

	-- Main Header
	local header = Instance.new("Frame")
	header.Name = "YonohubHeader"
	header.Size = UDim2.new(1, 0, 0, height)
	header.Position = UDim2.fromOffset(0, 0)
	header.BackgroundColor3 = Colors.HeaderBg
	header.BorderSizePixel = 0
	header.Active = true
	header.ZIndex = 10
	header.Parent = parent
	addCorner(header, radius)
	self.Frame = header

	local bottomFill = Instance.new("Frame")
	bottomFill.Name = "BottomFill"
	bottomFill.Size = UDim2.new(1, 0, 0, radius)
	bottomFill.Position = UDim2.new(0, 0, 1, -radius)
	bottomFill.BackgroundColor3 = Colors.HeaderBg
	bottomFill.BorderSizePixel = 0
	bottomFill.ZIndex = 9
	bottomFill.Parent = header
	self.BottomFill = bottomFill

	local divider = Instance.new("Frame")
	divider.Name = "Divider"
	divider.Size = UDim2.new(1, 0, 0, 1)
	divider.Position = UDim2.new(0, 0, 1, -1)
	divider.BackgroundColor3 = Colors.Divider
	divider.BorderSizePixel = 0
	divider.ZIndex = 11
	divider.Parent = header
	self.Divider = divider

	local accentBar = Instance.new("Frame")
	accentBar.Name = "AccentBar"
	accentBar.Size = UDim2.fromOffset(4, 18)
	accentBar.Position = UDim2.fromOffset(12, math.floor((height - 18) / 2))
	accentBar.BackgroundColor3 = accentColor
	accentBar.BorderSizePixel = 0
	accentBar.ZIndex = 11
	accentBar.Parent = header
	addCorner(accentBar, 2)
	self.AccentBar = accentBar

	-- Urutan kanan ke kiri: [Close] <- [Minimize] <- [Setting]
	local rightOffset = 10

	local closeBtn = Instance.new("TextButton")
	closeBtn.Name = "CloseButton"
	closeBtn.Size = UDim2.fromOffset(24, 24)
	closeBtn.Position = UDim2.new(1, -(rightOffset + 24), 0.5, -12)
	closeBtn.BackgroundColor3 = Colors.BtnBg
	closeBtn.Text = "×"
	closeBtn.TextColor3 = Colors.TextMain
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.TextSize = 15
	closeBtn.BorderSizePixel = 0
	closeBtn.AutoButtonColor = false
	closeBtn.ZIndex = 12
	closeBtn.Parent = header
	addCorner(closeBtn, 6)
	self.CloseButton = closeBtn
	rightOffset += 28

	local minBtn = Instance.new("TextButton")
	minBtn.Name = "MinimizeButton"
	minBtn.Size = UDim2.fromOffset(24, 24)
	minBtn.Position = UDim2.new(1, -(rightOffset + 24), 0.5, -12)
	minBtn.BackgroundColor3 = Colors.BtnBg
	minBtn.Text = "—"
	minBtn.TextColor3 = Colors.TextMain
	minBtn.Font = Enum.Font.GothamBold
	minBtn.TextSize = 12
	minBtn.BorderSizePixel = 0
	minBtn.AutoButtonColor = false
	minBtn.ZIndex = 12
	minBtn.Parent = header
	addCorner(minBtn, 6)
	self.MinimizeButton = minBtn
	rightOffset += 28

	local settingBtn = Instance.new("TextButton")
	settingBtn.Name = "SettingButton"
	settingBtn.Size = UDim2.fromOffset(24, 24)
	settingBtn.Position = UDim2.new(1, -(rightOffset + 24), 0.5, -12)
	settingBtn.BackgroundColor3 = Colors.BtnBg
	settingBtn.Text = "⚙"
	settingBtn.TextColor3 = Colors.TextMain
	settingBtn.Font = Enum.Font.GothamBold
	settingBtn.TextSize = 13
	settingBtn.BorderSizePixel = 0
	settingBtn.AutoButtonColor = false
	settingBtn.ZIndex = 12
	settingBtn.Parent = header
	addCorner(settingBtn, 6)
	self.SettingButton = settingBtn
	rightOffset += 28

	local textLeft = 22
	local textWidthOffset = -(textLeft + rightOffset + 6)

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Name = "TitleLabel"
	titleLabel.Size = UDim2.new(1, textWidthOffset, 0, 17)
	titleLabel.Position = UDim2.fromOffset(textLeft, 6)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = tostring(options.Title or "YONOHUB")
	titleLabel.TextColor3 = Colors.TextMain
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.TextSize = 13
	titleLabel.ZIndex = 11
	titleLabel.Parent = header
	self.TitleLabel = titleLabel

	local subtitleLabel = Instance.new("TextLabel")
	subtitleLabel.Name = "SubtitleLabel"
	subtitleLabel.Size = UDim2.new(1, textWidthOffset, 0, 13)
	subtitleLabel.Position = UDim2.fromOffset(textLeft, 24)
	subtitleLabel.BackgroundTransparency = 1
	subtitleLabel.Text = tostring(options.Subtitle or "Ready")
	subtitleLabel.TextColor3 = Colors.TextMuted
	subtitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	subtitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
	subtitleLabel.Font = Enum.Font.Gotham
	subtitleLabel.TextSize = 10
	subtitleLabel.ZIndex = 11
	subtitleLabel.Parent = header
	self.SubtitleLabel = subtitleLabel

	-- Popup Setting kecil di bawah tombol Setting
	local popup = Instance.new("Frame")
	popup.Name = "SettingPopup"
	popup.Size = UDim2.fromOffset(172, 92)
	popup.Position = UDim2.new(1, -180, 0, height + 4)
	popup.BackgroundColor3 = Colors.PanelBg
	popup.BorderSizePixel = 0
	popup.Visible = false
	popup.ZIndex = 30
	popup.Parent = parent
	addCorner(popup, 8)
	addStroke(popup, Colors.Divider, 1)
	self.SettingPopup = popup

	local popLayout = Instance.new("UIListLayout")
	popLayout.Padding = UDim.new(0, 4)
	popLayout.SortOrder = Enum.SortOrder.LayoutOrder
	popLayout.Parent = popup

	local popPad = Instance.new("UIPadding")
	popPad.PaddingTop = UDim.new(0, 6)
	popPad.PaddingBottom = UDim.new(0, 6)
	popPad.PaddingLeft = UDim.new(0, 6)
	popPad.PaddingRight = UDim.new(0, 6)
	popPad.Parent = popup

	local function makeQuickOption(key, labelText, initialOn, order)
		local stateOn = initialOn == true
		local btn = Instance.new("TextButton")
		btn.Name = "Opt_" .. key
		btn.LayoutOrder = order
		btn.Size = UDim2.new(1, 0, 0, 24)
		btn.BackgroundColor3 = Colors.RowBg
		btn.Text = labelText .. ": " .. (stateOn and "ON" or "OFF")
		btn.TextColor3 = stateOn and Colors.TextMain or Colors.TextMuted
		btn.Font = Enum.Font.GothamSemibold
		btn.TextSize = 10
		btn.BorderSizePixel = 0
		btn.AutoButtonColor = false
		btn.ZIndex = 31
		btn.Parent = popup
		addCorner(btn, 5)
		addStroke(btn, Colors.Divider, 1)

		btn.MouseButton1Click:Connect(function()
			stateOn = not stateOn
			btn.Text = labelText .. ": " .. (stateOn and "ON" or "OFF")
			btn.TextColor3 = stateOn and Colors.TextMain or Colors.TextMuted
			if type(options.OnToggleOption) == "function" then
				task.spawn(pcall, options.OnToggleOption, key, stateOn)
			end
		end)
		return btn
	end

	makeQuickOption("Toast", "Toast", options.ShowToast ~= false, 1)
	makeQuickOption("Floating", "Float Btn", options.ShowFloating ~= false, 2)
	makeQuickOption("Stats", "Live Stats", options.ShowStats ~= false, 3)

	-- Hover & Click Events
	track(settingBtn.MouseEnter:Connect(function()
		if not self.IsSettingOpen then
			tween(settingBtn, { BackgroundColor3 = Colors.BtnHover })
		end
	end))
	track(settingBtn.MouseLeave:Connect(function()
		if not self.IsSettingOpen then
			tween(settingBtn, { BackgroundColor3 = Colors.BtnBg })
		end
	end))
	track(settingBtn.MouseButton1Click:Connect(function()
		self:SetSettingOpen(not self.IsSettingOpen)
		if type(options.OnSettingClick) == "function" then
			task.spawn(pcall, options.OnSettingClick, self.IsSettingOpen)
		end
	end))

	track(minBtn.MouseEnter:Connect(function()
		tween(minBtn, { BackgroundColor3 = Colors.BtnHover })
	end))
	track(minBtn.MouseLeave:Connect(function()
		tween(minBtn, { BackgroundColor3 = Colors.BtnBg })
	end))
	track(minBtn.MouseButton1Click:Connect(function()
		self:SetMinimized(not self.IsMinimized)
		if type(options.OnMinimize) == "function" then
			task.spawn(pcall, options.OnMinimize, self.IsMinimized)
		end
	end))

	track(closeBtn.MouseEnter:Connect(function()
		tween(closeBtn, { BackgroundColor3 = Colors.CloseHover })
	end))
	track(closeBtn.MouseLeave:Connect(function()
		tween(closeBtn, { BackgroundColor3 = Colors.BtnBg })
	end))
	track(closeBtn.MouseButton1Click:Connect(function()
		self:SetSettingOpen(false)
		if type(options.OnClose) == "function" then
			task.spawn(pcall, options.OnClose)
		end
	end))

	-- Dragging pada DragTarget
	local draggingInput = nil
	local dragStartPos = nil
	local targetStartPos = nil

	track(header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingInput = input
			dragStartPos = input.Position
			targetStartPos = dragTarget.Position
		end
	end))

	track(UIS.InputChanged:Connect(function(input)
		if not draggingInput then return end
		local same = (input == draggingInput)
			or (draggingInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
		if not same then return end
		local delta = input.Position - dragStartPos
		dragTarget.Position = UDim2.new(
			targetStartPos.X.Scale,
			targetStartPos.X.Offset + delta.X,
			targetStartPos.Y.Scale,
			targetStartPos.Y.Offset + delta.Y
		)
	end))

	track(UIS.InputEnded:Connect(function(input)
		if draggingInput == input then
			draggingInput = nil
		end
	end))

	return self
end

function YonohubHeader:SetSettingOpen(open)
	self.IsSettingOpen = open == true
	self.SettingPopup.Visible = self.IsSettingOpen
	tween(self.SettingButton, {
		BackgroundColor3 = self.IsSettingOpen and Colors.Accent or Colors.BtnBg,
	})
end

function YonohubHeader:SetMinimized(min)
	self.IsMinimized = min == true
	if self.IsMinimized then
		self:SetSettingOpen(false)
	end
	self.MinimizeButton.Text = self.IsMinimized and "+" or "—"
	self.BottomFill.Visible = not self.IsMinimized
	self.Divider.Visible = not self.IsMinimized
end

function YonohubHeader:SetTitle(text)
	self.TitleLabel.Text = tostring(text or "")
end

function YonohubHeader:SetSubtitle(text)
	self.SubtitleLabel.Text = tostring(text or "")
end

function YonohubHeader:SetActive(active)
	self.IsActive = active == true
	tween(self.AccentBar, {
		BackgroundColor3 = self.IsActive and Colors.ActiveAccent or Colors.Accent,
	})
end

function YonohubHeader:Destroy()
	for _, c in ipairs(self.Connections) do
		pcall(function() c:Disconnect() end)
	end
	table.clear(self.Connections)
	if self.Frame and self.Frame.Parent then
		self.Frame:Destroy()
	end
end

return YonohubHeader
