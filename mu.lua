-- ==================== DB UI 纸白版 | 点一下就启动 ====================
if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local TeleportService = game:GetService("TeleportService")

local LP = Players.LocalPlayer

local connections = {}
local function connect(sig, fn)
    local c = sig:Connect(fn)
    table.insert(connections, c)
    return c
end

local function addCorner(obj, px)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, px or 16)
    c.Parent = obj
    return c
end

-- ==================== 颜色表（纸白） ====================
local C = {
    panel  = Color3.fromRGB(249, 249, 249),  -- 纸白 #F9F9F9
    card   = Color3.fromRGB(255, 255, 255),  -- 卡片纯白
    btn    = Color3.fromRGB(255, 255, 255),
    text   = Color3.fromRGB(15, 15, 18),
    dim    = Color3.fromRGB(120, 120, 130),
    dim2   = Color3.fromRGB(80, 80, 90),
    divider= Color3.fromRGB(205, 205, 212),
}

local THEME_BLUE = Color3.fromRGB(0, 140, 255)
local THEME_MID  = Color3.fromRGB(90, 200, 255)
local THEME_PINK = Color3.fromRGB(255, 90, 200)

local function resolveNotifyFont()
    local ok, f = pcall(function() return Enum.Font.SourceHanSans end)
    if ok and f then return f end
    return Enum.Font.Garamond
end
local NOTIFY_FONT = resolveNotifyFont()
local UI_FONT = NOTIFY_FONT

local function themeSeq(t)
    t = (t or 0) % 3
    local seg = math.floor(t)
    local k = t - seg
    k = k * k * (3 - 2 * k)
    local a, b, c
    if seg == 0 then
        a = THEME_BLUE:Lerp(THEME_MID, k)
        b = THEME_MID:Lerp(THEME_PINK, k)
        c = THEME_PINK:Lerp(THEME_BLUE, k)
    elseif seg == 1 then
        a = THEME_MID:Lerp(THEME_PINK, k)
        b = THEME_PINK:Lerp(THEME_BLUE, k)
        c = THEME_BLUE:Lerp(THEME_MID, k)
    else
        a = THEME_PINK:Lerp(THEME_BLUE, k)
        b = THEME_BLUE:Lerp(THEME_MID, k)
        c = THEME_MID:Lerp(THEME_PINK, k)
    end
    return ColorSequence.new({
        ColorSequenceKeypoint.new(0, a),
        ColorSequenceKeypoint.new(0.5, b),
        ColorSequenceKeypoint.new(1, c),
    })
end

local activeGradients = {}
local labelGradients = {}
local themeClock = 0

local function makeAnimatedStroke(parent, thickness)
    local stroke = Instance.new("UIStroke")
    stroke.Thickness = thickness or 2
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Color = Color3.new(1, 1, 1)
    stroke.Parent = parent
    local grad = Instance.new("UIGradient")
    grad.Color = themeSeq(themeClock * 0.8)
    grad.Rotation = 0
    grad.Parent = stroke
    table.insert(activeGradients, grad)
    return stroke, grad
end

local huiParent = nil
if LP then
    huiParent = LP:FindFirstChildOfClass("PlayerGui")
end
if not huiParent then
    if type(gethui) == "function" then
        pcall(function() huiParent = gethui() end)
    end
end
if not huiParent then
    huiParent = CoreGui
end

local Screen = Instance.new("ScreenGui")
Screen.Name = "DB_Ninja_Liquid_Skin"
Screen.ResetOnSpawn = false
Screen.IgnoreGuiInset = true
Screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Screen.DisplayOrder = 100
Screen.Parent = huiParent

local function fixText(obj)
    if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
        obj.TextScaled = false
        if not obj:GetAttribute("BaseTextSize") then
            obj:SetAttribute("BaseTextSize", obj.TextSize)
            obj:GetPropertyChangedSignal("TextSize"):Connect(function()
                local base = obj:GetAttribute("BaseTextSize")
                if base and obj.TextSize ~= base then
                    obj.TextSize = base
                end
            end)
        end
    end
end
for _, d in ipairs(Screen:GetDescendants()) do
    fixText(d)
end
Screen.DescendantAdded:Connect(fixText)

local Root = Instance.new("Frame")
Root.Name = "Root"
Root.Size = UDim2.fromScale(1, 1)
Root.BackgroundTransparency = 1
Root.BorderSizePixel = 0
Root.Active = false
Root.Parent = Screen

local BlurFX = Instance.new("BlurEffect")
BlurFX.Name = "DB_NinjaBlurFX"
BlurFX.Size = 0
BlurFX.Enabled = false
BlurFX.Parent = Lighting
-- >>>>>>>>>> 第 1 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 2 段开始 <<<<<<<<<<
-- ==================== 音效 ====================
local MASTER_VOLUME = 1.0
local SOUND_CLICK = { id = 876939830, pitch = 0.80, volume = 0.60 }
local SOUND_ON    = { id = 5852470908, pitch = 1.10, volume = 0.55 }
local SOUND_OFF   = { id = 876939830, pitch = 1.60, volume = 0.45 }
local SOUND_TOAST = { id = 9114302479, pitch = 1.05, volume = 0.50 }

local function playSound(def)
    local s = Instance.new("Sound")
    s.SoundId = "rbxassetid://" .. tostring(def.id)
    s.Volume = (def.volume or 0.6) * MASTER_VOLUME
    s.PlaybackSpeed = def.pitch or 1
    s.Parent = SoundService
    s:Play()
    task.delay(4, function()
        if s then s:Destroy() end
    end)
end

local function playClickSound() playSound(SOUND_CLICK) end
local function playToggleSound(on) playSound(on and SOUND_ON or SOUND_OFF) end
local function playToastSound() playSound(SOUND_TOAST) end

local function hookButton(btn)
    if btn:IsA("TextButton") or btn:IsA("ImageButton") then
        btn.Activated:Connect(playClickSound)
    end
end
for _, v in ipairs(Screen:GetDescendants()) do
    hookButton(v)
end
Screen.DescendantAdded:Connect(function(v) hookButton(v) end)

