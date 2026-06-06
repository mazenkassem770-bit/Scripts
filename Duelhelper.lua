-- ============================================================
--  ⚔️  DUEL HELPER  |  FPS Boost + Remove Accessories
--  Drag the GUI anywhere on screen
-- ============================================================

local Players         = game:GetService("Players")
local TweenService    = game:GetService("TweenService")
local RunService      = game:GetService("RunService")
local Lighting        = game:GetService("Lighting")

local LocalPlayer     = Players.LocalPlayer
local Camera          = workspace.CurrentCamera

-- ─── State ────────────────────────────────────────────────
local fpsActive      = false
local savedLighting  = {}
local savedEffects   = {}
local savedParts     = {}
local savedSky       = nil
local savedAtmo      = {}

-- ============================================================
--  FPS BOOST
-- ============================================================

local function saveOriginals()
    savedLighting = {
        GlobalShadows  = Lighting.GlobalShadows,
        FogEnd         = Lighting.FogEnd,
        FogStart       = Lighting.FogStart,
        Brightness     = Lighting.Brightness,
        ShadowSoftness = Lighting.ShadowSoftness,
        ClockTime      = Lighting.ClockTime,
    }
    savedEffects = {}
    for _, fx in ipairs(Lighting:GetChildren()) do
        if fx:IsA("BloomEffect")          or fx:IsA("BlurEffect") or
           fx:IsA("ColorCorrectionEffect") or fx:IsA("SunRaysEffect") or
           fx:IsA("DepthOfFieldEffect") then
            savedEffects[fx] = fx.Enabled
        end
    end
    local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
    if atmo then
        savedAtmo = { Density=atmo.Density, Glare=atmo.Glare, Haze=atmo.Haze, Offset=atmo.Offset }
    end
end

local function enableBoost()
    saveOriginals()
    Lighting.GlobalShadows  = false
    Lighting.FogEnd         = 9e9
    Lighting.FogStart       = 9e9
    Lighting.Brightness     = 1
    Lighting.ShadowSoftness = 0
    Lighting.ClockTime      = 14

    for _, fx in ipairs(Lighting:GetChildren()) do
        if fx:IsA("BloomEffect") or fx:IsA("BlurEffect") or
           fx:IsA("ColorCorrectionEffect") or fx:IsA("SunRaysEffect") or
           fx:IsA("DepthOfFieldEffect") then
            fx.Enabled = false
        end
    end

    local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
    if atmo then atmo.Density=0; atmo.Glare=0; atmo.Haze=0; atmo.Offset=0 end

    savedSky = Lighting:FindFirstChildOfClass("Sky")
    if savedSky then savedSky.Parent = nil end

    pcall(function() workspace.GlobalWind = Vector3.new(0,0,0) end)
    pcall(function() workspace.Terrain.Decoration = false end)

    savedParts = {}
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("ParticleEmitter") or v:IsA("Trail") or
           v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
            v.Enabled = false
        elseif v:IsA("BasePart") then
            savedParts[v] = v.CastShadow
            v.CastShadow  = false
        elseif v:IsA("MeshPart") or v:IsA("SpecialMesh") then
            pcall(function() v.RenderFidelity = Enum.RenderFidelity.Automatic end)
        elseif v:IsA("Beam") or v:IsA("SelectionBox") then
            v.Enabled = false
        end
    end

    pcall(function()
        UserSettings():GetService("UserGameSettings").SavedQualityLevel =
            Enum.SavedQualitySetting.QualityLevel01
    end)
    pcall(function() setfpscap(0)   end)
    pcall(function() setfpscap(240) end)
end

