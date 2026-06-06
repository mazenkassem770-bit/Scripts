local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

local lp = Players.LocalPlayer

local boosting = false
local s_light, s_fx, s_parts, s_atmo = {}, {}, {}, {}
local s_sky = nil

local function saveLighting()
	s_light = {
		GlobalShadows = Lighting.GlobalShadows,
		FogEnd = Lighting.FogEnd,
		FogStart = Lighting.FogStart,
		Brightness = Lighting.Brightness,
		ShadowSoftness = Lighting.ShadowSoftness,
		ClockTime = Lighting.ClockTime,
	}
	s_fx = {}
	for _, fx in ipairs(Lighting:GetChildren()) do
		if fx:IsA("BloomEffect") or fx:IsA("BlurEffect") or fx:IsA("ColorCorrectionEffect") or fx:IsA("SunRaysEffect") or fx:IsA("DepthOfFieldEffect") then
			s_fx[fx] = fx.Enabled
		end
	end
	local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmo then
		s_atmo = {Density=atmo.Density, Glare=atmo.Glare, Haze=atmo.Haze, Offset=atmo.Offset}
	end
end

local function enableBoost()
	saveLighting()
	Lighting.GlobalShadows = false
	Lighting.FogEnd = 9e9
	Lighting.FogStart = 9e9
	Lighting.Brightness = 1
	Lighting.ShadowSoftness = 0
	Lighting.ClockTime = 14
	for _, fx in ipairs(Lighting:GetChildren()) do
		if fx:IsA("BloomEffect") or fx:IsA("BlurEffect") or fx:IsA("ColorCorrectionEffect") or fx:IsA("SunRaysEffect") or fx:IsA("DepthOfFieldEffect") then
			fx.Enabled = false
		end
	end
	local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmo then atmo.Density=0; atmo.Glare=0; atmo.Haze=0; atmo.Offset=0 end
	s_sky = Lighting:FindFirstChildOfClass("Sky")
	if s_sky then s_sky.Parent = nil end
	pcall(function() workspace.GlobalWind = Vector3.new(0,0,0) end)
	pcall(function() workspace.Terrain.Decoration = false end)
	s_parts = {}
	for _, v in ipairs(workspace:GetDescendants()) do
		if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
			v.Enabled = false
		elseif v:IsA("BasePart") then
			s_parts[v] = v.CastShadow
			v.CastShadow = false
		elseif v:IsA("MeshPart") or v:IsA("SpecialMesh") then
			pcall(function() v.RenderFidelity = Enum.RenderFidelity.Automatic end)
		elseif v:IsA("Beam") or v:IsA("SelectionBox") then
			v.Enabled = false
		end
	end
	pcall(function() UserSettings():GetService("UserGameSettings").SavedQualityLevel = Enum.SavedQualitySetting.QualityLevel01 end)
	pcall(function() setfpscap(0) end)
	pcall(function() setfpscap(240) end)
end

local function disableBoost()
	Lighting.GlobalShadows = s_light.GlobalShadows
	Lighting.FogEnd = s_light.FogEnd or 100000
	Lighting.FogStart = s_light.FogStart or 0
	Lighting.Brightness = s_light.Brightness or 1
	Lighting.ShadowSoftness = s_light.ShadowSoftness or 0.5
	Lighting.ClockTime = s_light.ClockTime or 14
	for fx, state in pairs(s_fx) do
		pcall(function() fx.Enabled = state end)
	end
	local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmo then
		atmo.Density = s_atmo.Density or 0.395
		atmo.Glare = s_atmo.Glare or 0
		atmo.Haze = s_atmo.Haze or 0
		atmo.Offset = s_atmo.Offset or 0
	end
	if s_sky then s_sky.Parent = Lighting; s_sky = nil end
	pcall(function() workspace.Terrain.Decoration = true end)
	for part, shadow in pairs(s_parts) do
		pcall(function() part.CastShadow = shadow end)
	end
	s_parts = {}
	for _, v in ipairs(workspace:GetDescendants()) do
		if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") or v:IsA("Beam") or v:IsA("SelectionBox") then
			v.Enabled = true
		end
	end
	pcall(function() setfpscap(60) end)
end

local function stripAccs()
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then
			for _, v in ipairs(p.Character:GetChildren()) do
				if v:IsA("Accessory") or v:IsA("Hat") then v:Destroy() end
			end
		end
	end
end