-- ==================== 右下角提示 ====================
local activeToast = nil
local function showToast(text)
    playToastSound()
    if activeToast then
        activeToast:Destroy()
        activeToast = nil
    end
    local toast = Instance.new("Frame")
    toast.AnchorPoint = Vector2.new(1, 1)
    toast.Position = UDim2.new(1, 260, 1, -16)
    toast.Size = UDim2.fromOffset(220, 44)
    toast.BackgroundColor3 = C.panel
    toast.BackgroundTransparency = 0.1
    toast.BorderSizePixel = 0
    toast.Active = false
    toast.ZIndex = 400
    toast.Parent = Root
    addCorner(toast, 12)
    makeAnimatedStroke(toast, 1.5)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -20, 1, 0)
    label.Position = UDim2.fromOffset(10, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = C.text
    label.TextSize = 12
    label.Font = NOTIFY_FONT
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextYAlignment = Enum.TextYAlignment.Center
    label.Active = false
    label.ZIndex = 401
    label.Parent = toast

    activeToast = toast
    TweenService:Create(toast,
        TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        { Position = UDim2.new(1, -16, 1, -16) }):Play()

    task.delay(2.5, function()
        if not toast or not toast.Parent then return end
        TweenService:Create(toast,
            TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
            { Position = UDim2.new(1, 260, 1, -16), BackgroundTransparency = 1 }):Play()
        task.delay(0.3, function()
            if toast then toast:Destroy() end
            if activeToast == toast then activeToast = nil end
        end)
    end)
end

-- ==================== 全局渐变刷新 ====================
local gradientRotation = 0
connect(RunService.RenderStepped, function(dt)
    themeClock += dt
    gradientRotation = (gradientRotation + 150 * dt) % 360
    local seq = themeSeq(themeClock * 0.8)
    local off = math.sin(themeClock * 1.1) * 0.10
    local drift = math.cos(themeClock * 0.9) * 0.04
    for i = #activeGradients, 1, -1 do
        local g = activeGradients[i]
        if g and g.Parent then
            g.Color = seq
            g.Rotation = gradientRotation
            g.Offset = Vector2.new(off, drift)
        else
            table.remove(activeGradients, i)
        end
    end
    for i = #labelGradients, 1, -1 do
        local g = labelGradients[i]
        if g and g.Parent then
            g.Color = seq
        else
            table.remove(labelGradients, i)
        end
    end
end)
-- >>>>>>>>>> 第 2 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 3 段开始 <<<<<<<<<<
-- ==================== 灵动岛 ====================
local IslandW = 202
local IslandH = 32

local Island = Instance.new("Frame")
Island.AnchorPoint = Vector2.new(0.5, 0)
Island.Position = UDim2.new(0.5, 0, 0, 14)
Island.Size = UDim2.fromOffset(IslandW, IslandH)
Island.BackgroundColor3 = C.panel
Island.BackgroundTransparency = 0.15
Island.BorderSizePixel = 0
Island.ZIndex = 50
Island.Active = true
Island.Parent = Root

local islandCorner = addCorner(Island, IslandH / 2)
local islandStroke = makeAnimatedStroke(Island, 1.5)

local IslandInner = Instance.new("CanvasGroup")
IslandInner.Name = "IslandInner"
IslandInner.Size = UDim2.fromScale(1, 1)
IslandInner.BackgroundTransparency = 1
IslandInner.BorderSizePixel = 0
IslandInner.GroupTransparency = 0
IslandInner.ZIndex = 2
IslandInner.Parent = Island

local NinjaLabel = Instance.new("TextLabel")
NinjaLabel.AnchorPoint = Vector2.new(0, 0.5)
NinjaLabel.Position = UDim2.new(0, 13, 0.5, 0)
NinjaLabel.Size = UDim2.fromOffset(64, 20)
NinjaLabel.BackgroundTransparency = 1
NinjaLabel.Text = "DB UI"
NinjaLabel.TextColor3 = Color3.fromRGB(0, 0, 0)
NinjaLabel.TextSize = 14
NinjaLabel.Font = NOTIFY_FONT
NinjaLabel.TextXAlignment = Enum.TextXAlignment.Left
NinjaLabel.ZIndex = 52
NinjaLabel.Parent = IslandInner

local Div1 = Instance.new("Frame")
Div1.AnchorPoint = Vector2.new(0.5, 0.5)
Div1.Position = UDim2.new(0, 78, 0.5, 0)
Div1.Size = UDim2.fromOffset(1, 13)
Div1.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
Div1.BackgroundTransparency = 0.5
Div1.BorderSizePixel = 0
Div1.ZIndex = 52
Div1.Parent = IslandInner

local FpsLabel = Instance.new("TextLabel")
FpsLabel.AnchorPoint = Vector2.new(0, 0.5)
FpsLabel.Position = UDim2.new(0, 86, 0.5, 0)
FpsLabel.Size = UDim2.fromOffset(28, 20)
FpsLabel.BackgroundTransparency = 1
FpsLabel.Text = "--"
FpsLabel.TextColor3 = Color3.fromRGB(0, 0, 0)
FpsLabel.TextSize = 14
FpsLabel.Font = UI_FONT
FpsLabel.TextXAlignment = Enum.TextXAlignment.Left
FpsLabel.ZIndex = 52
FpsLabel.Parent = IslandInner

local FpsUnit = Instance.new("TextLabel")
FpsUnit.AnchorPoint = Vector2.new(0, 0.5)
FpsUnit.Position = UDim2.new(0, 116, 0.5, 0)
FpsUnit.Size = UDim2.fromOffset(18, 20)
FpsUnit.BackgroundTransparency = 1
FpsUnit.Text = "FPS"
FpsUnit.TextColor3 = Color3.fromRGB(0, 0, 0)
FpsUnit.TextSize = 11
FpsUnit.Font = UI_FONT
FpsUnit.TextXAlignment = Enum.TextXAlignment.Left
FpsUnit.ZIndex = 52
FpsUnit.Parent = IslandInner

local Div2 = Instance.new("Frame")
Div2.AnchorPoint = Vector2.new(0.5, 0.5)
Div2.Position = UDim2.new(0, 138, 0.5, 0)
Div2.Size = UDim2.fromOffset(1, 13)
Div2.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
Div2.BackgroundTransparency = 0.5
Div2.BorderSizePixel = 0
Div2.ZIndex = 52
Div2.Parent = IslandInner

local PingLabel = Instance.new("TextLabel")
PingLabel.AnchorPoint = Vector2.new(0, 0.5)
PingLabel.Position = UDim2.new(0, 144, 0.5, 0)
PingLabel.Size = UDim2.fromOffset(28, 20)
PingLabel.BackgroundTransparency = 1
PingLabel.Text = "--"
PingLabel.TextColor3 = Color3.fromRGB(0, 0, 0)
PingLabel.TextSize = 14
PingLabel.Font = UI_FONT
PingLabel.TextXAlignment = Enum.TextXAlignment.Left
PingLabel.ZIndex = 52
PingLabel.Parent = IslandInner

local PingUnit = Instance.new("TextLabel")
PingUnit.AnchorPoint = Vector2.new(0, 0.5)
PingUnit.Position = UDim2.new(0, 174, 0.5, 0)
PingUnit.Size = UDim2.fromOffset(18, 20)
PingUnit.BackgroundTransparency = 1
PingUnit.Text = "ms"
PingUnit.TextColor3 = Color3.fromRGB(0, 0, 0)
PingUnit.TextSize = 11
PingUnit.Font = UI_FONT
PingUnit.TextXAlignment = Enum.TextXAlignment.Left
PingUnit.ZIndex = 52
PingUnit.Parent = IslandInner

-- ==================== FPS / Ping ====================
local fpsAcc, fpsFrames = 0, 0
do
    local pingAcc = 1
    local pingItem = nil
    connect(RunService.RenderStepped, function(dt)
        fpsAcc += dt
        fpsFrames += 1
        if fpsAcc >= 0.75 then
            FpsLabel.Text = tostring(math.floor(fpsFrames / fpsAcc + 0.5))
            fpsAcc = 0
            fpsFrames = 0
        end
        pingAcc += dt
        if pingAcc >= 1 then
            pingAcc = 0
            local ping = 0
            pcall(function()
                if not (pingItem and pingItem.Parent) then
                    local network = game:GetService("Stats"):FindFirstChild("Network")
                    local ss = network and network:FindFirstChild("ServerStatsItem")
                    pingItem = ss and ss:FindFirstChild("Data Ping") or nil
                end
                if pingItem then ping = tonumber(pingItem:GetValue()) or 0 end
            end)
            if ping <= 0 then
                pcall(function() ping = LP:GetNetworkPing() * 1000 end)
            end
            if ping > 0 then
                PingLabel.Text = tostring(math.floor(ping + 0.5))
            end
        end
    end)
end
-- >>>>>>>>>> 第 3 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 4 段开始 <<<<<<<<<<
-- ==================== 主面板 ====================
local openMain, closeMain

local Main = Instance.new("Frame")
Main.Name = "MainPanel"
Main.AnchorPoint = Vector2.new(0.5, 0.5)
Main.Position = UDim2.new(0.5, 0, 0.5, 0)
Main.Size = UDim2.fromOffset(400, 320)
Main.BackgroundColor3 = C.panel
Main.BackgroundTransparency = 0.05
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Visible = false
Main.Active = true
Main.ZIndex = 10
Main.Parent = Root
addCorner(Main, 22)
makeAnimatedStroke(Main, 2.5)

-- ==================== 右侧上滑退出 / 减号 ====================
local SideControls = Instance.new("Frame")
SideControls.AnchorPoint = Vector2.new(0, 0)
SideControls.Position = UDim2.new(1, 6, 0, 0)
SideControls.Size = UDim2.fromOffset(30, 320)
SideControls.BackgroundTransparency = 1
SideControls.BorderSizePixel = 0
SideControls.ZIndex = 30
SideControls.Parent = Main

local SwipeBar = Instance.new("Frame")
SwipeBar.Size = UDim2.fromOffset(30, 282)
SwipeBar.Position = UDim2.fromOffset(0, 0)
SwipeBar.BackgroundColor3 = C.card
SwipeBar.BackgroundTransparency = 0.15
SwipeBar.BorderSizePixel = 0
SwipeBar.Active = true
SwipeBar.ZIndex = 31
SwipeBar.Parent = SideControls
addCorner(SwipeBar, 15)
makeAnimatedStroke(SwipeBar, 1.5)

local SwipeIcon = Instance.new("TextLabel")
SwipeIcon.Size = UDim2.fromScale(1, 1)
SwipeIcon.BackgroundTransparency = 1
SwipeIcon.Text = "↑"
SwipeIcon.TextColor3 = C.dim
SwipeIcon.TextSize = 16
SwipeIcon.Font = Enum.Font.GothamBold
SwipeIcon.ZIndex = 32
SwipeIcon.Parent = SwipeBar

local MinusCircle = Instance.new("TextButton")
MinusCircle.Size = UDim2.fromOffset(30, 30)
MinusCircle.Position = UDim2.fromOffset(0, 290)
MinusCircle.BackgroundColor3 = C.card
MinusCircle.BackgroundTransparency = 0.15
MinusCircle.BorderSizePixel = 0
MinusCircle.Text = "−"
MinusCircle.TextColor3 = C.text
MinusCircle.TextSize = 18
MinusCircle.Font = Enum.Font.GothamBold
MinusCircle.AutoButtonColor = false
MinusCircle.ZIndex = 31
MinusCircle.Parent = SideControls
addCorner(MinusCircle, 999)
makeAnimatedStroke(MinusCircle, 1.5)

MinusCircle.Activated:Connect(function()
    if closeMain then closeMain() end
end)

local swipeStartY = nil
SwipeBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        swipeStartY = input.Position.Y
    end
end)
SwipeBar.InputEnded:Connect(function(input)
    if not swipeStartY then return end
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        local dy = input.Position.Y - swipeStartY
        swipeStartY = nil
        if dy < -30 and closeMain then closeMain() end
    end
end)

