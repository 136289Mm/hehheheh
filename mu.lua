-- >>>>>>>>>> 第 1 段开始 <<<<<<<<<<
-- 【S O N I C】UI 框架 功能整合版
-- Author: 李佳 (yuh5710t)
-- 纯原生 Instance.new 手搓，无任何第三方 UI 库
-- 功能来源：NFXa(ESP库) / RCC Hub-反击(原名保留) 去重合并

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = cloneref and cloneref(game:GetService("VirtualUser"))
    or game:GetService("VirtualUser")
local Camera = workspace.CurrentCamera

for _, v in ipairs(CoreGui:GetChildren()) do
    if v.Name == "SonicBoot"
        or v.Name == "SonicGlassUI"
        or v.Name == "SonicFloat"
        or v.Name == "SonicToast"
        or v.Name == "SonicModal" then
        v:Destroy()
    end
end
_G.SonicMainGui = nil

local function L(lbl, url, name)
    task.spawn(function()
        pcall(function()
            local file = name .. ".png"
            if isfile and isfile(file) and getcustomasset then
                lbl.Image = getcustomasset(file)
            else
                local data = game:HttpGet(url)
                if writefile and getcustomasset then
                    writefile(file, data)
                    lbl.Image = getcustomasset(file)
                else
                    lbl.Image = url
                end
            end
        end)
    end)
end

local IMG_BG = "https://i.ibb.co/0jvDX1pH/Image-1796451963318-725.jpg"
local IMG_FLOAT = "https://i.ibb.co/W40XmMgR/Image-1796452018363-745.jpg"

local Theme = {
    Accent = Color3.fromRGB(100, 160, 255),
    Accent2 = Color3.fromRGB(180, 110, 255),
    TextMain = Color3.fromRGB(20, 30, 50),
    PanelBg = Color3.fromRGB(18, 24, 38),
}

local Themes = {
    { Name = "极光", C1 = Color3.fromRGB(100, 160, 255), C2 = Color3.fromRGB(180, 110, 255) },
    { Name = "烈火", C1 = Color3.fromRGB(255, 90, 80), C2 = Color3.fromRGB(255, 160, 80) },
    { Name = "薄荷", C1 = Color3.fromRGB(80, 230, 170), C2 = Color3.fromRGB(150, 240, 210) },
    { Name = "樱花", C1 = Color3.fromRGB(255, 120, 175), C2 = Color3.fromRGB(255, 190, 215) },
    { Name = "赛博", C1 = Color3.fromRGB(255, 60, 60), C2 = Color3.fromRGB(60, 120, 255) },
}
local CurTheme = 1

-- 全局开关表（等价于原 flags / Toggles）
local Flags = setmetatable({}, {
    __index = function(_, k)
        local low = string.lower(tostring(k))
        if low:find("distance") or low:find("range") or low:find("radius")
            or low:find("height") or low:find("speed") or low:find("strength")
            or low:find("max") or low:find("torque") or low:find("ping")
            or low:find("delay") then
            return 0
        end
        if low:find("name") then
            return "用户名(UserName)"
        end
        return false
    end,
})
-- >>>>>>>>>> 第 1 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 2 段开始 <<<<<<<<<<
-- 启动动画：结构
local BootGui = Instance.new("ScreenGui")
BootGui.Name = "SonicBoot"
BootGui.IgnoreGuiInset = true
BootGui.DisplayOrder = 9999
BootGui.Parent = CoreGui

local BootBg = Instance.new("Frame")
BootBg.Size = UDim2.fromScale(1, 1)
BootBg.BackgroundColor3 = Color3.fromRGB(250, 252, 255)
BootBg.BorderSizePixel = 0
BootBg.Parent = BootGui

local BootGlow = Instance.new("Frame")
BootGlow.AnchorPoint = Vector2.new(0.5, 0.5)
BootGlow.Size = UDim2.fromOffset(0, 0)
BootGlow.Position = UDim2.fromScale(0.5, 0.5)
BootGlow.BackgroundColor3 = Theme.Accent
BootGlow.BackgroundTransparency = 1
BootGlow.BorderSizePixel = 0
BootGlow.Parent = BootBg
local BGC = Instance.new("UICorner")
BGC.CornerRadius = UDim.new(1, 0)
BGC.Parent = BootGlow

local Letters = { "S", "O", "N", "I", "C" }
local LetterObjs = {}
for i, char in ipairs(Letters) do
    local lbl = Instance.new("TextLabel")
    lbl.AnchorPoint = Vector2.new(0.5, 0.5)
    lbl.Size = UDim2.fromOffset(80, 80)
    lbl.Position = UDim2.new(0.3 + (i - 1) * 0.08 + 0.04, 0, 0.5, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = char
    lbl.TextColor3 = Color3.fromRGB(20, 30, 50)
    lbl.TextSize = 60
    lbl.Font = Enum.Font.GothamBlack
    lbl.TextTransparency = 1
    lbl.ZIndex = 10
    lbl.Parent = BootBg
    table.insert(LetterObjs, lbl)
end

local AuthorLbl = Instance.new("TextLabel")
AuthorLbl.AnchorPoint = Vector2.new(0.5, 0.5)
AuthorLbl.Size = UDim2.fromOffset(320, 18)
AuthorLbl.Position = UDim2.fromScale(0.5, 0.54)
AuthorLbl.BackgroundTransparency = 1
AuthorLbl.Text = "Author: 李佳 (yuh5710t)"
AuthorLbl.TextColor3 = Theme.Accent2
AuthorLbl.Font = Enum.Font.Code
AuthorLbl.TextSize = 12
AuthorLbl.TextTransparency = 1
AuthorLbl.ZIndex = 10
AuthorLbl.Parent = BootBg

local SubText = Instance.new("TextLabel")
SubText.AnchorPoint = Vector2.new(0.5, 0.5)
SubText.Size = UDim2.fromOffset(300, 20)
SubText.Position = UDim2.fromScale(0.5, 0.6)
SubText.BackgroundTransparency = 1
SubText.Text = "INITIALIZING CORE..."
SubText.TextColor3 = Theme.Accent
SubText.Font = Enum.Font.Code
SubText.TextSize = 14
SubText.TextTransparency = 1
SubText.Parent = BootBg

local BarBg = Instance.new("Frame")
BarBg.AnchorPoint = Vector2.new(0.5, 0.5)
BarBg.Size = UDim2.fromOffset(200, 2)
BarBg.Position = UDim2.fromScale(0.5, 0.67)
BarBg.BackgroundColor3 = Color3.fromRGB(220, 230, 240)
BarBg.BackgroundTransparency = 1
BarBg.BorderSizePixel = 0
BarBg.Parent = BootBg

local BarFill = Instance.new("Frame")
BarFill.Size = UDim2.fromScale(0, 1)
BarFill.BackgroundColor3 = Theme.Accent
BarFill.BorderSizePixel = 0
BarFill.Parent = BarBg
-- >>>>>>>>>> 第 2 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 3 段开始 <<<<<<<<<<
-- 启动动画：时序
task.spawn(function()
    task.wait(0.2)
    TweenService:Create(BootGlow, TweenInfo.new(0.8, Enum.EasingStyle.Exponential), {
        Size = UDim2.fromOffset(400, 400),
        BackgroundTransparency = 0.85,
    }):Play()

    task.wait(0.6)
    for _, lbl in ipairs(LetterObjs) do
        local targetPos = lbl.Position
        lbl.Position = UDim2.new(targetPos.X.Scale, 0, targetPos.Y.Scale - 0.1, 0)
        lbl.Rotation = 90
        TweenService:Create(lbl, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            TextTransparency = 0,
            Position = targetPos,
            Rotation = 0,
        }):Play()
        task.wait(0.1)
    end

    task.wait(0.4)
    TweenService:Create(AuthorLbl, TweenInfo.new(0.4), { TextTransparency = 0 }):Play()
    TweenService:Create(BarBg, TweenInfo.new(0.4), { BackgroundTransparency = 0 }):Play()
    TweenService:Create(SubText, TweenInfo.new(0.4), { TextTransparency = 0.3 }):Play()

    local t0 = tick()
    while tick() - t0 < 2.5 do
        local p = (tick() - t0) / 2.5
        BarFill.Size = UDim2.fromScale(p, 1)
        SubText.Text = "LOADING ASSETS ... " .. math.floor(p * 100) .. "%"
        task.wait(0.02)
    end
    BarFill.Size = UDim2.fromScale(1, 1)

    task.wait(0.5)
    local MainGui = _G.SonicMainGui
    if MainGui then
        MainGui.Enabled = true
    end

    TweenService:Create(BootBg, TweenInfo.new(0.6), { BackgroundTransparency = 1 }):Play()
    for _, lbl in ipairs(LetterObjs) do
        TweenService:Create(lbl, TweenInfo.new(0.5), { TextTransparency = 1, Rotation = -45 }):Play()
    end
    TweenService:Create(AuthorLbl, TweenInfo.new(0.5), { TextTransparency = 1 }):Play()
    TweenService:Create(SubText, TweenInfo.new(0.5), { TextTransparency = 1 }):Play()
    TweenService:Create(BarBg, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
    TweenService:Create(BarFill, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
    TweenService:Create(BootGlow, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()

    task.wait(0.6)
    BootGui:Destroy()
end)
-- >>>>>>>>>> 第 3 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 4 段开始 <<<<<<<<<<
-- 主窗口骨架
local MainGui = Instance.new("ScreenGui")
MainGui.Name = "SonicGlassUI"
MainGui.IgnoreGuiInset = true
MainGui.ResetOnSpawn = false
MainGui.DisplayOrder = 50
MainGui.Enabled = false
MainGui.Parent = CoreGui
_G.SonicMainGui = MainGui

local WIN_W, WIN_H = 540, 360
local RADIUS = 18
local TOP_H = 44
local STATUS_H = 24
local NAV_X = 14
local NAV_W = 100
local NAV_Y = 50
local GAP = 8
local CONTENT_X = NAV_X + NAV_W + GAP

local MainFrame = Instance.new("Frame")
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.Size = UDim2.fromOffset(WIN_W, WIN_H)
MainFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
MainFrame.BackgroundTransparency = 0.96
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = MainGui
local MFC = Instance.new("UICorner")
MFC.CornerRadius = UDim.new(0, RADIUS)
MFC.Parent = MainFrame

local MFStroke = Instance.new("UIStroke")
MFStroke.Color = Theme.Accent
MFStroke.Thickness = 1.5
MFStroke.Transparency = 0.1
MFStroke.Parent = MainFrame

local StrokeGrad = Instance.new("UIGradient")
StrokeGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Theme.Accent),
    ColorSequenceKeypoint.new(1, Theme.Accent2),
})
StrokeGrad.Parent = MFStroke