local function tw(obj, props, dur)
	TweenService:Create(obj, TweenInfo.new(dur or 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

local pg = lp:WaitForChild("PlayerGui")
if pg:FindFirstChild("dh") then pg:FindFirstChild("dh"):Destroy() end

local sg = Instance.new("ScreenGui")
sg.Name = "dh"
sg.ResetOnSpawn = false
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sg.IgnoreGuiInset = true
sg.Parent = pg

-- window
local win = Instance.new("Frame")
win.Size = UDim2.new(0, 248, 0, 210)
win.Position = UDim2.new(0, 18, 0.5, -105)
win.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
win.BorderSizePixel = 0
win.Active = true
win.Draggable = true
win.Parent = sg
Instance.new("UICorner", win).CornerRadius = UDim.new(0, 7)
local winBorder = Instance.new("UIStroke", win)
winBorder.Color = Color3.fromRGB(42, 42, 42)
winBorder.Thickness = 1

-- topbar
local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 36)
top.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
top.BorderSizePixel = 0
top.Parent = win
Instance.new("UICorner", top).CornerRadius = UDim.new(0, 7)

local topPatch = Instance.new("Frame")
topPatch.Size = UDim2.new(1, 0, 0.5, 0)
topPatch.Position = UDim2.new(0, 0, 0.5, 0)
topPatch.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
topPatch.BorderSizePixel = 0
topPatch.Parent = top

local accentLine = Instance.new("Frame")
accentLine.Size = UDim2.new(1, 0, 0, 1)
accentLine.Position = UDim2.new(0, 0, 1, 0)
accentLine.BackgroundColor3 = Color3.fromRGB(195, 45, 45)
accentLine.BorderSizePixel = 0
accentLine.Parent = top
local accentGrad = Instance.new("UIGradient", accentLine)
accentGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(14, 14, 14)),
	ColorSequenceKeypoint.new(0.2, Color3.fromRGB(195, 45, 45)),
	ColorSequenceKeypoint.new(0.8, Color3.fromRGB(195, 45, 45)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 14, 14)),
})

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(1, -60, 1, 0)
titleLbl.Position = UDim2.new(0, 11, 0, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "duel helper"
titleLbl.TextColor3 = Color3.fromRGB(228, 228, 228)
titleLbl.TextSize = 13
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.ZIndex = 2
titleLbl.Parent = top

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 22, 0, 22)
closeBtn.Position = UDim2.new(1, -28, 0.5, -11)
closeBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
closeBtn.BorderSizePixel = 0
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(140, 140, 140)
closeBtn.TextSize = 10
closeBtn.Font = Enum.Font.GothamBold
closeBtn.ZIndex = 3
closeBtn.Parent = top
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 5)

-- body
local body = Instance.new("Frame")
body.Size = UDim2.new(1, -14, 1, -46)
body.Position = UDim2.new(0, 7, 0, 42)
body.BackgroundTransparency = 1
body.Parent = win
local bodyLayout = Instance.new("UIListLayout", body)
bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
bodyLayout.Padding = UDim.new(0, 6)

local function makeBtn(label, hint, order)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 50)
	btn.BackgroundColor3 = Color3.fromRGB(17, 17, 17)
	btn.BorderSizePixel = 0
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.LayoutOrder = order
	btn.Parent = body
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	local stroke = Instance.new("UIStroke", btn)
	stroke.Color = Color3.fromRGB(50, 50, 50)
	stroke.Thickness = 1

	local sideBar = Instance.new("Frame")
	sideBar.Size = UDim2.new(0, 2, 0.55, 0)
	sideBar.Position = UDim2.new(0, 0, 0.225, 0)
	sideBar.BackgroundColor3 = Color3.fromRGB(65, 65, 65)
	sideBar.BorderSizePixel = 0
	sideBar.Parent = btn
	Instance.new("UICorner", sideBar).CornerRadius = UDim.new(0, 2)

	local nameLbl = Instance.new("TextLabel")
	nameLbl.Size = UDim2.new(1, -16, 0, 18)
	nameLbl.Position = UDim2.new(0, 12, 0, 9)
	nameLbl.BackgroundTransparency = 1
	nameLbl.Text = label
	nameLbl.TextColor3 = Color3.fromRGB(220, 220, 220)
	nameLbl.TextSize = 12
	nameLbl.Font = Enum.Font.GothamBold
	nameLbl.TextXAlignment = Enum.TextXAlignment.Left
	nameLbl.Parent = btn

	local hintLbl = Instance.new("TextLabel")
	hintLbl.Size = UDim2.new(1, -16, 0, 14)
	hintLbl.Position = UDim2.new(0, 12, 0, 27)
	hintLbl.BackgroundTransparency = 1
	hintLbl.Text = hint
	hintLbl.TextColor3 = Color3.fromRGB(80, 80, 80)
	hintLbl.TextSize = 10
	hintLbl.Font = Enum.Font.Gotham
	hintLbl.TextXAlignment = Enum.TextXAlignment.Left
	hintLbl.Parent = btn

	btn.MouseEnter:Connect(function() tw(btn, {BackgroundColor3 = Color3.fromRGB(22, 22, 22)}) end)
	btn.MouseLeave:Connect(function() tw(btn, {BackgroundColor3 = Color3.fromRGB(17, 17, 17)}) end)

	return btn, nameLbl, hintLbl, sideBar