-- ==================== 主面板内容 ====================
local MainContent = Instance.new("Frame")
MainContent.Size = UDim2.fromScale(1, 1)
MainContent.BackgroundTransparency = 1
MainContent.BorderSizePixel = 0
MainContent.ZIndex = 3
MainContent.Parent = Main

local BrandLabel = Instance.new("TextLabel")
BrandLabel.Position = UDim2.fromOffset(12, 10)
BrandLabel.Size = UDim2.fromOffset(104, 20)
BrandLabel.BackgroundTransparency = 1
BrandLabel.Text = "DB UI"
BrandLabel.TextColor3 = C.text
BrandLabel.TextSize = 16
BrandLabel.Font = NOTIFY_FONT
BrandLabel.TextXAlignment = Enum.TextXAlignment.Left
BrandLabel.ZIndex = 4
BrandLabel.Parent = MainContent

local Sidebar = Instance.new("ScrollingFrame")
Sidebar.Position = UDim2.fromOffset(12, 36)
Sidebar.Size = UDim2.new(0, 120, 1, -92)
Sidebar.BackgroundTransparency = 1
Sidebar.BorderSizePixel = 0
Sidebar.ScrollBarThickness = 2
Sidebar.ScrollBarImageColor3 = C.divider
Sidebar.CanvasSize = UDim2.fromOffset(0, 14 * 28)
Sidebar.ZIndex = 4
Sidebar.Parent = MainContent

local Content = Instance.new("Frame")
Content.Position = UDim2.fromOffset(140, 10)
Content.Size = UDim2.new(1, -152, 1, -20)
Content.BackgroundTransparency = 1
Content.ZIndex = 4
Content.Parent = MainContent

local rows = Instance.new("ScrollingFrame")
rows.Position = UDim2.fromOffset(0, 0)
rows.Size = UDim2.fromScale(1, 1)
rows.BackgroundTransparency = 1
rows.BorderSizePixel = 0
rows.ScrollBarThickness = 2
rows.ScrollBarImageColor3 = C.divider
rows.CanvasSize = UDim2.fromOffset(0, 224)
rows.ZIndex = 4
rows.Parent = Content

local ProfileFrame = Instance.new("Frame")
ProfileFrame.AnchorPoint = Vector2.new(0, 1)
ProfileFrame.Position = UDim2.new(0, 12, 1, -10)
ProfileFrame.Size = UDim2.fromOffset(220, 34)
ProfileFrame.BackgroundTransparency = 1
ProfileFrame.ClipsDescendants = true
ProfileFrame.ZIndex = 4
ProfileFrame.Parent = MainContent

