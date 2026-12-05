-- >>>>>>>>>> 第 1 段开始 <<<<<<<<<<
-- 【S O N I C】UI 框架 血腥龙启动版
-- Author: 李佳 (yuh5710t)
-- 纯原生 Instance.new 手搓，无任何第三方 UI 库
-- 功能名严格沿用原脚本，不改名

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
    Card = Color3.fromRGB(255, 255, 255),
    Blood = Color3.fromRGB(200, 30, 45),
}

local Themes = {
    { Name = "极光", C1 = Color3.fromRGB(100, 160, 255), C2 = Color3.fromRGB(180, 110, 255) },
    { Name = "烈火", C1 = Color3.fromRGB(255, 90, 80), C2 = Color3.fromRGB(255, 160, 80) },
    { Name = "薄荷", C1 = Color3.fromRGB(80, 230, 170), C2 = Color3.fromRGB(150, 240, 210) },
    { Name = "樱花", C1 = Color3.fromRGB(255, 120, 175), C2 = Color3.fromRGB(255, 190, 215) },
    { Name = "赛博", C1 = Color3.fromRGB(255, 60, 60), C2 = Color3.fromRGB(60, 120, 255) },
    { Name = "血腥龙", C1 = Color3.fromRGB(200, 30, 45), C2 = Color3.fromRGB(255, 120, 60) },
}
local CurTheme = 1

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
-- 启动动画：血腥龙（一字形排开，逐节亮起）
local BootGui = Instance.new("ScreenGui")
BootGui.Name = "SonicBoot"
BootGui.IgnoreGuiInset = true
BootGui.DisplayOrder = 9999
BootGui.Parent = CoreGui

local BootBg = Instance.new("Frame")
BootBg.Size = UDim2.fromScale(1, 1)
BootBg.BackgroundColor3 = Color3.fromRGB(8, 4, 6)
BootBg.BorderSizePixel = 0
BootBg.Parent = BootGui

-- 血月：背后一圈暗红光晕
local BloodMoon = Instance.new("Frame")
BloodMoon.AnchorPoint = Vector2.new(0.5, 0.5)
BloodMoon.Size = UDim2.fromOffset(0, 0)
BloodMoon.Position = UDim2.fromScale(0.5, 0.45)
BloodMoon.BackgroundColor3 = Theme.Blood
BloodMoon.BackgroundTransparency = 1
BloodMoon.BorderSizePixel = 0
BloodMoon.Parent = BootBg
local BMC = Instance.new("UICorner")
BMC.CornerRadius = UDim.new(1, 0)
BMC.Parent = BloodMoon

-- 龙名：BLOODY DRAGON 一字排开
local NameText = Instance.new("TextLabel")
NameText.AnchorPoint = Vector2.new(0.5, 0.5)
NameText.Size = UDim2.fromOffset(420, 30)
NameText.Position = UDim2.fromScale(0.5, 0.30)
NameText.BackgroundTransparency = 1
NameText.Text = "B L O O D Y   D R A G O N"
NameText.TextColor3 = Theme.Blood
NameText.Font = Enum.Font.GothamBlack
NameText.TextSize = 20
NameText.TextTransparency = 1
NameText.ZIndex = 10
NameText.Parent = BootBg

-- 龙身：五节骨鳞，逐节亮起后连成一道
local SpineObjs = {}
for i = 1, 5 do
    local seg = Instance.new("Frame")
    seg.AnchorPoint = Vector2.new(0.5, 0.5)
    seg.Size = UDim2.fromOffset(0, 3)
    seg.Position = UDim2.new(0.18 + (i - 1) * 0.16, 0, 0.48, 0)
    seg.BackgroundColor3 = Theme.Blood
    seg.BackgroundTransparency = 1
    seg.BorderSizePixel = 0
    seg.ZIndex = 8
    seg.Parent = BootBg
    table.insert(SpineObjs, seg)
end

-- 龙爪：三道斜向爪痕
local ClawObjs = {}
for i = 1, 3 do
    local claw = Instance.new("Frame")
    claw.AnchorPoint = Vector2.new(0.5, 0.5)
    claw.Size = UDim2.fromOffset(2, 0)
    claw.Position = UDim2.new(0.32 + (i - 1) * 0.18, 0, 0.60, 0)
    claw.BackgroundColor3 = Color3.fromRGB(255, 120, 60)
    claw.BackgroundTransparency = 1
    claw.BorderSizePixel = 0
    claw.Rotation = 24
    claw.ZIndex = 8
    claw.Parent = BootBg
    table.insert(ClawObjs, claw)
end

local SubText = Instance.new("TextLabel")
SubText.AnchorPoint = Vector2.new(0.5, 0.5)
SubText.Size = UDim2.fromOffset(320, 18)
SubText.Position = UDim2.fromScale(0.5, 0.70)
SubText.BackgroundTransparency = 1
SubText.Text = "AWAKENING..."
SubText.TextColor3 = Theme.Blood
SubText.Font = Enum.Font.Code
SubText.TextSize = 12
SubText.TextTransparency = 1
SubText.Parent = BootBg

local AuthorLbl = Instance.new("TextLabel")
AuthorLbl.AnchorPoint = Vector2.new(0.5, 0.5)
AuthorLbl.Size = UDim2.fromOffset(320, 16)
AuthorLbl.Position = UDim2.fromScale(0.5, 0.75)
AuthorLbl.BackgroundTransparency = 1
AuthorLbl.Text = "Author: 李佳 (yuh5710t)"
AuthorLbl.TextColor3 = Color3.fromRGB(150, 90, 100)
AuthorLbl.Font = Enum.Font.Code
AuthorLbl.TextSize = 10
AuthorLbl.TextTransparency = 1
AuthorLbl.ZIndex = 10
AuthorLbl.Parent = BootBg