local WinScale = Instance.new("UIScale")
WinScale.Scale = 1
WinScale.Parent = MainFrame

local BgImage = Instance.new("ImageLabel")
BgImage.Size = UDim2.fromScale(1, 1)
BgImage.BackgroundTransparency = 1
BgImage.ScaleType = Enum.ScaleType.Crop
BgImage.ZIndex = 0
BgImage.Parent = MainFrame
L(BgImage, IMG_BG, "sonic_bg_new")

local BgOverlay = Instance.new("Frame")
BgOverlay.Size = UDim2.fromScale(1, 1)
BgOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
BgOverlay.BackgroundTransparency = 0.45
BgOverlay.BorderSizePixel = 0
BgOverlay.ZIndex = 1
BgOverlay.Parent = MainFrame
local BgOvC = Instance.new("UICorner")
BgOvC.CornerRadius = UDim.new(0, RADIUS)
BgOvC.Parent = BgOverlay
local BgOvGrad = Instance.new("UIGradient")
BgOvGrad.Rotation = 90
BgOvGrad.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.25),
    NumberSequenceKeypoint.new(0.6, 0.55),
    NumberSequenceKeypoint.new(1, 0.9),
})
BgOvGrad.Parent = BgOverlay
-- >>>>>>>>>> 第 4 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 5 段开始 <<<<<<<<<<
-- 标题栏
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, TOP_H)
TopBar.BackgroundTransparency = 1
TopBar.ZIndex = 10
TopBar.Parent = MainFrame

local TitleTxt = Instance.new("TextLabel")
TitleTxt.Size = UDim2.fromOffset(150, TOP_H)
TitleTxt.Position = UDim2.fromOffset(16, 0)
TitleTxt.BackgroundTransparency = 1
TitleTxt.Text = "S O N I C"
TitleTxt.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleTxt.Font = Enum.Font.GothamBlack
TitleTxt.TextSize = 15
TitleTxt.TextXAlignment = Enum.TextXAlignment.Left
TitleTxt.ZIndex = 11
TitleTxt.Parent = TopBar

local AuthorTag = Instance.new("TextLabel")
AuthorTag.Size = UDim2.fromOffset(190, TOP_H)
AuthorTag.Position = UDim2.fromOffset(108, 0)
AuthorTag.BackgroundTransparency = 1
AuthorTag.Text = "by 李佳 (yuh5710t)"
AuthorTag.TextColor3 = Theme.Accent
AuthorTag.Font = Enum.Font.Code
AuthorTag.TextSize = 9
AuthorTag.TextXAlignment = Enum.TextXAlignment.Left
AuthorTag.ZIndex = 11
AuthorTag.Parent = TopBar

local TopLine = Instance.new("Frame")
TopLine.Size = UDim2.new(1, -32, 0, 1)
TopLine.Position = UDim2.new(0, 16, 1, 0)
TopLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
TopLine.BackgroundTransparency = 0.75
TopLine.BorderSizePixel = 0
TopLine.ZIndex = 11
TopLine.Parent = TopBar

local LockBtn = Instance.new("TextButton")
LockBtn.Size = UDim2.fromOffset(24, 24)
LockBtn.Position = UDim2.new(1, -100, 0, 10)
LockBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
LockBtn.BackgroundTransparency = 0.8
LockBtn.Text = "="
LockBtn.TextColor3 = Color3.fromRGB(90, 100, 120)
LockBtn.Font = Enum.Font.GothamBold
LockBtn.TextSize = 12
LockBtn.AutoButtonColor = false
LockBtn.ZIndex = 11
LockBtn.Parent = TopBar
local LBC = Instance.new("UICorner")
LBC.CornerRadius = UDim.new(0, 6)
LBC.Parent = LockBtn

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.fromOffset(24, 24)
MinBtn.Position = UDim2.new(1, -66, 0, 10)
MinBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.BackgroundTransparency = 0.8
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(50, 50, 50)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
MinBtn.AutoButtonColor = false
MinBtn.ZIndex = 11
MinBtn.Parent = TopBar
local MBC = Instance.new("UICorner")
MBC.CornerRadius = UDim.new(1, 0)
MBC.Parent = MinBtn

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.fromOffset(24, 24)
CloseBtn.Position = UDim2.new(1, -32, 0, 10)
CloseBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.BackgroundTransparency = 0.8
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 11
CloseBtn.AutoButtonColor = false
CloseBtn.ZIndex = 11
CloseBtn.Parent = TopBar
local CBC = Instance.new("UICorner")
CBC.CornerRadius = UDim.new(0, 6)
CBC.Parent = CloseBtn
-- >>>>>>>>>> 第 5 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 6 段开始 <<<<<<<<<<
-- 左侧标签栏（原作者 Tab 名原样保留）
local Nav = Instance.new("Frame")
Nav.Size = UDim2.new(NAV_W, 256)
Nav.Position = UDim2.fromOffset(NAV_X, NAV_Y)
Nav.BackgroundTransparency = 1
Nav.ZIndex = 5
Nav.Parent = MainFrame

local NavBg = Instance.new("Frame")
NavBg.Size = UDim2.fromScale(1, 1)
NavBg.BackgroundColor3 = Theme.PanelBg
NavBg.BackgroundTransparency = 0.45
NavBg.BorderSizePixel = 0
NavBg.ZIndex = 4
NavBg.Parent = Nav
local NavBgC = Instance.new("UICorner")
NavBgC.CornerRadius = UDim.new(0, 12)
NavBgC.Parent = NavBg
local NavBgS = Instance.new("UIStroke")
NavBgS.Color = Color3.fromRGB(255, 255, 255)
NavBgS.Thickness = 1
NavBgS.Transparency = 0.78
NavBgS.Parent = NavBg