local function disableBoost()
    Lighting.GlobalShadows  = savedLighting.GlobalShadows
    Lighting.FogEnd         = savedLighting.FogEnd         or 100000
    Lighting.FogStart       = savedLighting.FogStart        or 0
    Lighting.Brightness     = savedLighting.Brightness      or 1
    Lighting.ShadowSoftness = savedLighting.ShadowSoftness  or 0.5
    Lighting.ClockTime      = savedLighting.ClockTime       or 14

    for fx, state in pairs(savedEffects) do
        pcall(function() fx.Enabled = state end)
    end

    local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
    if atmo then
        atmo.Density = savedAtmo.Density or 0.395
        atmo.Glare   = savedAtmo.Glare   or 0
        atmo.Haze    = savedAtmo.Haze    or 0
        atmo.Offset  = savedAtmo.Offset  or 0
    end

    if savedSky then savedSky.Parent = Lighting; savedSky = nil end
    pcall(function() workspace.Terrain.Decoration = true end)

    for part, shadow in pairs(savedParts) do
        pcall(function() part.CastShadow = shadow end)
    end
    savedParts = {}

    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("ParticleEmitter") or v:IsA("Trail") or
           v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") or
           v:IsA("Beam")  or v:IsA("SelectionBox") then
            v.Enabled = true
        end
    end
    pcall(function() setfpscap(60) end)
end

-- ─── Remove Accessories ───────────────────────────────────
local function removeAccessories()
    for _, player in ipairs(Players:GetPlayers()) do
        local char = player.Character
        if char then
            for _, obj in ipairs(char:GetChildren()) do
                if obj:IsA("Accessory") or obj:IsA("Hat") then
                    obj:Destroy()
                end
            end
        end
    end
end

-- ─── Tween helper ─────────────────────────────────────────
local function tween(obj, props, t, style, dir)
    TweenService:Create(
        obj,
        TweenInfo.new(t or 0.2, style or Enum.EasingStyle.Quad,
                      dir or Enum.EasingDirection.Out),
        props
    ):Play()
end

-- ============================================================
--  GUI  — BLACK THEME
-- ============================================================

local pGui = LocalPlayer:WaitForChild("PlayerGui")
local old  = pGui:FindFirstChild("DuelHelper")
if old then old:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name           = "DuelHelper"
ScreenGui.ResetOnSpawn   = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent         = pGui

-- ── Main frame ────────────────────────────────────────────
local Main = Instance.new("Frame")
Main.Name             = "Main"
Main.Size             = UDim2.new(0, 270, 0, 240)
Main.Position         = UDim2.new(0, 24, 0.5, -120)
Main.BackgroundColor3 = Color3.fromRGB(0, 0, 0)        -- ◀ pure black
Main.BorderSizePixel  = 0
Main.Active           = true
Main.Draggable        = true
Main.ClipsDescendants = true
Main.Parent           = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 14)

local mainStroke = Instance.new("UIStroke", Main)
mainStroke.Color     = Color3.fromRGB(55, 55, 55)      -- ◀ dark grey border
mainStroke.Thickness = 1.5

-- ── Title bar ─────────────────────────────────────────────
local TitleBar = Instance.new("Frame")
TitleBar.Size             = UDim2.new(1, 0, 0, 44)
TitleBar.BackgroundColor3 = Color3.fromRGB(10, 10, 10) -- ◀ near-black
TitleBar.BorderSizePixel  = 0
TitleBar.ZIndex           = 2
TitleBar.Parent           = Main
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 14)

local TitlePatch = Instance.new("Frame")
TitlePatch.Size             = UDim2.new(1, 0, 0.5, 0)
TitlePatch.Position         = UDim2.new(0, 0, 0.5, 0)
TitlePatch.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
TitlePatch.BorderSizePixel  = 0
TitlePatch.ZIndex           = 2
TitlePatch.Parent           = TitleBar

-- Thin white accent line under title
local AccentBar = Instance.new("Frame")
AccentBar.Size             = UDim2.new(1, 0, 0, 1)
AccentBar.Position         = UDim2.new(0, 0, 1, -1)
AccentBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
AccentBar.BorderSizePixel  = 0
AccentBar.ZIndex           = 3
AccentBar.Parent           = TitleBar