local BarBg = Instance.new("Frame")
BarBg.AnchorPoint = Vector2.new(0.5, 0.5)
BarBg.Size = UDim2.fromOffset(220, 2)
BarBg.Position = UDim2.fromScale(0.5, 0.82)
BarBg.BackgroundColor3 = Color3.fromRGB(60, 30, 36)
BarBg.BackgroundTransparency = 1
BarBg.BorderSizePixel = 0
BarBg.Parent = BootBg

local BarFill = Instance.new("Frame")
BarFill.Size = UDim2.fromScale(0, 1)
BarFill.BackgroundColor3 = Theme.Blood
BarFill.BorderSizePixel = 0
BarFill.Parent = BarBg
-- >>>>>>>>>> 第 2 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 3 段开始 <<<<<<<<<<
-- 启动动画时序：血月升起 -> 龙名显形 -> 骨鳞逐节 -> 爪痕落下 -> 收尾
task.spawn(function()
    task.wait(0.15)
    TweenService:Create(BloodMoon, TweenInfo.new(0.9, Enum.EasingStyle.Exponential), {
        Size = UDim2.fromOffset(420, 420),
        BackgroundTransparency = 0.88,
    }):Play()

    task.wait(0.35)
    TweenService:Create(NameText, TweenInfo.new(0.5, Enum.EasingStyle.Quad), {
        TextTransparency = 0,
    }):Play()

    task.wait(0.25)
    for i, seg in ipairs(SpineObjs) do
        TweenService:Create(seg, TweenInfo.new(0.18, Enum.EasingStyle.Linear), {
            Size = UDim2.fromOffset(120, 3),
            BackgroundTransparency = 0.1,
        }):Play()
        task.wait(0.07)
    end

    task.wait(0.15)
    for i, claw in ipairs(ClawObjs) do
        TweenService:Create(claw, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.fromOffset(2, 46 + i * 6),
            BackgroundTransparency = 0.15,
        }):Play()
        task.wait(0.06)
    end

    task.wait(0.2)
    TweenService:Create(SubText, TweenInfo.new(0.35), { TextTransparency = 0.2 }):Play()
    TweenService:Create(AuthorLbl, TweenInfo.new(0.35), { TextTransparency = 0.3 }):Play()
    TweenService:Create(BarBg, TweenInfo.new(0.35), { BackgroundTransparency = 0 }):Play()

    local t0 = tick()
    while tick() - t0 < 2.2 do
        local p = (tick() - t0) / 2.2
        BarFill.Size = UDim2.fromScale(p, 1)
        SubText.Text = "AWAKENING... " .. math.floor(p * 100) .. "%"
        task.wait(0.02)
    end
    BarFill.Size = UDim2.fromScale(1, 1)

    task.wait(0.45)
    local MainGui = _G.SonicMainGui
    if MainGui then
        MainGui.Enabled = true
    end

    -- 整屏血闪一下后收掉
    TweenService:Create(BootBg, TweenInfo.new(0.1), { BackgroundColor3 = Color3.fromRGB(120, 20, 30) }):Play()
    task.wait(0.1)
    TweenService:Create(BootBg, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
    for _, o in ipairs(SpineObjs) do
        TweenService:Create(o, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
    end
    for _, o in ipairs(ClawObjs) do
        TweenService:Create(o, TweenInfo.new(0.4), { BackgroundTransparency = 1, Size = UDim2.fromOffset(2, 0) }):Play()
    end
    TweenService:Create(NameText, TweenInfo.new(0.4), { TextTransparency = 1 }):Play()
    TweenService:Create(SubText, TweenInfo.new(0.4), { TextTransparency = 1 }):Play()
    TweenService:Create(AuthorLbl, TweenInfo.new(0.4), { TextTransparency = 1 }):Play()
    TweenService:Create(BarBg, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
    TweenService:Create(BarFill, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
    TweenService:Create(BloodMoon, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()

    task.wait(0.55)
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

local WIN_W, WIN_H = 500, 336
local RADIUS = 16
local TOP_H = 40
local STATUS_H = 22
local NAV_X = 12
local NAV_W = 106
local NAV_Y = 46
local GAP = 7
local CONTENT_X = NAV_X + NAV_W + GAP
local FLOAT_SIZE = 42
local CARD_W, CARD_H = 148, 30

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
TitleTxt.Size = UDim2.fromOffset(140, TOP_H)
TitleTxt.Position = UDim2.fromOffset(14, 0)
TitleTxt.BackgroundTransparency = 1
TitleTxt.Text = "S O N I C"
TitleTxt.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleTxt.Font = Enum.Font.GothamBlack
TitleTxt.TextSize = 14
TitleTxt.TextXAlignment = Enum.TextXAlignment.Left
TitleTxt.ZIndex = 11
TitleTxt.Parent = TopBar

local AuthorTag = Instance.new("TextLabel")
AuthorTag.Size = UDim2.fromOffset(180, TOP_H)
AuthorTag.Position = UDim2.fromOffset(100, 0)
AuthorTag.BackgroundTransparency = 1
AuthorTag.Text = "by 李佳 (yuh5710t)"
AuthorTag.TextColor3 = Theme.Accent
AuthorTag.Font = Enum.Font.Code
AuthorTag.TextSize = 8
AuthorTag.TextScaled = false
AuthorTag.TextXAlignment = Enum.TextXAlignment.Left
AuthorTag.ZIndex = 11
AuthorTag.Parent = TopBar

local TopLine = Instance.new("Frame")
TopLine.Size = UDim2.new(1, -28, 0, 1)
TopLine.Position = UDim2.new(0, 14, 1, 0)
TopLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
TopLine.BackgroundTransparency = 0.75
TopLine.BorderSizePixel = 0
TopLine.ZIndex = 11
TopLine.Parent = TopBar

local LockBtn = Instance.new("TextButton")
LockBtn.Size = UDim2.fromOffset(22, 22)
LockBtn.Position = UDim2.new(1, -94, 0, 9)
LockBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
LockBtn.BackgroundTransparency = 0.8
LockBtn.Text = "="
LockBtn.TextColor3 = Color3.fromRGB(90, 100, 120)
LockBtn.Font = Enum.Font.GothamBold
LockBtn.TextSize = 11
LockBtn.TextScaled = false
LockBtn.AutoButtonColor = false
LockBtn.ZIndex = 11
LockBtn.Parent = TopBar
local LBC = Instance.new("UICorner")
LBC.CornerRadius = UDim.new(0, 6)
LBC.Parent = LockBtn

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.fromOffset(22, 22)
MinBtn.Position = UDim2.new(1, -62, 0, 9)
MinBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.BackgroundTransparency = 0.8
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(50, 50, 50)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 13
MinBtn.TextScaled = false
MinBtn.AutoButtonColor = false
MinBtn.ZIndex = 11
MinBtn.Parent = TopBar
local MBC = Instance.new("UICorner")
MBC.CornerRadius = UDim.new(1, 0)
MBC.Parent = MinBtn

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(22, 22)
CloseBtn.Position = UDim2.new(1, -30, 0, 9)
CloseBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.BackgroundTransparency = 0.8
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 10
CloseBtn.TextScaled = false
CloseBtn.AutoButtonColor = false
CloseBtn.ZIndex = 11
CloseBtn.Parent = TopBar
local CBC = Instance.new("UICorner")
CBC.CornerRadius = UDim.new(0, 6)
CBC.Parent = CloseBtn
-- >>>>>>>>>> 第 5 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 6 段开始 <<<<<<<<<<
-- 左侧标签栏（TextScaled 关闭，字一定显示）
local Nav = Instance.new("Frame")
Nav.Size = UDim2.new(NAV_W, 208)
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
NavBar.Size = UDim2.fromOffset(3, 24)
NavBar.Position = UDim2.fromOffset(0, 8)
NavBar.BackgroundColor3 = Theme.Accent
NavBar.BorderSizePixel = 0
NavBar.ZIndex = 7
NavBar.Parent = Nav
local NavBarC = Instance.new("UICorner")
NavBarC.CornerRadius = UDim.new(1, 0)
NavBarC.Parent = NavBar

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -(CONTENT_X + 12), 1, -(NAV_Y + STATUS_H + 12))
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
            b.TextColor3 = Color3.fromRGB(215, 221, 231)
            b.BackgroundTransparency = 1
        end
    end
    TweenService:Create(NavBar, TweenInfo.new(0.22, Enum.EasingStyle.Quad), {
        Position = UDim2.fromOffset(0, (idx - 1) * 31 + 8),
    }):Play()
end

local function MakeTab(name, idx)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 28)
    btn.Position = UDim2.fromOffset(5, (idx - 1) * 31 + 8)
    btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    btn.BackgroundTransparency = 1
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(215, 221, 231)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.TextScaled = false
    btn.TextTruncate = Enum.TextTruncate.AtEnd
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
-- 滚动容器：两列卡片网格
local function MakeScroll(parent)
    local wrap = Instance.new("Frame")
    wrap.Size = UDim2.fromScale(1, 1)
    wrap.BackgroundTransparency = 1
    wrap.BorderSizePixel = 0
    wrap.ClipsDescendants = true
    wrap.ZIndex = 5
    wrap.Parent = parent

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, -6, 1, -4)
    scroll.Position = UDim2.fromOffset(3, 2)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 3
    scroll.ScrollBarImageColor3 = Theme.Accent
    scroll.ScrollBarImageTransparency = 0.4
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.ElasticBehavior = Enum.ElasticBehavior.Always
    scroll.ScrollingDirection = Enum.ScrollingDirection.Y
    scroll.ZIndex = 6
    scroll.Parent = wrap

    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 6)
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Parent = scroll

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 4)
    pad.PaddingLeft = UDim.new(0, 3)
    pad.PaddingRight = UDim.new(0, 3)
    pad.PaddingBottom = UDim.new(0, 4)
    pad.Parent = scroll

    list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        scroll.CanvasSize = UDim2.new(0, 0, 0, list.AbsoluteContentSize.Y + 8)
    end)

    return scroll, list