local Avatar = Instance.new("ImageLabel")
Avatar.Size = UDim2.fromOffset(28, 28)
Avatar.BackgroundColor3 = C.card
Avatar.BackgroundTransparency = 0.3
Avatar.BorderSizePixel = 0
Avatar.ZIndex = 5
Avatar.Parent = ProfileFrame
addCorner(Avatar, 999)
pcall(function()
    Avatar.Image = Players:GetUserThumbnailAsync(LP.UserId,
        Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
end)

local NameLabel = Instance.new("TextLabel")
NameLabel.Position = UDim2.fromOffset(36, 0)
NameLabel.Size = UDim2.fromOffset(180, 16)
NameLabel.BackgroundTransparency = 1
NameLabel.Text = "@" .. LP.Name
NameLabel.TextColor3 = C.text
NameLabel.TextSize = 12
NameLabel.Font = UI_FONT
NameLabel.TextXAlignment = Enum.TextXAlignment.Left
NameLabel.TextTruncate = Enum.TextTruncate.AtEnd
NameLabel.ZIndex = 5
NameLabel.Parent = ProfileFrame

local RegLabel = Instance.new("TextLabel")
RegLabel.Position = UDim2.fromOffset(36, 16)
RegLabel.Size = UDim2.fromOffset(180, 14)
RegLabel.BackgroundTransparency = 1
RegLabel.Text = "注册: " .. os.date("%Y-%m-%d", os.time() - LP.AccountAge * 86400)
RegLabel.TextColor3 = C.dim
RegLabel.TextSize = 9
RegLabel.Font = UI_FONT
RegLabel.TextXAlignment = Enum.TextXAlignment.Left
RegLabel.TextTruncate = Enum.TextTruncate.AtEnd
RegLabel.ZIndex = 5
RegLabel.Parent = ProfileFrame
-- >>>>>>>>>> 第 4 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 5 段开始 <<<<<<<<<<
-- ==================== 分类和真实功能数据（名字不改名） ====================
local CATEGORIES = { "主功能", "更新日志", "通用/杂顶", "设置" }

local FUNC_LIST = {
    { "AutoAttack",   "主功能" },
    { "enable",       "主功能" },
    { "enablenpc",    "主功能" },
    { "teamcheck",    "主功能" },
    { "friendcheck",  "主功能" },
    { "WeaponHit",    "主功能" },
    { "PurchaseChest","主功能" },
    { "OpenChest",    "主功能" },
    { "ESP_Enabled",  "通用/杂顶" },
    { "ESP_Box",      "通用/杂顶" },
    { "ESP_Skeleton", "通用/杂顶" },
    { "ESP_Health",   "通用/杂顶" },
    { "ESP_Distance", "通用/杂顶" },
    { "ESP_TeamCheck","通用/杂顶" },
    { "ESP_NPC",      "通用/杂顶" },
    { "Highlight",    "通用/杂顶" },
    { "AntiAfk",      "通用/杂顶" },
    { "setfpscap",    "通用/杂顶" },
    { "FullBright",   "通用/杂顶" },
    { "Copy JobId",   "更新日志" },
    { "Copy PlaceId", "更新日志" },
    { "Rejoin",       "更新日志" },
    { "Unload",       "设置" },
}

local EXAMPLES = {}
for c = 1, #CATEGORIES do EXAMPLES[c] = {} end
for _, item in ipairs(FUNC_LIST) do
    local ci = 1
    for i, c in ipairs(CATEGORIES) do
        if c == item[2] then ci = i end
    end
    table.insert(EXAMPLES[ci], item[1])
end

local states = {}
for c = 1, #CATEGORIES do
    states[c] = {}
    for e = 1, #EXAMPLES[c] do states[c][e] = false end
end

local inputValues, sliderValues = {}, {}
for c = 1, #CATEGORIES do
    inputValues[c] = ""
    sliderValues[c] = 50
end

-- ==================== 右上角功能名堆叠 ====================
local FUNC_ITEM_H = 46
local FuncStack = Instance.new("Frame")
FuncStack.AnchorPoint = Vector2.new(1, 0)
FuncStack.Position = UDim2.new(1, -18, 0, 14)
FuncStack.Size = UDim2.fromOffset(300, FUNC_ITEM_H)
FuncStack.BackgroundTransparency = 1
FuncStack.BorderSizePixel = 0
FuncStack.Visible = true
FuncStack.ZIndex = 300
FuncStack.Parent = Root

local funcItems = {}
local function updateFuncStackSize()
    FuncStack.Size = UDim2.fromOffset(300,
        math.max(FUNC_ITEM_H, #funcItems * FUNC_ITEM_H))
end
local function getFuncIndex(key)
    for i, item in ipairs(funcItems) do
        if item.key == key then return i end
    end
    return nil
end
local function relayoutFuncItems()
    for i, item in ipairs(funcItems) do
        local targetY = (i - 1) * FUNC_ITEM_H
        if item.tween then item.tween:Cancel() end
        item.tween = TweenService:Create(item.label,
            TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
            { Position = UDim2.new(1, 0, 0, targetY) })
        item.tween:Play()
    end
    updateFuncStackSize()
end
local function addFuncItem(key, name)
    if getFuncIndex(key) then return end
    local label = Instance.new("TextLabel")
    label.AnchorPoint = Vector2.new(1, 0)
    label.Position = UDim2.new(1, 340, 0, 0)
    label.Size = UDim2.fromOffset(300, 34)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextSize = 20
    label.Font = NOTIFY_FONT
    label.TextXAlignment = Enum.TextXAlignment.Right
    label.TextTransparency = 1
    label.ZIndex = 301
    label.Parent = FuncStack
    local grad = Instance.new("UIGradient")
    grad.Color = themeSeq(themeClock * 0.8)
    grad.Parent = label
    table.insert(labelGradients, grad)
    table.insert(funcItems, 1, { key = key, name = name, label = label })
    for i = 2, #funcItems do
        local item = funcItems[i]
        local targetY = (i - 1) * FUNC_ITEM_H
        if item.tween then item.tween:Cancel() end
        item.tween = TweenService:Create(item.label,
            TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
            { Position = UDim2.new(1, 0, 0, targetY) })
        item.tween:Play()
    end
    updateFuncStackSize()
    local fromTop = math.random(1, 2) == 1
    task.delay(0.55, function()
        if not label or not label.Parent then return end
        local idx = getFuncIndex(key)
        if not idx then return end
        local targetY = (idx - 1) * FUNC_ITEM_H
        if fromTop then
            label.Position = UDim2.new(1, 0, 0, targetY - 54)
        else
            label.Position = UDim2.new(1, 340, 0, targetY)
        end
        TweenService:Create(label,
            TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
            { Position = UDim2.new(1, 0, 0, targetY), TextTransparency = 0 }):Play()
    end)
end
local function removeFuncItem(key)
    local idx = getFuncIndex(key)
    if not idx then return end
    local item = table.remove(funcItems, idx)
    if item.tween then item.tween:Cancel() end
    local y = item.label.Position.Y.Offset
    TweenService:Create(item.label,
        TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
        { Position = UDim2.new(1, 340, 0, y), TextTransparency = 1 }):Play()
    task.delay(0.7, function()
        if item.label then item.label:Destroy() end
    end)
    task.delay(0.2, relayoutFuncItems)
end
-- >>>>>>>>>> 第 5 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 6 段开始 <<<<<<<<<<
-- ==================== 功能核心引用 ====================
-- Flags / Funcs / BulletHook / Remote / Lighting 由第 9 段功能核心定义
-- 这里只做分发：点一下快捷按钮就执行对应功能

local function runFunc(name)
    if name == "AutoAttack" then
        Flags.AutoAttack = not Flags.AutoAttack
        Funcs.Attack(Flags.AutoAttack)
        showToast("AutoAttack " .. (Flags.AutoAttack and "已启动" or "已停止"))

    elseif name == "enable" then
        BulletHook.enable = not BulletHook.enable
        showToast("enable " .. (BulletHook.enable and "已启动" or "已停止"))

    elseif name == "enablenpc" then
        BulletHook.enablenpc = not BulletHook.enablenpc
        showToast("enablenpc " .. (BulletHook.enablenpc and "已启动" or "已停止"))

    elseif name == "teamcheck" then
        BulletHook.teamcheck = not BulletHook.teamcheck
        Flags.ESPTeamCheck = BulletHook.teamcheck
        showToast("teamcheck " .. (BulletHook.teamcheck and "已启动" or "已停止"))

    elseif name == "friendcheck" then
        BulletHook.friendcheck = not BulletHook.friendcheck
        showToast("friendcheck " .. (BulletHook.friendcheck and "已启动" or "已停止"))

    elseif name == "WeaponHit" then
        Flags.WeaponHit = not Flags.WeaponHit
        Funcs.Chest(Flags.WeaponHit)
        showToast("WeaponHit " .. (Flags.WeaponHit and "已启动" or "已停止"))

    elseif name == "PurchaseChest" then
        local fn = Remote({ "Remotes" }, "PurchaseChestKeyFunction")
        if fn then
            pcall(function() fn:InvokeServer(1, 25000) end)
            showToast("PurchaseChestKey 已发送")
        else
            showToast("未找到 PurchaseChestKeyFunction")
        end

    elseif name == "OpenChest" then
        local fn = Remote({ "Remotes" }, "OpenChestFunction")
        if fn then
            pcall(function() fn:InvokeServer(1, false) end)
            showToast("OpenChest 已发送")
        else
            showToast("未找到 OpenChestFunction")
        end

    elseif name == "ESP_Enabled" then
        Flags.ESP = not Flags.ESP
        if not Flags.ESP then Funcs.ClearESP() end
        showToast("ESP " .. (Flags.ESP and "已启动" or "已停止"))

    elseif name == "ESP_Box" then
        Flags.ESPBox = not Flags.ESPBox
        showToast("ESP_Box " .. (Flags.ESPBox and "已启动" or "已停止"))

    elseif name == "ESP_Skeleton" then
        Flags.ESPSkeleton = not Flags.ESPSkeleton
        showToast("ESP_Skeleton " .. (Flags.ESPSkeleton and "已启动" or "已停止"))

    elseif name == "ESP_Health" then
        Flags.ESPHealth = not Flags.ESPHealth
        showToast("ESP_Health " .. (Flags.ESPHealth and "已启动" or "已停止"))

    elseif name == "ESP_Distance" then
        Flags.ESPDistance = not Flags.ESPDistance
        showToast("ESP_Distance " .. (Flags.ESPDistance and "已启动" or "已停止"))

    elseif name == "ESP_TeamCheck" then
        Flags.ESPTeamCheck = not Flags.ESPTeamCheck
        showToast("ESP_TeamCheck " .. (Flags.ESPTeamCheck and "已启动" or "已停止"))

    elseif name == "ESP_NPC" then
        Flags.ESPNPC = not Flags.ESPNPC
        showToast("ESP_NPC " .. (Flags.ESPNPC and "已启动" or "已停止"))

    elseif name == "Highlight" then
        Flags.Highlight = not Flags.Highlight
        if not Flags.Highlight then
            for _, o in ipairs(workspace:GetDescendants()) do
                if o:IsA("Highlight") and o.Name == "SonicHL" then
                    pcall(function() o:Destroy() end)
                end
            end
        end
        showToast("Highlight " .. (Flags.Highlight and "已启动" or "已停止"))

    elseif name == "AntiAfk" then
        Flags.AntiAfk = not Flags.AntiAfk
        Funcs.AntiAfk(Flags.AntiAfk)
        showToast("AntiAfk " .. (Flags.AntiAfk and "已启动" or "已停止"))

    elseif name == "setfpscap" then
        if setfpscap then
            pcall(function() setfpscap(240) end)
            showToast("FPS 已解锁至 240")
        else
            showToast("执行器不支持 setfpscap")
        end

    elseif name == "FullBright" then
        Flags.FullBright = not Flags.FullBright
        pcall(function()
            Lighting.Brightness = Flags.FullBright and 2 or 1
            Lighting.ClockTime = Flags.FullBright and 14 or 12
            Lighting.FogEnd = Flags.FullBright and 100000 or 1000
            Lighting.GlobalShadows = not Flags.FullBright
        end)
        showToast("FullBright " .. (Flags.FullBright and "已启动" or "已停止"))

    elseif name == "Copy JobId" then
        if setclipboard then
            pcall(function() setclipboard(game.JobId) end)
            showToast("已复制 JobId")
        else
            showToast("不支持剪贴板")
        end

    elseif name == "Copy PlaceId" then
        if setclipboard then
            pcall(function() setclipboard(tostring(game.PlaceId)) end)
            showToast("已复制 PlaceId")
        else
            showToast("不支持剪贴板")
        end

    elseif name == "Rejoin" then
        pcall(function()
            TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
        end)

    elseif name == "Unload" then
        Funcs.ClearESP()
        for _, c in ipairs(connections) do
            pcall(function() c:Disconnect() end)
        end
        Screen:Destroy()
        BlurFX:Destroy()
    end
end
-- >>>>>>>>>> 第 6 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 7 段开始 <<<<<<<<<<
local quickButtons = {}
local toggleRefs = {}
local setQuickActive
local removeQuickButton
local activeQuickDrag = nil

local function makeQuickButton(key, name, cat, ex)
    if quickButtons[key] then return end

    local btn = Instance.new("TextButton")
    btn.AnchorPoint = Vector2.new(0.5, 0.5)
    btn.Position = UDim2.fromScale(0.25 + math.random() * 0.5, 0.30 + math.random() * 0.40)
    btn.Size = UDim2.fromOffset(96, 30)
    btn.BackgroundColor3 = C.card
    btn.BackgroundTransparency = 0.25
    btn.BorderSizePixel = 0
    btn.Text = name
    btn.TextColor3 = C.text
    btn.TextSize = 12
    btn.Font = UI_FONT
    btn.AutoButtonColor = false
    btn.ZIndex = 250
    btn.Parent = Root
    addCorner(btn, 15)

    local border = Instance.new("Frame")
    border.Size = UDim2.fromScale(1, 1)
    border.BackgroundTransparency = 1
    border.Parent = btn
    addCorner(border, 15)

    local staticStroke = Instance.new("UIStroke")
    staticStroke.Thickness = 1.5
    staticStroke.Color = C.dim2
    staticStroke.Transparency = 0.15
    staticStroke.Parent = border

    local animStroke = makeAnimatedStroke(btn, 1.5)
    animStroke.Transparency = 1

    quickButtons[key] = {
        btn = btn, name = name, cat = cat, ex = ex,
        active = false,
        staticStroke = staticStroke,
        animStroke = animStroke,
    }

    local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
    local moved, lastDragTime = false, 0

    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            if activeQuickDrag and activeQuickDrag ~= key then return end
            activeQuickDrag = key
            dragging = true
            dragInput = input
            dragStart = input.Position
            startPos = btn.Position
            moved = false
        end
    end)

    connect(UIS.InputChanged, function(input)
        if not dragging or input ~= dragInput then return end
        local delta
        if input.UserInputType == Enum.UserInputType.Touch then
            delta = input.Position - dragStart
        elseif input.UserInputType == Enum.UserInputType.MouseMovement then
            local cur = UIS:GetMouseLocation()
            delta = Vector2.new(cur.X, cur.Y) - dragStart
        else
            return
        end
        if delta.Magnitude > 8 then moved = true end
        if moved then
            btn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                                    startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    connect(UIS.InputEnded, function(input)
        if not dragging or input ~= dragInput then return end
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
            dragInput = nil
            dragStart = nil
            if activeQuickDrag == key then activeQuickDrag = nil end
            if moved then lastDragTime = os.clock() end
        end
    end)

    -- 点一下就启动：拖动不算点击
    btn.Activated:Connect(function()
        if moved then return end
        if os.clock() - lastDragTime < 0.25 then return end
        local q = quickButtons[key]
        if not q then return end
        playToggleSound(q.active)
        runFunc(q.name)
    end)
end

setQuickActive = function(key, active)
    local q = quickButtons[key]
    if not q then return end
    q.active = active
    if active then
        addFuncItem(key, q.name)
        TweenService:Create(q.animStroke, TweenInfo.new(0.3), { Transparency = 0 }):Play()
        TweenService:Create(q.staticStroke, TweenInfo.new(0.3), { Transparency = 1 }):Play()
        TweenService:Create(q.btn, TweenInfo.new(0.3), { BackgroundTransparency = 0.15 }):Play()
    else
        removeFuncItem(key)
        TweenService:Create(q.animStroke, TweenInfo.new(0.3), { Transparency = 1 }):Play()
        TweenService:Create(q.staticStroke, TweenInfo.new(0.3), { Transparency = 0.15 }):Play()
        TweenService:Create(q.btn, TweenInfo.new(0.3), { BackgroundTransparency = 0.25 }):Play()
    end
end

removeQuickButton = function(key)
    local q = quickButtons[key]
    if not q then return end
    quickButtons[key] = nil
    removeFuncItem(key)
    TweenService:Create(q.btn,
        TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
        { BackgroundTransparency = 1, TextTransparency = 1 }):Play()
    task.delay(0.25, function()
        if q.btn then q.btn:Destroy() end
    end)
end
-- >>>>>>>>>> 第 7 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 8 段开始 <<<<<<<<<<
local quickButtons = {}
local toggleRefs = {}
local setQuickActive
local removeQuickButton
local activeQuickDrag = nil

-- ==================== 输入行 ====================
local function makeInputRow(cat)
    local row = Instance.new("CanvasGroup")
    row.Size = UDim2.new(1, 0, 0, 28)
    row.Position = UDim2.fromOffset(0, 170)
    row.BackgroundColor3 = C.card
    row.BackgroundTransparency = 0.25
    row.BorderSizePixel = 0
    row.GroupTransparency = 1
    row.ZIndex = 4
    row.Parent = rows
    addCorner(row, 10)

    local label = Instance.new("TextLabel")
    label.Position = UDim2.fromOffset(8, 0)
    label.Size = UDim2.fromOffset(64, 28)
    label.BackgroundTransparency = 1
    label.Text = "输入示例"
    label.TextColor3 = C.text
    label.TextSize = 12
    label.Font = UI_FONT
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 5
    label.Parent = row

    local box = Instance.new("TextBox")
    box.AnchorPoint = Vector2.new(1, 0.5)
    box.Position = UDim2.new(1, -8, 0.5, 0)
    box.Size = UDim2.fromOffset(100, 20)
    box.BackgroundColor3 = C.card
    box.BackgroundTransparency = 0.2
    box.BorderSizePixel = 0
    box.Text = inputValues[cat]
    box.PlaceholderText = "输入..."
    box.PlaceholderColor3 = C.dim
    box.TextColor3 = C.text
    box.TextSize = 11
    box.Font = UI_FONT
    box.ClearTextOnFocus = false
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.ZIndex = 5
    box.Parent = row
    addCorner(box, 10)

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 7)
    pad.PaddingRight = UDim.new(0, 7)
    pad.Parent = box

    box:GetPropertyChangedSignal("Text"):Connect(function()
        inputValues[cat] = box.Text
    end)

    task.delay(0.5, function()
        if row and row.Parent then
            TweenService:Create(row,
                TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                { Position = UDim2.fromOffset(0, 170), GroupTransparency = 0 }):Play()
        end
    end)
end

-- ==================== 滑块行 ====================
local activeSlider = nil
local function makeSliderRow(cat)
    local row = Instance.new("CanvasGroup")
    row.Size = UDim2.new(1, 0, 0, 28)
    row.Position = UDim2.fromOffset(0, 202)
    row.BackgroundColor3 = C.card
    row.BackgroundTransparency = 0.25
    row.BorderSizePixel = 0
    row.GroupTransparency = 1
    row.ZIndex = 4
    row.Parent = rows
    addCorner(row, 10)

    local label = Instance.new("TextLabel")
    label.Position = UDim2.fromOffset(8, 0)
    label.Size = UDim2.fromOffset(64, 28)
    label.BackgroundTransparency = 1
    label.Text = "滑动示例"
    label.TextColor3 = C.text
    label.TextSize = 12
    label.Font = UI_FONT
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 5
    label.Parent = row

    local num = Instance.new("TextLabel")
    num.AnchorPoint = Vector2.new(1, 0.5)
    num.Position = UDim2.new(1, -110, 0.5, 0)
    num.Size = UDim2.fromOffset(24, 28)
    num.BackgroundTransparency = 1
    num.Text = tostring(sliderValues[cat])
    num.TextColor3 = C.text
    num.TextSize = 11
    num.Font = UI_FONT
    num.TextXAlignment = Enum.TextXAlignment.Center
    num.ZIndex = 5
    num.Parent = row

    local track = Instance.new("Frame")
    track.AnchorPoint = Vector2.new(1, 0.5)
    track.Position = UDim2.new(1, -8, 0.5, 0)
    track.Size = UDim2.fromOffset(90, 5)
    track.BackgroundColor3 = C.divider
    track.BackgroundTransparency = 0.1
    track.BorderSizePixel = 0
    track.ZIndex = 5
    track.Parent = row
    addCorner(track, 3)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.fromScale(sliderValues[cat] / 100, 1)
    fill.BackgroundColor3 = THEME_BLUE
    fill.BorderSizePixel = 0
    fill.ZIndex = 6
    fill.Parent = track
    addCorner(fill, 3)

    local knob = Instance.new("Frame")
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.fromScale(sliderValues[cat] / 100, 0.5)
    knob.Size = UDim2.fromOffset(12, 12)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.ZIndex = 6
    knob.Parent = track
    addCorner(knob, 999)

    local hit = Instance.new("TextButton")
    hit.AnchorPoint = Vector2.new(1, 0.5)
    hit.Position = UDim2.new(1, -2, 0.5, 0)
    hit.Size = UDim2.fromOffset(104, 24)
    hit.BackgroundTransparency = 1
    hit.Text = ""
    hit.AutoButtonColor = false
    hit.ZIndex = 7
    hit.Parent = row

    local function setValue(v)
        v = math.clamp(math.floor(v + 0.5), 1, 100)
        sliderValues[cat] = v
        num.Text = tostring(v)
        fill.Size = UDim2.fromScale(v / 100, 1)
        knob.Position = UDim2.fromScale(v / 100, 0.5)
    end

    hit.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            activeSlider = { track = track, setValue = setValue }
            local rel = (input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X
            setValue(math.clamp(rel, 0, 1) * 99 + 1)
        end
    end)

    task.delay(0.6, function()
        if row and row.Parent then
            TweenService:Create(row,
                TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                { Position = UDim2.fromOffset(0, 202), GroupTransparency = 0 }):Play()
        end
    end)
end
-- >>>>>>>>>> 第 8 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 9 段开始 <<<<<<<<<<
-- ==================== 功能开关行 ====================
local function makeRow(cat, ex)
    local name = EXAMPLES[cat][ex]
    local key = tostring(cat) .. ":" .. name

    local row = Instance.new("CanvasGroup")
    row.Size = UDim2.new(1, 0, 0, 28)
    row.Position = UDim2.fromOffset(0, (ex - 1) * 32 + 10)
    row.BackgroundColor3 = C.card
    row.BackgroundTransparency = 0.25
    row.BorderSizePixel = 0
    row.GroupTransparency = 1
    row.ZIndex = 4
    row.Parent = rows
    addCorner(row, 10)

    local label = Instance.new("TextLabel")
    label.Position = UDim2.fromOffset(8, 0)
    label.Size = UDim2.new(1, -56, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = C.text
    label.TextSize = 12
    label.Font = UI_FONT
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 5
    label.Parent = row

    local track = Instance.new("Frame")
    track.AnchorPoint = Vector2.new(1, 0.5)
    track.Position = UDim2.new(1, -8, 0.5, 0)
    track.Size = UDim2.fromOffset(34, 20)
    track.BackgroundColor3 = states[cat][ex] and THEME_BLUE or C.card
    track.BackgroundTransparency = states[cat][ex] and 0.15 or 0.3
    track.BorderSizePixel = 0
    track.ZIndex = 5
    track.Parent = row
    addCorner(track, 10)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(14, 14)
    knob.Position = UDim2.fromOffset(states[cat][ex] and 17 or 3, 3)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.ZIndex = 6
    knob.Parent = track
    addCorner(knob, 999)

    toggleRefs[key] = { track = track, knob = knob }

    local hit = Instance.new("TextButton")
    hit.Size = UDim2.fromScale(1, 1)
    hit.BackgroundTransparency = 1
    hit.Text = ""
    hit.AutoButtonColor = false
    hit.ZIndex = 7
    hit.Parent = track

    -- 开关只放 / 收快捷按钮；点快捷按钮才真正启动
    hit.Activated:Connect(function()
        local on = not states[cat][ex]
        states[cat][ex] = on
        playToggleSound(on)
        showToast(on and (name .. " 快捷按钮已放置") or (name .. " 快捷按钮已移除"))
        TweenService:Create(track, TweenInfo.new(0.2), {
            BackgroundColor3 = on and THEME_BLUE or C.card,
            BackgroundTransparency = on and 0.15 or 0.3,
        }):Play()
        TweenService:Create(knob,
            TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            { Position = UDim2.fromOffset(on and 17 or 3, 3) }):Play()
        if on then
            if not quickButtons[key] then
                makeQuickButton(key, name, cat, ex)
            end
            setQuickActive(key, true)
        else
            if quickButtons[key] then
                removeQuickButton(key)
            end
        end
    end)

    task.delay((ex - 1) * 0.08, function()
        if row and row.Parent then
            TweenService:Create(row,
                TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                { Position = UDim2.fromOffset(0, (ex - 1) * 32), GroupTransparency = 0 }):Play()
        end
    end)
end

-- ==================== 分类切换 ====================
local catButtons = {}
local currentCat = 1
local renderCategory

renderCategory = function(cat)
    currentCat = cat
    activeSlider = nil
    for i, btn in ipairs(catButtons) do
        btn.BackgroundTransparency = (i == cat) and 0.3 or 1
        btn.TextColor3 = (i == cat) and C.text or C.dim
    end
    for _, child in ipairs(rows:GetChildren()) do
        if child:IsA("CanvasGroup") then child:Destroy() end
    end
    for e = 1, #EXAMPLES[cat] do
        makeRow(cat, e)
    end
    makeInputRow(cat)
    makeSliderRow(cat)
end

for i, name in ipairs(CATEGORIES) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 24)
    btn.Position = UDim2.fromOffset(0, (i - 1) * 28)
    btn.BackgroundColor3 = C.card
    btn.BackgroundTransparency = 1
    btn.BorderSizePixel = 1
    btn.Text = name
    btn.TextColor3 = C.dim
    btn.TextSize = 12
    btn.Font = UI_FONT
    btn.AutoButtonColor = false
    btn.TextTransparency = 1
    btn.ZIndex = 5
    btn.Parent = Sidebar
    addCorner(btn, 10)
    btn.Activated:Connect(function() renderCategory(i) end)
    catButtons[i] = btn
end

local function animateSidebar()
    for i, btn in ipairs(catButtons) do
        local targetY = (i - 1) * 28
        btn.Position = UDim2.fromOffset(0, targetY + 10)
        btn.TextTransparency = 1
        btn.BackgroundTransparency = 1
        task.delay((i - 1) * 0.10, function()
            if not btn or not btn.Parent then return end
            TweenService:Create(btn,
                TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                {
                    Position = UDim2.fromOffset(0, targetY),
                    TextTransparency = 0,
                    BackgroundTransparency = (i == currentCat) and 0.3 or 1,
                }):Play()
        end)
    end
end
-- >>>>>>>>>> 第 9 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 10 段开始 <<<<<<<<<<
-- ==================== 顶部信息条 ====================
local expanded = false
local morphing = false

local TopInfoLayer = Instance.new("Frame")
TopInfoLayer.AnchorPoint = Vector2.new(0.5, 0.5)
TopInfoLayer.Size = UDim2.fromOffset(356, 30)
TopInfoLayer.BackgroundTransparency = 1
TopInfoLayer.Visible = false
TopInfoLayer.ZIndex = 40
TopInfoLayer.Parent = Root

local function makeTopPill(text, x, width, radius)
    local p = Instance.new("TextButton")
    p.Position = UDim2.fromOffset(x, 0)
    p.Size = UDim2.fromOffset(width, 30)
    p.BackgroundColor3 = C.card
    p.BackgroundTransparency = 0.25
    p.BorderSizePixel = 0
    p.Text = text
    p.TextColor3 = C.text
    p.TextSize = 12
    p.Font = UI_FONT
    p.AutoButtonColor = false
    p.ZIndex = 41
    p.Parent = TopInfoLayer
    addCorner(p, radius)
    makeAnimatedStroke(p, 1.5)
    return p
end

local TimePill = makeTopPill("0:00", 0, 64, 10)
local FpsPill  = makeTopPill("FPS: --", 72, 74, 14)
local PingPill = makeTopPill("Ping: --", 154, 82, 18)
local ClearBtn = makeTopPill("清理快捷按钮", 244, 112, 12)

task.spawn(function()
    while task.wait(1) do
        TimePill.Text = os.date("!%H:%M", os.time() + 8 * 3600)
    end
end)

connect(RunService.RenderStepped, function()
    FpsPill.Text  = "FPS: " .. FpsLabel.Text
    PingPill.Text = "Ping: " .. PingLabel.Text
end)

ClearBtn.Activated:Connect(function()
    for c = 1, #CATEGORIES do
        for e = 1, #EXAMPLES[c] do
            states[c][e] = false
        end
    end
    local list = {}
    for key, q in pairs(quickButtons) do
        table.insert(list, q)
        quickButtons[key] = nil
        removeFuncItem(key)
    end
    for _, q in ipairs(list) do
        TweenService:Create(q.btn,
            TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
            { BackgroundTransparency = 1, TextTransparency = 1 }):Play()
        task.delay(0.25, function()
            if q.btn then q.btn:Destroy() end
        end)
    end
    for _, ref in pairs(toggleRefs) do
        if ref.track and ref.track.Parent then
            ref.track.BackgroundColor3 = C.card
            ref.track.BackgroundTransparency = 0.3
            ref.knob.Position = UDim2.fromOffset(3, 3)
        end
    end
end)

-- ==================== 尺寸自适应 ====================
local function updateSideControls()
    local h = Main.Size.Y.Offset
    if h <= 0 then return end
    SideControls.Size = UDim2.fromOffset(30, h)
    SwipeBar.Size = UDim2.fromOffset(30, math.max(36, h - 38))
    MinusCircle.Position = UDim2.fromOffset(0, h - 30)
end

local function updateLayout()
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(800, 450)
    local portrait = vp.Y > vp.X
    local w, h
    if portrait then
        w = math.clamp(vp.X * 0.85, 300, 440)
        h = math.clamp(vp.Y * 0.55, 300, 460)
    else
        w = math.clamp(vp.X * 0.50, 380, 540)
        h = math.clamp(vp.Y * 0.65, 300, 460)
    end
    Main.Size = UDim2.fromOffset(w, h)
    Main.Position = UDim2.new(0.5, 0, 0.5, 0)
    updateSideControls()
    TopInfoLayer.Position = UDim2.new(0.5, 0, 0.5, -h / 2 - 30)
end
updateLayout()
if workspace.CurrentCamera then
    connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), updateLayout)