local AccentGrad = Instance.new("UIGradient", AccentBar)
AccentGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(30,  30,  30)),
    ColorSequenceKeypoint.new(0.50, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(30,  30,  30)),
})

local TitleIcon = Instance.new("TextLabel")
TitleIcon.Size               = UDim2.new(0, 28, 1, -2)
TitleIcon.Position           = UDim2.new(0, 10, 0, 1)
TitleIcon.BackgroundTransparency = 1
TitleIcon.Text               = "⚔"
TitleIcon.TextColor3         = Color3.fromRGB(220, 220, 220)  -- ◀ white
TitleIcon.TextSize           = 18
TitleIcon.Font               = Enum.Font.GothamBold
TitleIcon.ZIndex             = 3
TitleIcon.Parent             = TitleBar

local TitleText = Instance.new("TextLabel")
TitleText.Size               = UDim2.new(1, -80, 1, 0)
TitleText.Position           = UDim2.new(0, 40, 0, 0)
TitleText.BackgroundTransparency = 1
TitleText.Text               = "Duel Helper"
TitleText.TextColor3         = Color3.fromRGB(255, 255, 255)  -- ◀ white
TitleText.TextSize           = 15
TitleText.Font               = Enum.Font.GothamBold
TitleText.TextXAlignment     = Enum.TextXAlignment.Left
TitleText.ZIndex             = 3
TitleText.Parent             = TitleBar

local VersionTag = Instance.new("TextLabel")
VersionTag.Size               = UDim2.new(0, 30, 0, 14)
VersionTag.Position           = UDim2.new(0, 148, 0.5, -7)
VersionTag.BackgroundColor3   = Color3.fromRGB(25, 25, 25)    -- ◀ dark
VersionTag.BorderSizePixel    = 0
VersionTag.Text               = "v2.0"
VersionTag.TextColor3         = Color3.fromRGB(180, 180, 180)
VersionTag.TextSize           = 9
VersionTag.Font               = Enum.Font.Gotham
VersionTag.ZIndex             = 3
VersionTag.Parent             = TitleBar
Instance.new("UICorner", VersionTag).CornerRadius = UDim.new(0, 4)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size             = UDim2.new(0, 28, 0, 28)
CloseBtn.Position         = UDim2.new(1, -34, 0.5, -14)
CloseBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)        -- ◀ dark close
CloseBtn.BorderSizePixel  = 0
CloseBtn.Text             = "✕"
CloseBtn.TextColor3       = Color3.fromRGB(200, 200, 200)
CloseBtn.TextSize         = 12
CloseBtn.Font             = Enum.Font.GothamBold
CloseBtn.ZIndex           = 4
CloseBtn.Parent           = TitleBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 7)

-- ── Content ───────────────────────────────────────────────
local Content = Instance.new("Frame")
Content.Size                = UDim2.new(1, -20, 1, -56)
Content.Position            = UDim2.new(0, 10, 0, 50)
Content.BackgroundTransparency = 1
Content.Parent              = Main

local ListLayout = Instance.new("UIListLayout", Content)
ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
ListLayout.Padding   = UDim.new(0, 9)