end

local Scrollers = {}
local Lists = {}
for i, page in ipairs(Pages) do
    Scrollers[i], Lists[i] = MakeScroll(page)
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
StatusBar.Size = UDim2.new(1, -24, 0, STATUS_H)
StatusBar.Position = UDim2.new(0.5, 0, 1, -6)
StatusBar.BackgroundTransparency = 1
StatusBar.ZIndex = 10
StatusBar.Parent = MainFrame

local TimeLbl = Instance.new("TextLabel")
TimeLbl.Size = UDim2.fromOffset(200, STATUS_H)
TimeLbl.Position = UDim2.fromOffset(10, 0)
TimeLbl.BackgroundTransparency = 1
TimeLbl.Text = "--:--:-- | FPS --"
TimeLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
TimeLbl.Font = Enum.Font.Code
TimeLbl.TextSize = 9
TimeLbl.TextScaled = false
TimeLbl.TextXAlignment = Enum.TextXAlignment.Left
TimeLbl.ZIndex = 11
TimeLbl.Parent = StatusBar

local CreditLbl = Instance.new("TextLabel")
CreditLbl.AnchorPoint = Vector2.new(1, 0.5)
CreditLbl.Size = UDim2.fromOffset(140, STATUS_H)
CreditLbl.Position = UDim2.new(1, -16, 0.5, 0)
CreditLbl.BackgroundTransparency = 1
CreditLbl.Text = "SONIC by 李佳"
CreditLbl.TextColor3 = Theme.Accent
CreditLbl.Font = Enum.Font.Code
CreditLbl.TextSize = 8
CreditLbl.TextScaled = false
CreditLbl.TextXAlignment = Enum.TextXAlignment.Right
CreditLbl.ZIndex = 11
CreditLbl.Parent = StatusBar