end

-- ==================== 打开 / 关闭 ====================
openMain = function()
    if expanded or morphing then return end
    expanded = true
    morphing = true
    BlurFX.Enabled = true
    TweenService:Create(BlurFX,
        TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Size = 14 }):Play()
    Main.Visible = false
    Island.Visible = true
    TweenService:Create(IslandInner, TweenInfo.new(0.2), { GroupTransparency = 1 }):Play()
    local tw = TweenService:Create(Island,
        TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
        { AnchorPoint = Vector2.new(0.5, 0.5), Position = Main.Position, Size = Main.Size })
    tw:Play()
    TweenService:Create(islandCorner,
        TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
        { CornerRadius = UDim.new(0, 22) }):Play()
    TweenService:Create(islandStroke,
        TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
        { Thickness = 2.5 }):Play()
    tw.Completed:Connect(function()
        if not expanded then return end
        Main.Visible = true
        Island.Visible = false
        TopInfoLayer.Visible = true
        animateSidebar()
        renderCategory(currentCat)
        morphing = false
    end)
end

closeMain = function()
    if not expanded or morphing then return end
    expanded = false
    morphing = true
    TopInfoLayer.Visible = false
    TweenService:Create(BlurFX,
        TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Size = 0 }):Play()
    task.delay(0.25, function()
        Main.Visible = false
        Island.Visible = true
        Island.AnchorPoint = Vector2.new(0.5, 0.5)
        Island.Position = Main.Position
        Island.Size = Main.Size
        islandCorner.CornerRadius = UDim.new(0, 22)
        islandStroke.Thickness = 2.5
        IslandInner.GroupTransparency = 1
        local tw = TweenService:Create(Island,
            TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
            {
                AnchorPoint = Vector2.new(0.5, 0),
                Position = UDim2.new(0.5, 0, 0, 14),
                Size = UDim2.fromOffset(IslandW, IslandH),
            })
        tw:Play()
        TweenService:Create(islandCorner,
            TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
            { CornerRadius = UDim.new(0, IslandH / 2) }):Play()
        TweenService:Create(islandStroke,
            TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
            { Thickness = 1.5 }):Play()
        tw.Completed:Connect(function()
            if expanded then return end
            TweenService:Create(IslandInner,
                TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                { GroupTransparency = 0 }):Play()
            BlurFX.Enabled = false
            morphing = false
        end)
    end)
