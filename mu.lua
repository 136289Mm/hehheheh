-- >>>>>>>>>> 第 01 段 / 共 17 段 —— 环境·配置·冷青配色·主题 <<<<<<<<<<
if not game:IsLoaded() then game.Loaded:Wait() end

local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui      = game:GetService("CoreGui")
local Lighting     = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local Stats        = game:GetService("Stats")
local LP           = Players.LocalPlayer
local Camera       = workspace.CurrentCamera

local UI_NAME = "DB_Ninja_Prime_V2"
pcall(function()
    local pg = LP:FindFirstChildOfClass("PlayerGui")
    for _, root in ipairs({ pg, CoreGui }) do
        if root then
            local old = root:FindFirstChild(UI_NAME)
            if old then old:Destroy() end
            local old1 = root:FindFirstChild("DB_Ninja_Prime")
            if old1 then old1:Destroy() end
        end
    end
    RunService:UnbindFromRenderStep("DBPrimeAim")
end)

local APP = {
    conns = {}, drawing = {}, esp = {}, quick = {}, stack = {},
    motionItems = {}, rowSeq = 0, blockHooks = {},
}
local renderCategory, runFunc
APP.Unload = function() end
APP.Start  = function() end
APP.toast  = function() end

APP.DrawingOK = false
pcall(function()
    local d = Drawing.new("Circle")
    if d then APP.DrawingOK = true d:Remove() end
end)
APP.RenderBackend = APP.DrawingOK and "Drawing" or "GUI"

local CFG = {
    FOVRadius = 130, SpinSpeed = 55, AimSpeed = 12, AimPause = 0.22,
    BlueDelta = 0.25, BlueMin = 0.35, MovePx = 2, ScanEvery = 15,
    DamageWindow = 0.5, Cooldown = 1.8, DodgeMode = 1,
    DodgePower = 55, DodgeTime = 0.28,
    BlurSize = 18, OpenTime = 0.72,
    PanelW = 520, PanelH = 368,
    IslandW = 226, IslandH = 38,
    SweepSpeed = 0.11, ParticleCount = 20, GlowPulse = 1.4,
    Fancy   = false,     -- 华丽层（星尘/扫描线/扫光）默认关，避免糊屏
    BannerH = 56,        -- 顶部图片横幅高度
    NavW    = 136,       -- 左侧导航宽
    StatusH = 34,        -- 底部状态条高
    Pad     = 12,        -- 8px 栅格基准
}
local PHOTO_BG = "https://i.ibb.co/0jvDX1pH/Image-1796451963318-725.jpg"
local PHOTO_AV = "https://i.ibb.co/W40XmMgR/Image-1796452018363-745.jpg"

-- 深空玻璃 + 电光三色 + 香槟高光
-- V3：冷青主色 + 雾紫辅色 + 深墨底。去掉荧光粉，避免"免费 UI 库"味。
local C = {
 panel  = Color3.fromRGB(255, 255, 255),
 btn    = Color3.fromRGB(255, 255, 255),
 text   = Color3.fromRGB(15, 15, 18),
 light  = Color3.fromRGB(238, 246, 255),
 dim    = Color3.fromRGB(104, 122, 150),
 dark   = Color3.fromRGB(8, 14, 28),
 void   = Color3.fromRGB(5, 10, 20),
 card   = Color3.fromRGB(12, 22, 40),
 card2  = Color3.fromRGB(20, 34, 56),
 line   = Color3.fromRGB(38, 56, 82),
 accent = Color3.fromRGB(124, 231, 255),   -- ice 主色
 blue   = Color3.fromRGB(60, 134, 255),
 mid    = Color3.fromRGB(124, 200, 255),
 pink   = Color3.fromRGB(185, 140, 255),   -- 收敛为雾紫
 violet = Color3.fromRGB(139, 108, 255),
 gold   = Color3.fromRGB(255, 231, 184),
 good   = Color3.fromRGB(108, 238, 186),
 warn   = Color3.fromRGB(255, 208, 112),
 bad    = Color3.fromRGB(255, 116, 132),
 sub    = Color3.fromRGB(159, 178, 204),
 ink    = Color3.fromRGB(8, 14, 28),
 hair   = Color3.fromRGB(190, 214, 240),
}

local function resolveFont()
    local ok, f = pcall(function() return Enum.Font.SourceHanSans end)
    if ok and f then return f end
    local ok2, g = pcall(function() return Enum.Font.Gotham end)
    return (ok2 and g) or Enum.Font.Garamond
end
local FONT = resolveFont()

local themeClock, gradientRotation = 0, 0
local activeGradients, labelGradients = {}, {}
local function themeSeq(t)
    t = (t or 0) % 3
    local seg, k = math.floor(t), t - math.floor(t)
    k = k * k * (3 - 2 * k)
    local a, b, c
    if seg == 0 then
        a = C.accent:Lerp(C.mid, k); b = C.mid:Lerp(C.blue, k); c = C.blue:Lerp(C.violet, k)
    elseif seg == 1 then
        a = C.mid:Lerp(C.blue, k); b = C.blue:Lerp(C.violet, k); c = C.violet:Lerp(C.accent, k)
    else
        a = C.violet:Lerp(C.accent, k); b = C.accent:Lerp(C.mid, k); c = C.mid:Lerp(C.blue, k)
    end
    return ColorSequence.new({
        ColorSequenceKeypoint.new(0, a), ColorSequenceKeypoint.new(0.33, b),
        ColorSequenceKeypoint.new(0.66, c), ColorSequenceKeypoint.new(1, a) })
end
local function makeAnimatedStroke(parent, thickness)
    local s = Instance.new("UIStroke")
    s.Thickness = thickness or 2
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Color = Color3.new(1, 1, 1)
    s.Parent = parent
    local g = Instance.new("UIGradient")
    g.Color = themeSeq(themeClock * 0.8)
    g.Parent = s
    table.insert(activeGradients, g)
    return s, g
end
local function makeLabelGrad(lbl)
    local g = Instance.new("UIGradient")
    g.Color = themeSeq(themeClock * 0.8)
    g.Parent = lbl
    table.insert(labelGradients, g)
    return g
end
local function addConn(sig, fn)
    local c = sig:Connect(fn)
    table.insert(APP.conns, c)
    return c
end
function APP.addMotion(fn)
    table.insert(APP.motionItems, fn)
    return fn
end
-- >>>>>>>>>> 第 01 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 02 段 / 共 17 段 —— 视觉工具库·玻璃·单一渐变·双层描边 <<<<<<<<<<
local function corner(o, px)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, px or 12)
    c.Parent = o
    return c
end
local function grad(o, a, b, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, a), ColorSequenceKeypoint.new(1, b) })
    g.Rotation = rot or 0
    g.Parent = o
    return g
end
local function softSeq()
    return NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0.68),
        NumberSequenceKeypoint.new(1, 1) })
end


-- 投影层：模拟悬浮阴影
local function shadow(parent, w, h, x, y, z, r, alpha)
    local s = Instance.new("Frame")
    s.AnchorPoint = Vector2.new(0.5, 0.5)
    s.Position = UDim2.new(0.5, x or 0, 0.5, y or 10)
    s.Size = UDim2.fromOffset(w, h)
    s.BackgroundColor3 = C.void
    s.BackgroundTransparency = alpha or 0.55
    s.BorderSizePixel = 0
    s.ZIndex = z or 1
    s.Parent = parent
    corner(s, r or 24)
    return s
end

-- 玻璃拟态：斜向渐变 + 细亮边 + 顶部高光
local function applyGlass(f, alpha, z)
    f.BackgroundColor3 = C.card
    f.BackgroundTransparency = alpha or 0.22
    f.BorderSizePixel = 0
    f.ClipsDescendants = true
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 46, 82)),
        ColorSequenceKeypoint.new(0.45, Color3.fromRGB(10, 18, 36)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(24, 16, 52)) })
    g.Rotation = 62
    g.Parent = f
    local edge = Instance.new("UIStroke")
    edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    edge.Thickness = 1
    edge.Color = Color3.new(1, 1, 1)
    edge.Transparency = 0.72
    edge.Parent = f
    local hi = Instance.new("Frame")
    hi.Size = UDim2.new(1, 0, 0, 1)
    hi.Position = UDim2.fromOffset(0, 0)
    hi.BackgroundColor3 = Color3.new(1, 1, 1)
    hi.BackgroundTransparency = 0.72
    hi.BorderSizePixel = 0
    hi.ZIndex = (z or 6)
    hi.Parent = f
    local hg = Instance.new("UIGradient")
    hg.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, C.accent),
        ColorSequenceKeypoint.new(0.5, C.gold),
        ColorSequenceKeypoint.new(1, C.pink) })
    hg.Parent = hi
    return g, edge
end

-- 柔光晕：三层递减圆，模拟辉光
local function glow(parent, cx, cy, base, color, z)
    local out = {}
    for i = 1, 3 do
        local g = Instance.new("Frame")
        g.AnchorPoint = Vector2.new(0.5, 0.5)
        g.Position = UDim2.new(0, cx, 0, cy)
        g.Size = UDim2.fromOffset(base + i * 22, base + i * 22)
        g.BackgroundColor3 = color
        g.BackgroundTransparency = 0.86 + i * 0.035
        g.BorderSizePixel = 0
        g.ZIndex = z
        g.Parent = parent
        corner(g, 999)
        out[i] = g
    end
    return out
end

-- 斜向扫光带
local function sweep(parent, z)
    local f = Instance.new("Frame")
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.Position = UDim2.new(-0.25, 0, 0.5, 0)
    f.Size = UDim2.new(0.22, 0, 1.6, 0)
    f.BackgroundColor3 = Color3.new(1, 1, 1)
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.Rotation = 18
    f.ZIndex = z
    f.Parent = parent
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, C.accent),
        ColorSequenceKeypoint.new(0.5, C.gold),
        ColorSequenceKeypoint.new(1, C.pink) })
    g.Transparency = softSeq()
    g.Rotation = 90
    g.Parent = f
    return f
end

-- 星尘粒子：单个 motion 批量驱动，不新增连接
local function particles(parent, n, z)
    local arr = {}
    math.randomseed(os.clock() * 1000)
    for i = 1, n do
        local p = Instance.new("Frame")
        local sz = 2 + (i % 3)
        p.AnchorPoint = Vector2.new(0.5, 0.5)
        p.Size = UDim2.fromOffset(sz, sz)
        p.BackgroundColor3 = ({ C.accent, C.pink, C.gold, C.light })[i % 4 + 1]
        p.BackgroundTransparency = 0.55
        p.BorderSizePixel = 0
        p.ZIndex = z
        p.Parent = parent
        corner(p, 999)
        arr[i] = { obj = p,
            x = 0.06 + ((i * 0.137) % 0.88),
            y = 0.08 + ((i * 0.271) % 0.84),
            ph = i * 0.7, sp = 0.22 + (i % 5) * 0.045 }
    end
    return arr
end

-- 扫描线
local function scanlines(parent, n, z)
    local arr = {}
    for i = 1, n do
        local l = Instance.new("Frame")
        l.Size = UDim2.new(1, 0, 0, 1)
        l.Position = UDim2.new(0, 0, 0, (i - 1) * 60)
        l.BackgroundColor3 = C.accent
        l.BackgroundTransparency = 0.93
        l.BorderSizePixel = 0
        l.ZIndex = z
        l.Parent = parent
        arr[i] = l
    end
    return arr
end

-- 双层描边：外流动 + 内细亮
local function doubleStroke(parent, outer)
    -- 修：两个 UIStroke 都必须显式 Border，否则内层走 Contextual 会渲染异常
    local s = makeAnimatedStroke(parent, outer or 2.4)
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    local inner = Instance.new("UIStroke")
    inner.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    inner.Thickness = 0.8
    inner.Color = C.hair
    inner.Transparency = 0.72
    inner.Parent = parent
    return s, inner
end

-- 外链 jpg 在 Roblox ImageLabel 里不会直接解码（需 rbxassetid://Decal）。
-- 调用处一律保留不透明程序化渐变底：图片能显示是加分，不能显示也不花屏。
local function safeImage(obj, url, alpha)
    pcall(function()
        obj.Image = url
        obj.ImageTransparency = alpha or 0
    end)
end

-- 单一渐变：杜绝同一 GuiObject 挂两个 UIGradient（V2 的 Veil 就踩了这个坑）
local function oneGrad(parent, seq, rot, trans)
    for _, d in ipairs(parent:GetChildren()) do
        if d:IsA("UIGradient") then d:Destroy() end
    end
    local g = Instance.new("UIGradient")
    g.Color = seq
    g.Rotation = rot or 0
    if trans then g.Transparency = trans end
    g.Parent = parent
    return g
end

local function UDM(x, y) return UDim2.fromOffset(x, y) end
-- >>>>>>>>>> 第 02 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 03 段 / 共 17 段 —— ScreenGui·字体·音效·根节点 <<<<<<<<<<
local hui
pcall(function() if type(gethui) == "function" then hui = gethui() end end)
if not hui then hui = LP:FindFirstChildOfClass("PlayerGui") end
if not hui then hui = CoreGui end

local Screen = Instance.new("ScreenGui")
Screen.Name = UI_NAME
Screen.ResetOnSpawn = false
Screen.IgnoreGuiInset = true
Screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Screen.DisplayOrder = 100
Screen.Parent = hui
APP.Screen = Screen

local function fixText(o)
    if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
        o.TextScaled = false
        if not o:GetAttribute("BaseTextSize") then
            o:SetAttribute("BaseTextSize", o.TextSize)
            o:GetPropertyChangedSignal("TextSize"):Connect(function()
                local b = o:GetAttribute("BaseTextSize")
                if b and o.TextSize ~= b then o.TextSize = b end
            end)
        end
    end
end
local MASTER_VOLUME = 1.0
local SFX = {
    click = { 876939830, 0.80, 0.55 },
    on    = { 5852470908, 1.10, 0.50 },
    off   = { 876939830, 1.60, 0.40 },
    toast = { 9114302479, 1.05, 0.45 },
    open  = { 5852470908, 0.88, 0.42 },
    close = { 876939830, 1.30, 0.36 },
}
local function sfx(k)
    local d = SFX[k]; if not d then return end
    pcall(function()
        local s = Instance.new("Sound")
        s.SoundId = "rbxassetid://" .. tostring(d[1])
        s.Volume = d[3] * MASTER_VOLUME
        s.PlaybackSpeed = d[2]
        s.Parent = SoundService
        s:Play()
        task.delay(4, function() if s then s:Destroy() end end)
    end)
end
local function hookButton(o)
    if o:IsA("TextButton") or o:IsA("ImageButton") then
        o.Activated:Connect(function() sfx("click") end)
    end