local frames = 0
local lastT = tick()
RunService.RenderStepped:Connect(function()
    frames = frames + 1
    if tick() - lastT >= 1 then
        TimeLbl.Text = os.date("%H:%M:%S") .. " | FPS " .. frames
        frames = 0
        lastT = tick()
    end
end)

local ResizeGrip = Instance.new("TextButton")
ResizeGrip.AnchorPoint = Vector2.new(1, 1)
ResizeGrip.Size = UDim2.fromOffset(12, 12)
ResizeGrip.Position = UDim2.new(1, -4, 1, -4)
ResizeGrip.BackgroundTransparency = 1
ResizeGrip.Text = "//"
ResizeGrip.TextColor3 = Color3.fromRGB(255, 255, 255)
ResizeGrip.Font = Enum.Font.GothamBold
ResizeGrip.TextSize = 7
ResizeGrip.TextScaled = false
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
    local w = math.clamp(sizeStart.X + (cur.X - resizeStart.X), 440, 860)
    local h = math.clamp(sizeStart.Y + (cur.Y - resizeStart.Y), 300, 640)
    MainFrame.Size = UDim2.fromOffset(w, h)
    Nav.Size = UDim2.new(NAV_W, h - NAV_Y - STATUS_H - 12)
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        resizing = false
    end
end)
-- >>>>>>>>>> 第 8 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 9 段开始 <<<<<<<<<<
-- 组件工厂：卡片化按钮 / 开关
local UI = {}

local function styleHover(btn)
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundTransparency = 0.32 }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundTransparency = 0.6 }):Play()
    end)
end

local function cardBase(parent, layoutOrder)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(0, CARD_W, 0, CARD_H)
    c.BackgroundColor3 = Theme.Card
    c.BackgroundTransparency = 0.42
    c.BorderSizePixel = 0
    c.LayoutOrder = layoutOrder
    c.ClipsDescendants = true
    c.ZIndex = 2
    c.Parent = parent
    local cc = Instance.new("UICorner")
    cc.CornerRadius = UDim.new(0, 7)
    cc.Parent = c
    local cs = Instance.new("UIStroke")
    cs.Color = Color3.fromRGB(255, 255, 255)
    cs.Thickness = 1
    cs.Transparency = 0.74
    cs.Parent = c
    return c
end

function UI.Button(parent, text, layoutOrder, callback)
    local holder = cardBase(parent, layoutOrder)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromScale(1, 1)
    btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    btn.BackgroundTransparency = 0.6
    btn.Text = text
    btn.TextColor3 = Theme.TextMain
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 9
    btn.TextScaled = true
    btn.TextTruncate = Enum.TextTruncate.AtEnd
    btn.AutoButtonColor = false
    btn.ZIndex = 3
    btn.Parent = holder
    styleHover(btn)
    btn.MouseButton1Up:Connect(function()
        pcall(callback)
    end)
    return holder
end

function UI.Label(parent, text, layoutOrder)
    local holder = cardBase(parent, layoutOrder)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -12, 1, -6)
    lbl.Position = UDim2.fromOffset(6, 3)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(220, 229, 243)
    lbl.Font = Enum.Font.Code
    lbl.TextSize = 8
    lbl.TextScaled = true
    lbl.TextWrapped = true
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextYAlignment = Enum.TextYAlignment.Center
    lbl.ZIndex = 3
    lbl.Parent = holder
    return holder
end

function UI.Toggle(parent, text, layoutOrder, default, onChange)
    local state = default and true or false
    Flags[text] = state

    local holder = cardBase(parent, layoutOrder)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -42, 1, 0)
    lbl.Position = UDim2.fromOffset(6, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Theme.TextMain
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 9
    lbl.TextScaled = true
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 3
    lbl.Parent = holder

    local track = Instance.new("Frame")
    track.AnchorPoint = Vector2.new(1, 0.5)
    track.Size = UDim2.fromOffset(26, 13)
    track.Position = UDim2.new(1, -6, 0.5, 0)
    track.BackgroundColor3 = Color3.fromRGB(200, 210, 225)
    track.BorderSizePixel = 0
    track.ZIndex = 3
    track.Parent = holder
    local tc = Instance.new("UICorner")
    tc.CornerRadius = UDim.new(1, 0)
    tc.Parent = track

    local knob = Instance.new("Frame")
    knob.AnchorPoint = Vector2.new(0, 0.5)
    knob.Size = UDim2.fromOffset(9, 9)
    knob.Position = UDim2.fromOffset(2, 6.5)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.ZIndex = 4
    knob.Parent = track
    local kc = Instance.new("UICorner")
    kc.CornerRadius = UDim.new(1, 0)
    kc.Parent = knob

    local function render()
        if state then
            track.BackgroundColor3 = Theme.Accent
            knob.Position = UDim2.fromOffset(15, 6.5)
        else
            track.BackgroundColor3 = Color3.fromRGB(200, 210, 225)
            knob.Position = UDim2.fromOffset(2, 6.5)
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
-- 滑块卡片 + 折叠组（标题条只占顶部，body 用 row 包两卡）
function UI.Slider(parent, text, layoutOrder, minV, maxV, default, onChange)
    local value = default or minV
    Flags[text] = value

    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(0, CARD_W, 0, 34)
    holder.BackgroundColor3 = Theme.Card
    holder.BackgroundTransparency = 0.42
    holder.BorderSizePixel = 0
    holder.LayoutOrder = layoutOrder
    holder.ClipsDescendants = true
    holder.ZIndex = 2
    holder.Parent = parent
    local hc = Instance.new("UICorner")
    hc.CornerRadius = UDim.new(0, 7)
    hc.Parent = holder
    local hs = Instance.new("UIStroke")
    hs.Color = Color3.fromRGB(255, 255, 255)
    hs.Thickness = 1
    hs.Transparency = 0.74
    hs.Parent = holder

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -12, 0, 13)
    lbl.Position = UDim2.fromOffset(6, 3)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Theme.TextMain
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 8
    lbl.TextScaled = true
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 3
    lbl.Parent = holder

    local valLbl = Instance.new("TextLabel")
    valLbl.AnchorPoint = Vector2.new(1, 0)
    valLbl.Size = UDim2.new(0, 38, 0, 13)
    valLbl.Position = UDim2.new(1, -6, 0, 3)
    valLbl.BackgroundTransparency = 1
    valLbl.Text = tostring(math.floor(value))
    valLbl.TextColor3 = Theme.Accent
    valLbl.Font = Enum.Font.Code
    valLbl.TextSize = 8
    valLbl.TextScaled = false
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.ZIndex = 3
    valLbl.Parent = holder

    local trackBg = Instance.new("Frame")
    trackBg.AnchorPoint = Vector2.new(0.5, 1)
    trackBg.Size = UDim2.new(1, -14, 0, 3)
    trackBg.Position = UDim2.new(0.5, 0, 1, -6)
    trackBg.BackgroundColor3 = Color3.fromRGB(205, 216, 231)
    trackBg.BorderSizePixel = 0
    trackBg.ZIndex = 3
    trackBg.Parent = holder
    local tbc = Instance.new("UICorner")
    tbc.CornerRadius = UDim.new(1, 0)
    tbc.Parent = trackBg

    local fill = Instance.new("Frame")
    fill.Size = UDim2.fromScale(0, 1)
    fill.BackgroundColor3 = Theme.Accent
    fill.BorderSizePixel = 0
    fill.ZIndex = 4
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
            if span <= 0 then span = 1 end
            apply(trackBg.AbsolutePosition.X + (value - minV) / span * trackBg.AbsoluteSize.X)
        end)
    end)

    return { Get = function() return value end }