end

-- ==================== 点击灵动岛 ====================
local islandTouch, islandStart = nil, nil
local islandMoved = false

Island.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        if islandTouch then return end
        islandTouch = input
        islandStart = input.Position
        islandMoved = false
    end
end)

connect(UIS.InputChanged, function(input)
    if input ~= islandTouch then return end
    if input.UserInputType == Enum.UserInputType.Touch then
        if (input.Position - islandStart).Magnitude > 10 then islandMoved = true end
    elseif input.UserInputType == Enum.UserInputType.MouseMovement then
        local cur = UIS:GetMouseLocation()
        if (Vector2.new(cur.X, cur.Y) - islandStart).Magnitude > 10 then
            islandMoved = true
        end
    end
end)

local function finishIslandTap(input)
    if input ~= islandTouch then return end
    local wasMoved = islandMoved
    islandTouch = nil
    islandStart = nil
    islandMoved = false
    if not wasMoved then
        if expanded then closeMain() else openMain() end
    end
end
connect(UIS.TouchEnded, finishIslandTap)
connect(UIS.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        finishIslandTap(input)
    end
end)

UIS.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        if expanded then closeMain() else openMain() end
    end
end)
-- >>>>>>>>>> 第 10 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 11 段开始 <<<<<<<<<<
-- ==================== 状态表 ====================
local Flags = setmetatable({}, {
    __index = function(_, k)
        local low = string.lower(tostring(k))
        if low:find("maxdistance") or low:find("distance") or low:find("range")
            or low:find("radius") or low:find("speed") or low:find("strength") then
            return 0
        end
        return false
    end,
})