local NavBar = Instance.new("Frame")
NavBar.Size = UDim2.fromOffset(3, 30)
NavBar.Position = UDim2.fromOffset(0, 10)
NavBar.BackgroundColor3 = Theme.Accent
NavBar.BorderSizePixel = 0
NavBar.ZIndex = 7
NavBar.Parent = Nav
local NavBarC = Instance.new("UICorner")
NavBarC.CornerRadius = UDim.new(1, 0)
NavBarC.Parent = NavBar

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -(CONTENT_X + 14), 1, -(NAV_Y + STATUS_H + 14))
Content.Position = UDim2.fromOffset(CONTENT_X, NAV_Y)
Content.BackgroundTransparency = 1
Content.ClipsDescendants = true
Content.ZIndex = 5
Content.Parent = MainFrame

local Tabs = { "主功能", "更新日志", "通用/杂顶", "设置" }
local tabBtns = {}
local Pages = {}
local curPage = nil

local function SelectTab(idx)
    for i, b in ipairs(tabBtns) do
        if i == idx then
            b.TextColor3 = Color3.fromRGB(120, 200, 255)
            b.BackgroundTransparency = 0.82
        else
            b.TextColor3 = Color3.fromRGB(205, 210, 220)
            b.BackgroundTransparency = 1
        end
    end
    TweenService:Create(NavBar, TweenInfo.new(0.22, Enum.EasingStyle.Quad), {
        Position = UDim2.fromOffset(0, (idx - 1) * 34 + 10),
    }):Play()
end

local function MakeTab(name, idx)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -14, 0, 30)
    btn.Position = UDim2.fromOffset(7, (idx - 1) * 34 + 10)
    btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    btn.BackgroundTransparency = 1
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(205, 210, 220)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.AutoButtonColor = false
    btn.ZIndex = 6
    btn.Parent = Nav
    table.insert(tabBtns, btn)

    local page = Instance.new("Frame")
    page.Size = UDim2.fromScale(1, 1)
    page.BackgroundTransparency = 1
    page.Visible = false
    page.ZIndex = 5
    page.Parent = Content
    Pages[idx] = page

    btn.MouseButton1Up:Connect(function()
        if curPage == page then
            return
        end
        if curPage then
            curPage.Visible = false
        end
        page.Visible = true
        curPage = page
        SelectTab(idx)
    end)

    if idx == 1 then
        page.Visible = true
        curPage = page
    end
end

for i, name in ipairs(Tabs) do
    MakeTab(name, i)
end
-- >>>>>>>>>> 第 6 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 7 段开始 <<<<<<<<<<
-- 滚动容器：防越界唯一出口
local function MakeScroll(parent)
    local wrap = Instance.new("Frame")
    wrap.Size = UDim2.fromScale(1, 1)
    wrap.BackgroundTransparency = 1
    wrap.BorderSizePixel = 0
    wrap.ClipsDescendants = true
    wrap.ZIndex = 5
    wrap.Parent = parent

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, -8, 1, -6)
    scroll.Position = UDim2.fromOffset(4, 3)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 4
    scroll.ScrollBarImageColor3 = Theme.Accent
    scroll.ScrollBarImageTransparency = 0.35
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.ElasticBehavior = Enum.ElasticBehavior.Always
    scroll.ScrollingDirection = Enum.ScrollingDirection.Y
    scroll.ZIndex = 6
    scroll.Parent = wrap

    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 6)
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Parent = scroll

    list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        scroll.CanvasSize = UDim2.new(0, 0, 0, list.AbsoluteContentSize.Y + 4)
    end)

    return scroll
end

local Scrollers = {}
for i, page in ipairs(Pages) do
    Scrollers[i] = MakeScroll(page)
end

for _, sc in ipairs(Scrollers) do
    sc.InputEnded:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.Touch
            and input.UserInputType ~= Enum.UserInputType.MouseWheel then
            return
        end
        local maxY = math.max(0, sc.AbsoluteCanvasSize.Y - sc.AbsoluteWindowSize.Y)
        if sc.CanvasPosition.Y > maxY then
            TweenService:Create(sc, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
                CanvasPosition = Vector2.new(0, maxY),
            }):Play()
        end
    end)
end
-- >>>>>>>>>> 第 7 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 8 段开始 <<<<<<<<<<
-- 状态栏 + 缩放手柄
local StatusBar = Instance.new("Frame")
StatusBar.AnchorPoint = Vector2.new(0.5, 1)
StatusBar.Size = UDim2.new(1, -28, 0, STATUS_H)
StatusBar.Position = UDim2.new(0.5, 0, 1, -8)
StatusBar.BackgroundTransparency = 1
StatusBar.ZIndex = 10
StatusBar.Parent = MainFrame

local TimeLbl = Instance.new("TextLabel")
TimeLbl.Size = UDim2.fromOffset(220, STATUS_H)
TimeLbl.Position = UDim2.fromOffset(12, 0)
TimeLbl.BackgroundTransparency = 1
TimeLbl.Text = "时间: --:--:--  |  FPS: --"
TimeLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
TimeLbl.Font = Enum.Font.Code
TimeLbl.TextSize = 11
TimeLbl.TextXAlignment = Enum.TextXAlignment.Left
TimeLbl.ZIndex = 11
TimeLbl.Parent = StatusBar

local CreditLbl = Instance.new("TextLabel")
CreditLbl.AnchorPoint = Vector2.new(1, 0.5)
CreditLbl.Size = UDim2.fromOffset(150, STATUS_H)
CreditLbl.Position = UDim2.new(1, -18, 0.5, 0)
CreditLbl.BackgroundTransparency = 1
CreditLbl.Text = "SONIC by 李佳"
CreditLbl.TextColor3 = Theme.Accent
CreditLbl.Font = Enum.Font.Code
CreditLbl.TextSize = 9
CreditLbl.TextXAlignment = Enum.TextXAlignment.Right
CreditLbl.ZIndex = 11
CreditLbl.Parent = StatusBar

local frames = 0
local lastT = tick()
RunService.RenderStepped:Connect(function()
    frames = frames + 1
    if tick() - lastT >= 1 then
        TimeLbl.Text = "时间: " .. os.date("%H:%M:%S") .. "  |  FPS: " .. frames
        frames = 0
        lastT = tick()
    end
end)

local ResizeGrip = Instance.new("TextButton")
ResizeGrip.AnchorPoint = Vector2.new(1, 1)
ResizeGrip.Size = UDim2.fromOffset(14, 14)
ResizeGrip.Position = UDim2.new(1, -4, 1, -4)
ResizeGrip.BackgroundTransparency = 1
ResizeGrip.Text = "//"
ResizeGrip.TextColor3 = Color3.fromRGB(255, 255, 255)
ResizeGrip.Font = Enum.Font.GothamBold
ResizeGrip.TextSize = 8
ResizeGrip.AutoButtonColor = false
ResizeGrip.ZIndex = 12
ResizeGrip.Parent = MainFrame

local resizing = false
local resizeStart = nil
local sizeStart = nil

ResizeGrip.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        resizing = true
        resizeStart = Vector2.new(input.Position.X, input.Position.Y)
        sizeStart = Vector2.new(MainFrame.Size.X.Offset, MainFrame.Size.Y.Offset)
    end
end)

RunService.RenderStepped:Connect(function()
    if not resizing then
        return
    end
    local cur = UserInputService:GetMouseLocation()
    local w = math.clamp(sizeStart.X + (cur.X - resizeStart.X), 460, 860)
    local h = math.clamp(sizeStart.Y + (cur.Y - resizeStart.Y), 320, 640)
    MainFrame.Size = UDim2.fromOffset(w, h)
    Nav.Size = UDim2.fromOffset(NAV_W, h - NAV_Y - STATUS_H - 14)
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        resizing = false
    end
end)
-- >>>>>>>>>> 第 8 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 9 段开始 <<<<<<<<<<
-- 组件工厂：按钮 / 开关
local UI = {}

local function styleBtn(btn)
    btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    btn.BackgroundTransparency = 0.6
    btn.TextColor3 = Theme.TextMain
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.AutoButtonColor = false
    btn.ClipsDescendants = true
    local bs = Instance.new("UIStroke")
    bs.Color = Color3.fromRGB(255, 255, 255)
    bs.Thickness = 1
    bs.Transparency = 0.72
    bs.Parent = btn
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundTransparency = 0.35 }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundTransparency = 0.6 }):Play()
    end)
    return btn