end

function UI.Collapse(parent, title, layoutOrder)
    local open = false

    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 22)
    holder.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    holder.BackgroundTransparency = 0.55
    holder.BorderSizePixel = 0
    holder.LayoutOrder = layoutOrder
    holder.ClipsDescendants = false
    holder.ZIndex = 2
    holder.Parent = parent
    local hc = Instance.new("UICorner")
    hc.CornerRadius = UDim.new(0, 7)
    hc.Parent = holder

    -- 标题条固定高度，不压住下方卡片（这是"点卡片切标签"的根因）
    local head = Instance.new("TextButton")
    head.Size = UDim2.new(1, 0, 0, 22)
    head.BackgroundTransparency = 1
    head.Text = " + " .. title
    head.TextColor3 = Theme.TextMain
    head.Font = Enum.Font.GothamBold
    head.TextSize = 9
    head.TextScaled = false
    head.TextXAlignment = Enum.TextXAlignment.Left
    head.AutoButtonColor = false
    head.ZIndex = 3
    head.Parent = holder

    local body = Instance.new("Frame")
    body.Size = UDim2.new(1, -8, 0, 0)
    body.Position = UDim2.fromOffset(4, 24)
    body.BackgroundTransparency = 1
    body.Visible = false
    body.ZIndex = 2
    body.Parent = holder

    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 6)
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Parent = body

    list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        if open then
            body.Size = UDim2.new(1, -8, 0, list.AbsoluteContentSize.Y)
            holder.Size = UDim2.new(1, 0, 0, 24 + list.AbsoluteContentSize.Y)
        end
    end)

    -- 每行一个 row，row 内用 Grid 排两张卡（避开 AutomaticSize+Grid 高度算 0 的坑）
    local function Row(lo)
        local r = Instance.new("Frame")
        r.Size = UDim2.new(1, 0, 0, CARD_H)
        r.BackgroundTransparency = 1
        r.BorderSizePixel = 0
        r.LayoutOrder = lo
        r.ZIndex = 2
        r.Parent = body
        local g = Instance.new("UIGridLayout")
        g.CellSize = UDim2.new(0, CARD_W, 0, CARD_H)
        g.CellPadding = UDim2.new(0, 6, 0, 0)
        g.SortOrder = Enum.SortOrder.LayoutOrder
        g.FillDirection = Enum.FillDirection.Horizontal
        g.FillDirectionMaxCells = 2
        g.StartCorner = Enum.StartCorner.TopLeft
        g.HorizontalAlignment = Enum.HorizontalAlignment.Left
        g.VerticalAlignment = Enum.VerticalAlignment.Top
        g.Parent = r
        g:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            r.Size = UDim2.new(1, 0, 0, g.AbsoluteContentSize.Y)
        end)
        return r
    end

    head.MouseButton1Up:Connect(function()
        open = not open
        head.Text = (open and " - " or " + ") .. title
        body.Visible = open
        if open then
            task.wait()
            body.Size = UDim2.new(1, -8, 0, list.AbsoluteContentSize.Y)
            holder.Size = UDim2.new(1, 0, 0, 24 + list.AbsoluteContentSize.Y)
        else
            holder.Size = UDim2.new(1, 0, 0, 22)
        end
    end)

    return Row
end
-- >>>>>>>>>> 第 10 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 11 段开始 <<<<<<<<<<
-- 悬浮球：纯正方形 + 一条蓝线，无特效
local FloatGui = Instance.new("ScreenGui")
FloatGui.Name = "SonicFloat"
FloatGui.ResetOnSpawn = false
FloatGui.IgnoreGuiInset = true
FloatGui.Parent = CoreGui

local FloatBtn = Instance.new("TextButton")
FloatBtn.Size = UDim2.fromOffset(0, 0)
FloatBtn.Position = UDim2.new(1, -80, 0.5, 0)
FloatBtn.BackgroundTransparency = 1
FloatBtn.Text = ""
FloatBtn.AutoButtonColor = false
FloatBtn.Visible = false
FloatBtn.ClipsDescendants = false
FloatBtn.Parent = FloatGui