local Funcs = {}
local ATTACK_PLACE = 124143542106350

local function Remote(path, name)
    local ok, obj = pcall(function()
        local cur = game:GetService("ReplicatedStorage")
        for _, seg in ipairs(path) do
            cur = cur:WaitForChild(seg, 3)
            if not cur then return nil end
        end
        return cur:FindFirstChild(name, 3)
    end)
    if ok then return obj end
    return nil
end

local function IsTeammate(plr)
    if not plr or plr == LP then return false end
    if Flags.ESPTeamCheck then
        if plr.Team and LP.Team and plr.Team == LP.Team and not plr.Neutral then
            return true
        end
    end
    return false
end

-- ==================== ESP ====================
local ESPDrawings = {}
local function NewBox(color)
    local o = Drawing.new("Square")
    o.Visible = false
    o.Color = color or Color3.fromRGB(255, 255, 255)
    o.Thickness = 1
    o.Filled = false
    return o
end
local function NewText(color, size)
    local o = Drawing.new("Text")
    o.Visible = false
    o.Color = color or Color3.fromRGB(255, 255, 255)
    o.Size = size or 14
    o.Font = Drawing.Fonts.Monospace
    o.Outline = true
    o.OutlineColor = Color3.new(0, 0, 0)
    return o
end
local function EnsureESP(plr)
    if ESPDrawings[plr] then return end
    local sk = {}
    for i = 1, 15 do
        local line = Drawing.new("Line")
        line.Visible = false
        line.Color = Color3.fromRGB(0, 255, 255)
        line.Thickness = 2
        sk[i] = line
    end
    ESPDrawings[plr] = {
        box = NewBox(Color3.fromRGB(255, 255, 255)),
        skeleton = sk,
        healthBar = NewBox(Color3.fromRGB(0, 255, 0)),
        healthBg = NewBox(Color3.new(0, 0, 0)),
        healthText = NewText(Color3.fromRGB(255, 255, 255), 14),
        distText = NewText(Color3.fromRGB(255, 255, 0), 14),
        nameText = NewText(Color3.fromRGB(120, 200, 255), 13),
    }
end
local function RemoveESP(plr)
    local d = ESPDrawings[plr]
    if not d then return end
    for _, v in pairs(d) do
        pcall(function() v:Remove() end)
    end
    ESPDrawings[plr] = nil
end
Funcs.ClearESP = function()
    for plr in pairs(ESPDrawings) do
        RemoveESP(plr)
    end
end