end

function UI.Button(parent, text, layoutOrder, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 30)
    btn.Text = text
    btn.LayoutOrder = layoutOrder
    btn.Parent = parent
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 8)
    bc.Parent = btn
    styleBtn(btn)
    btn.MouseButton1Up:Connect(function()
        pcall(callback)
    end)
    return btn
end

function UI.Label(parent, text, layoutOrder)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 24)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(215, 225, 240)
    lbl.Font = Enum.Font.Code
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextWrapped = true
    lbl.LayoutOrder = layoutOrder
    lbl.ZIndex = 2
    lbl.Parent = parent
    return lbl
end

function UI.Toggle(parent, text, layoutOrder, default, onChange)
    local state = default and true or false
    Flags[text] = state

    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 30)
    holder.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    holder.BackgroundTransparency = 0.6
    holder.BorderSizePixel = 0
    holder.LayoutOrder = layoutOrder
    holder.ClipsDescendants = true
    holder.Parent = parent
    local hc = Instance.new("UICorner")
    hc.CornerRadius = UDim.new(0, 8)
    hc.Parent = holder

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -50, 1, 0)
    lbl.Position = UDim2.fromOffset(10, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Theme.TextMain
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 2
    lbl.Parent = holder

    local track = Instance.new("Frame")
    track.AnchorPoint = Vector2.new(0, 0.5)
    track.Size = UDim2.fromOffset(30, 15)
    track.Position = UDim2.new(1, -38, 0.5, 0)
    track.BackgroundColor3 = Color3.fromRGB(200, 210, 225)
    track.BorderSizePixel = 0
    track.ZIndex = 2
    track.Parent = holder
    local tc = Instance.new("UICorner")
    tc.CornerRadius = UDim.new(1, 0)
    tc.Parent = track

    local knob = Instance.new("Frame")
    knob.AnchorPoint = Vector2.new(0, 0.5)
    knob.Size = UDim2.fromOffset(11, 11)
    knob.Position = UDim2.fromOffset(2, 7.5)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.ZIndex = 3
    knob.Parent = track
    local kc = Instance.new("UICorner")
    kc.CornerRadius = UDim.new(1, 0)
    kc.Parent = knob

    local function render()
        if state then
            track.BackgroundColor3 = Theme.Accent
            knob.Position = UDim2.fromOffset(17, 7.5)
        else
            track.BackgroundColor3 = Color3.fromRGB(200, 210, 225)
            knob.Position = UDim2.fromOffset(2, 7.5)
        end
    end
    render()

    holder.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            state = not state
            Flags[text] = state
            render()
            pcall(onChange, state)
        end
    end)

    return {
        Set = function(_, v)
            state = v and true or false
            Flags[text] = state
            render()
        end,
        Get = function()
            return state
        end,
    }
end
-- >>>>>>>>>> 第 9 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 10 段开始 <<<<<<<<<<
-- 组件工厂：滑块 / 折叠组
function UI.Slider(parent, text, layoutOrder, minV, maxV, default, onChange)
    local value = default or minV
    Flags[text] = value

    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 38)
    holder.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    holder.BackgroundTransparency = 0.6
    holder.BorderSizePixel = 0
    holder.LayoutOrder = layoutOrder
    holder.ClipsDescendants = true
    holder.Parent = parent
    local hc = Instance.new("UICorner")
    hc.CornerRadius = UDim.new(0, 8)
    hc.Parent = holder

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -66, 0, 16)
    lbl.Position = UDim2.fromOffset(10, 4)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Theme.TextMain
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 2
    lbl.Parent = holder

    local valLbl = Instance.new("TextLabel")
    valLbl.AnchorPoint = Vector2.new(1, 0)
    valLbl.Size = UDim2.fromOffset(52, 16)
    valLbl.Position = UDim2.new(1, -8, 0, 4)
    valLbl.BackgroundTransparency = 1
    valLbl.Text = tostring(math.floor(value))
    valLbl.TextColor3 = Theme.Accent
    valLbl.Font = Enum.Font.Code
    valLbl.TextSize = 10
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.ZIndex = 2
    valLbl.Parent = holder

    local trackBg = Instance.new("Frame")
    trackBg.AnchorPoint = Vector2.new(0.5, 1)
    trackBg.Size = UDim2.new(1, -20, 0, 4)
    trackBg.Position = UDim2.new(0.5, 0, 1, -7)
    trackBg.BackgroundColor3 = Color3.fromRGB(210, 220, 235)
    trackBg.BorderSizePixel = 0
    trackBg.ZIndex = 2
    trackBg.Parent = holder
    local tbc = Instance.new("UICorner")
    tbc.CornerRadius = UDim.new(1, 0)
    tbc.Parent = trackBg

    local fill = Instance.new("Frame")
    fill.Size = UDim2.fromScale(0, 1)
    fill.BackgroundColor3 = Theme.Accent
    fill.BorderSizePixel = 0
    fill.ZIndex = 3
    fill.Parent = trackBg
    local fc = Instance.new("UICorner")
    fc.CornerRadius = UDim.new(1, 0)
    fc.Parent = fill

    local dragging = false

    local function apply(x)
        local w = trackBg.AbsoluteSize.X
        local ratio = 0
        if w > 0 then
            ratio = math.clamp((x - trackBg.AbsolutePosition.X) / w, 0, 1)
        end
        value = minV + (maxV - minV) * ratio
        fill.Size = UDim2.fromScale(ratio, 1)
        valLbl.Text = tostring(math.floor(value))
        Flags[text] = value
        pcall(onChange, value)
    end

    trackBg.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            apply(input.Position.X)
        end
    end)

    trackBg.InputChanged:Connect(function(input)
        if dragging then
            apply(input.Position.X)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    task.delay(0.05, function()
        pcall(function()
            local span = maxV - minV
            if span <= 0 then
                span = 1
            end
            apply(trackBg.AbsolutePosition.X + (value - minV) / span * trackBg.AbsoluteSize.X)
        end)
    end)

    return {
        Get = function()
            return value
        end,
    }
end

function UI.Collapse(parent, title, layoutOrder)
    local open = false

    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 28)
    holder.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    holder.BackgroundTransparency = 0.5
    holder.BorderSizePixel = 0
    holder.LayoutOrder = layoutOrder
    holder.ClipsDescendants = true
    holder.Parent = parent
    local hc = Instance.new("UICorner")
    hc.CornerRadius = UDim.new(0, 8)
    hc.Parent = holder

    local head = Instance.new("TextButton")
    head.Size = UDim2.new(1, 0, 0, 28)
    head.BackgroundTransparency = 1
    head.Text = "  +  " .. title
    head.TextColor3 = Theme.TextMain
    head.Font = Enum.Font.GothamBold
    head.TextSize = 11
    head.TextXAlignment = Enum.TextXAlignment.Left
    head.AutoButtonColor = false
    head.ZIndex = 2
    head.Parent = holder

    local body = Instance.new("Frame")
    body.Size = UDim2.new(1, -12, 0, 0)
    body.Position = UDim2.fromOffset(6, 30)
    body.BackgroundTransparency = 1
    body.ClipsDescendants = true
    body.ZIndex = 2
    body.Parent = holder

    local bodyList = Instance.new("UIListLayout")
    bodyList.Padding = UDim.new(0, 6)
    bodyList.SortOrder = Enum.SortOrder.LayoutOrder
    bodyList.Parent = body

    head.MouseButton1Up:Connect(function()
        open = not open
        head.Text = (open and "  -  " or "  +  ") .. title
        local target = 28
        if open then
            target = 30 + bodyList.AbsoluteContentSize.Y
        end
        TweenService:Create(holder, TweenInfo.new(0.22, Enum.EasingStyle.Quad), {
            Size = UDim2.new(1, 0, 0, target),
        }):Play()
    end)

    return body
end
-- >>>>>>>>>> 第 10 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 11 段开始 <<<<<<<<<<
-- 悬浮球：纯正方形 + 一条蓝线
local FloatGui = Instance.new("ScreenGui")
FloatGui.Name = "SonicFloat"
FloatGui.ResetOnSpawn = false
FloatGui.IgnoreGuiInset = true
FloatGui.Parent = CoreGui