local FloatCorner = Instance.new("UICorner")
FloatCorner.CornerRadius = UDim.new(0, 9)
FloatCorner.Parent = FloatBtn

local FlatImg = Instance.new("ImageLabel")
FlatImg.Size = UDim2.fromScale(1, 1)
FlatImg.BackgroundTransparency = 1
FlatImg.ScaleType = Enum.ScaleType.Crop
FlatImg.ZIndex = 1
FlatImg.Parent = FloatBtn
local FlatC = Instance.new("UICorner")
FlatC.CornerRadius = UDim.new(0, 9)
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

local function ClampBall(x, y)
    local vp = Camera and Camera.ViewportSize or Vector2.new(1920, 1080)
    x = math.clamp(x, 8, vp.X - FLOAT_SIZE - 8)
    y = math.clamp(y, TOP_H + 8, vp.Y - FLOAT_SIZE - STATUS_H - 8)
    return x, y
end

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
    local bx, by = ClampBall(
        MainFrame.AbsolutePosition.X + MainFrame.AbsoluteSize.X / 2 - FLOAT_SIZE / 2,
        MainFrame.AbsolutePosition.Y + MainFrame.AbsoluteSize.Y / 2 - FLOAT_SIZE / 2
    )
    FloatBtn.Position = UDim2.new(0, bx, 0, by)
    FloatBtn.Size = UDim2.fromOffset(0, 0)
    TweenService:Create(FloatBtn, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.fromOffset(FLOAT_SIZE, FLOAT_SIZE),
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
-- 主面板拖拽 + 悬浮球拖拽（点击不误触）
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

local fDownVec = nil
local fStartB, fStartD = 0, 0
local fPending = nil
local fMoved = false
local fActive = false
local fDownTime = 0
local CLICK_SLOP = 14
local CLICK_TIME = 0.5

FloatBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        fActive = true
        fMoved = false
        fPending = nil
        fDownTime = tick()
        fDownVec = Vector2.new(input.Position.X, input.Position.Y)
        fStartB = FloatBtn.Position.X.Offset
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
    local cur = fPending or UserInputService:GetLocation()
    if not cur then
        cur = UserInputService:GetMouseLocation()
    end
    local dx = cur.X - fDownVec.X
    local dy = cur.Y - fDownVec.Y
    if not fMoved then
        if math.abs(dx) > CLICK_SLOP or math.abs(dy) > CLICK_SLOP then
            fMoved = true
        else
            return
        end
    end
    local nx, ny = ClampBall(fStartB + dx, fStartD + dy)
    FloatBtn.Position = UDim2.new(0, nx, 0, ny)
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
    if (not fMoved) and held < CLICK_TIME then
        RestoreFromBall()
    end
    fDownVec = nil
    fPending = nil
end)
-- >>>>>>>>>> 第 13 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 14 段开始 <<<<<<<<<<
-- 提示浮层 + 确认弹窗
local ToastGui = Instance.new("ScreenGui")
ToastGui.Name = "SonicToast"
ToastGui.IgnoreGuiInset = true
ToastGui.ResetOnSpawn = false
ToastGui.DisplayOrder = 9000
ToastGui.Parent = CoreGui

local ToastHolder = Instance.new("Frame")
ToastHolder.AnchorPoint = Vector2.new(0.5, 0)
ToastHolder.Position = UDim2.new(0.5, 0, 0, 72)
ToastHolder.Size = UDim2.fromOffset(280, 30)
ToastHolder.BackgroundTransparency = 1
ToastHolder.Parent = ToastGui

local toastList = Instance.new("UIListLayout")
toastList.HorizontalAlignment = Enum.HorizontalAlignment.Center
toastList.Padding = UDim.new(0, 5)
toastList.SortOrder = Enum.SortOrder.LayoutOrder
toastList.Parent = ToastHolder

local function Toast(text, dur)
    local t = Instance.new("Frame")
    t.Size = UDim2.fromOffset(280, 28)
    t.BackgroundColor3 = Color3.fromRGB(24, 30, 45)
    t.BackgroundTransparency = 1
    t.BorderSizePixel = 0
    t.ClipsDescendants = true
    t.Parent = ToastHolder
    local tc = Instance.new("UICorner")
    tc.CornerRadius = UDim.new(0, 7)
    tc.Parent = t
    local ts = Instance.new("UIStroke")
    ts.Color = Theme.Accent
    ts.Thickness = 1
    ts.Transparency = 1
    ts.Parent = t

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -16, 1, 0)
    lbl.Position = UDim2.fromOffset(10, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(235, 242, 255)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 9
    lbl.TextScaled = false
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
Dialog.Size = UDim2.fromOffset(250, 122)
Dialog.BackgroundColor3 = Color3.fromRGB(24, 30, 45)
Dialog.BackgroundTransparency = 0.1
Dialog.BorderSizePixel = 0
Dialog.ClipsDescendants = true
Dialog.Parent = Mask
local DC = Instance.new("UICorner")
DC.CornerRadius = UDim.new(0, 12)
DC.Parent = Dialog
local DS = Instance.new("UIStroke")
DS.Color = Theme.Accent
DS.Thickness = 1.5
DS.Transparency = 0.25
DS.Parent = Dialog

local DYes = Instance.new("TextButton")
DYes.Size = UDim2.fromOffset(96, 24)
DYes.Position = UDim2.fromOffset(16, 84)
DYes.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
DYes.BackgroundTransparency = 0.7
DYes.Text = "确认"
DYes.TextColor3 = Theme.TextMain
DYes.Font = Enum.Font.GothamBold
DYes.TextSize = 9
DYes.TextScaled = false
DYes.AutoButtonColor = false
DYes.Parent = Dialog
local DYC = Instance.new("UICorner")
DYC.CornerRadius = UDim.new(0, 7)
DYC.Parent = DYes

local DNo = Instance.new("TextButton")
DNo.Size = UDim2.fromOffset(96, 24)
DNo.Position = UDim2.fromOffset(136, 84)
DNo.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
DNo.BackgroundTransparency = 0.7
DNo.Text = "取消"
DNo.TextColor3 = Theme.TextMain
DNo.Font = Enum.Font.GothamBold
DNo.TextSize = 9
DNo.TextScaled = false
DNo.AutoButtonColor = false
DNo.Parent = Dialog
local DNC = Instance.new("UICorner")
DNC.CornerRadius = UDim.new(0, 7)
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
-- 【功能核心】ESP / 光环 / 宝箱 / 子弹追踪
local Funcs = {}

local ATTACK_PLACE = 124143542106350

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
    if Flags.ESPTeamCheck then
        if plr.Team and LocalPlayer.Team and plr.Team == LocalPlayer.Team and not plr.Neutral then
            return true
        end
    end
    return false
end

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
        pcall(function() v:Remove() end)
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
-- ESP 主循环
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
    local bot = select(2, WorldToScreen(root.Position))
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
        data.healthBar.Color = Color3.fromRGB(math.floor(255 * (1 - pct)), math.floor(255 * pct), 0)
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
end)
-- >>>>>>>>>> 第 16 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 17 段开始 <<<<<<<<<<
-- AutoAttack / WeaponHit / AntiAfk / setfpscap
local attackConn = nil
local chestConn = nil
local afkConn = nil