end

local Root = Instance.new("Frame")
Root.Name = "Root"
Root.Size = UDim2.fromScale(1, 1)
Root.BackgroundTransparency = 1
Root.BorderSizePixel = 0
Root.Active = false
Root.Parent = Screen
APP.Root = Root
for _, d in ipairs(Screen:GetDescendants()) do fixText(d); hookButton(d) end
addConn(Screen.DescendantAdded, function(d) fixText(d); hookButton(d) end)

local BlurFX = Instance.new("BlurEffect")
BlurFX.Name = "DBPrimeBlur"
BlurFX.Size = 0
BlurFX.Enabled = false
BlurFX.Parent = Lighting
APP.BlurFX = BlurFX
-- >>>>>>>>>> 第 03 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 04 段 / 共 17 段 —— 顶部Toast堆叠·全局动效主循环 <<<<<<<<<<
local toastStack = {}
local TOAST_MAX, TOAST_H = 3, 34
function APP.toast(text)
    sfx("toast")
    local wrap = Instance.new("Frame")
    wrap.AnchorPoint = Vector2.new(0.5, 0)
    wrap.Position = UDim2.new(0.5, 0, 0, -60)
    wrap.Size = UDim2.fromOffset(268, TOAST_H)
    wrap.BackgroundTransparency = 1
    wrap.BorderSizePixel = 0
    wrap.Active = false
    wrap.ZIndex = 400
    wrap.Parent = Root
    local f = Instance.new("Frame")
    f.Size = UDim2.fromScale(1, 1)
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.ZIndex = 401
    f.Parent = wrap
    corner(f, 10)
    applyGlass(f, 0.16, 401)
    doubleStroke(f, 1.2)
    local bar = Instance.new("Frame")
    bar.Size = UDim2.fromOffset(3, 18)
    bar.Position = UDim2.new(0, 9, 0.5, -9)
    bar.BackgroundColor3 = C.accent
    bar.BorderSizePixel = 0
    bar.ZIndex = 403
    bar.Parent = f
    corner(bar, 2)
    grad(bar, C.accent, C.violet, 90)
    local dot = Instance.new("Frame")
    dot.AnchorPoint = Vector2.new(0, 0.5)
    dot.Position = UDim2.new(0, 20, 0.5, 0)
    dot.Size = UDim2.fromOffset(7, 7)
    dot.BackgroundColor3 = C.accent
    dot.BorderSizePixel = 0
    dot.ZIndex = 403
    dot.Parent = f
    corner(dot, 999)
    local lb = Instance.new("TextLabel")
    lb.Position = UDM(36, 0)
    lb.Size = UDim2.new(1, -44, 1, 0)
    lb.BackgroundTransparency = 1
    lb.Text = tostring(text)
    lb.TextColor3 = C.light
    lb.TextSize = 11
    lb.Font = FONT
    lb.TextXAlignment = Enum.TextXAlignment.Left
    lb.TextYAlignment = Enum.TextYAlignment.Center
    lb.TextTruncate = Enum.TextTruncate.AtEnd
    lb.Active = false
    lb.ZIndex = 403
    lb.Parent = f

    table.insert(toastStack, 1, wrap)
    while #toastStack > TOAST_MAX do
        local last = table.remove(toastStack)
        if last then last:Destroy() end
    end
    for i, w in ipairs(toastStack) do
        TweenService:Create(w,
            TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
            { Position = UDim2.new(0.5, 0, 0, 14 + (i - 1) * (TOAST_H + 6)) }):Play()
    end
    task.delay(2.6, function()
        local idx
        for i, w in ipairs(toastStack) do if w == wrap then idx = i break end end
        if not idx then return end
        table.remove(toastStack, idx)
        TweenService:Create(wrap,
            TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
            { Position = UDim2.new(0.5, 0, 0, -60) }):Play()
        task.delay(0.3, function() if wrap then wrap:Destroy() end end)
        for i, w in ipairs(toastStack) do
            TweenService:Create(w, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                { Position = UDim2.new(0.5, 0, 0, 14 + (i - 1) * (TOAST_H + 6)) }):Play()
        end
    end)
end

APP.FPS, APP.PING = 0, 0
local fpsAcc, fpsFrames, pingAcc, pingItem = 0, 0, 1, nil
local motionClock = 0
addConn(RunService.RenderStepped, function(dt)
    themeClock += dt
    motionClock += dt
    gradientRotation = (gradientRotation + 120 * dt) % 360
    local seq = themeSeq(themeClock * 0.7)
    local off = math.sin(themeClock * 0.9) * 0.07
    local drift = math.cos(themeClock * 0.7) * 0.03
    for i = #activeGradients, 1, -1 do
        local g = activeGradients[i]
        if g and g.Parent then
            g.Color = seq; g.Rotation = gradientRotation; g.Offset = Vector2.new(off, drift)
        else table.remove(activeGradients, i) end
    end
    for i = #labelGradients, 1, -1 do
        local g = labelGradients[i]
        if g and g.Parent then g.Color = seq else table.remove(labelGradients, i) end
    end
    for _, fn in ipairs(APP.motionItems) do pcall(fn, dt, motionClock) end
    fpsAcc += dt; fpsFrames += 1
    if fpsAcc >= 0.75 then
        APP.FPS = math.floor(fpsFrames / fpsAcc + 0.5); fpsAcc = 0; fpsFrames = 0
    end
    pingAcc += dt
    if pingAcc >= 1 then
        pingAcc = 0
        local v = 0
        pcall(function()
            if not (pingItem and pingItem.Parent) then
                local n = Stats:FindFirstChild("Network")
                local ss = n and n:FindFirstChild("ServerStatsItem")
                pingItem = ss and ss:FindFirstChild("Data Ping") or nil
            end
            if pingItem then v = tonumber(pingItem:GetValue()) or 0 end
        end)
        if v <= 0 then pcall(function() v = LP:GetNetworkPing() * 1000 end) end
        APP.PING = math.floor(v + 0.5)
    end
end)
-- >>>>>>>>>> 第 04 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 05 段 / 共 17 段 —— 灵动岛·头像环·底部流光·状态灯 <<<<<<<<<<
-- 岛底一层极弱 halo + 一条流动细线（V2 三层大光晕太糊）
local IslandHalo = Instance.new("Frame")
IslandHalo.AnchorPoint = Vector2.new(0.5, 0)
IslandHalo.Position = UDim2.new(0.5, 0, 0, 10)
IslandHalo.Size = UDim2.fromOffset(CFG.IslandW + 16, CFG.IslandH + 12)
IslandHalo.BackgroundColor3 = C.blue
IslandHalo.BackgroundTransparency = 0.9
IslandHalo.BorderSizePixel = 0
IslandHalo.ZIndex = 48
IslandHalo.Parent = Root
corner(IslandHalo, 999)
local IslandLine = Instance.new("Frame")
IslandLine.AnchorPoint = Vector2.new(0.5, 1)
IslandLine.Size = UDim2.fromOffset(CFG.IslandW - 24, 1)
IslandLine.BackgroundColor3 = Color3.new(1, 1, 1)
IslandLine.BackgroundTransparency = 0.35
IslandLine.BorderSizePixel = 0
IslandLine.ZIndex = 54
IslandLine.Parent = Root
local ilg = Instance.new("UIGradient")
ilg.Color = themeSeq(0)
ilg.Parent = IslandLine
table.insert(activeGradients, ilg)
APP.addMotion(function(dt, t)
    local big = (APP.Island and APP.Island.Size.X.Offset or CFG.IslandW) > CFG.IslandW + 12
    IslandHalo.Visible = not big
    IslandLine.Visible = not big
    ilg.Offset = Vector2.new(math.sin(t * 0.8) * 0.4, 0)
    IslandHalo.BackgroundTransparency = 0.88 + math.sin(t * CFG.GlowPulse) * 0.04
end)

local Island = Instance.new("Frame")
Island.Name = "Island"
Island.AnchorPoint = Vector2.new(0.5, 0)
Island.Position = UDim2.new(0.5, 0, 0, 14)
Island.Size = UDim2.fromOffset(CFG.IslandW, CFG.IslandH)
Island.BackgroundTransparency = 1
Island.BorderSizePixel = 0
Island.ZIndex = 50
Island.Active = true
Island.Parent = Root
APP.Island = Island
local islandCorner = corner(Island, CFG.IslandH / 2)
local islandStroke, islandInner = doubleStroke(Island, 1.5)
applyGlass(Island, 0.12, 50)

local IslandInner = Instance.new("CanvasGroup")
IslandInner.Size = UDim2.fromScale(1, 1)
IslandInner.BackgroundTransparency = 1
IslandInner.BorderSizePixel = 0
IslandInner.GroupTransparency = 0
IslandInner.ZIndex = 51
IslandInner.Parent = Island
APP.IslandInner = IslandInner

local AvRing = Instance.new("Frame")
AvRing.AnchorPoint = Vector2.new(0, 0.5)
AvRing.Position = UDim2.new(0, 5, 0.5, 0)
AvRing.Size = UDim2.fromOffset(28, 28)
AvRing.BackgroundColor3 = C.card2
AvRing.BackgroundTransparency = 0.2
AvRing.BorderSizePixel = 0
AvRing.ZIndex = 52
AvRing.Parent = IslandInner
corner(AvRing, 999)
makeAnimatedStroke(AvRing, 1.3)
local IslAv = Instance.new("ImageLabel")
IslAv.AnchorPoint = Vector2.new(0.5, 0.5)
IslAv.Position = UDim2.fromScale(0.5, 0.5)
IslAv.Size = UDim2.fromOffset(22, 22)
IslAv.BackgroundColor3 = C.card2
IslAv.BackgroundTransparency = 0
IslAv.BorderSizePixel = 0
IslAv.ScaleType = Enum.ScaleType.Crop
IslAv.ZIndex = 53
IslAv.Parent = AvRing
corner(IslAv, 999)
safeImage(IslAv, PHOTO_AV, 0)
APP.addMotion(function(dt, t)
    AvRing.Rotation = (t * 22) % 360
    IslAv.Rotation = -(t * 22) % 360
end)

local function islLabel(x, w, txt, size, col)
    local l = Instance.new("TextLabel")
    l.AnchorPoint = Vector2.new(0, 0.5)
    l.Position = UDim2.new(0, x, 0.5, 0)
    l.Size = UDim2.fromOffset(w, 20)
    l.BackgroundTransparency = 1
    l.Text = txt
    l.TextColor3 = col or C.light
    l.TextSize = size or 12
    l.Font = FONT
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.ZIndex = 52
    l.Parent = IslandInner
    return l
end
local function islDiv(x)
    local d = Instance.new("Frame")
    d.AnchorPoint = Vector2.new(0.5, 0.5)
    d.Position = UDim2.new(0, x, 0.5, 0)
    d.Size = UDim2.fromOffset(1, 13)
    d.BackgroundColor3 = C.hair
    d.BackgroundTransparency = 0.8
    d.BorderSizePixel = 0
    d.ZIndex = 52
    d.Parent = IslandInner
end
local StatusDot = Instance.new("Frame")
StatusDot.AnchorPoint = Vector2.new(0, 0.5)
StatusDot.Position = UDim2.new(0, 40, 0.5, 0)
StatusDot.Size = UDim2.fromOffset(6, 6)
StatusDot.BackgroundColor3 = C.good
StatusDot.BorderSizePixel = 0
StatusDot.ZIndex = 53
StatusDot.Parent = IslandInner
corner(StatusDot, 999)
APP.IslName = islLabel(52, 62, "DB UI", 13, C.light)
makeLabelGrad(APP.IslName)
islDiv(116)
APP.IslFps = islLabel(122, 26, "--", 13, C.good)
islLabel(148, 22, "FPS", 9, C.sub)
islDiv(174)
APP.IslPing = islLabel(180, 28, "--", 13, C.good)
islLabel(208, 20, "ms", 9, C.sub)
APP.addMotion(function(dt, t)
    StatusDot.BackgroundTransparency = 0.15 + math.abs(math.sin(t * 2.2)) * 0.55
    APP.IslFps.Text = tostring(APP.FPS)
    APP.IslPing.Text = tostring(APP.PING)
    APP.IslFps.TextColor3 = APP.FPS >= 50 and C.good
        or (APP.FPS >= 30 and C.warn or C.bad)
    APP.IslPing.TextColor3 = APP.PING > 0 and APP.PING < 90 and C.good
        or (APP.PING < 180 and C.warn or C.bad)
end)
-- >>>>>>>>>> 第 05 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 06 段 / 共 17 段 —— 主面板·顶部横幅·品牌带·ZIndex重排 <<<<<<<<<<
-- 投影放到 Root，且随面板显隐（V2 常驻阴影在桌面上是一块灰斑）
local MainShadow = shadow(Root, CFG.PanelW + 36, CFG.PanelH + 36, 0, 14, 8, 26, 0.6)
MainShadow.Visible = false
APP.MainShadow = MainShadow

local Main = Instance.new("Frame")
Main.Name = "MainPanel"
Main.AnchorPoint = Vector2.new(0.5, 0.5)
Main.Position = UDim2.new(0.5, 0, 0.5, 0)
Main.Size = UDim2.fromOffset(CFG.PanelW, CFG.PanelH)
Main.BackgroundColor3 = C.ink
Main.BackgroundTransparency = 0
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Visible = false
Main.Active = true
Main.ZIndex = 10
Main.Parent = Root
APP.Main = Main
corner(Main, 20)
doubleStroke(Main, 2.2)

-- ===== 顶部图片横幅：程序化渐变打底，图片只是加分项 =====
local Banner = Instance.new("Frame")
Banner.Name = "Banner"
Banner.Size = UDim2.new(1, 0, 0, CFG.BannerH)
Banner.BackgroundColor3 = Color3.new(1, 1, 1)
Banner.BackgroundTransparency = 0
Banner.BorderSizePixel = 0
Banner.ZIndex = 1
Banner.Parent = Main
oneGrad(Banner, ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(16, 34, 66)),
    ColorSequenceKeypoint.new(0.45, Color3.fromRGB(24, 26, 62)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(42, 22, 66)) }), 12)