local Camera = workspace.CurrentCamera
connect(RunService.RenderStepped, function()
    Camera = workspace.CurrentCamera or Camera
    if not Flags.ESP then
        Funcs.ClearESP()
        return
    end
    local myChar = LP.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot or not Camera then return end
    local maxD = Flags.ESPMaxDistance
    if type(maxD) ~= "number" or maxD <= 0 then maxD = 1000 end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and plr.Character then
            if IsTeammate(plr) then
                RemoveESP(plr)
            else
                EnsureESP(plr)
                local char = plr.Character
                local hum = char:FindFirstChildOfClass("Humanoid")
                local root = char:FindFirstChild("HumanoidRootPart")
                local head = char:FindFirstChild("Head")
                local d = ESPDrawings[plr]
                if hum and root and head and d then
                    local dist = (root.Position - myRoot.Position).Magnitude
                    local top, onScreen = Camera:WorldToViewportPoint(
                        head.Position + Vector3.new(0, 0.4, 0))
                    local bot = select(2, Camera:WorldToViewportPoint(root.Position))
                    if onScreen and dist <= maxD and hum.Health > 0 then
                        local hh = math.max(math.abs(top.Y - bot.Y), 8)
                        local ww = hh * 0.55
                        d.box.Visible = Flags.ESPBox and true or false
                        if Flags.ESPBox then
                            d.box.Position = Vector2.new(top.X - ww / 2, top.Y)
                            d.box.Size = Vector2.new(ww, hh)
                        end
                        if Flags.ESPHealth then
                            local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                            d.healthBg.Visible = true
                            d.healthBg.Position = Vector2.new(top.X - ww / 2 - 6, top.Y)
                            d.healthBg.Size = Vector2.new(3, hh)
                            d.healthBar.Visible = true
                            d.healthBar.Position = Vector2.new(
                                top.X - ww / 2 - 6, top.Y + hh * (1 - pct))
                            d.healthBar.Size = Vector2.new(3, hh * pct)
                            d.healthBar.Color = Color3.fromRGB(
                                math.floor(255 * (1 - pct)), math.floor(255 * pct), 0)
                            d.healthText.Visible = true
                            d.healthText.Position = Vector2.new(top.X + ww / 2 + 4, top.Y)
                            d.healthText.Text = tostring(math.floor(hum.Health))
                        else
                            d.healthBg.Visible = false
                            d.healthBar.Visible = false
                            d.healthText.Visible = false
                        end
                        if Flags.ESPDistance then
                            d.distText.Visible = true
                            d.distText.Position = Vector2.new(top.X - 30, bot.Y + 2)
                            d.distText.Text = tostring(math.floor(dist)) .. "m"
                        else
                            d.distText.Visible = false
                        end
                    else
                        d.box.Visible = false
                        d.healthBg.Visible = false
                        d.healthBar.Visible = false
                        d.healthText.Visible = false
                        d.distText.Visible = false
                    end
                end
            end
        end
    end
end)

-- ==================== AutoAttack ====================
local attackConn, chestConn, afkConn = nil, nil, nil

Funcs.Attack = function(enabled)
    if attackConn then
        attackConn:Disconnect()
        attackConn = nil
    end
    if not enabled then return end
    if game.PlaceId ~= ATTACK_PLACE then
        showToast("仅在该地图生效")
        return
    end
    local RS = game:GetService("ReplicatedStorage")
    local ns = RS:FindFirstChild("WeaponsSystem")
        and RS.WeaponsSystem:FindFirstChild("Network")
    if not ns then
        showToast("未找到 WeaponsSystem.Network")
        return
    end
    local WeaponFired = ns:FindFirstChild("WeaponFired")
    local WeaponHitR = ns:FindFirstChild("WeaponHit")
    local charFolder = workspace:FindFirstChild("Character") or workspace
    attackConn = RunService.Heartbeat:Connect(function()
        if not Flags.AutoAttack then
            if attackConn then
                attackConn:Disconnect()
                attackConn = nil
            end
            return
        end
        task.wait(0.3)
        local myChar = LP.Character
        if not myChar then return end
        local weapon = myChar:FindFirstChildOfClass("Tool")
        if not weapon then return end
        local isMelee = not weapon:FindFirstChild("AmmoCapacity", true)
        for _, obj in ipairs(charFolder:GetChildren()) do
            if obj:IsA("Model") and obj ~= myChar then
                local hum = obj:FindFirstChildOfClass("Humanoid")
                local head = obj:FindFirstChild("Head")
                if hum and head and hum.Health > 0 then
                    local owner = Players:GetPlayerFromCharacter(obj)
                    if not IsTeammate(owner) then
                        if isMelee and WeaponFired then
                            pcall(function()
                                WeaponFired:FireServer(weapon, {
                                    attackType = "Normal",
                                    comboIndex = 1,
                                    position = head.Position,
                                })
                            end)
                        elseif not isMelee and WeaponHitR then
                            pcall(function()
                                WeaponHitR:FireServer(weapon, {
                                    p = head.Position, pid = 1, part = head,
                                    d = 1, maxDist = math.huge, h = hum,
                                    m = Enum.Material.Snow,
                                    n = Vector3.new(1, 0, 0),
                                    t = tick() % 1, sid = math.random(1, 10),
                                })
                            end)
                        end
                    end
                end
            end
        end
    end)
end

-- ==================== 宝箱 ====================
Funcs.Chest = function(enabled)
    if chestConn then
        chestConn:Disconnect()
        chestConn = nil
    end
    if not enabled then return end
    if game.PlaceId ~= ATTACK_PLACE then
        showToast("仅在该地图生效")
        return
    end
    local purchaseRemote = Remote({ "Remotes" }, "PurchaseChestKeyFunction")
    local openRemote = Remote({ "Remotes" }, "OpenChestFunction")
    if not purchaseRemote or not openRemote then
        showToast("未找到宝箱远端")
        return
    end
    local lastTime = 0
    chestConn = RunService.Heartbeat:Connect(function()
        if not Flags.WeaponHit then
            if chestConn then
                chestConn:Disconnect()
                chestConn = nil
            end
            return
        end
        local now = tick()
        if now - lastTime >= 0.1 then
            lastTime = now
            pcall(function()
                purchaseRemote:InvokeServer(1, 25000)
                openRemote:InvokeServer(1, false)
            end)
        end
    end)
end

-- ==================== 防挂 ====================
Funcs.AntiAfk = function(enabled)
    if afkConn then
        afkConn:Disconnect()
        afkConn = nil
    end
    if not enabled then return end
    local VirtualUser = cloneref and cloneref(game:GetService("VirtualUser"))
        or game:GetService("VirtualUser")
    afkConn = LP.Idled:Connect(function()
        if not Flags.AntiAfk then return end
        pcall(function()
            VirtualUser:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
            task.wait(1)
            VirtualUser:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
        end)
    end)
end

-- ==================== 子弹追踪 ====================
local BulletHook = {
    enable = false, enablenpc = false,
    teamcheck = false, friendcheck = false,
}
pcall(function()
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
        local method = getnamecallmethod()
        if (BulletHook.enable or BulletHook.enablenpc)
            and method == "Raycast" and not checkcaller() then
            local args = { ... }
            local origin = args[1]
                or (workspace.CurrentCamera
                    and workspace.CurrentCamera.CFrame.Position)
                or Vector3.new(0, 0, 0)
            local myChar = LP.Character
            local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
            if myRoot then
                local targetHead, best = nil, math.huge
                local pool = BulletHook.enablenpc
                    and (workspace:FindFirstChild("Character") or workspace):GetChildren()
                    or Players:GetPlayers()
                for _, ent in ipairs(pool) do
                    local char = ent:IsA("Player") and ent.Character or ent
                    if char and char ~= myChar then
                        local hum = char:FindFirstChildOfClass("Humanoid")
                        local root = char:FindFirstChild("HumanoidRootPart")
                        local head = char:FindFirstChild("Head")
                        local ff = char:FindFirstChild("ForceField")
                        if hum and root and head and not ff and hum.Health > 0 then
                            local dd = (root.Position - myRoot.Position).Magnitude
                            if dd < best then
                                best = dd
                                targetHead = head
                            end
                        end
                    end
                end
                if targetHead then
                    return {
                        Instance = targetHead,
                        Position = targetHead.Position,
                        Normal = (origin - targetHead.Position).Unit,
                        Material = Enum.Material.Plastic,
                        Distance = (targetHead.Position - origin).Magnitude,
                    }
                end
            end
        end
        return oldNamecall(self, ...)
    end))
end)

-- ==================== 收尾：直接出灵动岛 ====================
Island.Visible = true
Main.Visible = false
TweenService:Create(IslandInner,
    TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    { GroupTransparency = 0 }):Play()

showToast("DB UI 已就绪 | 点开关放按钮，点按钮即启动")
-- >>>>>>>>>> 第 11 段结束 <<<<<<<<<<