Funcs.Attack = function(enabled)
    if attackConn then
        attackConn:Disconnect()
        attackConn = nil
    end
    if not enabled then
        return
    end
    if game.PlaceId ~= ATTACK_PLACE then
        Toast("仅在该地图生效")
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
        if not Flags.AutoAttack then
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
        Toast("仅在该地图生效")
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
        Toast("执行器不支持 setfpscap")
    end
end
-- >>>>>>>>>> 第 17 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 18 段开始 <<<<<<<<<<
-- 子弹追踪：Raycast 命中改写
local BulletHook = { enable = false, enablenpc = false, teamcheck = false, friendcheck = false }
local oldNamecall
local hookOk, hookErr = pcall(function()
    oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
        local method = getnamecallmethod()
        if (BulletHook.enable or BulletHook.enablenpc) and method == "Raycast"
            and not checkcaller() then
            local args = { ... }
            local origin = args[1] or (Camera and Camera.CFrame.Position) or Vector3.new(0, 0, 0)
            local myChar = LocalPlayer.Character
            local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
            if myRoot then
                local targetHead = nil
                local best = math.huge
                local pool = BulletHook.enablenpc
                    and GetCharModel():GetChildren()
                    or Players:GetPlayers()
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
-- 填充「主功能」
local P1 = Scrollers[1]
local g1 = UI.Collapse(P1, "反击功能", 1)
local g2 = UI.Collapse(P1, "WeaponHit", 2)

UI.Toggle(g1, "AutoAttack", 1, false, function(v)
    Flags.AutoAttack = v
    Funcs.Attack(v)
end)
UI.Toggle(g1, "enable", 2, false, function(v)
    BulletHook.enable = v
end)
UI.Toggle(g1, "enablenpc", 3, false, function(v)
    BulletHook.enablenpc = v
end)
UI.Toggle(g1("teamcheck", 4), "teamcheck", 1, false, function(v)
    BulletHook.teamcheck = v
    Flags.ESPTeamCheck = v
end)
UI.Toggle(g1("friendcheck", 5), "friendcheck", 1, false, function(v)
    BulletHook.friendcheck = v
end)

UI.Toggle(g2, "WeaponHit", 1, false, function(v)
    Flags.WeaponHit = v
    Funcs.Chest(v)
end)
UI.Label(g2, "无限金币/自动添加宝箱", 2)
UI.Label(g2, "金币显示0但可一直花", 3)
UI.Label(g2("OpenChest", 4), "仅狙击/喷子宝箱", 1)
UI.Button(g2("OpenChest", 4), "PurchaseChestKey", 1, function()
    local fn = Remote({ "Remotes" }, "PurchaseChestKeyFunction")
    if fn then
        pcall(function() fn:InvokeServer(1, 25000) end)
        Toast("已发送")
    else
        Toast("未找到 PurchaseChestKeyFunction")
    end
end)
UI.Button(g2("OpenChest", 4), "OpenChest", 2, function()
    local fn = Remote({ "Remotes" }, "OpenChestFunction")
    if fn then
        pcall(function() fn:InvokeServer(1, false) end)
        Toast("已发送")
    else
        Toast("未找到 OpenChestFunction")
    end
end)
-- >>>>>>>>>> 第 19 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 20 段开始 <<<<<<<<<<
-- 填充「更新日志/使用前提」
local P2 = Scrollers[2]
local c1 = UI.Collapse(P2, "使用说明", 1)
local c2 = UI.Collapse(P2, "1.0", 2)
local c3 = UI.Collapse(P2, "Server", 3)

UI.Label(c1, "AutoAttack只能攻击视野内部分人", 1)
UI.Label(c1, "宝箱退出后消失", 2)
UI.Label(c1("行2", 2), "无限金币=显示0但可一直花", 1)
UI.Label(c1("行2", 2), "仅狙击/喷子宝箱, 喷子需自购", 2)

UI.Label(c2, "新增加无限手雷(并入WeaponHit)", 1)
UI.Label(c2, "S O N I C: NFXa + RCC Hub-反击", 2)
UI.Label(c2, "Author: 李佳 (yuh5710t)", 3)

UI.Label(c3, "PlaceId: " .. tostring(game.PlaceId), 1)
UI.Label(c3, "JobId: " .. tostring(game.JobId), 2)
UI.Button(c3("行2", 2), "Copy JobId", 1, function()
    if setclipboard then
        pcall(function() setclipboard(game.JobId) end)
        Toast("已复制")
    else
        Toast("不支持剪贴板")
    end
end)
UI.Button(c3("行2", 2), "Copy PlaceId", 2, function()
    if setclipboard then
        pcall(function() setclipboard(tostring(game.PlaceId)) end)
        Toast("已复制")
    end
end)
UI.Button(c3, "Rejoin", 3, function()
    Confirm("S O N I C", "重新加入服务器？", function()
        pcall(function()
            TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
        end)
    end)
end)
-- >>>>>>>>>> 第 22 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 21 段开始 <<<<<<<<<<
-- 填充「通用/杂顶」：ESP 全套
local P3 = Scrollers[3]
local e1 = UI.Collapse(P3, "ESP", 1)
local e2 = UI.Collapse(P3, "NPC", 2)
local e3 = UI.Collapse(P3, "Highlight", 3)
local e4 = UI.Collapse(P3, "Misc", 4)

UI.Toggle(e1, "ESP_Enabled", 1, false, function(v)
    Flags.ESP = v
    if not v then
        Funcs.ClearESP()
    end
end)
UI.Toggle(e1, "ESP_Box", 2, false, function(v) Flags.ESPBox = v end)
UI.Toggle(e1("行2", 2), "ESP_Skeleton", 1, false, function(v) Flags.ESPSkeleton = v end)
UI.Toggle(e1("行2", 2), "ESP_Health", 2, false, function(v) Flags.ESPHealth = v end)
UI.Toggle(e1("行3", 3), "ESP_Distance", 1, false, function(v) Flags.ESPDistance = v end)
UI.Toggle(e1("行3", 3), "ESP_TeamCheck", 2, false, function(v) Flags.ESPTeamCheck = v end)
UI.Slider(e1("行4", 4), "ESP_MaxDistance", 1, 100, 3000, 1000, function(v)
    Flags.ESPMaxDistance = v
end)

UI.Toggle(e2, "ESP_NPC", 1, false, function(v) Flags.ESPNPC = v end)
UI.Label(e2, "扫描 workspace 内 Humanoid 模型", 2)

UI.Toggle(e3, "Add/Remove", 1, false, function(v)
    Flags.Highlight = v
    if not v then
        for _, o in ipairs(workspace:GetDescendants()) do
            if o:IsA("Highlight") and o.Name == "SonicHL" then
                pcall(function() o:Destroy() end)
            end
        end
    end
end)
UI.Label(e3, "ESPLibrary: Add / Clear / Remove", 2)

UI.Toggle(e4, "AntiAfk", 1, false, function(v) Funcs.AntiAfk(v) end)
UI.Button(e4, "Reset", 2, function()
    local c = LocalPlayer.Character
    if c then
        pcall(function() c:BreakJoints() end)
    end
end)
UI.Button(e4("行2", 2), "setfpscap", 1, function() Funcs.UnlockFps() end)
UI.Slider(e4("行2", 2), "WalkSpeed", 2, 16, 200, 16, function(v)
    local hum = LocalPlayer.Character
        and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        pcall(function() hum.WalkSpeed = v end)
    end
end)
UI.Slider(e4("行3", 3), "JumpPower", 1, 50, 200, 50, function(v)
    local hum = LocalPlayer.Character
        and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        pcall(function() hum.JumpPower = v end)
    end
end)
-- >>>>>>>>>> 第 21 段结束 <<<<<<<<<<
-- >>>>>>>>>> 第 22 段结束（收尾）
local P4 = Scrollers[4]
local s1 = UI.Collapse(P4, "菜单", 1)
local s2 = UI.Collapse(P4, "环境", 2)
local s3 = UI.Collapse(P4, "ThemeManager", 3)
local s4 = UI.Collapse(P4, "About", 4)

UI.Button(s1, "Unload", 1, function()
    Funcs.ClearESP()
    if attackConn then attackConn:Disconnect() end
    if chestConn then chestConn:Disconnect() end
    if afkConn then afkConn:Disconnect() end
    MainGui:Destroy()
    FloatGui:Destroy()
    ToastGui:Destroy()
    ModalGui:Destroy()
end)
UI.Label(s1, "MenuKeybind: RightShift", 2)
UI.Toggle(s1("行2", 2), "界面动画", 1, true, function() end)
UI.Toggle(s1("行2", 2), "显示署名", 2, true, function(v)
    AuthorTag.Visible = v
    CreditLbl.Visible = v
end)

UI.Toggle(s2, "FullBright", 1, false, function(v)
    pcall(function()
        Lighting.Brightness = v and 2 or 1
        Lighting.ClockTime = v and 14 or 12
        Lighting.FogEnd = v and 100000 or 1000
        Lighting.GlobalShadows = not v
    end)
end)
UI.Slider(s2, "BgTransparency", 2, 10, 95, 45, function(v)
    BgOverlay.BackgroundTransparency = v / 100
end)
UI.Button(s2("行2", 2), "ResetPos", 1, function()
    MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
    WinScale.Scale = 1
    Toast("已复位")
end)
UI.Button(s2("行2", 2), "ResetSize", 2, function()
    MainFrame.Size = UDim2.fromOffset(WIN_W, WIN_H)
    Nav.Size = UDim2.new(NAV_W, 208)
    Toast("已复位")
end)

for i, t in ipairs(Themes) do
    UI.Button(s3, t.Name, i, function()
        CurTheme = i
        Theme.Accent = t.C1
        Theme.Accent2 = t.C2
        StrokeGrad.Color = ColorSequence.new(t.C1, t.C2)
        NavBar.BackgroundColor3 = t.C1
        BlueLine.Color = t.C1
        Toast(t.Name)
    end)
end

UI.Label(s4, "S O N I C | 纯原生手搓 UI", 1)
UI.Label(s4, "Author: 李佳 (yuh5710t)", 2)
UI.Label(s4, "NFXa + RCC Hub-反击", 3)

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
Toast("S O N I C 已就绪 | by 李佳", 3)
-- >>>>>>>>>> 第 22 段结束 <<<<<<<<<<