local FloatBtn = Instance.new("TextButton")
FloatBtn.Size = UDim2.fromOffset(0, 0)
FloatBtn.Position = UDim2.new(1, -84, 0.5, 0)
FloatBtn.BackgroundTransparency = 1
FloatBtn.Text = ""
FloatBtn.AutoButtonColor = false
FloatBtn.Visible = false
FloatBtn.ClipsDescendants = false
FloatBtn.Parent = FloatGui

local FloatCorner = Instance.new("UICorner")
FloatCorner.CornerRadius = UDim.new(0, 10)
FloatCorner.Parent = FloatBtn

local FlatImg = Instance.new("ImageLabel")
FlatImg.Size = UDim2.fromScale(1, 1)
FlatImg.BackgroundTransparency = 1
FlatImg.ScaleType = Enum.ScaleType.Crop
FlatImg.ZIndex = 1
FlatImg.Parent = FloatBtn
local FlatC = Instance.new("UICorner")
FlatC.CornerRadius = UDim.new(0, 10)
FlatC.Parent = FlatImg
L(FlatImg, IMG_FLOAT, "sonic_float_new")

local BlueLine = Instance.new("UIStroke")
BlueLine.Color = Color3.fromRGB(90, 165, 255)
BlueLine.Thickness = 2
BlueLine.Transparency = 0.05
BlueLine.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
BlueLine.Parent = FloatBtn
-- >>>>>>>>>> 第 11 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 12 段开始 <<<<<<<<<<
-- 最小化 / 还原 / 关闭
local animLock = false

local function MinimizeToBall()
    if animLock then
        return
    end
    animLock = true
    TweenService:Create(WinScale, TweenInfo.new(0.2, Enum.EasingStyle.Quad), { Scale = 0 }):Play()
    TweenService:Create(MainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
        Position = UDim2.fromOffset(
            FloatBtn.AbsolutePosition.X + FloatBtn.AbsoluteSize.X / 2,
            FloatBtn.AbsolutePosition.Y + FloatBtn.AbsoluteSize.Y / 2
        ),
    }):Play()
    task.wait(0.2)
    MainFrame.Visible = false
    MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
    FloatBtn.Visible = true
    FloatBtn.Size = UDim2.fromOffset(0, 0)
    TweenService:Create(FloatBtn, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.fromOffset(46, 46),
    }):Play()
    task.wait(0.3)
    animLock = false
end

local function RestoreFromBall()
    if animLock then
        return
    end
    animLock = true
    MainFrame.Position = UDim2.fromOffset(
        FloatBtn.AbsolutePosition.X + FloatBtn.AbsoluteSize.X / 2,
        FloatBtn.AbsolutePosition.Y + FloatBtn.AbsoluteSize.Y / 2
    )
    FloatBtn.Visible = false
    MainFrame.Visible = true
    WinScale.Scale = 0
    TweenService:Create(MainFrame, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, 0, 0.5, 0),
    }):Play()
    TweenService:Create(WinScale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Scale = 1,
    }):Play()
    task.wait(0.28)
    animLock = false
end

MinBtn.MouseButton1Up:Connect(function()
    MinimizeToBall()
end)

CloseBtn.MouseButton1Up:Connect(function()
    MainGui:Destroy()
    FloatGui:Destroy()
end)
-- >>>>>>>>>> 第 12 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 13 段开始 <<<<<<<<<<
-- 主面板拖拽：RenderStepped 直驱
local dragging = false
local dragStartVec = nil
local startPosVec = nil
local pendingVec = nil
local mActive = false

TopBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        mActive = true
        dragging = false
        pendingVec = nil
        dragStartVec = Vector2.new(input.Position.X, input.Position.Y)
        startPosVec = Vector2.new(MainFrame.Position.X.Offset, MainFrame.Position.Y.Offset)
    end
end)

TopBar.InputChanged:Connect(function(input)
    if mActive and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        pendingVec = Vector2.new(input.Position.X, input.Position.Y)
    end
end)

RunService.RenderStepped:Connect(function()
    if not mActive or not dragStartVec then
        return
    end
    local cur = pendingVec or UserInputService:GetMouseLocation()
    local dx = cur.X - dragStartVec.X
    local dy = cur.Y - dragStartVec.Y
    if not dragging then
        if math.abs(dx) > 3 or math.abs(dy) > 3 then
            dragging = true
        else
            return
        end
    end
    MainFrame.Position = UDim2.new(0, startPosVec.X + dx, 0, startPosVec.Y + dy)
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        mActive = false
        dragStartVec = nil
        pendingVec = nil
    end
end)

-- 悬浮球拖拽 / 点击分流
local fDownVec = nil
local fStartA, fStartB, fStartC, fStartD = 0, 0, 0, 0
local fPending = nil
local fMoved = false
local fActive = false
local fDownTime = 0

FloatBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        fActive = true
        fMoved = false
        fPending = nil
        fDownTime = tick()
        fDownVec = Vector2.new(input.Position.X, input.Position.Y)
        fStartA = FloatBtn.Position.X.Scale
        fStartB = FloatBtn.Position.X.Offset
        fStartC = FloatBtn.Position.Y.Scale
        fStartD = FloatBtn.Position.Y.Offset
    end
end)

FloatBtn.InputChanged:Connect(function(input)
    if fActive and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        fPending = Vector2.new(input.Position.X, input.Position.Y)
    end
end)

RunService.RenderStepped:Connect(function()
    if not fActive or not fDownVec then
        return
    end
    local cur = fPending or UserInputService:GetMouseLocation()
    local dx = cur.X - fDownVec.X
    local dy = cur.Y - fDownVec.Y
    if not fMoved then
        if math.abs(dx) > 6 or math.abs(dy) > 6 then
            fMoved = true
        else
            return
        end
    end
    FloatBtn.Position = UDim2.new(fStartA, fStartB + dx, fStartC, fStartD + dy)
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType ~= Enum.UserInputType.MouseButton1
        and input.UserInputType ~= Enum.UserInputType.Touch then
        return
    end
    if not fActive then
        return
    end
    fActive = false
    local held = tick() - fDownTime
    if (not fMoved) and held < 0.6 then
        RestoreFromBall()
    end
    fDownVec = nil
    fPending = nil
end)
-- >>>>>>>>>> 第 13 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 14 段开始 <<<<<<<<<<
-- 通用提示 + 确认弹窗
local ToastGui = Instance.new("ScreenGui")
ToastGui.Name = "SonicToast"
ToastGui.IgnoreGuiInset = true
ToastGui.ResetOnSpawn = false
ToastGui.DisplayOrder = 9000
ToastGui.Parent = CoreGui

local ToastHolder = Instance.new("Frame")
ToastHolder.AnchorPoint = Vector2.new(0.5, 0)
ToastHolder.Position = UDim2.new(0.5, 0, 0, 78)
ToastHolder.Size = UDim2.fromOffset(300, 34)
ToastHolder.BackgroundTransparency = 1
ToastHolder.Parent = ToastGui

local toastList = Instance.new("UIListLayout")
toastList.HorizontalAlignment = Enum.HorizontalAlignment.Center
toastList.Padding = UDim.new(0, 6)
toastList.SortOrder = Enum.SortOrder.LayoutOrder
toastList.Parent = ToastHolder