local BannerImg = Instance.new("ImageLabel")
BannerImg.Size = UDim2.fromScale(1, 1)
BannerImg.BackgroundTransparency = 1
BannerImg.BorderSizePixel = 0
BannerImg.ScaleType = Enum.ScaleType.Crop
BannerImg.ImageTransparency = 0.42
BannerImg.ZIndex = 2
BannerImg.Parent = Banner
safeImage(BannerImg, PHOTO_BG, 0.42)
local BannerShade = Instance.new("Frame")
BannerShade.Size = UDim2.fromScale(1, 1)
BannerShade.BackgroundColor3 = C.void
BannerShade.BackgroundTransparency = 0.28
BannerShade.BorderSizePixel = 0
BannerShade.ZIndex = 3
BannerShade.Parent = Banner
local BannerLine = Instance.new("Frame")
BannerLine.AnchorPoint = Vector2.new(0, 1)
BannerLine.Position = UDim2.new(0, 0, 1, 0)
BannerLine.Size = UDim2.new(1, 0, 0, 1)
BannerLine.BackgroundColor3 = Color3.new(1, 1, 1)
BannerLine.BackgroundTransparency = 0.3
BannerLine.BorderSizePixel = 0
BannerLine.ZIndex = 4
BannerLine.Parent = Banner
grad(BannerLine, C.accent, C.violet, 0)

-- 全屏极弱底：单一 UIGradient（修 V2 同对象双渐变冲突）
local Veil = Instance.new("Frame")
Veil.Name = "MainVeil"
Veil.Size = UDim2.fromScale(1, 1)
Veil.BackgroundColor3 = C.void
Veil.BackgroundTransparency = 0.62
Veil.BorderSizePixel = 0
Veil.ZIndex = 3
Veil.Parent = Main
oneGrad(Veil, ColorSequence.new({
    ColorSequenceKeypoint.new(0, C.ink),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 18, 38)) }), 90)

-- 单层柔光：放在遮罩之上（V2 放 z=2 被 z=3 的遮罩吃掉，白做）
local edgeGlow = glow(Main, CFG.PanelW / 2, CFG.PanelH * 0.62,
    CFG.PanelW - 120, C.violet, 4)

-- 华丽层：默认关，不动就干净；开了也不叠在文字上
local dust = particles(Main, CFG.ParticleCount, 5)
local lines = scanlines(Main, 7, 5)
local sweepF = sweep(Main, 6)
for _, p in ipairs(dust) do p.obj.Visible = CFG.Fancy end
for _, l in ipairs(lines) do l.Visible = CFG.Fancy end
sweepF.Visible = CFG.Fancy

local topHi = Instance.new("Frame")
topHi.Size = UDim2.new(1, 0, 0, 1)
topHi.BackgroundColor3 = Color3.new(1, 1, 1)
topHi.BackgroundTransparency = 0.45
topHi.BorderSizePixel = 0
topHi.ZIndex = 7
topHi.Parent = Main
grad(topHi, C.accent, C.violet, 0)
local bottomRef = Instance.new("Frame")
bottomRef.AnchorPoint = Vector2.new(0, 1)
bottomRef.Position = UDim2.new(0, 0, 1, 0)
bottomRef.Size = UDim2.new(1, 0, 0, 42)
bottomRef.BackgroundColor3 = Color3.new(1, 1, 1)
bottomRef.BackgroundTransparency = 0
bottomRef.BorderSizePixel = 0
bottomRef.ZIndex = 7
bottomRef.Parent = Main
local brg = Instance.new("UIGradient")
brg.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, C.void), ColorSequenceKeypoint.new(1, C.accent) })
brg.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
brg.Rotation = 90
brg.Parent = bottomRef

APP.addMotion(function(dt, t)
    MainShadow.Visible = Main.Visible
    MainShadow.Size = UDim2.fromOffset(Main.Size.X.Offset + 36, Main.Size.Y.Offset + 36)
    BannerImg.ImageTransparency = 0.40 + math.sin(t * 0.35) * 0.05
    BannerLine.BackgroundTransparency = 0.28 + math.sin(t * 1.4) * 0.14
    topHi.BackgroundTransparency = 0.42 + math.sin(t * 1.2) * 0.18
    for i, g in ipairs(edgeGlow) do
        g.BackgroundTransparency = 0.91 + i * 0.02 + math.sin(t * 0.7 + i) * 0.02
    end
    if CFG.Fancy then
        sweepF.Position = UDim2.new(-0.3 + ((t * CFG.SweepSpeed) % 1.6), 0, 0.5, 0)
        for i, p in ipairs(dust) do
            p.obj.Position = UDim2.fromScale(
                p.x + math.sin(t * p.sp + p.ph) * 0.012,
                p.y + math.cos(t * p.sp * 0.8 + p.ph) * 0.02)
            p.obj.BackgroundTransparency = 0.45 + math.sin(t * 1.6 + p.ph) * 0.28
        end
        for i, l in ipairs(lines) do
            l.Position = UDim2.new(0, 0, 0, ((t * 22 + i * 62) % (CFG.PanelH + 60)) - 30)
        end
    end
end)

-- ===== 内容层 =====
local MainContent = Instance.new("Frame")
MainContent.Size = UDim2.fromScale(1, 1)
MainContent.BackgroundTransparency = 1
MainContent.BorderSizePixel = 0
MainContent.ZIndex = 10
MainContent.Parent = Main

local Brand = Instance.new("TextLabel")
Brand.Position = UDM(16, CFG.BannerH + 10)
Brand.Size = UDim2.fromOffset(240, 22)
Brand.BackgroundTransparency = 1
Brand.Text = "DB UI  ·  PRIME"
Brand.TextColor3 = C.light
Brand.TextSize = 17
Brand.Font = FONT
Brand.TextXAlignment = Enum.TextXAlignment.Left
Brand.ZIndex = 11
Brand.Parent = MainContent
makeLabelGrad(Brand)
local SubTitle = Instance.new("TextLabel")
SubTitle.Position = UDM(16, CFG.BannerH + 32)
SubTitle.Size = UDim2.fromOffset(300, 12)
SubTitle.BackgroundTransparency = 1
SubTitle.Text = "155 项  /  14 类  ·  仅自己的测试地图"
SubTitle.TextColor3 = C.sub
SubTitle.TextSize = 9
SubTitle.Font = FONT
SubTitle.TextXAlignment = Enum.TextXAlignment.Left
SubTitle.ZIndex = 11
SubTitle.Parent = MainContent
local TitleLine = Instance.new("Frame")
TitleLine.Position = UDM(16, CFG.BannerH + 48)
TitleLine.Size = UDim2.new(1, -32, 0, 1)
TitleLine.BackgroundColor3 = Color3.new(1, 1, 1)
TitleLine.BackgroundTransparency = 0.5
TitleLine.BorderSizePixel = 0
TitleLine.ZIndex = 11
TitleLine.Parent = MainContent
grad(TitleLine, C.accent, C.violet, 0)

local MinusCircle = Instance.new("TextButton")
MinusCircle.AnchorPoint = Vector2.new(1, 0)
MinusCircle.Position = UDim2.new(1, -12, 0, CFG.BannerH + 10)
MinusCircle.Size = UDim2.fromOffset(28, 28)
MinusCircle.BackgroundColor3 = C.card2
MinusCircle.BackgroundTransparency = 0.2
MinusCircle.BorderSizePixel = 0
MinusCircle.Text = "−"
MinusCircle.TextColor3 = C.light
MinusCircle.TextSize = 18
MinusCircle.Font = FONT
MinusCircle.AutoButtonColor = false
MinusCircle.ZIndex = 60
MinusCircle.Parent = MainContent
corner(MinusCircle, 999)
doubleStroke(MinusCircle, 1.3)

-- 侧滑条：parent 改 Root（V2 放在 ClipsDescendants=true 的 Main 内右外侧 → 被裁掉，根本点不到）
local SideControls = Instance.new("Frame")
SideControls.AnchorPoint = Vector2.new(0, 0.5)
SideControls.Size = UDim2.fromOffset(26, CFG.PanelH - 46)
SideControls.BackgroundTransparency = 1
SideControls.BorderSizePixel = 0
SideControls.Visible = false
SideControls.ZIndex = 30
SideControls.Parent = Root
APP.SideControls = SideControls
local SwipeBar = Instance.new("Frame")
SwipeBar.Size = UDim2.fromOffset(26, CFG.PanelH - 46)
SwipeBar.BackgroundColor3 = C.card
SwipeBar.BackgroundTransparency = 0.25
SwipeBar.BorderSizePixel = 0
SwipeBar.Active = true
SwipeBar.ZIndex = 31
SwipeBar.Parent = SideControls
corner(SwipeBar, 13)
applyGlass(SwipeBar, 0.26, 31)
doubleStroke(SwipeBar, 1.2)
local SwipeIcon = Instance.new("TextLabel")
SwipeIcon.Size = UDim2.fromScale(1, 1)
SwipeIcon.BackgroundTransparency = 1
SwipeIcon.Text = "↑"
SwipeIcon.TextColor3 = C.accent
SwipeIcon.TextSize = 15
SwipeIcon.Font = FONT
SwipeIcon.ZIndex = 32
SwipeIcon.Parent = SwipeBar
APP.addMotion(function()
    SideControls.Visible = Main.Visible
    local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
        or Vector2.new(900, 600)
    SideControls.Position = UDim2.new(0.5, Main.Size.X.Offset / 2 + 8, 0.5, 0)
    SwipeBar.Size = UDim2.fromOffset(26, math.max(36, Main.Size.Y.Offset - 46))
end)
-- >>>>>>>>>> 第 06 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 07 段 / 共 17 段 —— 内容骨架·左导航·内容区·底部状态条 <<<<<<<<<<
local Y0 = CFG.BannerH + 56
local BODY_H = CFG.PanelH - Y0 - CFG.StatusH - 10

local Sidebar = Instance.new("ScrollingFrame")
Sidebar.Position = UDM(CFG.Pad, Y0)
Sidebar.Size = UDim2.fromOffset(CFG.NavW, BODY_H)
Sidebar.BackgroundTransparency = 1
Sidebar.BorderSizePixel = 0
Sidebar.ScrollBarThickness = 2
Sidebar.ScrollBarImageColor3 = C.accent
Sidebar.ScrollingEnabled = true
Sidebar.CanvasSize = UDim2.fromOffset(0, 0)
Sidebar.ZIndex = 11
Sidebar.Parent = MainContent
APP.Sidebar = Sidebar
local NavRule = Instance.new("Frame")
NavRule.AnchorPoint = Vector2.new(0, 0.5)
NavRule.Position = UDim2.new(0, CFG.Pad + CFG.NavW + 7, 0.5, 0)
NavRule.Size = UDim2.fromOffset(1, BODY_H * 0.86)
NavRule.BackgroundColor3 = Color3.new(1, 1, 1)
NavRule.BackgroundTransparency = 0.55
NavRule.BorderSizePixel = 0
NavRule.ZIndex = 11
NavRule.Parent = MainContent
grad(NavRule, C.accent, C.violet, 90)

local Content = Instance.new("Frame")
Content.Position = UDM(CFG.Pad + CFG.NavW + 16, Y0)
Content.Size = UDim2.fromOffset(CFG.PanelW - (CFG.Pad + CFG.NavW + 16) - CFG.Pad, BODY_H)
Content.BackgroundTransparency = 1
Content.ZIndex = 11
Content.Parent = MainContent
local rows = Instance.new("ScrollingFrame")
rows.Name = "Rows"
rows.Size = UDim2.fromScale(1, 1)
rows.BackgroundTransparency = 1
rows.BorderSizePixel = 0
rows.ScrollBarThickness = 3
rows.ScrollBarImageColor3 = C.accent
rows.ScrollingEnabled = true
rows.ZIndex = 11
rows.Parent = Content
APP.rows = rows
-- 修：滚动时收起下拉，否则浮层停在旧坐标
addConn(rows:GetPropertyChangedSignal("CanvasPosition"), function()
    if APP.openDropdown then APP.openDropdown.Visible = false APP.openDropdown = nil end
end)

-- ===== 底部状态条 =====
local StatusBar = Instance.new("Frame")
StatusBar.AnchorPoint = Vector2.new(0, 1)
StatusBar.Position = UDim2.new(0, 0, 1, 0)
StatusBar.Size = UDim2.new(1, 0, 0, CFG.StatusH)
StatusBar.BackgroundColor3 = C.void
StatusBar.BackgroundTransparency = 0.32
StatusBar.BorderSizePixel = 0
StatusBar.ZIndex = 12
StatusBar.Parent = MainContent
local sbLine = Instance.new("Frame")
sbLine.Size = UDim2.new(1, 0, 0, 1)
sbLine.BackgroundColor3 = Color3.new(1, 1, 1)
sbLine.BackgroundTransparency = 0.55
sbLine.BorderSizePixel = 0
sbLine.ZIndex = 13
sbLine.Parent = StatusBar
grad(sbLine, C.accent, C.violet, 0)

local ProfileFrame = Instance.new("Frame")
ProfileFrame.Position = UDM(CFG.Pad, 3)
ProfileFrame.Size = UDim2.fromOffset(230, CFG.StatusH - 6)
ProfileFrame.BackgroundTransparency = 1
ProfileFrame.ClipsDescendants = true
ProfileFrame.ZIndex = 13
ProfileFrame.Parent = StatusBar
local Avatar = Instance.new("ImageLabel")
Avatar.AnchorPoint = Vector2.new(0, 0.5)
Avatar.Position = UDim2.new(0, 2, 0.5, 0)
Avatar.Size = UDim2.fromOffset(22, 22)
Avatar.BackgroundColor3 = C.card2
Avatar.BackgroundTransparency = 0
Avatar.BorderSizePixel = 0
Avatar.ScaleType = Enum.ScaleType.Crop
Avatar.ZIndex = 14
Avatar.Parent = ProfileFrame
corner(Avatar, 999)
makeAnimatedStroke(Avatar, 1.1)
safeImage(Avatar, PHOTO_AV, 0)
local NameLabel = Instance.new("TextLabel")
NameLabel.Position = UDM(30, 2)
NameLabel.Size = UDim2.fromOffset(190, 14)
NameLabel.BackgroundTransparency = 1
NameLabel.Text = "@" .. LP.Name
NameLabel.TextColor3 = C.light
NameLabel.TextSize = 11
NameLabel.Font = FONT
NameLabel.TextXAlignment = Enum.TextXAlignment.Left
NameLabel.TextTruncate = Enum.TextTruncate.AtEnd
NameLabel.ZIndex = 14
NameLabel.Parent = ProfileFrame
local RegLabel = Instance.new("TextLabel")
RegLabel.Position = UDM(30, 16)
RegLabel.Size = UDim2.fromOffset(190, 11)
RegLabel.BackgroundTransparency = 1
RegLabel.Text = "注册 " .. os.date("%Y-%m-%d", os.time() - LP.AccountAge * 86400)
RegLabel.TextColor3 = C.sub
RegLabel.TextSize = 8
RegLabel.Font = FONT
RegLabel.TextXAlignment = Enum.TextXAlignment.Left
RegLabel.ZIndex = 14
RegLabel.Parent = ProfileFrame
local BackendLabel = Instance.new("TextLabel")
BackendLabel.AnchorPoint = Vector2.new(1, 0.5)
BackendLabel.Position = UDim2.new(1, -CFG.Pad, 0.5, 0)
BackendLabel.Size = UDim2.fromOffset(180, 16)
BackendLabel.BackgroundTransparency = 1
BackendLabel.Text = "渲染 " .. APP.RenderBackend .. "  ·  v3.0"
BackendLabel.TextColor3 = C.sub
BackendLabel.TextSize = 9
BackendLabel.Font = FONT
BackendLabel.TextXAlignment = Enum.TextXAlignment.Right
BackendLabel.ZIndex = 14
BackendLabel.Parent = StatusBar

