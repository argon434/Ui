local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")

local YonohubHeader = {}
YonohubHeader.__index = YonohubHeader

local DefaultColors = {
	HeaderBg = Color3.fromRGB(30, 30, 36),
	ButtonBg = Color3.fromRGB(40, 40, 48),
	ButtonHover = Color3.fromRGB(52, 52, 64),
	Divider = Color3.fromRGB(52, 52, 62),
	Accent = Color3.fromRGB(59, 130, 246),
	ActiveAccent = Color3.fromRGB(16, 185, 129),
	TextMain = Color3.fromRGB(242, 242, 247),
	TextMuted = Color3.fromRGB(155, 155, 168),
	CloseHover = Color3.fromRGB(220, 60, 60),
}

local function addCorner(inst, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = inst
	return c
end

local function tween(inst, props, duration)
	local t = TweenService:Create(
		inst,
		TweenInfo.new(duration or 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		props
	)
	t:Play()
	return t
end

--[[
	Options:
	- Parent (Instance): Parent frame/gui untuk header (wajib/disarankan)
	- DragTarget (Instance): Frame utama yang ikut ter-drag saat header digeser (default: Parent)
	- Title (string): Judul utama header (default: "YONOHUB")
	- Subtitle (string): Subjudul / status awal (default: "Ready")
	- Height (number): Tinggi header dalam px (default: 44)
	- CornerRadius (number): Radius sudut atas (default: 10)
	- ShowMinimize (boolean): Tampilkan tombol minimize (default: true)
	- ShowClose (boolean): Tampilkan tombol close (default: true)
	- AccentColor (Color3): Warna aksen pill/indikator
	- OnMinimize (function(isMinimized)): Callback saat tombol minimize diklik
	- OnClose (function()): Callback saat tombol close diklik
	- OnDragEnd (function(newPosition)): Callback opsional saat selesai drag
]]
function YonohubHeader.new(options)
	options = options or {}
	local parent = options.Parent
	assert(parent and typeof(parent) == "Instance", "[YonohubHeader]: 'Parent' instance diperlukan.")

	local dragTarget = options.DragTarget or parent
	local height = tonumber(options.Height) or 44
	local radius = tonumber(options.CornerRadius) or 10
	local showMinimize = options.ShowMinimize ~= false
	local showClose = options.ShowClose ~= false
	local accentColor = options.AccentColor or DefaultColors.Accent

	local self = setmetatable({
		Parent = parent,
		DragTarget = dragTarget,
		Height = height,
		IsMinimized = false,
		IsActive = false,
		Connections = {},
	}, YonohubHeader)

	local function track(conn)
		table.insert(self.Connections, conn)
		return conn
	end

	-- Main Header Frame
	local header = Instance.new("Frame")
	header.Name = "YonohubHeader"
	header.Size = UDim2.new(1, 0, 0, height)
	header.Position = UDim2.fromOffset(0, 0)
	header.BackgroundColor3 = DefaultColors.HeaderBg
	header.BorderSizePixel = 0
	header.Active = true
	header.ZIndex = 10
	header.Parent = parent
	addCorner(header, radius)
	self.Frame = header

	-- Menutupi sudut bawah agar menyatu dengan panel konten di bawahnya
	local bottomFill = Instance.new("Frame")
	bottomFill.Name = "BottomFill"
	bottomFill.Size = UDim2.new(1, 0, 0, radius)
	bottomFill.Position = UDim2.new(0, 0, 1, -radius)
	bottomFill.BackgroundColor3 = DefaultColors.HeaderBg
	bottomFill.BorderSizePixel = 0
	bottomFill.ZIndex = 9
	bottomFill.Parent = header
	self.BottomFill = bottomFill

	-- Garis pemisah bawah
	local divider = Instance.new("Frame")
	divider.Name = "Divider"
	divider.Size = UDim2.new(1, 0, 0, 1)
	divider.Position = UDim2.new(0, 0, 1, -1)
	divider.BackgroundColor3 = DefaultColors.Divider
	divider.BorderSizePixel = 0
	divider.ZIndex = 11
	divider.Parent = header
	self.Divider = divider

	-- Indikator aksen kiri ala Rayfield
	local accentBar = Instance.new("Frame")
	accentBar.Name = "AccentBar"
	accentBar.Size = UDim2.fromOffset(4, math.clamp(height - 24, 14, 24))
	accentBar.Position = UDim2.fromOffset(12, math.floor((height - accentBar.Size.Y.Offset) / 2))
	accentBar.BackgroundColor3 = accentColor
	accentBar.BorderSizePixel = 0
	accentBar.ZIndex = 11
	accentBar.Parent = header
	addCorner(accentBar, 2)
	self.AccentBar = accentBar

	-- Hitung ruang kanan untuk tombol kontrol
	local rightOffset = 10
	local closeBtn, minBtn

	if showClose then
		closeBtn = Instance.new("TextButton")
		closeBtn.Name = "CloseButton"
		closeBtn.Size = UDim2.fromOffset(24, 24)
		closeBtn.Position = UDim2.new(1, -(rightOffset + 24), 0.5, -12)
		closeBtn.BackgroundColor3 = DefaultColors.ButtonBg
		closeBtn.Text = "×"
		closeBtn.TextColor3 = DefaultColors.TextMain
		closeBtn.Font = Enum.Font.GothamBold
		closeBtn.TextSize = 15
		closeBtn.BorderSizePixel = 0
		closeBtn.AutoButtonColor = false
		closeBtn.ZIndex = 12
		closeBtn.Parent = header
		addCorner(closeBtn, 6)
		self.CloseButton = closeBtn
		rightOffset += 28
	end

	if showMinimize then
		minBtn = Instance.new("TextButton")
		minBtn.Name = "MinimizeButton"
		minBtn.Size = UDim2.fromOffset(24, 24)
		minBtn.Position = UDim2.new(1, -(rightOffset + 24), 0.5, -12)
		minBtn.BackgroundColor3 = DefaultColors.ButtonBg
		minBtn.Text = "—"
		minBtn.TextColor3 = DefaultColors.TextMain
		minBtn.Font = Enum.Font.GothamBold
		minBtn.TextSize = 12
		minBtn.BorderSizePixel = 0
		minBtn.AutoButtonColor = false
		minBtn.ZIndex = 12
		minBtn.Parent = header
		addCorner(minBtn, 6)
		self.MinimizeButton = minBtn
		rightOffset += 28
	end

	local textLeft = 22
	local textWidthOffset = -(textLeft + rightOffset + 6)

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Name = "TitleLabel"
	titleLabel.Size = UDim2.new(1, textWidthOffset, 0, 17)
	titleLabel.Position = UDim2.fromOffset(textLeft, 6)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = tostring(options.Title or "YONOHUB")
	titleLabel.TextColor3 = DefaultColors.TextMain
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
	subtitleLabel.TextColor3 = DefaultColors.TextMuted
	subtitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	subtitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
	subtitleLabel.Font = Enum.Font.Gotham
	subtitleLabel.TextSize = 10
	subtitleLabel.ZIndex = 11
	subtitleLabel.Parent = header
	self.SubtitleLabel = subtitleLabel

	-- Event tombol Minimize
	if minBtn then
		track(minBtn.MouseEnter:Connect(function()
			tween(minBtn, { BackgroundColor3 = DefaultColors.ButtonHover })
		end))
		track(minBtn.MouseLeave:Connect(function()
			tween(minBtn, { BackgroundColor3 = DefaultColors.ButtonBg })
		end))
		track(minBtn.MouseButton1Click:Connect(function()
			self:SetMinimized(not self.IsMinimized)
			if type(options.OnMinimize) == "function" then
				task.spawn(pcall, options.OnMinimize, self.IsMinimized)
			end
		end))
	end

	-- Event tombol Close
	if closeBtn then
		track(closeBtn.MouseEnter:Connect(function()
			tween(closeBtn, { BackgroundColor3 = DefaultColors.CloseHover })
		end))
		track(closeBtn.MouseLeave:Connect(function()
			tween(closeBtn, { BackgroundColor3 = DefaultColors.ButtonBg })
		end))
		track(closeBtn.MouseButton1Click:Connect(function()
			if type(options.OnClose) == "function" then
				task.spawn(pcall, options.OnClose)
			end
		end))
	end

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
		local isSamePointer = (input == draggingInput)
			or (draggingInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
		if not isSamePointer then return end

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
			if type(options.OnDragEnd) == "function" then
				task.spawn(pcall, options.OnDragEnd, dragTarget.Position)
			end
		end
	end))

	return self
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
		BackgroundColor3 = self.IsActive and DefaultColors.ActiveAccent or DefaultColors.Accent,
	})
end

function YonohubHeader:SetAccentColor(color)
	if typeof(color) == "Color3" then
		self.AccentBar.BackgroundColor3 = color
	end
end

function YonohubHeader:SetMinimized(minimized)
	self.IsMinimized = minimized == true
	if self.MinimizeButton then
		self.MinimizeButton.Text = self.IsMinimized and "+" or "—"
	end
	self.BottomFill.Visible = not self.IsMinimized
	self.Divider.Visible = not self.IsMinimized
end

function YonohubHeader:Destroy()
	for _, conn in ipairs(self.Connections) do
		pcall(function() conn:Disconnect() end)
	end
	table.clear(self.Connections)
	if self.Frame and self.Frame.Parent then
		self.Frame:Destroy()
	end
end

return YonohubHeader