local function Toast(text, dur)
    local t = Instance.new("Frame")
    t.Size = UDim2.fromOffset(290, 30)
    t.BackgroundColor3 = Color3.fromRGB(24, 30, 45)
    t.BackgroundTransparency = 1
    t.BorderSizePixel = 0
    t.ClipsDescendants = true
    t.Parent = ToastHolder
    local tc = Instance.new("UICorner")
    tc.CornerRadius = UDim.new(0, 8)
    tc.Parent = t
    local ts = Instance.new("UIStroke")
    ts.Color = Theme.Accent
    ts.Thickness = 1
    ts.Transparency = 1
    ts.Parent = t

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -16, 1, 0)
    lbl.Position = UDim2.fromOffset(12, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(235, 242, 255)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = t

    TweenService:Create(t, TweenInfo.new(0.2), { BackgroundTransparency = 0.15 }):Play()
    TweenService:Create(lbl, TweenInfo.new(0.2), { TextTransparency = 0 }):Play()
    TweenService:Create(ts, TweenInfo.new(0.2), { Transparency = 0.3 }):Play()

    task.delay(dur or 2.5, function()
        pcall(function()
            TweenService:Create(t, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
            TweenService:Create(lbl, TweenInfo.new(0.25), { TextTransparency = 1 }):Play()
            task.wait(0.25)
            t:Destroy()
        end)
    end)
end

local ModalGui = Instance.new("ScreenGui")
ModalGui.Name = "SonicModal"
ModalGui.IgnoreGuiInset = true
ModalGui.ResetOnSpawn = false
ModalGui.DisplayOrder = 9500
ModalGui.Enabled = false
ModalGui.Parent = CoreGui

local Mask = Instance.new("Frame")
Mask.Size = UDim2.fromScale(1, 1)
Mask.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
Mask.BackgroundTransparency = 0.5
Mask.BorderSizePixel = 0
Mask.Parent = ModalGui

local Dialog = Instance.new("Frame")
Dialog.AnchorPoint = Vector2.new(0.5, 0.5)
Dialog.Position = UDim2.new(0.5, 0, 0.5, 0)
Dialog.Size = UDim2.fromOffset(270, 132)
Dialog.BackgroundColor3 = Color3.fromRGB(24, 30, 45)
Dialog.BackgroundTransparency = 0.1
Dialog.BorderSizePixel = 0
Dialog.ClipsDescendants = true
Dialog.Parent = Mask
local DC = Instance.new("UICorner")
DC.CornerRadius = UDim.new(0, 14)
DC.Parent = Dialog
local DS = Instance.new("UIStroke")
DS.Color = Theme.Accent
DS.Thickness = 1.5
DS.Transparency = 0.25
DS.Parent = Dialog

local DYes = Instance.new("TextButton")
DYes.Size = UDim2.fromOffset(104, 26)
DYes.Position = UDim2.fromOffset(18, 90)
DYes.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
DYes.BackgroundTransparency = 0.7
DYes.Text = "确认"
DYes.TextColor3 = Theme.TextMain
DYes.Font = Enum.Font.GothamBold
DYes.TextSize = 10
DYes.AutoButtonColor = false
DYes.Parent = Dialog
local DYC = Instance.new("UICorner")
DYC.CornerRadius = UDim.new(0, 8)
DYC.Parent = DYes

local DNo = Instance.new("TextButton")
DNo.Size = UDim2.fromOffset(104, 26)
DNo.Position = UDim2.fromOffset(146, 90)
DNo.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
DNo.BackgroundTransparency = 0.7
DNo.Text = "取消"
DNo.TextColor3 = Theme.TextMain
DNo.Font = Enum.Font.GothamBold
DNo.TextSize = 10
DNo.AutoButtonColor = false
DNo.Parent = Dialog
local DNC = Instance.new("UICorner")
DNC.CornerRadius = UDim.new(0, 8)
DNC.Parent = DNo

local function Confirm(title, text, onYes)
    ModalGui.Enabled = true
    DYes.MouseButton1Up:Connect(function()
        ModalGui.Enabled = false
        pcall(onYes)
    end)
    DNo.MouseButton1Up:Connect(function()
        ModalGui.Enabled = false
    end)
end
-- >>>>>>>>>> 第 14 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 15 段开始 <<<<<<<<<<
-- 【功能核心】ESP / 光环 / 宝箱 / 子弹追踪 / 杂项
local Funcs = {}

-- 远端安全解析：名字不存在返回 nil，不报错
local function Remote(path, name)
    local ok, obj = pcall(function()
        local cur = ReplicatedStorage
        for _, seg in ipairs(path) do
            cur = cur:WaitForChild(seg, 3)
            if not cur then
                return nil
            end
        end
        return cur:FindFirstChild(name, 3)
    end)
    if ok then
        return obj
    end
    return nil
end

local function GetCharModel()
    local ok, folder = pcall(function()
        return workspace:WaitForChild("Character", 3)
    end)
    if ok and folder then
        return folder
    end
    return workspace
end

local function IsTeammate(plr)
    if not plr or plr == LocalPlayer then
        return false
    end
    if Flags.ESPTeamCheck or Flags["队伍检测"] then
        if plr.Team and LocalPlayer.Team and plr.Team == LocalPlayer.Team and not plr.Neutral then
            return true
        end
    end
    return false
end

-- ===== ESP：Drawing 手绘 =====
local ESPDrawings = {}
local NPCDrawings = {}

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
    if ESPDrawings[plr] then
        return
    end
    local skeleton = {}
    for i = 1, 15 do
        local line = Drawing.new("Line")
        line.Visible = false
        line.Color = Color3.fromRGB(0, 255, 255)
        line.Thickness = 2
        skeleton[i] = line
    end
    ESPDrawings[plr] = {
        box = NewBox(Color3.fromRGB(255, 255, 255)),
        skeleton = skeleton,
        healthBar = NewBox(Color3.fromRGB(0, 255, 0)),
        healthBg = NewBox(Color3.new(0, 0, 0)),
        healthText = NewText(Color3.fromRGB(255, 255, 255), 14),
        distText = NewText(Color3.fromRGB(255, 255, 0), 14),
        nameText = NewText(Color3.fromRGB(120, 200, 255), 13),
    }
end

local function RemoveESP(plr)
    local d = ESPDrawings[plr]
    if not d then
        return
    end
    for _, v in pairs(d) do
        if typeof(v) == "Instance" or type(v.Remove) == "function" then
            pcall(function() v:Remove() end)
        end
    end
    ESPDrawings[plr] = nil
end

Funcs.ClearESP = function()
    for plr, _ in pairs(ESPDrawings) do
        RemoveESP(plr)
    end
    for _, d in pairs(NPCDrawings) do
        for _, v in pairs(d) do
            pcall(function() v:Remove() end)
        end
    end
    NPCDrawings = {}
end
-- >>>>>>>>>> 第 15 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 16 段开始 <<<<<<<<<<
-- ESP 主循环（每帧，带过滤与限距）
local function WorldToScreen(point)
    if not Camera then
        return Vector2.new(0, 0), false, 0
    end
    local vec, onScreen = Camera:WorldToViewportPoint(point)
    return Vector2.new(vec.X, vec.Y), onScreen, vec.Z
end

local function DrawOne(data, char, myRoot)
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
    local head = char:FindFirstChild("Head")
    if not hum or not root or hum.Health <= 0 then
        return
    end

    local maxD = Flags.ESPMaxDistance
    if type(maxD) ~= "number" or maxD <= 0 then
        maxD = 1000
    end
    local dist = (root.Position - myRoot.Position).Magnitude
    if dist > maxD then
        return
    end

    local top, onScreen = WorldToScreen(head.Position + Vector3.new(0, 0.4, 0))
    local bot, _ = WorldToScreen(root.Position)
    if not onScreen then
        return
    end

    local h = math.max(math.abs(top.Y - bot.Y), 8)
    local w = h * 0.55

    if Flags.ESPBox then
        data.box.Visible = true
        data.box.Position = Vector2.new(top.X - w / 2, top.Y)
        data.box.Size = Vector2.new(w, h)
    else
        data.box.Visible = false
    end

    if Flags.ESPHealth then
        local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
        data.healthBg.Visible = true
        data.healthBg.Position = Vector2.new(top.X - w / 2 - 6, top.Y)
        data.healthBg.Size = Vector2.new(3, h)
        data.healthBar.Visible = true
        data.healthBar.Position = Vector2.new(top.X - w / 2 - 6, top.Y + h * (1 - pct))
        data.healthBar.Size = Vector2.new(3, h * pct)
        data.healthBar.Color = Color3.fromRGB(
            math.floor(255 * (1 - pct)),
            math.floor(255 * pct),
            0
        )
        data.healthText.Visible = true
        data.healthText.Position = Vector2.new(top.X + w / 2 + 4, top.Y)
        data.healthText.Text = tostring(math.floor(hum.Health))
    else
        data.healthBg.Visible = false
        data.healthBar.Visible = false
        data.healthText.Visible = false
    end

    if Flags.ESPDistance then
        data.distText.Visible = true
        data.distText.Position = Vector2.new(top.X - 30, bot.Y + 2)
        data.distText.Text = tostring(math.floor(dist)) .. "m"
    else
        data.distText.Visible = false
    end
end

RunService.RenderStepped:Connect(function()
    Camera = workspace.CurrentCamera or Camera
    if not Flags.ESP then
        Funcs.ClearESP()
        return
    end

    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then
        return
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            if IsTeammate(plr) then
                RemoveESP(plr)
            else
                EnsureESP(plr)
                DrawOne(ESPDrawings[plr], plr.Character, myRoot)
            end
        end
    end

    if Flags.ESPNPC == false then
        for _, d in pairs(NPCDrawings) do
            for _, v in pairs(d) do
                pcall(function() v:Remove() end)
            end
        end
        NPCDrawings = {}
        return
    end
end)
-- >>>>>>>>>> 第 16 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 17 段开始 <<<<<<<<<<
-- 杀戮光环 / 宝箱 / 防挂机 / 解锁FPS
local attackConn = nil
local chestConn = nil
local afkConn = nil

local ATTACK_PLACE = 124143542106350

Funcs.Attack = function(enabled)
    if attackConn then
        attackConn:Disconnect()
        attackConn = nil
    end
    if not enabled then
        return
    end
    if game.PlaceId ~= ATTACK_PLACE then
        Toast("杀戮光环仅在该地图生效")
        return
    end
    local ns = ReplicatedStorage:FindFirstChild("WeaponsSystem")
        and ReplicatedStorage.WeaponsSystem:FindFirstChild("Network")
    if not ns then
        Toast("未找到 WeaponsSystem.Network")
        return
    end
    local WeaponFired = ns:FindFirstChild("WeaponFired")
    local WeaponHit = ns:FindFirstChild("WeaponHit")
    local charFolder = workspace:FindFirstChild("Character") or workspace

    attackConn = RunService.Heartbeat:Connect(function()
        if not Flags.Attack then
            if attackConn then
                attackConn:Disconnect()
                attackConn = nil
            end
            return
        end
        task.wait(0.3)
        local myChar = LocalPlayer.Character
        if not myChar then
            return
        end
        local weapon = myChar:FindFirstChildOfClass("Tool")
        if not weapon then
            return
        end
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
                        elseif not isMelee and WeaponHit then
                            pcall(function()
                                WeaponHit:FireServer(weapon, {
                                    p = head.Position,
                                    pid = 1,
                                    part = head,
                                    d = 1,
                                    maxDist = math.huge,
                                    h = hum,
                                    m = Enum.Material.Snow,
                                    n = Vector3.new(1, 0, 0),
                                    t = tick() % 1,
                                    sid = math.random(1, 10),
                                })
                            end)
                        end
                    end
                end
            end
        end
    end)
end

Funcs.Chest = function(enabled)
    if chestConn then
        chestConn:Disconnect()
        chestConn = nil
    end
    if not enabled then
        return
    end
    if game.PlaceId ~= ATTACK_PLACE then
        Toast("宝箱功能仅在该地图生效")
        return
    end
    local purchaseRemote = Remote({ "Remotes" }, "PurchaseChestKeyFunction")
    local openRemote = Remote({ "Remotes" }, "OpenChestFunction")
    if not purchaseRemote or not openRemote then
        Toast("未找到宝箱远端")
        return
    end
    local lastTime = 0
    chestConn = RunService.Heartbeat:Connect(function()
        if not Flags.Chest then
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

Funcs.AntiAfk = function(enabled)
    if afkConn then
        afkConn:Disconnect()
        afkConn = nil
    end
    if not enabled then
        return
    end
    afkConn = LocalPlayer.Idled:Connect(function()
        if not Flags.AntiAfk then
            return
        end
        pcall(function()
            VirtualUser:Button2Down(Vector2.new(0, 0), Camera.CFrame)
            task.wait(1)
            VirtualUser:Button2Up(Vector2.new(0, 0), Camera.CFrame)
        end)
    end)
end

Funcs.UnlockFps = function()
    if setfpscap then
        pcall(function() setfpscap(240) end)
        Toast("FPS 已解锁至 240")
    else
        Toast("当前执行器不支持 setfpscap")
    end
end
-- >>>>>>>>>> 第 17 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 18 段开始 <<<<<<<<<<
-- 子弹追踪：Raycast 命中改写（hookmetamethod）
local BulletHook = { enable = false, npc = false, teamcheck = false, friendcheck = false }
local oldNamecall
local hookOk, hookErr = pcall(function()
    oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
        local method = getnamecallmethod()
        if (BulletHook.enable or BulletHook.npc) and method == "Raycast"
            and not checkcaller() then
            local args = { ... }
            local origin = args[1] or (Camera and Camera.CFrame.Position) or Vector3.new(0, 0, 0)
            local myChar = LocalPlayer.Character
            local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
            if myRoot then
                local targetHead = nil
                local best = math.huge
                local pool = BulletHook.npc and GetCharModel():GetChildren() or Players:GetPlayers()
                for _, ent in ipairs(pool) do
                    local char = ent:IsA("Player") and ent.Character or ent
                    if char and char ~= myChar then
                        local owner = ent:IsA("Player") and ent or Players:GetPlayerFromCharacter(char)
                        local skip = false
                        if BulletHook.teamcheck and owner and owner.Team == LocalPlayer.Team
                            and not owner.Neutral then
                            skip = true
                        end
                        if BulletHook.friendcheck and owner
                            and LocalPlayer:IsFriendsWith(owner.UserId) then
                            skip = true
                        end
                        local hum = char:FindFirstChildOfClass("Humanoid")
                        local root = char:FindFirstChild("HumanoidRootPart")
                        local head = char:FindFirstChild("Head")
                        local ff = char:FindFirstChild("ForceField")
                        if not skip and hum and root and head and not ff and hum.Health > 0 then
                            local d = (root.Position - myRoot.Position).Magnitude
                            if d < best then
                                best = d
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
if not hookOk then
    warn("[S O N I C] 子弹追踪不可用: " .. tostring(hookErr))
end
-- >>>>>>>>>> 第 18 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 19 段开始 <<<<<<<<<<
-- ===== 填充「主功能」页（原作者 Tab 名保留）=====
local P1 = Scrollers[1]

local g1 = UI.Collapse(P1, "反击功能", 1)
UI.Toggle(g1, "杀戮光环", 1, false, function(v)
    Flags.Attack = v
    Funcs.Attack(v)
end)
UI.Toggle(g1, "子弹追踪(玩家)", 2, false, function(v)
    BulletHook.enable = v
    if v then
        Toast("子弹追踪已开启")
    end
end)
UI.Toggle(g1, "子弹追踪(NPC)", 3, false, function(v)
    BulletHook.npc = v
end)
UI.Toggle(g1, "队伍检测", 4, false, function(v)
    BulletHook.teamcheck = v
    Flags.ESPTeamCheck = v
end)
UI.Toggle(g1, "好友检测", 5, false, function(v)
    BulletHook.friendcheck = v
end)

local g2 = UI.Collapse(P1, "经济 / 宝箱", 2)
UI.Toggle(g2, "无限金币/自动添加宝箱", 1, false, function(v)
    Flags.Chest = v
    Funcs.Chest(v)
end)
UI.Label(g2, "原作者说明: 金币显示为0但可一直花", 2)
UI.Label(g2, "退出后宝箱会消失, 仅狙击/喷子宝箱", 3)
UI.Button(g2, "手动购买一次宝箱钥匙", 4, function()
    local fn = Remote({ "Remotes" }, "PurchaseChestKeyFunction")
    if fn then
        pcall(function() fn:InvokeServer(1, 25000) end)
        Toast("已发送购买请求")
    else
        Toast("未找到 PurchaseChestKeyFunction")
    end
end)
UI.Button(g2, "手动开一次宝箱", 5, function()
    local fn = Remote({ "Remotes" }, "OpenChestFunction")
    if fn then
        pcall(function() fn:InvokeServer(1, false) end)
        Toast("已发送开箱请求")
    else
        Toast("未找到 OpenChestFunction")
    end
end)
-- >>>>>>>>>> 第 19 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 20 段开始 <<<<<<<<<<
-- ===== 填充「更新日志」页（原 Tab: 更新日志/使用前提）=====
local P2 = Scrollers[2]

local c1 = UI.Collapse(P2, "使用说明", 1)
UI.Label(c1, "杀戮光环只能攻击视野里的部分人", 1)
UI.Label(c1, "自动增加宝箱在退出后宝箱会消失", 2)
UI.Label(c1, "无限金币指的是金币显示是0但是可以一直花", 3)
UI.Label(c1, "增加宝箱只能增加狙击宝箱和喷子宝箱", 4)
UI.Label(c1, "喷子宝箱需要自己购买", 5)

local c2 = UI.Collapse(P2, "版本记录", 2)
UI.Label(c2, "1.0 新增加无限手雷(并入无限金币)", 1)
UI.Label(c2, "S O N I C 整合: NFXa(ESP库) + RCC Hub-反击", 2)
UI.Label(c2, "Author: 李佳 (yuh5710t)", 3)

local c3 = UI.Collapse(P2, "游戏信息", 3)
UI.Label(c3, "PlaceId: " .. tostring(game.PlaceId), 1)
UI.Label(c3, "JobId: " .. tostring(game.JobId), 2)
UI.Button(c3, "复制服务器ID", 3, function()
    if setclipboard then
        pcall(function() setclipboard(game.JobId) end)
        Toast("JobId 已复制")
    else
        Toast("执行器不支持剪贴板")
    end
end)
UI.Button(c3, "复制PlaceId", 4, function()
    if setclipboard then
        pcall(function() setclipboard(tostring(game.PlaceId)) end)
        Toast("PlaceId 已复制")
    else
        Toast("不支持")
    end
end)
UI.Button(c3, "重新服务器", 5, function()
    Confirm("S O N I C", "确定要重新加入服务器吗？", function()
        pcall(function()
            TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
        end)
    end)
end)
-- >>>>>>>>>> 第 20 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 21 段开始 <<<<<<<<<<
-- ===== 填充「通用/杂顶」页（ESP 全功能）=====
local P3 = Scrollers[3]

local e1 = UI.Collapse(P3, "玩家 ESP", 1)
UI.Toggle(e1, "ESP", 1, false, function(v)
    Flags.ESP = v
    if not v then
        Funcs.ClearESP()
    end
end)
UI.Toggle(e1, "方框 ESPBox", 2, false, function(v) Flags.ESPBox = v end)
UI.Toggle(e1, "骨骼 Skeleton", 3, false, function(v) Flags.ESPSkeleton = v end)
UI.Toggle(e1, "血条 ESPHealth", 4, false, function(v) Flags.ESPHealth = v end)
UI.Toggle(e1, "距离 ESPDistance", 5, false, function(v) Flags.ESPDistance = v end)
UI.Toggle(e1, "名字标签", 6, false, function(v) Flags.ESPName = v end)
UI.Toggle(e1, "队伍检测", 7, false, function(v) Flags.ESPTeamCheck = v end)
UI.Slider(e1, "最大距离", 8, 100, 3000, 1000, function(v) Flags.ESPMaxDistance = v end)

local e2 = UI.Collapse(P3, "NPC ESP", 2)
UI.Toggle(e2, "ESPNPC", 1, false, function(v) Flags.ESPNPC = v end)
UI.Label(e2, "扫描 workspace 内带 Humanoid 的模型", 2)

local e3 = UI.Collapse(P3, "Highlight 穿透(库二)", 3)
UI.Toggle(e3, "高亮描边", 1, false, function(v)
    Flags.Highlight = v
    if not v then
        for _, o in ipairs(workspace:GetDescendants()) do
            if o:IsA("Highlight") and o.Name == "SonicHL" then
                pcall(function() o:Destroy() end)
            end
        end
    end
end)
UI.Label(e3, "来源: NFXa 的 ESPLibrary(Highlight)", 2)

local e4 = UI.Collapse(P3, "通用", 4)
UI.Toggle(e4, "防挂机 Anti-AFK", 1, false, function(v) Funcs.AntiAfk(v) end)
UI.Button(e4, "重置角色", 2, function()
    local c = LocalPlayer.Character
    if c then
        pcall(function() c:BreakJoints() end)
    end
end)
UI.Button(e4, "解锁FPS", 3, function() Funcs.UnlockFps() end)

local e5 = UI.Collapse(P3, "人物", 5)
UI.Slider(e5, "走路速度", 1, 16, 200, 16, function(v)
    local hum = LocalPlayer.Character
        and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        pcall(function() hum.WalkSpeed = v end)
    end
end)
UI.Slider(e5, "跳跃力量", 2, 50, 200, 50, function(v)
    local hum = LocalPlayer.Character
        and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        pcall(function() hum.JumpPower = v end)
    end
end)
UI.Button(e5, "应用速度/跳跃", 3, function()
    local hum = LocalPlayer.Character
        and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        pcall(function()
            hum.WalkSpeed = Flags["走路速度"] or 16
            hum.JumpPower = Flags["跳跃力量"] or 50
        end)
        Toast("已应用")
    end
end)
-- >>>>>>>>>> 第 21 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 22 段开始 <<<<<<<<<<
-- ===== 填充「设置」页 + 收尾 =====
local P4 = Scrollers[4]

local s1 = UI.Collapse(P4, "菜单", 1)
UI.Button(s1, "卸载脚本", 1, function()
    MainGui:Destroy()
    FloatGui:Destroy()
    ToastGui:Destroy()
    ModalGui:Destroy()
    Funcs.ClearESP()
    if attackConn then attackConn:Disconnect() end
    if chestConn then chestConn:Disconnect() end
    if afkConn then afkConn:Disconnect() end
end)
UI.Label(s1, "菜单快捷键: RightShift", 2)
UI.Toggle(s1, "界面动画", 3, true, function() end)
UI.Toggle(s1, "显示署名", 4, true, function(v)
    AuthorTag.Visible = v
    CreditLbl.Visible = v
end)

local s2 = UI.Collapse(P4, "环境", 2)
UI.Toggle(s2, "环境全亮", 1, false, function(v)
    pcall(function()
        Lighting.Brightness = v and 2 or 1
        Lighting.ClockTime = v and 14 or 12
        Lighting.FogEnd = v and 100000 or 1000
        Lighting.GlobalShadows = not v
    end)
end)
UI.Toggle(s2, "去掉景深/模糊", 2, false, function(v)
    for _, o in ipairs(Lighting:GetChildren()) do
        if o:IsA("DepthOfFieldEffect") or o:IsA("BlurEffect") then
            pcall(function() o.Enabled = not v end)
        end
    end
end)
UI.Slider(s2, "背景透明度", 3, 10, 95, 45, function(v)
    BgOverlay.BackgroundTransparency = v / 100
end)
UI.Button(s2, "重置窗口位置", 4, function()
    MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
    WinScale.Scale = 1
    Toast("窗口已复位")
end)
UI.Button(s2, "恢复默认尺寸", 5, function()
    MainFrame.Size = UDim2.fromOffset(WIN_W, WIN_H)
    Nav.Size = UDim2.fromOffset(NAV_W, 256)
    Toast("尺寸已复位")
end)

local s3 = UI.Collapse(P4, "主题配色", 3)
for i, t in ipairs(Themes) do
    UI.Button(s3, t.Name, i, function()
        CurTheme = i
        Theme.Accent = t.C1
        Theme.Accent2 = t.C2
        StrokeGrad.Color = ColorSequence.new(t.C1, t.C2)
        NavBar.BackgroundColor3 = t.C1
        BlueLine.Color = t.C1
        Toast("主题: " .. t.Name)
    end)
end

local s4 = UI.Collapse(P4, "关于", 4)
UI.Label(s4, "S O N I C | 纯原生手搓 UI", 1)
UI.Label(s4, "Author: 李佳 (yuh5710t)", 2)
UI.Label(s4, "整合: NFXa + RCC Hub-反击", 3)

-- 快捷键
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then
        return
    end
    if input.KeyCode == Enum.KeyCode.RightShift then
        MainGui.Enabled = not MainGui.Enabled
    end
end)

SelectTab(1)
task.wait(0.1)
Toast("S O N I C 已就绪 | by 李佳 (yuh5710t)", 3)
-- >>>>>>>>>> 第 22 段结束 <<<<<<<<<<