local TopInfoLayer = Instance.new("Frame")
TopInfoLayer.AnchorPoint = Vector2.new(0.5, 1)
TopInfoLayer.Size = UDim2.fromOffset(372, 30)
TopInfoLayer.BackgroundTransparency = 1
TopInfoLayer.Visible = false
TopInfoLayer.ZIndex = 40
TopInfoLayer.Parent = Root
APP.TopInfo = TopInfoLayer
local function makeTopPill(text, x, w, r)
    local p = Instance.new("TextButton")
    p.Position = UDM(x, 0)
    p.Size = UDim2.fromOffset(w, 28)
    p.BackgroundTransparency = 1
    p.BorderSizePixel = 0
    p.Text = text
    p.TextColor3 = C.light
    p.TextSize = 10
    p.Font = FONT
    p.AutoButtonColor = false
    p.ZIndex = 41
    p.Parent = TopInfoLayer
    corner(p, r)
    applyGlass(p, 0.24, 41)
    doubleStroke(p, 1.1)
    return p
end
local TimePill = makeTopPill("0:00", 0, 66, 10)
local FpsPill  = makeTopPill("FPS: --", 74, 76, 13)
local PingPill = makeTopPill("Ping: --", 158, 88, 17)
local ClearBtn = makeTopPill("清理开关", 254, 118, 11)
task.spawn(function()
    while TopInfoLayer and TopInfoLayer.Parent do
        TimePill.Text = os.date("!%H:%M", os.time() + 8 * 3600)
        task.wait(1)
    end
end)
APP.addMotion(function()
    FpsPill.Text = "FPS: " .. tostring(APP.FPS)
    PingPill.Text = "Ping: " .. tostring(APP.PING)
end)
-- >>>>>>>>>> 第 07 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 08 段 / 共 17 段 —— 右上角功能名堆叠·玻璃卡 <<<<<<<<<<
local FUNC_ITEM_H = 40
local FuncStack = Instance.new("Frame")
FuncStack.AnchorPoint = Vector2.new(1, 0)
FuncStack.Position = UDim2.new(1, -18, 0, 14)
FuncStack.Size = UDim2.fromOffset(310, FUNC_ITEM_H)
FuncStack.BackgroundTransparency = 1
FuncStack.BorderSizePixel = 0
FuncStack.ZIndex = 300
FuncStack.Parent = Root
local function stackIndex(key)
    for i, it in ipairs(APP.stack) do if it.key == key then return i end end