end

local fBtn, fLbl, fHint, fBar = makeBtn("fps boost", "off", 1)
local aBtn, aLbl, aHint, aBar = makeBtn("remove accessories", "strips hats from all players", 2)

-- status bar
local statusFrame = Instance.new("Frame")
statusFrame.Size = UDim2.new(1, 0, 0, 20)
statusFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
statusFrame.BorderSizePixel = 0
statusFrame.LayoutOrder = 3
statusFrame.Parent = body
Instance.new("UICorner", statusFrame).CornerRadius = UDim.new(0, 5)
local sfStroke = Instance.new("UIStroke", statusFrame)
sfStroke.Color = Color3.fromRGB(35, 35, 35)
sfStroke.Thickness = 1

local sDot = Instance.new("Frame")
sDot.Size = UDim2.new(0, 6, 0, 6)
sDot.Position = UDim2.new(0, 7, 0.5, -3)
sDot.BackgroundColor3 = Color3.fromRGB(80, 180, 100)
sDot.BorderSizePixel = 0
sDot.Parent = statusFrame
Instance.new("UICorner", sDot).CornerRadius = UDim.new(1, 0)

local sTxt = Instance.new("TextLabel", statusFrame)
sTxt.Size = UDim2.new(1, -20, 1, 0)
sTxt.Position = UDim2.new(0, 18, 0, 0)
sTxt.BackgroundTransparency = 1
sTxt.Text = "ready"
sTxt.TextColor3 = Color3.fromRGB(75, 75, 75)
sTxt.TextSize = 10
sTxt.Font = Enum.Font.Gotham
sTxt.TextXAlignment = Enum.TextXAlignment.Left

local function setStatus(msg, r, g, b)
	sTxt.Text = msg
	sTxt.TextColor3 = Color3.fromRGB(r, g, b)
	tw(sDot, {BackgroundColor3 = Color3.fromRGB(r, g, b)}, 0.2)
end

fBtn.MouseButton1Click:Connect(function()
	boosting = not boosting
	if boosting then
		enableBoost()
		fLbl.TextColor3 = Color3.fromRGB(90, 210, 120)
		fHint.Text = "on"
		fHint.TextColor3 = Color3.fromRGB(65, 155, 85)
		tw(fBar, {BackgroundColor3 = Color3.fromRGB(80, 200, 110)}, 0.2)
		setStatus("boost active", 70, 190, 100)
	else
		disableBoost()
		fLbl.TextColor3 = Color3.fromRGB(220, 220, 220)
		fHint.Text = "off"
		fHint.TextColor3 = Color3.fromRGB(80, 80, 80)
		tw(fBar, {BackgroundColor3 = Color3.fromRGB(65, 65, 65)}, 0.2)
		setStatus("ready", 75, 75, 75)
	end
end)

aBtn.MouseButton1Click:Connect(function()
	stripAccs()
	aHint.Text = "done"
	aHint.TextColor3 = Color3.fromRGB(140, 140, 140)
	tw(aBar, {BackgroundColor3 = Color3.fromRGB(195, 45, 45)}, 0.2)
	setStatus("accessories removed", 175, 65, 65)
end)

closeBtn.MouseButton1Click:Connect(function()
	tw(win, {Position = UDim2.new(-0.3, 0, win.Position.Y.Scale, win.Position.Y.Offset)}, 0.15)
	task.delay(0.16, function() sg:Destroy() end)
end)
closeBtn.MouseEnter:Connect(function() tw(closeBtn, {BackgroundColor3 = Color3.fromRGB(145, 28, 28)}, 0.12) end)
closeBtn.MouseLeave:Connect(function() tw(closeBtn, {BackgroundColor3 = Color3.fromRGB(28, 28, 28)}, 0.12) end)

win.Position = UDim2.new(-0.3, 0, 0.5, -105)
tw(win, {Position = UDim2.new(0, 18, 0.5, -105)}, 0.3)