-- ── Button factory (black theme) ──────────────────────────
local function MakeButton(icon, title, subtitle, order)
    local Btn = Instance.new("TextButton")
    Btn.Size             = UDim2.new(1, 0, 0, 56)
    Btn.BackgroundColor3 = Color3.fromRGB(8, 8, 8)            -- ◀ black btn
    Btn.BorderSizePixel  = 0
    Btn.Text             = ""
    Btn.AutoButtonColor  = false
    Btn.LayoutOrder      = order
    Btn.Parent           = Content
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 10)

    local stroke = Instance.new("UIStroke", Btn)
    stroke.Color        = Color3.fromRGB(60, 60, 60)          -- ◀ grey border
    stroke.Thickness    = 1
    stroke.Transparency = 0.2

    local Badge = Instance.new("Frame")
    Badge.Size                 = UDim2.new(0, 38, 0, 38)
    Badge.Position             = UDim2.new(0, 9, 0.5, -19)
    Badge.BackgroundColor3     = Color3.fromRGB(20, 20, 20)   -- ◀ dark badge
    Badge.BackgroundTransparency = 0
    Badge.BorderSizePixel      = 0
    Badge.Parent               = Btn
    Instance.new("UICorner", Badge).CornerRadius = UDim.new(0, 8)

    local BadgeIcon = Instance.new("TextLabel", Badge)
    BadgeIcon.Size               = UDim2.new(1, 0, 1, 0)
    BadgeIcon.BackgroundTransparency = 1
    BadgeIcon.Text               = icon
    BadgeIcon.TextSize           = 18
    BadgeIcon.Font               = Enum.Font.GothamBold
    BadgeIcon.TextColor3         = Color3.fromRGB(255, 255, 255)

    local TitleLbl = Instance.new("TextLabel")
    TitleLbl.Size               = UDim2.new(1, -78, 0, 20)
    TitleLbl.Position           = UDim2.new(0, 56, 0, 10)
    TitleLbl.BackgroundTransparency = 1
    TitleLbl.Text               = title
    TitleLbl.TextColor3         = Color3.fromRGB(255, 255, 255)
    TitleLbl.TextSize           = 14
    TitleLbl.Font               = Enum.Font.GothamBold
    TitleLbl.TextXAlignment     = Enum.TextXAlignment.Left
    TitleLbl.Parent             = Btn

    local SubLbl = Instance.new("TextLabel")
    SubLbl.Size               = UDim2.new(1, -78, 0, 16)
    SubLbl.Position           = UDim2.new(0, 56, 0, 30)
    SubLbl.BackgroundTransparency = 1
    SubLbl.Text               = subtitle
    SubLbl.TextColor3         = Color3.fromRGB(140, 140, 140) -- ◀ grey sub
    SubLbl.TextSize           = 11
    SubLbl.Font               = Enum.Font.Gotham
    SubLbl.TextXAlignment     = Enum.TextXAlignment.Left
    SubLbl.Parent             = Btn

    local Dot = Instance.new("Frame")
    Dot.Size             = UDim2.new(0, 9, 0, 9)
    Dot.Position         = UDim2.new(1, -18, 0.5, -4)
    Dot.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
    Dot.BorderSizePixel  = 0
    Dot.Parent           = Btn
    Instance.new("UICorner", Dot).CornerRadius = UDim.new(1, 0)

    Btn.MouseEnter:Connect(function()
        tween(Btn,    {BackgroundColor3 = Color3.fromRGB(20, 20, 20)}, 0.15)
        tween(stroke, {Transparency = 0}, 0.15)
    end)
    Btn.MouseLeave:Connect(function()
        tween(Btn,    {BackgroundColor3 = Color3.fromRGB(8, 8, 8)},  0.15)
        tween(stroke, {Transparency = 0.2}, 0.15)
    end)

    return Btn, TitleLbl, SubLbl, Dot
end

local FpsBtn, FpsTitle, FpsSub, FpsDot =
    MakeButton("🚀", "FPS Boost", "Click to activate max performance", 1)

local AccBtn, AccTitle, AccSub, AccDot =
    MakeButton("🗑", "Remove Accessories", "Strip all hats from every player", 2)

-- ── Status bar ────────────────────────────────────────────
local StatusFrame = Instance.new("Frame")
StatusFrame.Size             = UDim2.new(1, 0, 0, 26)
StatusFrame.BackgroundColor3 = Color3.fromRGB(8, 8, 8)        -- ◀ black
StatusFrame.BorderSizePixel  = 0
StatusFrame.LayoutOrder      = 3
StatusFrame.Parent           = Content
Instance.new("UICorner", StatusFrame).CornerRadius = UDim.new(0, 7)