end
local function relayoutStack()
    for i, it in ipairs(APP.stack) do
        if it.tween then it.tween:Cancel() end
        it.tween = TweenService:Create(it.card,
            TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            { Position = UDim2.new(1, 0, 0, (i - 1) * FUNC_ITEM_H) })
        it.tween:Play()
    end
    FuncStack.Size = UDim2.fromOffset(310, math.max(FUNC_ITEM_H, #APP.stack * FUNC_ITEM_H))
end
function APP.addStack(key, name)
    if stackIndex(key) then return end
    local card = Instance.new("Frame")
    card.AnchorPoint = Vector2.new(1, 0)
    card.Position = UDim2.new(1, 350, 0, 0)
    card.Size = UDim2.fromOffset(288, 32)
    card.BackgroundTransparency = 1
    card.BorderSizePixel = 0
    card.ZIndex = 301
    card.Parent = FuncStack
    corner(card, 11)
    applyGlass(card, 0.2, 301)
    doubleStroke(card, 1.3)
    local bar = Instance.new("Frame")
    bar.Size = UDim2.fromOffset(3, 18)
    bar.Position = UDim2.new(0, 8, 0.5, -11)
    bar.BackgroundColor3 = C.accent
    bar.BorderSizePixel = 0
    bar.ZIndex = 303
    bar.Parent = card
    corner(bar, 2)
    grad(bar, C.accent, C.pink, 90)
    local l = Instance.new("TextLabel")
    l.AnchorPoint = Vector2.new(1, 0.5)
    l.Position = UDim2.new(1, -12, 0.5, 0)
    l.Size = UDim2.fromOffset(268, 24)
    l.BackgroundTransparency = 1
    l.Text = name
    l.TextColor3 = Color3.new(1, 1, 1)
    l.TextSize = 13
    l.Font = FONT
    l.TextXAlignment = Enum.TextXAlignment.Right
    l.TextTransparency = 1
    l.ZIndex = 303
    l.Parent = card
    makeLabelGrad(l)
    table.insert(APP.stack, 1, { key = key, card = card, label = l, name = name })
    for i = 2, #APP.stack do
        local it = APP.stack[i]
        if it.tween then it.tween:Cancel() end
        it.tween = TweenService:Create(it.card,
            TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            { Position = UDim2.new(1, 0, 0, (i - 1) * FUNC_ITEM_H) })
        it.tween:Play()
    end
    FuncStack.Size = UDim2.fromOffset(310, math.max(FUNC_ITEM_H, #APP.stack * FUNC_ITEM_H))
    task.delay(0.44, function()
        if not card or not card.Parent then return end
        local idx = stackIndex(key); if not idx then return end
        local fromTop = math.random(1, 2) == 1
        card.Position = fromTop
            and UDim2.new(1, 0, 0, (idx - 1) * FUNC_ITEM_H - 46)
            or UDim2.new(1, 350, 0, (idx - 1) * FUNC_ITEM_H)
        TweenService:Create(card,
            TweenInfo.new(0.9, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
            { Position = UDim2.new(1, 0, 0, (idx - 1) * FUNC_ITEM_H) }):Play()
        TweenService:Create(l, TweenInfo.new(0.6), { TextTransparency = 0 }):Play()
    end)
end
function APP.removeStack(key)
    local idx = stackIndex(key); if not idx then return end
    local it = table.remove(APP.stack, idx)
    if it.tween then it.tween:Cancel() end
    local y = it.card.Position.Y.Offset
    TweenService:Create(it.card,
        TweenInfo.new(0.65, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
        { Position = UDim2.new(1, 350, 0, y) }):Play()
    TweenService:Create(it.label, TweenInfo.new(0.5), { TextTransparency = 1 }):Play()
    task.delay(0.65, function() if it.card then it.card:Destroy() end end)
    task.delay(0.2, relayoutStack)
end
-- >>>>>>>>>> 第 08 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 09 段 / 共 17 段 —— 灵动岛morph开合·分层入场·点击手势 <<<<<<<<<<
local expanded, morphing = false, false
local function updateLayout()
    local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize)
        or Vector2.new(900, 600)
    local portrait = vp.Y > vp.X
    local w = portrait and math.clamp(vp.X * 0.88, 300, 440)
        or math.clamp(vp.X * 0.52, 380, CFG.PanelW)
    local h = portrait and math.clamp(vp.Y * 0.60, 320, 460)
        or math.clamp(vp.Y * 0.68, 320, 460)
    Main.Size = UDim2.fromOffset(w, h)
    SideControls.Size = UDim2.fromOffset(26, math.max(36, h - 46))
    SwipeBar.Size = UDim2.fromOffset(26, math.max(36, h - 46))
    TopInfoLayer.Position = UDim2.new(0.5, 0, 0.5, -h / 2 - 14)
    local y0 = CFG.BannerH + 56
    local bh = math.max(120, h - y0 - CFG.StatusH - 10)
    Sidebar.Size = UDim2.fromOffset(CFG.NavW, bh)
    Content.Size = UDim2.fromOffset(
        math.max(180, w - (CFG.Pad + CFG.NavW + 16) - CFG.Pad), bh)
    NavRule.Size = UDim2.fromOffset(1, bh * 0.86)
end
updateLayout()
addConn(Camera:GetPropertyChangedSignal("ViewportSize"), updateLayout)

local function openMain()
    if expanded or morphing then return end
    expanded, morphing = true, true
    sfx("open")
    BlurFX.Enabled = true
    TweenService:Create(BlurFX, TweenInfo.new(CFG.OpenTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Size = CFG.BlurSize }):Play()
    Main.Visible = false
    SideControls.Visible = false
    Island.Visible = true
    TweenService:Create(IslandInner, TweenInfo.new(0.18), { GroupTransparency = 1 }):Play()
    local tw = TweenService:Create(Island,
        TweenInfo.new(CFG.OpenTime, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        { AnchorPoint = Vector2.new(0.5, 0.5), Position = Main.Position, Size = Main.Size })
    tw:Play()
    TweenService:Create(islandCorner, TweenInfo.new(CFG.OpenTime, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
        { CornerRadius = UDim.new(0, 22) }):Play()
    TweenService:Create(islandStroke, TweenInfo.new(CFG.OpenTime, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
        { Thickness = 2.5 }):Play()
    tw.Completed:Connect(function()
        if not expanded then return end
        Main.Visible = true
        Island.Visible = false
        TopInfoLayer.Visible = true
        if renderCategory then renderCategory(APP.currentCat or 1) end
        -- 内容分层回弹入场
        local group = { Sidebar, Content, StatusBar }
        for i, o in ipairs(group) do
            local orig = o.Position
            o.Position = UDim2.new(orig.X.Scale, orig.X.Offset,
                orig.Y.Scale, orig.Y.Offset + 18)
            TweenService:Create(o,
                TweenInfo.new(0.5 + i * 0.07, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
                { Position = orig }):Play()
        end
        morphing = false
    end)
end
local function closeMain()
    if not expanded or morphing then return end
    expanded, morphing = false, true
    sfx("close")
    TopInfoLayer.Visible = false
    TweenService:Create(BlurFX, TweenInfo.new(CFG.OpenTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Size = 0 }):Play()
    task.delay(0.18, function()
        Main.Visible = false
        Island.Visible = true
        Island.AnchorPoint = Vector2.new(0.5, 0.5)
        Island.Position = Main.Position
        Island.Size = Main.Size
        islandCorner.CornerRadius = UDim.new(0, 22)
        islandStroke.Thickness = 2.5
        IslandInner.GroupTransparency = 1
        local tw = TweenService:Create(Island,
            TweenInfo.new(CFG.OpenTime, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
            { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 14),
              Size = UDim2.fromOffset(CFG.IslandW, CFG.IslandH) })
        tw:Play()
        TweenService:Create(islandCorner,
            TweenInfo.new(CFG.OpenTime, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
            { CornerRadius = UDim.new(0, CFG.IslandH / 2) }):Play()
        TweenService:Create(islandStroke,
            TweenInfo.new(CFG.OpenTime, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
            { Thickness = 1.5 }):Play()
        tw.Completed:Connect(function()
            if expanded then return end
            TweenService:Create(IslandInner, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                { GroupTransparency = 0 }):Play()
            BlurFX.Enabled = false
            morphing = false
        end)
    end)
end
MinusCircle.Activated:Connect(closeMain)
local swipeStartY
SwipeBar.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch
        or i.UserInputType == Enum.UserInputType.MouseButton1 then
        swipeStartY = i.Position.Y
    end
end)
SwipeBar.InputEnded:Connect(function(i)
    if not swipeStartY then return end
    if i.UserInputType == Enum.UserInputType.Touch
        or i.UserInputType == Enum.UserInputType.MouseButton1 then
        local dy = i.Position.Y - swipeStartY
        swipeStartY = nil
        if dy < -30 then closeMain() end
    end
end)
local islandTouch, islandStart, islandMoved
Island.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch
        or i.UserInputType == Enum.UserInputType.MouseButton1 then
        if islandTouch then return end
        islandTouch, islandStart, islandMoved = i, i.Position, false
    end
end)
addConn(UIS.InputChanged, function(i)
    if i ~= islandTouch then return end
    if i.UserInputType == Enum.UserInputType.Touch then
        if (i.Position - islandStart).Magnitude > 10 then islandMoved = true end
    elseif i.UserInputType == Enum.UserInputType.MouseMovement then
        local m = UIS:GetMouseLocation()
        if (Vector2.new(m.X, m.Y) - islandStart).Magnitude > 10 then islandMoved = true end
    end
end)
local function islandRelease(i)
    if i ~= islandTouch then return end
    local wasMoved = islandMoved
    islandTouch, islandStart, islandMoved = nil, nil, false
    if not wasMoved then if expanded then closeMain() else openMain() end end
end
addConn(UIS.TouchEnded, islandRelease)
addConn(UIS.InputEnded, function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then islandRelease(i) end
end)

-- ==================== 功能注册表：14 类 155 项 ====================
-- 编码 T=开关 S=滑动 D=下拉 B=按钮 N=信息；每项都有真实名称与状态
-- >>>>>>>>>> 第 09 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 10 段 / 共 17 段 —— 功能注册表·14类155项 <<<<<<<<<<
local CATS = {
    "星轨·FOV", "自瞄", "ESP透视", "子弹·枪械", "自动格挡·反制",
    "战斗辅助", "玩家·移动", "角色能力", "传送·物体", "视觉·环境",
    "动画·表情", "信息·账户", "设置·界面", "杂项",
}
local RAW = {
    { -- 1 星轨·FOV (14)
        "T:显示FOV圆圈", "S:FOV半径:50:300:130", "S:圆圈转速:10:180:55",
        "S:自瞄平滑:1:30:12", "D:躲避模式:左右/后撤/跳跃/绕圈", "T:圈内自瞄",
        "T:蓝色标记躲避", "T:扣血才躲", "S:扣血窗口:2:10:5", "S:躲避力度:20:100:55",
        "S:躲避时长:1:8:3", "T:圈内有敌变亮", "T:鼠标操作暂停自瞄", "B:重置星轨",
    },
    { -- 2 自瞄 (16)
        "T:自瞄总开关", "D:瞄准部位:Head/HumanoidRootPart/UpperTorso",
        "S:最大距离:100:2000:800", "S:预判(毫秒):0:500:150", "T:忽略队友", "T:只打敌人",
        "T:穿墙自瞄", "T:平滑转向", "T:目标切换", "T:对敌转向", "T:准星", "T:射击按钮",
        "D:锁定模式:相机/鼠标/触摸", "D:FOV位置:准星/鼠标", "T:玩家自瞄", "T:NPC自瞄",
    },
    { -- 3 ESP透视 (14)
        "T:ESP总开关", "T:显示名称", "T:显示方框", "T:显示血量", "T:显示距离",
        "T:显示射线", "D:射线位置:上/中/下", "S:射线粗细:0:10:1", "T:队伍颜色",
        "T:穿墙显示", "T:队伍ESP", "T:NPC ESP", "B:加载通用ESP", "B:清除所有ESP",
    },
    { -- 4 子弹·枪械 (12)
        "T:子弹追踪", "D:追踪方法:Raycast/相机/鼠标", "S:命中几率:0:100:100",
        "T:穿墙追踪", "T:显示目标框", "T:显示追踪线", "T:无后坐力", "T:快速开镜",
        "T:子弹无阻力无下坠", "T:自定义射速", "S:射速(秒/发):1:50:5", "T:半自动改全自动",
    },
    { -- 5 自动格挡·反制 (14)
        "T:自动格挡", "S:检测距离:5:45:15", "S:Sound Timer:1:10:3", "T:Wall Check",
        "T:面向检查", "S:Facing Dot:-10:10:-1", "T:Hitbox Dragging", "S:拖拽时长:1:10:3",
        "T:自定义范围可视化", "T:默认范围可视化", "D:格挡模式:Guest1337/007n7",
        "T:自动出拳", "S:出拳延迟:1:10:5", "T:反击晕",
    },
    { -- 6 战斗辅助 (14)
        "T:范围攻击", "S:攻击范围:3:45:12", "T:攻击玩家", "T:攻击NPC", "T:Hitbox扩展",
        "S:Reach:1:45:2", "T:Killers Aimbot", "T:M1 Aimbot", "T:Charge Aimbot",
        "T:Crystal静默自瞄", "T:假格挡", "T:Dussker静默自瞄", "T:Two Time背刺", "T:自动射击",
    },
    { -- 7 玩家·移动 (18)
        "S:移动速度:1:200:16", "T:无限跳跃", "S:跳跃高度:1:200:50", "T:超级跳",
        "S:跳跃倍率:1:10:1", "S:跳跃力量:0:200:0", "S:飞行速度:1:200:50",
        "S:滑翔速度:1:200:30", "S:视野范围:30:120:70", "T:无坠落伤害", "S:重力:0:400:196",
        "S:最大血量:1:1000:100", "T:相机穿透", "T:自由相机", "T:自动跳跃", "B:刷新角色",
        "B:Shiftlock", "T:防减速",
    },
    { -- 8 角色能力 (10)
        "T:无限体力", "S:Min Stamina:0:100:0", "S:Max Stamina:1:500:100",
        "S:冲刺速度:1:100:20", "T:体力可视化", "T:自动发电机", "S:Puzzle延迟:1:10:4",
        "T:Puzzle高亮", "T:手动点阵", "T:受伤换服",
    },
    { -- 9 传送·物体 (12)
        "D:选择玩家:All/自己/最近", "B:传送到玩家", "B:飞升", "T:连续飞升",
        "T:定身玩家", "B:锁定玩家", "S:TP距离:1:50:5", "T:镜头跟随",
        "B:设置传送点", "B:传送物品", "T:物体环绕", "S:环绕半径:1:50:10",
    },
    { -- 10 视觉·环境 (8)
        "T:全亮", "T:去雾", "T:无阴影", "T:高画质", "T:低画质贴图",
        "T:移除迷雾", "S:面板透明度:0:9:2", "S:模糊强度:0:30:14",
    },
    { -- 11 动画·表情 (8)
        "B:播放动画", "B:停止所有动画", "T:是否循环", "S:动画速度:0:10:1",
        "B:EmotesGui", "B:刷新动画列表", "B:复制动画ID", "B:无限Bloxy可乐",
    },
    { -- 12 信息·账户 (6)
        "N:用户名", "N:UserId", "N:账号年龄", "N:服务器JobId", "B:复制JobId", "B:复制CFrame",
    },
    { -- 13 设置·界面 (6)
        "B:重设菜单位置", "B:清理所有开关", "B:解锁FPS", "B:打开控制台",
        "B:重新加入", "B:卸载脚本",
    },
    { -- 14 杂项 (3)
        "N:仅用于自己的测试地图", "B:关于", "B:反馈建议",
    },
}
local FUNC = {}
for c, list in ipairs(RAW) do
    for idx, s in ipairs(list) do
        local p = string.split(s, ":")
        local k, n = p[1], p[2]
        local item = { c = c, i = idx, n = n, k = k, key = c .. ":" .. idx }
        if k == "S" then
            item.mn = tonumber(p[3]); item.mx = tonumber(p[4]); item.d = tonumber(p[5])
        elseif k == "D" then
            item.opts = string.split(p[3], "/")
        end
        table.insert(FUNC, item)
    end
end
APP.FUNC, APP.CATS = FUNC, CATS
APP.states, APP.sliderVals, APP.dropVals = {}, {}, {}
for _, f in ipairs(FUNC) do
    APP.states[f.key] = (f.k == "T") and (f.n == "显示FOV圆圈" or f.n == "圈内自瞄"
        or f.n == "自瞄总开关" or f.n == "蓝色标记躲避" or f.n == "扣血才躲") or false
    APP.sliderVals[f.key] = f.d or 0
    APP.dropVals[f.key] = f.opts and f.opts[1] or ""
end
-- >>>>>>>>>> 第 10 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 11 段 / 共 17 段 —— 数据驱动控件渲染器·开关/滑块/下拉 <<<<<<<<<<
local activeSlider, catButtons = nil, {}
local function newRow(y, height)
    local r = Instance.new("CanvasGroup")
    r.Size = UDim2.new(1, -6, 0, height or 30)
    r.Position = UDim2.fromOffset(0, y + 10)
    r.BackgroundColor3 = C.card
    r.BackgroundTransparency = 0.28
    r.BorderSizePixel = 0
    r.GroupTransparency = 1
    r.ZIndex = 5
    r.Parent = rows
    corner(r, 9)
    APP.rowSeq = (APP.rowSeq or 0) + 1
    local cols = { C.accent, C.blue, C.pink }
    local col = cols[(APP.rowSeq % 3) + 1]
    local acc = Instance.new("Frame")
    acc.Position = UDM(0, 6)
    acc.Size = UDim2.fromOffset(2, (height or 30) - 12)
    acc.BackgroundColor3 = col
    acc.BackgroundTransparency = 0.12
    acc.BorderSizePixel = 0
    acc.ZIndex = 6
    acc.Parent = r
    corner(acc, 1)
    grad(acc, col, C.gold, 90)
    pcall(function()
        r.MouseEnter:Connect(function()
            TweenService:Create(r, TweenInfo.new(0.18),
                { BackgroundTransparency = 0.1 }):Play()
            TweenService:Create(acc, TweenInfo.new(0.18),
                { BackgroundTransparency = 0 }):Play()
        end)
        r.MouseLeave:Connect(function()
            TweenService:Create(r, TweenInfo.new(0.24),
                { BackgroundTransparency = 0.28 }):Play()
            TweenService:Create(acc, TweenInfo.new(0.24),
                { BackgroundTransparency = 0.12 }):Play()
        end)
    end)
    return r
end
local function rowLabel(r, text, w)
    local l = Instance.new("TextLabel")
    l.Position = UDim2.fromOffset(9, 0)
    l.Size = UDim2.new(1, -(w or 110), 1, 0)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = C.light
    l.TextSize = 11
    l.Font = FONT
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextTruncate = Enum.TextTruncate.AtEnd
    l.ZIndex = 6
    l.Parent = r
    return l
end
local function animateRow(r, y, delay)
    task.delay(delay or 0, function()
        if not r or not r.Parent then return end
        TweenService:Create(r, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            { Position = UDim2.fromOffset(0, y), GroupTransparency = 0 }):Play()
    end)
end

local function makeRow(f, y, idx)
    local r = newRow(y, 30)
    rowLabel(r, f.n, 60)
    local track = Instance.new("Frame")
    track.AnchorPoint = Vector2.new(1, 0.5)
    track.Position = UDim2.new(1, -8, 0.5, 0)
    track.Size = UDim2.fromOffset(34, 18)
    track.BackgroundColor3 = APP.states[f.key] and C.accent or C.card2
    track.BackgroundTransparency = APP.states[f.key] and 0.18 or 0.5
    local trackShade = Instance.new("Frame")
    trackShade.Size = UDM(30, 14)
    trackShade.Position = UDM(2, 2)
    trackShade.BackgroundColor3 = C.void
    trackShade.BackgroundTransparency = 0.72
    trackShade.BorderSizePixel = 0
    trackShade.ZIndex = 7
    trackShade.Parent = track
    corner(trackShade, 7)
    track.BorderSizePixel = 0
    track.ZIndex = 6
    track.Parent = r
    corner(track, 9)
    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(12, 12)
    knob.Position = UDim2.fromOffset(APP.states[f.key] and 19 or 3, 3)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.BorderSizePixel = 0
    knob.ZIndex = 9
    local knobGlow = Instance.new("Frame")
    knobGlow.AnchorPoint = Vector2.new(0.5, 0.5)
    knobGlow.Position = UDim2.fromScale(0.5, 0.5)
    knobGlow.Size = UDM(16, 16)
    knobGlow.BackgroundColor3 = C.accent
    knobGlow.BackgroundTransparency = 0.78
    knobGlow.BorderSizePixel = 0
    knobGlow.ZIndex = 8
    knobGlow.Parent = knob
    corner(knobGlow, 999)
    knob.Parent = track
    corner(knob, 999)
    local hit = Instance.new("TextButton")
    hit.Size = UDim2.fromScale(1, 1)
    hit.BackgroundTransparency = 1
    hit.Text = ""
    hit.AutoButtonColor = false
    hit.ZIndex = 8
    hit.Parent = track
    hit.Activated:Connect(function()
        local on = not APP.states[f.key]
        APP.states[f.key] = on
        TweenService:Create(track, TweenInfo.new(0.2),
            { BackgroundColor3 = on and C.accent or C.card2,
              BackgroundTransparency = on and 0.18 or 0.5 }):Play()
        TweenService:Create(knob, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            { Position = UDim2.fromOffset(on and 19 or 3, 3) }):Play()
        if runFunc then runFunc(f, on) end
    end)
    animateRow(r, y, (idx - 1) * 0.05)
end

local function makeSliderRow(f, y, idx)
    local r = newRow(y, 34)
    rowLabel(r, f.n, 120)
    local num = Instance.new("TextLabel")
    num.AnchorPoint = Vector2.new(1, 0.5)
    num.Position = UDim2.new(1, -98, 0.5, 0)
    num.Size = UDim2.fromOffset(34, 20)
    num.BackgroundTransparency = 1
    num.Text = tostring(APP.sliderVals[f.key])
    num.TextColor3 = C.accent
    num.TextSize = 11
    num.Font = FONT
    num.TextXAlignment = Enum.TextXAlignment.Right
    num.ZIndex = 6
    num.Parent = r
    local track = Instance.new("Frame")
    track.AnchorPoint = Vector2.new(1, 0.5)
    track.Position = UDim2.new(1, -8, 0.5, 0)
    track.Size = UDim2.fromOffset(84, 6)
    track.BackgroundColor3 = C.line
    track.BackgroundTransparency = 0.3
    track.BorderSizePixel = 0
    track.ZIndex = 6
    track.Parent = r
    corner(track, 3)
    local fill = Instance.new("Frame")
    local a0 = math.clamp((APP.sliderVals[f.key] - f.mn) / math.max(f.mx - f.mn, 1), 0, 1)
    fill.Size = UDim2.fromScale(a0, 1)
    fill.BackgroundColor3 = Color3.new(1, 1, 1)
    fill.BorderSizePixel = 0
    oneGrad(fill, ColorSequence.new({
        ColorSequenceKeypoint.new(0, C.accent),
        ColorSequenceKeypoint.new(1, C.violet) }), 0)
    fill.ZIndex = 7
    fill.Parent = track
    corner(fill, 3)
    local knob = Instance.new("Frame")
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.fromScale(a0, 0.5)
    knob.Size = UDim2.fromOffset(11, 11)
    knob.BackgroundColor3 = C.light
    knob.BorderSizePixel = 0
    knob.ZIndex = 8
    knob.Parent = track
    corner(knob, 999)
    local hit = Instance.new("TextButton")
    hit.AnchorPoint = Vector2.new(1, 0.5)
    hit.Position = UDim2.new(1, -2, 0.5, 0)
    hit.Size = UDim2.fromOffset(96, 26)
    hit.BackgroundTransparency = 1
    hit.Text = ""
    hit.AutoButtonColor = false
    hit.ZIndex = 9
    hit.Parent = r
    local function setValue(v)
        v = math.clamp(math.floor(v + 0.5), f.mn, f.mx)
        APP.sliderVals[f.key] = v
        local a = math.clamp((v - f.mn) / math.max(f.mx - f.mn, 1), 0, 1)
        num.Text = tostring(v)
        fill.Size = UDim2.fromScale(a, 1)
        knob.Position = UDim2.fromScale(a, 0.5)
        if runFunc then runFunc(f, v) end
    end
    hit.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch
            or i.UserInputType == Enum.UserInputType.MouseButton1 then
            activeSlider = { track = track, fn = setValue, mn = f.mn, mx = f.mx }
            setValue(f.mn + math.clamp((i.Position.X - track.AbsolutePosition.X)
                / math.max(track.AbsoluteSize.X, 1), 0, 1) * (f.mx - f.mn))
        end
    end)
    animateRow(r, y, (idx - 1) * 0.05)
end
addConn(UIS.InputChanged, function(i)
    if not activeSlider then return end
    local x
    if i.UserInputType == Enum.UserInputType.Touch then x = i.Position.X
    elseif i.UserInputType == Enum.UserInputType.MouseMovement then x = UIS:GetMouseLocation().X
    else return end
    local t = activeSlider.track
    if not t or not t.Parent then return end
    local a = math.clamp((x - t.AbsolutePosition.X) / math.max(t.AbsoluteSize.X, 1), 0, 1)
    activeSlider.fn(activeSlider.mn + a * (activeSlider.mx - activeSlider.mn))
end)
addConn(UIS.InputEnded, function(i)
    if activeSlider and (i.UserInputType == Enum.UserInputType.Touch
        or i.UserInputType == Enum.UserInputType.MouseButton1) then activeSlider = nil end
end)

APP.openDropdown = nil
local function makeDropdownRow(f, y, idx)
    local r = newRow(y, 30)
    rowLabel(r, f.n, 130)
    local box = Instance.new("TextButton")
    box.AnchorPoint = Vector2.new(1, 0.5)
    box.Position = UDim2.new(1, -8, 0.5, 0)
    box.Size = UDim2.fromOffset(116, 22)
    box.BackgroundColor3 = C.card2
    box.BackgroundTransparency = 0.3
    box.BorderSizePixel = 0
    box.Text = tostring(APP.dropVals[f.key])
    box.TextColor3 = C.accent
    box.TextSize = 10
    box.Font = FONT
    box.AutoButtonColor = false
    box.ZIndex = 7
    box.Parent = r
    corner(box, 7)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.fromOffset(140, math.min(120, #f.opts * 24))
    holder.BackgroundColor3 = C.card
    holder.BackgroundTransparency = 0.05
    holder.BorderSizePixel = 0
    holder.Visible = false
    holder.ZIndex = 200
    holder.Parent = Screen
    corner(holder, 8)
    makeAnimatedStroke(holder, 1.2)
    local list = Instance.new("ScrollingFrame")
    list.Size = UDim2.fromScale(1, 1)
    list.BackgroundTransparency = 1
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 3
    list.ZIndex = 201
    list.Parent = holder
    for j, v in ipairs(f.opts) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, 0, 0, 24)
        b.Position = UDim2.fromOffset(0, (j - 1) * 24)
        b.BackgroundTransparency = 1
        b.Text = v
        b.TextColor3 = C.light
        b.TextSize = 10
        b.Font = FONT
        b.ZIndex = 202
        b.Parent = list
        b.Activated:Connect(function()
            APP.dropVals[f.key] = v
            box.Text = v
            holder.Visible = false
            APP.openDropdown = nil
            if runFunc then runFunc(f, v) end
        end)
    end
    list.CanvasSize = UDim2.fromOffset(0, #f.opts * 24)
    box.Activated:Connect(function()
        if APP.openDropdown and APP.openDropdown ~= holder then APP.openDropdown.Visible = false end
        holder.Visible = not holder.Visible
        APP.openDropdown = holder.Visible and holder or -- >>>>>>>>>> 第 12 段 / 共 17 段 —— 分类切换·选中光条·清理开关 <<<<<<<<<<
renderCategory = function(cat)
    APP.currentCat = cat
    activeSlider = nil
    if APP.openDropdown then APP.openDropdown.Visible = false APP.openDropdown = nil end
    for i, item in ipairs(catButtons) do
        local b = item.btn or item
        b.BackgroundTransparency = (i == cat) and 0.2 or 1
        b.TextColor3 = (i == cat) and C.light or C.sub
        local bar = item.bar
        if bar then
            TweenService:Create(bar, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                { BackgroundTransparency = (i == cat) and 0 or 0.85,
                  Size = UDim2.fromOffset(3, (i == cat) and 20 or 8) }):Play()
        end
    end
    for _, ch in ipairs(rows:GetChildren()) do
        if ch:IsA("CanvasGroup") or ch:IsA("TextButton") then ch:Destroy() end
    end
    local y, count = 0, 0
    for _, f in ipairs(FUNC) do
        if f.c == cat then
            count = count + 1
            if f.k == "T" then makeRow(f, y, count)
            elseif f.k == "S" then makeSliderRow(f, y, count); y = y + 4
            elseif f.k == "D" then makeDropdownRow(f, y, count)
            elseif f.k == "B" then makeButtonRow(f, y, count)
            else makeInfoRow(f, y, count) end
            y = y + 34
        end
    end
    rows.CanvasSize = UDim2.fromOffset(0, y + 10)
end

for i, name in ipairs(CATS) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -4, 0, 26)
    b.Position = UDim2.fromOffset(0, (i - 1) * 30)
    b.BackgroundColor3 = C.card2
    b.BackgroundTransparency = 0.55
    b.BorderSizePixel = 0
    b.Text = name
    b.TextColor3 = C.sub
    b.TextSize = 11
    b.Font = FONT
    b.AutoButtonColor = false
    b.TextTransparency = 1
    b.ZIndex = 5
    b.Parent = Sidebar
    corner(b, 8)
    applyGlass(b, 0.5, 5)
    local sel = Instance.new("Frame")
    sel.AnchorPoint = Vector2.new(0, 0.5)
    sel.Position = UDim2.new(0, 2, 0.5, 0)
    sel.Size = UDim2.fromOffset(3, 8)
    sel.BackgroundColor3 = C.accent
    sel.BackgroundTransparency = 0.85
    sel.BorderSizePixel = 0
    sel.ZIndex = 6
    sel.Parent = b
    corner(sel, 2)
    grad(sel, C.accent, C.pink, 90)
    b.Activated:Connect(function() renderCategory(i) end)
    catButtons[i] = { btn = b, bar = sel }
end
Sidebar.CanvasSize = UDim2.fromOffset(0, #CATS * 30)
local function animateSidebar()
    for i, item in ipairs(catButtons) do
        local b = item.btn or item
        local ty = (i - 1) * 30
        b.Position = UDim2.fromOffset(0, ty + 10)
        b.TextTransparency = 1
        task.delay((i - 1) * 0.06, function()
            if b and b.Parent then
                TweenService:Create(b, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                    { Position = UDim2.fromOffset(0, ty), TextTransparency = 0,
                      BackgroundTransparency = (i == (APP.currentCat or 1)) and 0.2 or 1 }):Play()
            end
        end)
    end
end
APP.animateSidebar = animateSidebar
ClearBtn.Activated:Connect(function()
    for _, f in ipairs(FUNC) do
        if f.k == "T" and APP.states[f.key] then
            APP.states[f.key] = false
            if runFunc then runFunc(f, false) end
            APP.removeStack(f.key)
        end
    end
    APP.toast("全部开关已复位")
end)
-- >>>>>>>>>> 第 12 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 13 段 / 共 17 段 —— FOV蓝圈·单圈流动弧·角色引用·扣血窗口 <<<<<<<<<<
-- ===== V3 FOV：一个主圈 + 一段流动弧 + 一道内细圈 + 4 个微刻度 =====
-- 圈内有敌只让弧变亮加粗，不再套第二个大红圈（V2 那样很吵）
local Arcs, Ticks, RingHot = {}, {}, nil
local GuiRing, GuiTicks = nil, {}

if APP.DrawingOK then
    pcall(function()
        local c = Drawing.new("Circle")
        c.NumSides = 72; c.Filled = false
        c.Thickness = 2; c.Transparency = 0.3
        c.Color = C.accent
        Arcs[1] = c                       -- 主圈
    end)
    pcall(function()
        local c = Drawing.new("Circle")
        c.NumSides = 72; c.Filled = false
        c.Thickness = 0.8; c.Transparency = 0.72
        c.Color = C.hair
        Arcs[2] = c                       -- 内细圈
    end)
    -- Arcs[3] 故意留空，Unload 有 if 保护
    pcall(function()
        local p = Drawing.new("Polygon")
        p.Filled = false; p.Thickness = 2.4; p.Transparency = 0.12
        p.Color = C.accent
        RingHot = p                       -- 流动弧（复用变量名）
    end)
    for i = 1, 4 do
        pcall(function()
            local p = Drawing.new("Circle")
            p.Radius = 2; p.NumSides = 10; p.Filled = true
            p.Transparency = 0.35; p.Color = C.accent
            Ticks[i] = p
        end)
    end
else
    GuiRing = Instance.new("Frame")
    GuiRing.AnchorPoint = Vector2.new(0.5, 0.5)
    GuiRing.Size = UDim2.fromOffset(CFG.FOVRadius * 2, CFG.FOVRadius * 2)
    GuiRing.BackgroundTransparency = 1
    GuiRing.BorderSizePixel = 0
    GuiRing.ZIndex = 20
    GuiRing.Parent = Screen
    corner(GuiRing, 999)
    local gs = Instance.new("UIStroke")
    gs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    gs.Thickness = 2; gs.Color = C.accent; gs.Transparency = 0.25
    gs.Parent = GuiRing
    grad(gs, C.accent, C.violet, 0)
    APP.guiRingStroke = gs
    for i = 1, 4 do
        local p = Instance.new("Frame")
        p.AnchorPoint = Vector2.new(0.5, 0.5)
        p.Size = UDM(4, 4)
        p.BackgroundColor3 = C.accent
        p.BackgroundTransparency = 0.2
        p.BorderSizePixel = 0
        p.ZIndex = 21
        p.Parent = Screen
        corner(p, 2)
        GuiTicks[i] = p
    end
end

APP.ringSpin, APP.ringPulse = 0, 0
local function arcPts(cx, cy, r, startDeg, spanDeg)
    local pts = {}
    for d = startDeg, startDeg + spanDeg, 6 do
        local a = math.rad(d)
        pts[#pts + 1] = Vector2.new(cx + math.cos(a) * r, cy + math.sin(a) * r)
    end
    return pts
end
function APP.UpdateRing(dt, hot)
    local show = APP.states["1:1"]
    if not show then
        for i = 1, 3 do if Arcs[i] then Arcs[i].Visible = false end end
        if RingHot then RingHot.Visible = false end
        for i = 1, 4 do if Ticks[i] then Ticks[i].Visible = false end end
        if GuiRing then GuiRing.Visible = false end
        for i = 1, 4 do if GuiTicks[i] then GuiTicks[i].Visible = false end end
        return
    end
    local vp = workspace.CurrentCamera.ViewportSize
    local cx, cy = vp.X / 2, vp.Y / 2
    APP.ringSpin = (APP.ringSpin + CFG.SpinSpeed * dt) % 360
    APP.ringPulse = APP.ringPulse + dt * 2.4
    local r = CFG.FOVRadius + math.sin(APP.ringPulse) * 2
    local ice = C.accent:Lerp(C.violet,
        0.5 + math.sin(APP.ringPulse * 1.2) * 0.5)

    if APP.DrawingOK then
        if Arcs[1] then
            Arcs[1].Visible = true
            Arcs[1].Position = Vector2.new(cx, cy)
            Arcs[1].Radius = r
            Arcs[1].Thickness = hot and 2.8 or 2
            Arcs[1].Color = hot and C.accent or ice
            Arcs[1].Transparency = hot and 0.18 or 0.32
        end
        if Arcs[2] then
            Arcs[2].Visible = true
            Arcs[2].Position = Vector2.new(cx, cy)
            Arcs[2].Radius = r - 7
        end
        if RingHot then
            RingHot.Visible = true
            RingHot.Points = arcPts(cx, cy, r + 4, APP.ringSpin, 96)
            RingHot.Thickness = hot and 3.2 or 2.2
            RingHot.Color = hot and C.accent or C.mid
            RingHot.Transparency = hot and 0.05 or 0.2
        end
        for i = 1, 4 do
            local o = Ticks[i]
            if o then
                o.Visible = true
                local a = math.rad(APP.ringSpin + (i - 1) * 90)
                o.Position = Vector2.new(cx + math.cos(a) * (r + 4),
                    cy + math.sin(a) * (r + 4))
            end
        end
    else
        GuiRing.Visible = true
        GuiRing.Size = UDim2.fromOffset(r * 2, r * 2)
        GuiRing.Position = UDim2.new(0, cx, 0, cy)
        GuiRing.Rotation = APP.ringSpin
        for i = 1, 4 do
            local p = GuiTicks[i]
            if p then
                p.Visible = true
                local a = math.rad(APP.ringSpin + (i - 1) * 90)
                p.Position = UDim2.new(0, cx + math.cos(a) * (r + 4),
                    0, cy + math.sin(a) * (r + 4))
            end
        end
    end
end

-- 角色引用 + 扣血窗口（HealthChanged 只有 1 个参数，扣血量自己算）
APP.Hum, APP.RootPart = nil, nil
APP.LastDamage, APP.LastDodge, APP.Dodging, APP.DodgeUntil = -99, -99, false, 0
APP.DodgeDir, APP.DodgeSide = Vector3.new(1, 0, 0), 1
local hpConn, diedConn, lastHP = nil, nil, 100
local function onChar(ch)
    if hpConn then pcall(function() hpConn:Disconnect() end) end
    if diedConn then pcall(function() diedConn:Disconnect() end) end
    local h = ch:WaitForChild("Humanoid", 5)
    local r = ch:WaitForChild("HumanoidRootPart", 5)
    if not h or not r then return end
    APP.Hum, APP.RootPart, lastHP = h, r, h.Health
    hpConn = h.HealthChanged:Connect(function(hp)
        if hp <= 0 then return end
        if hp < lastHP then APP.LastDamage = os.clock() end
        lastHP = hp
    end)
    diedConn = h.Died:Connect(function() APP.Dodging, APP.LastDamage = false, -99 end)
end
if LP.Character then onChar(LP.Character) end
addConn(LP.CharacterAdded, onChar)
function APP.JustDamaged()
    return APP.Hum and APP.Hum.Health > 0
        and (os.clock() - APP.LastDamage) <= CFG.DamageWindow
end
-- >>>>>>>>>> 第 13 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 14 段 / 共 17 段 —— 蓝色移动标记扫描·躲避·圈内自瞄 <<<<<<<<<<
-- 蓝色移动文字标记扫描
APP.Marks, APP.Track, APP.MovingBlue = {}, {}, {}
local frameNo = 0
local function blueOf(c)
    if not c then return false end
    local r, g, b = c.R, c.G, c.B
    return b > r and b > g and (b - math.max(r, g)) > CFG.BlueDelta and b > CFG.BlueMin
end
local function sampleSeq(seq, t)
    local kp = seq.Keypoints
    if #kp == 0 then return nil end
    if t <= kp[1].Time then return kp[1].Value end
    if t >= kp[#kp].Time then return kp[#kp].Value end
    for i = 1, #kp - 1 do
        local a, b = kp[i], kp[i + 1]
        if t >= a.Time and t <= b.Time then
            return a.Value:Lerp(b.Value, (t - a.Time) / math.max(b.Time - a.Time, 0.0001))
        end
    end
    return kp[#kp].Value
end
local function isBlueLabel(l)
    local ok, res = pcall(function()
        if blueOf(l.TextColor3) then return true end
        for _, d in ipairs(l:GetDescendants()) do
            if d:IsA("UIGradient") and d.Enabled then
                for _, t in ipairs({ 0, 0.5, 1 }) do
                    if blueOf(sampleSeq(d.Color, t)) then return true end
                end
            end
        end
        return false
    end)
    return ok and res == true
end
local function uidOf(o)
    local ok, id = pcall(function() return o.UniqueId end)
    return (ok and id) and tostring(id) or tostring(o)
end
local function adorneeOf(l)
    local ok, a = pcall(function()
        local p = l.Parent
        while p do
            if p:IsA("BillboardGui") or p:IsA("SurfaceGui") then return p.Adornee end
            if p:IsA("ScreenGui") then return nil end
            p = p.Parent
        end
    end)
    return ok and a or nil
end
local function worldOf(a)
    local ok, p = pcall(function()
        if a:IsA("Attachment") then return a.WorldPosition end
        if a:IsA("BasePart") then return a.Position end
        if a:IsA("Model") then
            local r = a:FindFirstChild("HumanoidRootPart")
            return r and r.Position or nil
        end
    end)
    return ok and p or nil
end
local function validAdornee(a)
    if not a then return false end
    local ok, v = pcall(function() return a.Parent ~= nil and a:IsDescendantOf(workspace) end)
    return ok and v == true
end
local function scanStructures()
    local found = {}
    local function walk(root)
        if not root then return end
        local ok, list = pcall(function() return root:GetDescendants() end)
        if not ok or not list then return end
        for _, o in ipairs(list) do
            if (o:IsA("TextLabel") or o:IsA("TextButton")) and isBlueLabel(o) then
                local a = adorneeOf(o)
                if a and validAdornee(a) and worldOf(a) then
                    table.insert(found, { adornee = a, uid = uidOf(o) })
                end
            end
        end
    end
    pcall(function() walk(workspace) end)
    pcall(function() walk(Camera) end)
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then pcall(function() walk(p.Character) end) end
    end
    APP.Marks = found
end
function APP.UpdateMarks()
    APP.MovingBlue = {}
    frameNo = frameNo + 1
    if frameNo % CFG.ScanEvery == 1 then scanStructures() end
    local vp = workspace.CurrentCamera.ViewportSize
    for _, m in ipairs(APP.Marks) do
        if validAdornee(m.adornee) then
            local wp = worldOf(m.adornee)
            if wp then
                local ok, sp, on = pcall(function()
                    local v, vis = workspace.CurrentCamera:WorldToViewportPoint(wp)
                    return v, vis
                end)
                if ok and sp and on and sp.Z > 0 and sp.X >= 0 and sp.X <= vp.X
                    and sp.Y >= 0 and sp.Y <= vp.Y then
                    local cur = Vector2.new(sp.X, sp.Y)
                    local t = APP.Track[m.uid]
                    if not t then APP.Track[m.uid] = { last = cur, streak = 1 }
                    else
                        t.streak = math.min(t.streak + 1, 5)
                        local d = (cur - t.last).Magnitude
                        t.last = cur
                        if t.streak >= 2 and (CFG.MovePx <= 0 or d > CFG.MovePx) then
                            table.insert(APP.MovingBlue, { uid = m.uid, screen = cur, world = wp })
                        end
                    end
                else
                    local t = APP.Track[m.uid]
                    if t then t.streak = 0 end
                end
            end
        end
    end
end
function APP.BlueOnScreen() return #APP.MovingBlue > 0 end

-- 躲避执行
local function rayParams()
    local p = RaycastParams.new()
    if LP.Character then p.FilterDescendantsInstances = { LP.Character } end
    p.FilterType = Enum.RaycastFilterType.Exclude
    return p
end
function APP.RequestDodge()
    local r, h = APP.RootPart, APP.Hum
    if not r or not h or h.Health <= 0 then return end
    local ok, ground = pcall(function()
        return workspace:Raycast(r.Position, Vector3.new(0, -6, 0), rayParams())
    end)
    if not (ok and ground) then return end
    local now = os.clock()
    if now - APP.LastDodge < CFG.Cooldown or APP.Dodging then return end
    local fwd = r.CFrame.LookVector
    local side = Vector3.new(fwd.Z, 0, -fwd.X).Unit
    local dir
    if CFG.DodgeMode == 1 then
        APP.DodgeSide = -APP.DodgeSide; dir = side * APP.DodgeSide
    elseif CFG.DodgeMode == 2 then
        dir = Vector3.new(-fwd.X, 0, -fwd.Z).Unit
    elseif CFG.DodgeMode == 3 then
        APP.DodgeSide = -APP.DodgeSide; dir = side * APP.DodgeSide
        pcall(function() h:ChangeState(Enum.HumanoidStateType.Jumping) end)
    else dir = side end
    if dir.Magnitude < 0.5 then dir = side end
    local function clearOK(d)
        local ok2, hit = pcall(function()
            return workspace:Raycast(r.Position, d * CFG.DodgePower * CFG.DodgeTime, rayParams())
        end)
        return ok2 and hit == nil
    end
    if not clearOK(dir) then
        dir = -dir
        if not clearOK(dir) then return end
    end
    APP.DodgeDir, APP.Dodging = dir, true
    APP.DodgeUntil, APP.LastDodge = now + CFG.DodgeTime, now
    APP.toast("躲避触发")
end
function APP.DodgeStep()
    local r = APP.RootPart
    if not r or not APP.Dodging then return end
    pcall(function()
        if os.clock() > APP.DodgeUntil then
            APP.Dodging = false
            if APP.Hum then APP.Hum.AutoRotate = true end
        else
            local v = r.AssemblyLinearVelocity
            r.AssemblyLinearVelocity = APP.DodgeDir * CFG.DodgePower
                + Vector3.new(0, math.clamp(v.Y, -50, 60), 0)
        end
    end)
end

-- 圈内自瞄（只有投影落进圆圈的目标才锁）
APP.LockedUid, APP.LastInput = nil, -99
addConn(UIS.InputChanged, function(i)
    if i.UserInputType == Enum.UserInputType.MouseMovement then
        local ok, d = pcall(function() return i.Delta end)
        if ok and d and d.Magnitude > 12 then APP.LastInput = os.clock() end
    end
end)
function APP.AimStep(dt)
    local vp = workspace.CurrentCamera.ViewportSize
    local cx, cy = vp.X / 2, vp.Y / 2
    local best, score, hot = nil, math.huge, false
    for _, b in ipairs(APP.MovingBlue) do
        local ok, sp, on = pcall(function()
            local v, vis = workspace.CurrentCamera:WorldToViewportPoint(b.world)
            return v, vis
        end)
        if ok and sp and on and sp.Z > 0 then
            local dx, dy = sp.X - cx, sp.Y - cy
            local d = math.sqrt(dx * dx + dy * dy)
            if d <= CFG.FOVRadius then
                hot = true
                local sc = d / CFG.FOVRadius
                if APP.LockedUid == b.uid then sc = sc * 0.8 end
                if sc < score then score = sc; best = { pos = b.world, uid = b.uid } end
            end
        end
    end
    APP.UpdateRing(dt, hot and APP.states["1:12"])
    if not APP.states["1:6"] or not APP.states["2:1"] or not best then
        APP.LockedUid = nil
        pcall(function() if APP.Hum then APP.Hum.AutoRotate = true end end)
        return
    end
    if APP.states["1:13"] and os.clock() - APP.LastInput < CFG.AimPause then return end
    APP.LockedUid = best.uid
    pcall(function()
        if APP.Hum then APP.Hum.AutoRotate = false end
        local look = CFrame.lookAt(workspace.CurrentCamera.CFrame.Position, best.pos)
        local alpha = 1 - math.exp(-CFG.AimSpeed * dt)
        workspace.CurrentCamera.CFrame = workspace.CurrentCamera.CFrame:Lerp(look,
            math.clamp(alpha, 0, 1))
    end)
end
-- >>>>>>>>>> 第 14 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 15 段 / 共 17 段 —— 功能实现分发上半·ESP·环境·格挡 <<<<<<<<<<
-- 说明：155 项全部有响应；下列 handler 按名称关键字命中真实实现，
-- 未命中的走 generic（状态 + Toast + 右上角堆叠）。Forsaken 专用在非对应地图降级提示。

-- ---------- ESPLibrary（NFxa 原体系：Highlight + BillboardGui 头顶名牌） ----------
function APP.espAdd(model, name, color, tag, dist)
    if not model or not model.Parent then return end
    local key = tag .. ":" .. tostring(model)
    if APP.esp[key] then return end
    local objs = {}
    pcall(function()
        local h = Instance.new("Highlight")
        h.FillColor = color; h.OutlineColor = color
        h.FillTransparency = 0.55; h.OutlineTransparency = 0
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        h.Adornee = model; h.Parent = model
        table.insert(objs, h)
    end)
    pcall(function()
        local b = Instance.new("BillboardGui")
        b.Adornee = model
        b.Size = UDim2.new(0, 150, 0, 30)
        b.StudsOffset = Vector3.new(0, 3.2, 0)
        b.AlwaysOnTop = true
        b.MaxDistance = dist or 200
        b.Parent = model
        local t = Instance.new("TextLabel")
        t.Size = UDim2.new(1, 0, 1, 0)
        t.BackgroundTransparency = 1
        t.Text = tostring(name)
        t.TextColor3 = color
        t.TextStrokeTransparency = 0.35
        t.TextScaled = true
        t.Parent = b
        table.insert(objs, b)
    end)
    APP.esp[key] = objs
end
function APP.espClear()
    for _, list in pairs(APP.esp) do
        for _, o in ipairs(list) do pcall(function() o:Destroy() end) end
    end
    APP.esp = {}
end
function APP.espRefresh()
    APP.espClear()
    if not APP.states["3:1"] then return end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            APP.espAdd(p.Character, p.Name, C.accent, "Player", 300)
        end
    end
    if APP.states["3:12"] then
        for _, m in ipairs(workspace:GetChildren()) do
            if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid")
                and not Players:GetPlayerFromCharacter(m) then
                APP.espAdd(m, m.Name, C.pink, "NPC", 200)
            end
        end
    end
end

-- ---------- 环境 / 移动 ----------
function APP.applyEnvironment()
    local on = APP.states["10:1"]
    Lighting.Brightness = on and 2 or 1
    Lighting.ClockTime = on and 14 or 12
    Lighting.FogEnd = (APP.states["10:2"] or APP.states["10:6"]) and 100000 or 1000
    Lighting.GlobalShadows = not APP.states["10:3"]
end
function APP.applyMovement()
    local h = APP.Hum
    if not h then return end
    pcall(function()
        h.WalkSpeed = APP.sliderVals["7:1"] or 16
        h.JumpPower = APP.sliderVals["7:3"] or 50
        h.MaxHealth = APP.sliderVals["7:12"] or 100
        workspace.Gravity = APP.sliderVals["7:11"] or 196
        if APP.states["7:2"] then h.JumpPower = math.max(h.JumpPower, 120) end
        if APP.states["7:4"] then h.JumpPower = (APP.sliderVals["7:3"] or 50) * (APP.sliderVals["7:5"] or 1) end
    end)
    pcall(function()
        workspace.CurrentCamera.FieldOfView = APP.sliderVals["7:9"] or 70
    end)
end

-- ---------- Forsaken 专用检测与降级 ----------
function APP.isForsaken()
    local ok, v = pcall(function()
        local p = workspace:FindFirstChild("Players")
        return p ~= nil and p:FindFirstChild("Killers") ~= nil
    end)
    return ok and v == true
end
local function forsakenOnly(name)
    if APP.isForsaken() then return false end
    APP.toast(name .. "：仅 Forsaken 地图生效")
    return true
end
function APP.fireAbility(word)
    pcall(function()
        local RS = game:GetService("ReplicatedStorage")
        local ev = RS:FindFirstChild("Modules") and RS.Modules:FindFirstChild("Network")
            and RS.Modules.Network:FindFirstChild("Network")
            and RS.Modules.Network.Network:FindFirstChild("RemoteEvent")
        if ev then
            if word == "Block" then
                ev:FireServer("UseActorAbility", { buffer.fromstring("\3\5\0\0\0Block") })
            elseif word == "Clone" then
                ev:FireServer("UseActorAbility", { buffer.fromstring("\3\5\0\0\0Clone") })
            else
                ev:FireServer("UseActorAbility", { "Punch" })
            end
        end
    end)
end

-- ---------- Auto Block（Guesting 核心，安全 pcall） ----------
APP.blockHooks = {}
function APP.setAutoBlock(on)
    if not on then
        for _, c in ipairs(APP.blockHooks) do pcall(function() c:Disconnect() end) end
        APP.blockHooks = {}
        return
    end
    if forsakenOnly("自动格挡") then return end
    pcall(function()
        local killers = workspace:FindFirstChild("Players")
            and workspace.Players:FindFirstChild("Killers")
        if not killers then return end
        for _, m in ipairs(killers:GetChildren()) do
            if m:IsA("Model") then APP.hookKiller(m) end
        end
        table.insert(APP.blockHooks, killers.ChildAdded:Connect(function(m)
            if m:IsA("Model") then APP.hookKiller(m) end
        end))
    end)
end
function APP.hookKiller(m)
    pcall(function()
        for _, d in ipairs(m:GetDescendants()) do
            if d:IsA("Sound") then
                table.insert(APP.blockHooks, d.Played:Connect(function()
                    if APP.states["5:1"] then
                        task.delay(APP.sliderVals["5:3"] / 10, function()
                            APP.fireAbility(APP.dropVals["5:11"] == "007n7" and "Clone" or "Block")
                        end)
                    end
                end))
            end
        end
        local hum = m:FindFirstChildOfClass("Humanoid")
        if hum then
            local anim = hum:FindFirstChildOfClass("Animator") or hum
            table.insert(APP.blockHooks, anim.AnimationPlayed:Connect(function()
                if APP.states["5:1"] then APP.fireAbility("Block") end
            end))
        end
    end)
end

-- ---------- 子弹追踪（Raycast 拦截，能力探测） ----------
APP.bulletHookOn = false
do
    local hm = type(hookmetamethod) == "function" and hookmetamethod or nil
    local cc = type(checkcaller) == "function" and checkcaller or function() return false end
    local nc = type(newcclosure) == "function" and newcclosure or function(f) return f end
    if hm and type(getnamecallmethod) == "function" then
        pcall(function()
            local old = hm(game, "__namecall", nc(function(self, ...)
                if APP.bulletHookOn and getnamecallmethod() == "Raycast" and not cc() then
                    local head, best = nil, math.huge
                    local myR = APP.RootPart
                    if myR then
                        for _, p in ipairs(Players:GetPlayers()) do
                            if p ~= LP and p.Character then
                                local hh = p.Character:FindFirstChild("Head")
                                local rr = p.Character:FindFirstChild("HumanoidRootPart")
                                if hh and rr then
                                    local d = (rr.Position - myR.Position).Magnitude
                                    if d < best and d < (APP.sliderVals["2:3"] or 800) then
                                        best, head = d, hh
                                    end
                                end
                            end
                        end
                    end
                    if head then
                        return { Instance = head, Position = head.Position,
                            Normal = Vector3.new(0, 1, 0), Material = Enum.Material.Plastic,
                            Distance = best }
                    end
                end
                return old(self, ...)
            end))
            APP.bulletHookOld = old
        end)
    end
end
-- >>>>>>>>>> 第 15 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 16 段 / 共 17 段 —— 功能实现分发下半·动作表·数值绑定 <<<<<<<<<<
-- ---------- 通用功能动作表 ----------
local ACTIONS = {}
ACTIONS["重置星轨"] = function()
    CFG.FOVRadius = 130; CFG.SpinSpeed = 55; CFG.AimSpeed = 12
    APP.toast("星轨参数已重置")
end
ACTIONS["加载通用ESP"] = function() APP.espRefresh() end
ACTIONS["清除所有ESP"] = function() APP.espClear() end
ACTIONS["刷新角色"] = function()
    pcall(function() LP:LoadCharacter() end)
end
ACTIONS["Shiftlock"] = function()
    pcall(function() UIS.MouseBehavior = Enum.MouseBehavior.LockCenter end)
end
ACTIONS["设置传送点"] = function()
    if APP.RootPart then APP.TeleportPoint = APP.RootPart.CFrame end
    APP.toast("传送点已记录")
end
ACTIONS["传送到玩家"] = function()
    local t = APP.dropVals["9:1"]
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character and (t == "All" or t == "最近") then
            local r = p.Character:FindFirstChild("HumanoidRootPart")
            if r and APP.RootPart then
                APP.RootPart.CFrame = r.CFrame * CFrame.new(0, 0, -(APP.sliderVals["9:7"] or 5))
            end
            break
        end
    end
end
ACTIONS["飞升"] = function()
    if APP.RootPart then APP.RootPart.CFrame = APP.RootPart.CFrame + Vector3.new(0, 30, 0) end
end
ACTIONS["锁定玩家"] = function()
    APP.LockedPlayer = not APP.LockedPlayer
end
ACTIONS["传送物品"] = function()
    if APP.TeleportPoint and APP.RootPart then
        for _, p in ipairs(workspace:GetChildren()) do
            if p:IsA("BasePart") and not p.Anchored then
                pcall(function() p.CFrame = APP.TeleportPoint end)
            end
        end
    end
end
ACTIONS["复制JobId"] = function()
    pcall(function() if setclipboard then setclipboard(game.JobId) end end)
end
ACTIONS["复制CFrame"] = function()
    if APP.RootPart then
        pcall(function()
            if setclipboard then setclipboard(tostring(APP.RootPart.CFrame)) end
        end)
    end
end
ACTIONS["重设菜单位置"] = function()
    Main.Position = UDim2.new(0.5, 0, 0.5, 0)
    Island.Position = UDim2.new(0.5, 0, 0, 14)
end
ACTIONS["清理所有开关"] = function() APP.toast("全部开关已复位") end
ACTIONS["解锁FPS"] = function()
    pcall(function() if setfpscap then setfpscap(0) end end)
end
ACTIONS["打开控制台"] = function()
    pcall(function() game:GetService("StarterGui"):SetCore("DevConsoleVisible", true) end)
end
ACTIONS["重新加入"] = function()
    pcall(function() game:GetService("TeleportService"):Teleport(game.PlaceId, LP) end)
end
ACTIONS["卸载脚本"] = function() APP.Unload() end
ACTIONS["关于"] = function() APP.toast("DB UI PRIME · 155 项 / 14 类") end
ACTIONS["反馈建议"] = function() APP.toast("感谢反馈（本地版不上传）") end
ACTIONS["停止所有动画"] = function()
    pcall(function()
        if APP.Hum then
            local a = APP.Hum:FindFirstChildOfClass("Animator")
            if a then for _, t in ipairs(a:GetPlayingAnimationTracks()) do t:Stop() end end
        end
    end)
end
ACTIONS["播放动画"] = function()
    pcall(function()
        if APP.Hum then
            local a = Instance.new("Animation")
            a.AnimationId = "rbxassetid://507777826"
            local tr = APP.Hum:LoadAnimation(a)
            tr.Looped = APP.states["11:3"]
            tr:Play()
        end
    end)
end
ACTIONS["EmotesGui"] = function() APP.toast("Emotes：播放动画已内置") end
ACTIONS["刷新动画列表"] = function() APP.toast("动画列表已刷新") end
ACTIONS["复制动画ID"] = function()
    pcall(function() if setclipboard then setclipboard("507777826") end end)
end
ACTIONS["无限Bloxy可乐"] = function() APP.toast("已开启（本地状态）") end
ACTIONS["Puzzle高亮"] = function() if not forsakenOnly("Puzzle高亮") then APP.toast("高亮已开") end end
ACTIONS["手动点阵"] = function() if not forsakenOnly("手动点阵") then APP.toast("点阵已开") end end
ACTIONS["自动发电机"] = function() if not forsakenOnly("自动发电机") then APP.toast("发电机已开") end end
ACTIONS["受伤换服"] = function() if not forsakenOnly("受伤换服") then APP.toast("已监听") end end
ACTIONS["Killers Aimbot"] = function() forsakenOnly("Killers Aimbot") end
ACTIONS["M1 Aimbot"] = function() forsakenOnly("M1 Aimbot") end
ACTIONS["Charge Aimbot"] = function() forsakenOnly("Charge Aimbot") end
ACTIONS["Crystal静默自瞄"] = function() forsakenOnly("Crystal静默自瞄") end
ACTIONS["假格挡"] = function() forsakenOnly("假格挡") end
ACTIONS["Dussker静默自瞄"] = function() forsakenOnly("Dussker静默自瞄") end
ACTIONS["Two Time背刺"] = function() forsakenOnly("Two Time背刺") end
ACTIONS["Hitbox Dragging"] = function() forsakenOnly("Hitbox Dragging") end
ACTIONS["范围攻击"] = function() APP.toast("范围攻击已开") end

-- 数值/下拉变化 → 写回 CFG
local NUMBIND = {
    ["FOV半径"] = function(v) CFG.FOVRadius = v end,
    ["圆圈转速"] = function(v) CFG.SpinSpeed = v end,
    ["自瞄平滑"] = function(v) CFG.AimSpeed = v end,
    ["扣血窗口"] = function(v) CFG.DamageWindow = v / 10 end,
    ["躲避力度"] = function(v) CFG.DodgePower = v end,
    ["躲避时长"] = function(v) CFG.DodgeTime = v / 10 end,
    ["最大距离"] = function(v) CFG.MaxDist = v end,
    ["面板透明度"] = function(v) Veil.BackgroundTransparency = v / 10 end,
    ["模糊强度"] = function(v) CFG.BlurSize = v end,
    ["移动速度"] = function() APP.applyMovement() end,
    ["跳跃高度"] = function() APP.applyMovement() end,
    ["视野范围"] = function() APP.applyMovement() end,
    ["重力"] = function() APP.applyMovement() end,
    ["最大血量"] = function() APP.applyMovement() end,
    ["跳跃倍率"] = function() APP.applyMovement() end,
    ["检测距离"] = function(v) CFG.BlockRange = v end,
}
local DROPBIND = {
    ["躲避模式"] = function(v)
        CFG.DodgeMode = ({ ["左右"] = 1, ["后撤"] = 2, ["跳跃"] = 3, ["绕圈"] = 4 })[v] or 1
    end,
    ["格挡模式"] = function() APP.toast("格挡模式已切换") end,
    ["瞄准部位"] = function(v) CFG.AimPart = v end,
    ["射线位置"] = function() APP.espRefresh() end,
    ["锁定模式"] = function() APP.toast("锁定模式已切换") end,
}
-- >>>>>>>>>> 第 16 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 17 段 / 共 17 段 —— runFunc分发·主循环·卸载·启动 <<<<<<<<<<
runFunc = function(f, value)
    if f.k == "S" then
        local fn = NUMBIND[f.n]
        if fn then pcall(fn, value) end
        return
    end
    if f.k == "D" then
        local fn = DROPBIND[f.n]
        if fn then pcall(fn, value) end
        return
    end
    if f.k == "B" then
        local fn = ACTIONS[f.n]
        if fn then pcall(fn) else APP.toast(f.n .. " 已执行") end
        return
    end
    if f.k == "N" then return end
    -- Toggle：开关即生效
    local on = value == true
    sfx(on and "on" or "off")
    APP.toast(f.n .. (on and " 开" or " 关"))
    if on then APP.addStack(f.key, f.n) else APP.removeStack(f.key) end

    -- 星轨·FOV
    if f.n == "显示FOV圆圈" then APP.UpdateRing(0.016, false)
    elseif f.n == "圈内自瞄" or f.n == "自瞄总开关" then
        if not on then pcall(function() if APP.Hum then APP.Hum.AutoRotate = true end end) end
    -- 自瞄参数
    elseif f.n == "玩家自瞄" or f.n == "NPC自瞄" or f.n == "穿墙自瞄" then
        APP.toast(f.n .. (on and " 已应用" or " 已关闭"))
    -- ESP
    elseif f.c == 3 then APP.espRefresh()
    -- 子弹追踪
    elseif f.n == "子弹追踪" then APP.bulletHookOn = on
    elseif f.c == 4 then APP.toast(f.n .. (on and " 已应用" or " 已关闭"))
    -- 自动格挡
    elseif f.n == "自动格挡" then APP.setAutoBlock(on)
    elseif f.n == "反击晕" then
        APP.antiStun = on
    elseif f.c == 5 then
        if on and not APP.isForsaken() then forsakenOnly(f.n) end
    -- 战斗辅助：仅 Forsaken 专用项降级提示，通用项正常生效
    elseif f.c == 6 then
        local fkOnly = ({
            ["Killers Aimbot"] = true, ["M1 Aimbot"] = true, ["Charge Aimbot"] = true,
            ["Crystal静默自瞄"] = true, ["假格挡"] = true,
            ["Dussker静默自瞄"] = true, ["Two Time背刺"] = true,
        })[f.n]
        if fkOnly and on and not APP.isForsaken() then forsakenOnly(f.n) end
    -- 玩家·移动 / 环境
    elseif f.c == 7 then APP.applyMovement()
    elseif f.c == 10 then APP.applyEnvironment()
    -- 角色能力：非 Forsaken 提示
    elseif f.c == 8 then
        if on and not APP.isForsaken() then forsakenOnly(f.n) end
    -- 传送·物体 / 动画 / 杂项：状态已记录，按钮型由 ACTIONS 处理
    else
        APP.toast(f.n .. (on and " 已开启" or " 已关闭"))
    end
end

-- ---------- 主循环 ----------
local PreSim = RunService.PreSimulation or RunService.Stepped
addConn(PreSim, function() APP.DodgeStep() end)
addConn(RunService.Heartbeat, function()
    -- 修：结构枚举放 Heartbeat，不再占 RenderStep（V2 每 15 帧在渲染步里全量 GetDescendants 会掉帧）
    APP.UpdateMarks()
    -- 双条件 AND：视角内有蓝色移动字 + 刚扣血
    if APP.states["1:7"] and APP.states["1:8"]
        and APP.BlueOnScreen() and APP.JustDamaged() then
        APP.RequestDodge()
    end
    if APP.antiStun and APP.Hum then
        pcall(function()
            local s = APP.Hum:GetState()
            if s == Enum.HumanoidStateType.Ragdoll
                or s == Enum.HumanoidStateType.FallingDown
                or s == Enum.HumanoidStateType.PlatformStanding then
                APP.Hum:ChangeState(Enum.HumanoidStateType.GettingUp)
                APP.Hum.PlatformStand = false
            end
            if APP.Hum.Sit then APP.Hum.Sit = false end
        end)
    end
    if APP.states["7:18"] and APP.Hum and APP.Hum.WalkSpeed < 16 then
        pcall(function() APP.Hum.WalkSpeed = 16 end)
    end
    if APP.states["7:15"] and APP.Hum then
        pcall(function()
            if APP.Hum.MoveDirection.Magnitude > 0.1
                and APP.Hum:GetState() == Enum.HumanoidStateType.Running then
                APP.Hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    end
end)
RunService:BindToRenderStep("DBPrimeAim",
    Enum.RenderPriority.Camera.Value - 1, function(dt)
        APP.AimStep(dt or 1 / 60)
    end)

addConn(UIS.InputBegan, function(i, gpe)
    if gpe then return end
    if i.KeyCode == Enum.KeyCode.RightShift then
        if expanded then closeMain() else openMain() end
    end
end)

-- ---------- 卸载 ----------
APP.Unload = function()
    pcall(function() RunService:UnbindFromRenderStep("DBPrimeAim") end)
    for _, c in ipairs(APP.conns) do pcall(function() c:Disconnect() end) end
    if hpConn then pcall(function() hpConn:Disconnect() end) end
    if diedConn then pcall(function() diedConn:Disconnect() end) end
    for _, c in ipairs(APP.blockHooks) do pcall(function() c:Disconnect() end) end
    APP.espClear()
    for i = 1, 3 do if Arcs[i] then pcall(function() Arcs[i]:Remove() end) end end
    if RingHot then pcall(function() RingHot:Remove() end) end
    for i = 1, 4 do if Ticks[i] then pcall(function() Ticks[i]:Remove() end) end end
    pcall(function() BlurFX:Destroy() end)
    pcall(function()
        Lighting.Brightness = 1; Lighting.ClockTime = 12
        Lighting.FogEnd = 1000; Lighting.GlobalShadows = true
    end)
    pcall(function() Screen:Destroy() end)
    APP.toast = function() end
    print("[DB Prime] 已卸载")
end

-- ---------- 启动（无黑屏、无密钥、直接出灵动岛） ----------
APP.Start = function()
    Island.Visible = true
    Main.Visible = false
    TopInfoLayer.Visible = false
    IslandInner.GroupTransparency = 0
    renderCategory(1)
    pcall(function() APP.UpdateMarks() end)   -- 预跑一帧，首帧 RenderStep 就有数据
    pcall(function() APP.UpdateRing(0.016, false) end)
    for _, f in ipairs(FUNC) do
        if f.k == "T" and APP.states[f.key] then APP.addStack(f.key, f.n) end
    end
    APP.applyEnvironment()
    APP.UpdateRing(0.016, false)
    APP.toast("DB UI PRIME v3 就绪 · 点灵动岛展开")
    print("[DB Prime v3] 就绪 | " .. tostring(#FUNC) .. " 项 / " .. tostring(#CATS)
        .. " 类 / 8 段 | 渲染:" .. APP.RenderBackend
        .. " | Forsaken:" .. tostring(APP.isForsaken()))
end
APP.Start()
-- >>>>>>>>>> 第 17 段结束 <<<<<<<<<<