local sStroke = Instance.new("UIStroke", StatusFrame)
sStroke.Color = Color3.fromRGB(40, 40, 40); sStroke.Thickness = 1

local StatusDot = Instance.new("Frame")
StatusDot.Size             = UDim2.new(0, 7, 0, 7)
StatusDot.Position         = UDim2.new(0, 9, 0.5, -3)
StatusDot.BackgroundColor3 = Color3.fromRGB(80, 200, 120)
StatusDot.BorderSizePixel  = 0
StatusDot.Parent           = StatusFrame
Instance.new("UICorner", StatusDot).CornerRadius = UDim.new(1, 0)

local StatusText = Instance.new("TextLabel", StatusFrame)
StatusText.Size               = UDim2.new(1, -24, 1, 0)
StatusText.Position           = UDim2.new(0, 22, 0, 0)
StatusText.BackgroundTransparency = 1
StatusText.Text               = "Ready — script loaded"
StatusText.TextColor3         = Color3.fromRGB(120, 120, 120)
StatusText.TextSize           = 11
StatusText.Font               = Enum.Font.Gotham
StatusText.TextXAlignment     = Enum.TextXAlignment.Left

local function setStatus(msg, r, g, b)
    StatusText.Text       = msg
    StatusText.TextColor3 = Color3.fromRGB(r, g, b)
    tween(StatusDot, {BackgroundColor3 = Color3.fromRGB(r, g, b)}, 0.3)
end

-- ============================================================
--  BUTTON LOGIC
-- ============================================================

FpsBtn.MouseButton1Click:Connect(function()
    fpsActive = not fpsActive
    if fpsActive then
        enableBoost()
        FpsTitle.Text         = "FPS Boost  ✓"
        FpsSub.Text           = "Max performance — smoothest possible"
        FpsSub.TextColor3     = Color3.fromRGB(100, 255, 150)
        tween(FpsDot, {BackgroundColor3 = Color3.fromRGB(80, 255, 130)}, 0.3)
        setStatus("FPS Boost ON — running at max!", 80, 220, 130)
    else
        disableBoost()
        FpsTitle.Text         = "FPS Boost"
        FpsSub.Text           = "Click to activate max performance"
        FpsSub.TextColor3     = Color3.fromRGB(140, 140, 140)
        tween(FpsDot, {BackgroundColor3 = Color3.fromRGB(80, 80, 80)}, 0.3)
        setStatus("FPS Boost disabled — settings restored", 120, 120, 120)
    end
end)

AccBtn.MouseButton1Click:Connect(function()
    removeAccessories()
    AccSub.Text           = "Done! All accessories removed"
    AccSub.TextColor3     = Color3.fromRGB(210, 210, 210)
    tween(AccDot, {BackgroundColor3 = Color3.fromRGB(200, 200, 200)}, 0.3)
    setStatus("Accessories stripped from all players", 200, 200, 200)
end)

-- Close: slide left, no shrink
CloseBtn.MouseButton1Click:Connect(function()
    tween(Main,
        {Position = UDim2.new(-0.25, 0, Main.Position.Y.Scale, Main.Position.Y.Offset)},
        0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In
    )
    task.delay(0.22, function() ScreenGui:Destroy() end)
end)
CloseBtn.MouseEnter:Connect(function()
    tween(CloseBtn, {BackgroundColor3 = Color3.fromRGB(180, 30, 30)}, 0.15)
end)
CloseBtn.MouseLeave:Connect(function()
    tween(CloseBtn, {BackgroundColor3 = Color3.fromRGB(30, 30, 30)}, 0.15)
end)

-- ── Entrance: slide in from left ─────────────────────────
Main.Position = UDim2.new(-0.25, 0, 0.5, -120)
tween(Main,
    {Position = UDim2.new(0, 24, 0.5, -120)},
    0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out
)

print("✅ [Duel Helper v2.0] Loaded — drag the GUI anywhere!")
