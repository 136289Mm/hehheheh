-- 段01：基础 / 全局 / 配色 / 旧 UI 清理 / Lighting 快照 / 工具
Players = game:GetService("Players")
TS = game:GetService("TweenService")
UIS = game:GetService("UserInputService")
RS = game:GetService("RunService")
L = game:GetService("Lighting")
lp = Players.LocalPlayer
Tk = task
if type(Tk) ~= "table" then
    Tk = {
        spawn = function(f) coroutine.resume(coroutine.create(f)) end,
        wait = function(s) local a = tick() repeat wait() until tick() - a >= (s or 0) end,
        delay = function(s, f) spawn(function() wait(s or 0) f() end) end,
    }
end
function clamp(v, a, b)
    if v < a then return a end
    if v > b then return b end
    return v
end
function noise(i, k)
    local x = math.sin(i*12.9898 + k*78.233) * 43758.5453
    return x - math.floor(x)
end
C = {
    void=Color3.fromRGB(7,7,13), deep=Color3.fromRGB(14,14,24),
    card=Color3.fromRGB(24,23,38), lift=Color3.fromRGB(34,32,52),
    line=Color3.fromRGB(86,68,124), text=Color3.fromRGB(232,226,248),
    sub=Color3.fromRGB(146,136,178), violet=Color3.fromRGB(186,116,255),
    rose=Color3.fromRGB(255,96,178), ice=Color3.fromRGB(120,214,255),
    mint=Color3.fromRGB(132,255,214), gold=Color3.fromRGB(255,206,132),
    sun=Color3.fromRGB(255,214,150), ink=Color3.fromRGB(8,8,16),
    moon=Color3.fromRGB(176,206,255), blood=Color3.fromRGB(255,92,84),
}
LM = {
    conns={}, snap={}, mode="dawn", on=true, t=0, acc=0, rate=30,
    anchor=nil, introDone=false, introRig=nil, field=nil,
    sunBall=nil, moonBall=nil, spot=nil, surf=nil, ground=nil,
    pillars={}, fins={}, motes={}, prisms={}, emitters={},
    sky=nil, oldSky=nil, bloom=nil, cc=nil, rays=nil, dof=nil,
    atm=nil, blur=nil,
    mods={bloom=1,ray=1,dof=1,atm=1,blur=0,fog=1,bright=1,sat=1,con=1,expose=0.12},
    fxOn={bloom=true,cc=true,rays=true,dof=true,atm=true,blur=false,fog=true},
    weather="none", weatherRate=1, wind=0, autoTime=false,
    timeSpeed=1, clock=7.2, moonPhase=0, follow=true,
    dustOn=true, shadows=true, sunSpeed=1, cycle=false, cycleT=0, prismOn=true,
    custom={}, presets={},
}
SU = { pages={}, tabs={}, cur=nil, ready=false, scale=1, refreshers={} }
LM.reg = function(c) table.insert(LM.conns, c) return c end
METAL, NEON, SMOOTH = Enum.Material.Metal, Enum.Material.Neon, Enum.Material.SmoothPlastic
function pickHost()
    local ok, h = pcall(function() return gethui and gethui() end)
    if ok and h then return h end
    ok, h = pcall(function() return game:GetService("CoreGui") end)
    if ok and h then return h end
    ok, h = pcall(function() return lp:WaitForChild("PlayerGui", 3) end)
    if ok and h then return h end
    return nil
end
host = pickHost()
for _, v in ipairs(host and host:GetChildren() or {}) do
    if v.Name == "SonicFinalUI" or v.Name == "SonicFloat" or v.Name == "SonicLoader" then
        pcall(function() v:Destroy() end)
    end
end
local LKEYS = {"Brightness","Ambient","OutdoorAmbient","ColorShift_Top",
    "ColorShift_Bottom","FogColor","FogStart","FogEnd","GlobalShadows",
    "ExposureCompensation","ClockTime","GeographicLatitude","Technology"}
for _, k in ipairs(LKEYS) do pcall(function() LM.snap[k] = L[k] end) end
function LM.restoreLighting()
    for k, v in pairs(LM.snap) do pcall(function() L[k] = v end) end
    pcall(function() if LM.sky then LM.sky:Destroy() LM.sky = nil end end)
    pcall(function() if LM.oldSky then LM.oldSky.Parent = L LM.oldSky = nil end end)
    for _, o in ipairs({LM.bloom,LM.cc,LM.rays,LM.dof,LM.atm,LM.blur}) do
        pcall(function() if o then o:Destroy() end end)
    end
    LM.bloom, LM.cc, LM.rays, LM.dof, LM.atm, LM.blur = nil,nil,nil,nil,nil,nil
end
function tw(o, prop, val, dur, style)
    pcall(function()
        local t = {} t[prop] = val
        TS:Create(o, TweenInfo.new(dur or 0.6, style or Enum.EasingStyle.Quart), t):Play()
    end)
end
function corner(o, r)
    local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0,r) c.Parent = o return c
end
function stroke(o, col, th, tr)
    local s = Instance.new("UIStroke") s.Color = col s.Thickness = th or 1
    s.Transparency = tr or 0.4 s.Parent = o return s
end
function grad(o, c1, c2, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new({ColorSequenceKeypoint.new(0,c1),
        ColorSequenceKeypoint.new(1,c2)}) g.Rotation = rot or 90 g.Parent = o return g
end
print("[界光] seg01 ok / 全局共享 / 旧 UI 清理 / Lighting 快照")
-- 段02：14 套光影预设（每套 12 项，逐项可再调）
local function P(key, label, t)
    t.key = key t.label = label LM.presets[key] = t
    LM.presetOrder = LM.presetOrder or {}
    table.insert(LM.presetOrder, key)
end
P("dawn","晨光",{bright=2.25,amb=Color3.fromRGB(96,104,132),out=Color3.fromRGB(130,140,168),
 top=Color3.fromRGB(255,196,142),bot=Color3.fromRGB(92,120,158),fog=Color3.fromRGB(226,186,164),
 fs=26,fe=430,clock=7.1,lat=28,bloom=0.88,bsize=54,thresh=0.80,sat=0.12,con=0.10,
 tint=Color3.fromRGB(255,232,214),ray=0.64,haze=0.9,density=0.28,
 atmCol=Color3.fromRGB(255,198,158),sun=Color3.fromRGB(255,214,150)})
P("golden","黄金",{bright=2.6,amb=Color3.fromRGB(128,104,84),out=Color3.fromRGB(168,134,96),
 top=Color3.fromRGB(255,186,96),bot=Color3.fromRGB(120,92,72),fog=Color3.fromRGB(248,190,120),
 fs=20,fe=340,clock=17.4,lat=24,bloom=1.25,bsize=62,thresh=0.70,sat=0.28,con=0.20,
 tint=Color3.fromRGB(255,214,160),ray=0.92,haze=1.2,density=0.34,
 atmCol=Color3.fromRGB(255,176,104),sun=Color3.fromRGB(255,190,110)})
P("noon","正午",{bright=2.0,amb=Color3.fromRGB(120,132,150),out=Color3.fromRGB(168,182,200),
 top=Color3.fromRGB(220,236,255),bot=Color3.fromRGB(140,168,196),fog=Color3.fromRGB(206,224,240),
 fs=40,fe=560,clock=12.0,lat=20,bloom=0.42,bsize=40,thresh=0.92,sat=0.02,con=0.04,
 tint=Color3.fromRGB(240,248,255),ray=0.30,haze=0.5,density=0.18,
 atmCol=Color3.fromRGB(200,224,246),sun=Color3.fromRGB(255,248,226)})
P("dusk","昏影",{bright=1.82,amb=Color3.fromRGB(84,74,112),out=Color3.fromRGB(126,96,132),
 top=Color3.fromRGB(255,150,110),bot=Color3.fromRGB(72,64,116),fog=Color3.fromRGB(196,132,148),
 fs=22,fe=370,clock=18.1,lat=32,bloom=1.18,bsize=60,thresh=0.72,sat=0.22,con=0.18,
 tint=Color3.fromRGB(255,198,186),ray=0.80,haze=1.1,density=0.36,
 atmCol=Color3.fromRGB(228,140,140),sun=Color3.fromRGB(255,166,112)})
P("bluehour","蓝调",{bright=1.05,amb=Color3.fromRGB(48,66,112),out=Color3.fromRGB(62,84,138),
 top=Color3.fromRGB(112,150,224),bot=Color3.fromRGB(40,52,102),fog=Color3.fromRGB(86,110,168),
 fs=24,fe=330,clock=19.3,lat=38,bloom=1.05,bsize=58,thresh=0.68,sat=0.10,con=0.22,
 tint=Color3.fromRGB(190,214,255),ray=0.34,haze=0.9,density=0.32,
 atmCol=Color3.fromRGB(96,132,198),sun=Color3.fromRGB(150,190,255)})
P("night","夜靛",{bright=0.78,amb=Color3.fromRGB(38,52,84),out=Color3.fromRGB(46,62,96),
 top=Color3.fromRGB(92,128,196),bot=Color3.fromRGB(28,40,74),fog=Color3.fromRGB(40,58,96),
 fs=18,fe=310,clock=23.4,lat=40,bloom=1.38,bsize=66,thresh=0.60,sat=-0.04,con=0.24,
 tint=Color3.fromRGB(186,214,255),ray=0.10,haze=0.6,density=0.22,
 atmCol=Color3.fromRGB(86,124,190),sun=Color3.fromRGB(150,200,255)})
P("bloodmoon","血月",{bright=0.92,amb=Color3.fromRGB(72,30,38),out=Color3.fromRGB(98,38,46),
 top=Color3.fromRGB(192,58,62),bot=Color3.fromRGB(52,16,28),fog=Color3.fromRGB(122,36,44),
 fs=16,fe=280,clock=0.6,lat=44,bloom=1.55,bsize=70,thresh=0.56,sat=0.30,con=0.30,
 tint=Color3.fromRGB(255,170,164),ray=0.20,haze=1.0,density=0.38,
 atmCol=Color3.fromRGB(182,54,62),sun=Color3.fromRGB(255,96,84)})
P("aurora","极光",{bright=1.38,amb=Color3.fromRGB(46,86,96),out=Color3.fromRGB(58,104,112),
 top=Color3.fromRGB(140,255,214),bot=Color3.fromRGB(112,86,180),fog=Color3.fromRGB(72,140,150),
 fs=20,fe=390,clock=21.6,lat=62,bloom=1.62,bsize=74,thresh=0.54,sat=0.36,con=0.20,
 tint=Color3.fromRGB(190,255,236),ray=0.24,haze=0.8,density=0.30,
 atmCol=Color3.fromRGB(110,230,196),sun=Color3.fromRGB(160,255,220)})
P("storm","雷暴",{bright=0.95,amb=Color3.fromRGB(46,52,66),out=Color3.fromRGB(58,64,80),
 top=Color3.fromRGB(96,108,132),bot=Color3.fromRGB(32,38,52),fog=Color3.fromRGB(62,72,90),
 fs=12,fe=210,clock=15.0,lat=36,bloom=0.70,bsize=48,thresh=0.80,sat=-0.18,con=0.32,
 tint=Color3.fromRGB(190,204,224),ray=0.06,haze=1.4,density=0.52,
 atmCol=Color3.fromRGB(78,92,112),sun=Color3.fromRGB(178,196,220)})
P("fogcity","雾都",{bright=1.10,amb=Color3.fromRGB(96,96,104),out=Color3.fromRGB(116,116,126),
 top=Color3.fromRGB(186,186,196),bot=Color3.fromRGB(92,92,104),fog=Color3.fromRGB(168,168,178),
 fs=6,fe=150,clock=8.4,lat=48,bloom=0.55,bsize=44,thresh=0.86,sat=-0.22,con=0.14,
 tint=Color3.fromRGB(214,214,222),ray=0.10,haze=1.6,density=0.62,
 atmCol=Color3.fromRGB(150,152,164),sun=Color3.fromRGB(220,218,208)})
P("snow","雪原",{bright=1.85,amb=Color3.fromRGB(142,158,180),out=Color3.fromRGB(176,192,212),
 top=Color3.fromRGB(226,240,255),bot=Color3.fromRGB(158,180,206),fog=Color3.fromRGB(216,232,248),
 fs=14,fe=260,clock=10.2,lat=58,bloom=0.95,bsize=56,thresh=0.78,sat=-0.12,con=0.12,
 tint=Color3.fromRGB(232,244,255),ray=0.28,haze=1.1,density=0.40,
 atmCol=Color3.fromRGB(200,224,246),sun=Color3.fromRGB(236,246,255)})
P("neon","霓虹",{bright=1.20,amb=Color3.fromRGB(54,28,86),out=Color3.fromRGB(72,36,110),
 top=Color3.fromRGB(186,72,220),bot=Color3.fromRGB(30,18,72),fog=Color3.fromRGB(72,30,110),
 fs=14,fe=290,clock=22.2,lat=34,bloom=1.95,bsize=82,thresh=0.42,sat=0.48,con=0.28,
 tint=Color3.fromRGB(226,170,255),ray=0.30,haze=1.0,density=0.34,
 atmCol=Color3.fromRGB(140,60,190),sun=Color3.fromRGB(255,104,210)})
P("volcano","火山",{bright=1.30,amb=Color3.fromRGB(78,40,28),out=Color3.fromRGB(104,52,34),
 top=Color3.fromRGB(220,96,42),bot=Color3.fromRGB(56,22,18),fog=Color3.fromRGB(140,54,30),
 fs=10,fe=200,clock=16.8,lat=26,bloom=1.45,bsize=68,thresh=0.58,sat=0.34,con=0.34,
 tint=Color3.fromRGB(255,186,140),ray=0.36,haze=1.5,density=0.56,
 atmCol=Color3.fromRGB(212,84,40),sun=Color3.fromRGB(255,132,64)})
P("abyss","深海",{bright=0.85,amb=Color3.fromRGB(16,52,70),out=Color3.fromRGB(20,64,84),
 top=Color3.fromRGB(36,120,148),bot=Color3.fromRGB(8,32,54),fog=Color3.fromRGB(14,64,88),
 fs=8,fe=170,clock=13.5,lat=12,bloom=1.10,bsize=60,thresh=0.66,sat=0.16,con=0.26,
 tint=Color3.fromRGB(140,220,240),ray=0.14,haze=0.8,density=0.58,
 atmCol=Color3.fromRGB(24,104,136),sun=Color3.fromRGB(96,200,224)})
P("sakura","樱花",{bright=1.95,amb=Color3.fromRGB(140,112,130),out=Color3.fromRGB(176,140,158),
 top=Color3.fromRGB(255,206,220),bot=Color3.fromRGB(150,120,148),fog=Color3.fromRGB(240,196,212),
 fs=22,fe=360,clock=9.6,lat=36,bloom=1.05,bsize=58,thresh=0.74,sat=0.24,con=0.10,
 tint=Color3.fromRGB(255,226,236),ray=0.52,haze=0.9,density=0.28,
 atmCol=Color3.fromRGB(248,186,206),sun=Color3.fromRGB(255,224,214)})
print("[界光] seg02 ok / 15 套预设 / 每套 20 项参数")
-- 段03：后处理栈（可重入）+ 自有天空 + 逐项开关
local function makeFX(cls)
    local o = nil
    pcall(function() o = Instance.new(cls) o.Parent = L end)
    return o
end
function LM.installFX()
    for _, o in ipairs({LM.bloom,LM.cc,LM.rays,LM.dof,LM.atm,LM.blur}) do
        pcall(function() if o then o:Destroy() end end)
    end
    LM.bloom,LM.cc,LM.rays,LM.dof,LM.atm,LM.blur = nil,nil,nil,nil,nil,nil
    pcall(function() if LM.sky then LM.sky:Destroy() LM.sky = nil end end)
    pcall(function() L.GlobalShadows = LM.shadows end)
    pcall(function() L.Technology = Enum.Technology.ShadowMap end)
    if not LM.oldSky then
        pcall(function()
            for _, c in ipairs(L:GetChildren()) do
                if c:IsA("Sky") then LM.oldSky = c c.Parent = nil break end
            end
        end)
    end
    pcall(function()
        LM.sky = Instance.new("Sky") LM.sky.Parent = L
        LM.sky.CelestialBodiesShown = true
        LM.sky.SunAngularSize = 13 LM.sky.MoonAngularSize = 10
        LM.sky.StarCount = 4200
    end)
    LM.bloom = makeFX("BloomEffect")
    LM.cc    = makeFX("ColorCorrectionEffect")
    LM.rays  = makeFX("SunRaysEffect")
    LM.dof   = makeFX("DepthOfFieldEffect")
    LM.atm   = makeFX("Atmosphere")
    LM.blur  = makeFX("BlurEffect")
    pcall(function() if LM.rays then LM.rays.Spread = 0.42 end end)
    pcall(function() if LM.dof then LM.dof.NearIntensity = 0 end end)
    pcall(function() if LM.blur then LM.blur.Size = 0 end end)
end
function LM.syncFXSwitches()
    pcall(function() if LM.bloom then LM.bloom.Enabled = LM.fxOn.bloom end end)
    pcall(function() if LM.cc then LM.cc.Enabled = LM.fxOn.cc end end)
    pcall(function() if LM.rays then LM.rays.Enabled = LM.fxOn.rays end end)
    pcall(function() if LM.dof then LM.dof.Enabled = LM.fxOn.dof end end)
    pcall(function() if LM.atm then LM.atm.Enabled = LM.fxOn.atm end end)
    pcall(function() if LM.blur then LM.blur.Enabled = LM.fxOn.blur end end)
    pcall(function() L.GlobalShadows = LM.shadows end)
end
print("[界光] seg03 ok / Bloom·调色·日晕·景深·大气·模糊 / 逐项开关")
-- 段04：apply 平滑过渡 + 逐项倍率 + 自定义预设 + 轮播
function LM.apply(name, dur)
    local p = LM.presets[name] or LM.custom[name]
    if not p then print("[界光] 未知预设：" .. tostring(name)) return end
    LM.mode = name
    local d, m, fx = dur or 0.9, LM.mods, LM.fxOn
    tw(L,"Brightness",p.bright*m.bright,d)      tw(L,"Ambient",p.amb,d)
    tw(L,"OutdoorAmbient",p.out,d)              tw(L,"ColorShift_Top",p.top,d)
    tw(L,"ColorShift_Bottom",p.bot,d)
    if fx.fog then
        tw(L,"FogColor",p.fog,d) tw(L,"FogStart",p.fs,d) tw(L,"FogEnd",p.fe*m.fog,d)
    end
    tw(L,"ClockTime",p.clock,d) LM.clock = p.clock
    tw(L,"GeographicLatitude",p.lat,d)
    tw(L,"ExposureCompensation",m.expose,d)
    if LM.bloom then
        tw(LM.bloom,"Intensity",p.bloom*m.bloom,d) tw(LM.bloom,"Size",p.bsize,d)
        tw(LM.bloom,"Threshold",p.thresh,d)
    end
    if LM.cc then
        tw(LM.cc,"Saturation",p.sat*m.sat,d) tw(LM.cc,"Contrast",p.con*m.con,d)
        tw(LM.cc,"TintColor",p.tint,d)
    end
    if LM.rays then tw(LM.rays,"Intensity",p.ray*m.ray,d) end
    if LM.dof then tw(LM.dof,"FarIntensity",0.14*m.dof,d) end
    if LM.atm then
        tw(LM.atm,"Haze",p.haze,d) tw(LM.atm,"Density",p.density*m.atm,d)
        tw(LM.atm,"Color",p.atmCol,d)
    end
    if LM.blur then tw(LM.blur,"Size",m.blur*24,d) end
    pcall(function() if LM.sunBall then LM.sunBall.Color = p.sun end end)
    pcall(LM.syncFXSwitches)
    pcall(SU.refreshAll)
end
function LM.setMod(k, v)
    if LM.mods[k] == nil then return end
    LM.mods[k] = clamp(tonumber(v) or 1, 0, 3)
    pcall(function() LM.apply(LM.mode, 0.3) end)
end
function LM.toggleFX(k)
    if LM.fxOn[k] == nil then return end
    LM.fxOn[k] = not LM.fxOn[k]
    pcall(function() LM.apply(LM.mode, 0.3) end)
end
function LM.saveCustom(slot)
    local p = LM.presets[LM.mode] or LM.custom[LM.mode]
    if not p then return end
    local copy = {}
    for k, v in pairs(p) do copy[k] = v end
    for k, v in pairs(LM.mods) do if k == "bright" then copy.bright = p.bright*v end end
    copy.label = "自定义 " .. tostring(slot)
    LM.custom[tostring(slot)] = copy
    print("[界光] 已存自定义槽 " .. tostring(slot))
end
function LM.cycleStep()
    local o = LM.presetOrder
    if not o or #o == 0 then return end
    local i = 1
    for j, k in ipairs(o) do if k == LM.mode then i = j end end
    pcall(function() LM.apply(o[(i % #o) + 1], 1.2) end)
end
function _G.LumenSet(name) pcall(function() LM.apply(name) end) end
function _G.LumenSave(s) pcall(function() LM.saveCustom(s or "1") end) end
function _G.LumenLoad(s) pcall(function() LM.apply(tostring(s or "1")) end) end
print("[界光] seg04 ok / apply 逐项倍率 / 自定义槽 / 15 套轮播")
-- 段05：本地物理启动演出 A —— workspace 真 3D 建件
function LM.stage(txt, p)
    pcall(function() if SU.stage then SU.stage(txt, p) end end)
end
function LM.finishIntro()
    if LM.introDone then return end
    LM.introDone = true
    pcall(function() if LM.introRig then LM.introRig:Destroy() LM.introRig = nil end end)
end
function LM.buildIntro()
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local f = hrp.CFrame.LookVector
    local flat = Vector3.new(f.X, 0, f.Z)
    if flat.Magnitude < 0.01 then flat = Vector3.new(0,0,-1) end
    local base = hrp.Position + flat.Unit*9 + Vector3.new(0,0.8,0)
    local rig = Instance.new("Model")
    rig.Name = "LumenIntroRig" rig.Parent = workspace
    LM.introRig = rig
    local D = { base=base, columns={}, motes={}, rings={}, prisms={}, shards={} }
    local function piece(cf, size, col, cls, shape, light, alpha)
        local p = Instance.new(cls)
        p.Size = size p.Color = col p.Material = NEON
        p.Anchored = true p.CanCollide = false p.Massless = true
        p.CFrame = cf p.Transparency = alpha or 1 p.Parent = rig
        if shape and cls == "Part" then p.Shape = shape end
        if light then
            pcall(function()
                local pl = Instance.new("PointLight")
                pl.Brightness = light pl.Range = 16 pl.Color = col pl.Shadows = true
                pl.Parent = p
            end)
        end
        return p
    end
    D.ground = piece(CFrame.new(base + Vector3.new(0,-1.4,0)), Vector3.new(2,0.04,2),
        C.violet, "Part", Enum.PartType.Cylinder, 0, 0.55)
    for i = 1, 16 do
        local a = math.rad(i*22.5)
        local h = 6.5 + noise(i,2)*4.5
        local from = base + Vector3.new(math.cos(a)*(5+noise(i,3)*4), 8+noise(i,4)*7,
            math.sin(a)*(5+noise(i,5)*4))
        local p = piece(CFrame.new(from), Vector3.new(0.7,h,0.7),
            i%3==0 and C.ice or (i%3==1 and C.violet or C.sun),
            "Part", Enum.PartType.Cylinder, (i%4==0) and 1.4 or 0, 1)
        local goal = CFrame.new(base + Vector3.new(math.cos(a)*3.6, h*0.42-1.0, math.sin(a)*3.6))
        table.insert(D.columns, { p=p, goal=goal, batch=(i%2)+1, a=a })
    end
    for i = 1, 24 do
        local a = math.rad(i*15)
        local from = base + Vector3.new(math.cos(a)*(3+noise(i,6)*6), 7+noise(i,7)*7,
            math.sin(a)*(3+noise(i,8)*6))
        local p = piece(CFrame.new(from), Vector3.new(0.26,0.26,0.26),
            i%3==0 and C.gold or (i%3==1 and C.ice or C.mint),
            "Part", Enum.PartType.Ball, (i%3==0) and 1.8 or 0, 1)
        local mid = CFrame.new(base + Vector3.new(math.cos(a)*4.6,-0.9,math.sin(a)*4.6))
        local goal = CFrame.new(base + Vector3.new(math.cos(a)*2.0,1.4+noise(i,9)*2.2,
            math.sin(a)*2.0))
        table.insert(D.motes, { p=p, mid=mid, goal=goal, a=a, batch=(i%2)+1 })
    end
    for layer = 1, 3 do
        for k = 1, 12 do
            local a = math.rad(k*30 + layer*12)
            local r0 = 12 + layer*3
            local p = piece(CFrame.new(base + Vector3.new(math.cos(a)*r0,1.0+layer*1.4,
                math.sin(a)*r0)) * CFrame.Angles(0,-a,0), Vector3.new(1.1,0.16,2.2),
                layer==2 and C.rose or (layer==3 and C.ice or C.violet),
                "WedgePart", nil, 0, 1)
            local r1 = 2.6 + layer*0.7
            local goal = CFrame.new(base + Vector3.new(math.cos(a)*r1,1.2+layer*0.9,
                math.sin(a)*r1)) * CFrame.Angles(0,-a+1.2,0)
            table.insert(D.rings, { p=p, goal=goal, layer=layer, a=a })
        end
    end
    D.core = piece(CFrame.new(base + Vector3.new(0,-2.6,0)), Vector3.new(1.6,1.6,1.6),
        C.sun, "Part", Enum.PartType.Ball, 3.2, 1)
    for i = 1, 8 do
        local a = math.rad(i*45)
        local p = piece(CFrame.new(base + Vector3.new(0,-2.6,0)), Vector3.new(0.34,0.9,0.34),
            i%2==0 and C.ice or C.rose, "WedgePart", nil, 0, 1)
        local goal = CFrame.new(base + Vector3.new(math.cos(a)*2.2,0.9,math.sin(a)*2.2))
            * CFrame.Angles(0,-a,math.rad(20))
        table.insert(D.prisms, { p=p, goal=goal, a=a })
    end
    return D
end
print("[界光] seg05 ok / 16 光柱·24 光球·36 环段·棱核八棱 / 全在 workspace")
-- 段06：本地物理启动演出 B —— 五阶段时序
function LM.playIntro3D(done)
    local D = LM.buildIntro()
    if not D then LM.finishIntro() pcall(done) return end
    local base = D.base
    local ok = pcall(function()
        LM.stage("> 校准光照场 · 压暗环境", 0.04)
        tw(L,"Brightness",0.12,0.34) tw(L,"FogEnd",70,0.34)
        TS:Create(D.ground, TweenInfo.new(0.70, Enum.EasingStyle.Quart), {
            Size = Vector3.new(30,0.04,30), Transparency = 0.72
        }):Play()
        for batch = 1, 2 do
            local off = (batch-1)*0.34
            Tk.delay(0.12+off, function()
                pcall(function()
                    LM.stage("> 光柱下坠 · 第 " .. batch .. " 批", 0.10+batch*0.13)
                    for _, e in ipairs(D.columns) do
                        if e.batch == batch then
                            TS:Create(e.p, TweenInfo.new(0.62, Enum.EasingStyle.Bounce), {
                                CFrame = e.goal, Transparency = 0.58
                            }):Play()
                        end
                    end
                    for _, e in ipairs(D.motes) do
                        if e.batch == batch then
                            TS:Create(e.p, TweenInfo.new(0.64, Enum.EasingStyle.Bounce), {
                                CFrame = e.mid, Transparency = 0
                            }):Play()
                        end
                    end
                end)
            end)
            Tk.delay(0.76+off, function()
                pcall(function()
                    for _, e in ipairs(D.motes) do
                        if e.batch == batch then
                            local up = CFrame.new(e.mid.Position + Vector3.new(0,0.8,0))
                            TS:Create(e.p, TweenInfo.new(0.20, Enum.EasingStyle.Back),
                                {CFrame = up}):Play()
                        end
                    end
                end)
            end)
        end
        Tk.delay(0.96, function()
            pcall(function()
                LM.stage("> 收拢光环 · 棱核裂变", 0.46)
                for _, e in ipairs(D.rings) do
                    TS:Create(e.p, TweenInfo.new(0.56, Enum.EasingStyle.Quart), {
                        CFrame = e.goal, Transparency = 0.18
                    }):Play()
                end
                for _, e in ipairs(D.motes) do
                    TS:Create(e.p, TweenInfo.new(0.52, Enum.EasingStyle.Back),
                        {CFrame = e.goal}):Play()
                end
                for _, e in ipairs(D.prisms) do
                    TS:Create(e.p, TweenInfo.new(0.52, Enum.EasingStyle.Back), {
                        CFrame = e.goal, Transparency = 0
                    }):Play()
                end
                TS:Create(D.core, TweenInfo.new(0.48, Enum.EasingStyle.Bounce), {
                    CFrame = CFrame.new(base + Vector3.new(0,0.9,0)), Transparency = 0
                }):Play()
                pcall(function()
                    local pl = D.core:FindFirstChildOfClass("PointLight")
                    if pl then TS:Create(pl, TweenInfo.new(0.50),
                        {Brightness = 12, Range = 52}):Play() end
                end)
            end)
        end)
        Tk.delay(1.52, function()
            pcall(function()
                LM.stage("> 光源爆亮 · 接管全局光影", 0.78)
                LM.installFX() LM.apply("dawn", 0.7) LM.buildField()
                for i, e in ipairs(D.columns) do
                    local a = e.a
                    TS:Create(e.p, TweenInfo.new(0.50, Enum.EasingStyle.Quart), {
                        CFrame = e.goal + Vector3.new(math.cos(a)*9,5.0,math.sin(a)*9),
                        Size = Vector3.new(0.01,0.01,0.01), Transparency = 1
                    }):Play()
                end
                for i, e in ipairs(D.motes) do
                    local a = e.a
                    TS:Create(e.p, TweenInfo.new(0.50, Enum.EasingStyle.Quart), {
                        CFrame = e.goal + Vector3.new(math.cos(a)*7,4.2,math.sin(a)*7),
                        Size = Vector3.new(0.01,0.01,0.01), Transparency = 1
                    }):Play()
                end
                for _, e in ipairs(D.rings) do
                    TS:Create(e.p, TweenInfo.new(0.46), {Transparency = 1}):Play()
                end
                for _, e in ipairs(D.prisms) do
                    TS:Create(e.p, TweenInfo.new(0.46), {Transparency = 1}):Play()
                end
                TS:Create(D.core, TweenInfo.new(0.48), {
                    Size = Vector3.new(0.01,0.01,0.01), Transparency = 1
                }):Play()
                TS:Create(D.ground, TweenInfo.new(0.55), {Transparency = 1}):Play()
            end)
        end)
        Tk.delay(2.30, function()
            LM.finishIntro() LM.on = true
            LM.stage("> 光影就绪 · 进入控制台", 1)
            pcall(done)
        end)
    end)
    if not ok then LM.finishIntro() pcall(done) end
end
function _G.LumenBoot()
    LM.introDone = false
    pcall(function() SU.ready = false end)
    pcall(function() if SU.resetLoader then SU.resetLoader() end end)
    Tk.spawn(function() pcall(function()
        LM.playIntro3D(function() pcall(SU.readyUp) end) end) end)
    Tk.delay(3.6, function() pcall(LM.finishIntro) end)
end
print("[界光] seg06 ok / 五阶段物理演出 / 加载层只做状态镜像")
-- 段07：常驻光场 —— 光柱 / 太阳 / 月亮 / 棱镜鳍 / 折射片 / 光尘 / 地面光印
function LM.buildField()
    pcall(function() if LM.field then LM.field:Destroy() end end)
    LM.field = Instance.new("Model")
    LM.field.Name = "LumenField" LM.field.Parent = workspace
    LM.pillars, LM.fins, LM.motes, LM.prisms = {}, {}, {}, {}
    local function fp(cf, size, col, cls, shape, alpha, solid)
        local p = Instance.new(cls)
        p.Size = size p.Color = col p.Material = NEON
        p.Anchored = true p.CanCollide = solid and true or false p.Massless = true
        p.CFrame = cf p.Transparency = alpha p.Parent = LM.field
        if shape and cls == "Part" then p.Shape = shape end
        return p
    end
    for i = 1, 6 do
        local p = fp(CFrame.new(), Vector3.new(2.4+noise(i,1)*2.2,28,2.4+noise(i,1)*2.2),
            i%2==0 and C.ice or C.sun, "Part", Enum.PartType.Cylinder, 0.78)
        table.insert(LM.pillars, { p=p, a=math.rad(i*60), r=7+noise(i,2)*9, ph=i*0.7 })
    end
    LM.sunBall = fp(CFrame.new(), Vector3.new(9,9,9), C.sun,
        "Part", Enum.PartType.Ball, 0.16)
    pcall(function()
        local pl = Instance.new("PointLight")
        pl.Brightness = 2.4 pl.Range = 170 pl.Color = C.sun pl.Shadows = true
        pl.Parent = LM.sunBall
    end)
    LM.moonBall = fp(CFrame.new(), Vector3.new(6.5,6.5,6.5), C.moon,
        "Part", Enum.PartType.Ball, 0.24)
    pcall(function()
        local pl = Instance.new("PointLight")
        pl.Brightness = 0.9 pl.Range = 90 pl.Color = C.moon pl.Shadows = true
        pl.Parent = LM.moonBall
    end)
    for i = 1, 4 do
        local p = Instance.new("WedgePart")
        p.Size = Vector3.new(1.0,9.5,5.2) p.Color = C.lift p.Material = SMOOTH
        p.Anchored = true p.CanCollide = true p.Transparency = 0.10
        p.Parent = LM.field
        table.insert(LM.fins, { p=p, a=math.rad(i*90+20), r=18 })
    end
    for i = 1, 7 do
        local a = math.rad(i*(360/7))
        local p = fp(CFrame.new(), Vector3.new(0.12,3.2,1.6),
            i%2==0 and C.rose or C.ice, "WedgePart", nil, 0.42)
        table.insert(LM.prisms, { p=p, a=a, r=24 })
    end
    for i = 1, 12 do
        local p = fp(CFrame.new(), Vector3.new(0.22,0.22,0.22),
            i%3==0 and C.gold or (i%3==1 and C.ice or C.mint),
            "Part", Enum.PartType.Ball, 0.26)
        table.insert(LM.motes, { p=p, ph=i*0.63, r=4+noise(i,3)*11 })
    end
    LM.ground = fp(CFrame.new(), Vector3.new(34,0.03,34), C.violet,
        "Part", Enum.PartType.Cylinder, 0.88)
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    LM.anchor = hrp and hrp.Position or Vector3.new(0,3,0)
    pcall(LM.buildLights)
    pcall(LM.buildWeather)
    pcall(SU.flare)
end
print("[界光] seg07 ok / 光柱·太阳·月亮·投影鳍·折射片·光尘 / 全预建")
-- 段08：三类真光源 —— PointLight / SpotLight 光锥 / SurfaceLight 反照 + 天气粒子
function LM.buildLights()
    if not LM.field then return end
    pcall(function()
        local anchor = Instance.new("Part")
        anchor.Name = "LightRig" anchor.Size = Vector3.new(0.2,0.2,0.2)
        anchor.Anchored = true anchor.CanCollide = false anchor.Transparency = 1
        anchor.Parent = LM.field
        LM.lightRig = anchor
        local sp = Instance.new("SpotLight")
        sp.Name = "VolumeSpot" sp.Brightness = 3.2 sp.Range = 90
        sp.Angle = math.rad(42) sp.Face = Enum.NormalId.Bottom
        sp.Color = C.ice sp.Shadows = true sp.Parent = anchor
        LM.spot = sp
        local su = Instance.new("SurfaceLight")
        su.Name = "BounceSurface" su.Brightness = 1.1 su.Range = 34
        su.Face = Enum.NormalId.Top su.Color = C.sun su.Shadows = false
        su.Parent = LM.ground
        LM.surf = su
    end)
end
LM.WEATHER = {
    rain = { rate=260, speed=NumberRange and NumberRange.new(28,42) or 30,
        life=NumberRange and NumberRange.new(1.2,2.0) or 1.6,
        size=NumberSequence and NumberSequence.new(0.06,0.14) or 0.1,
        col=Color3.fromRGB(170,210,255), acc=-24, spread=6 },
    snow = { rate=140, speed=NumberRange and NumberRange.new(3,7) or 5,
        life=NumberRange and NumberRange.new(4,7) or 5.5,
        size=NumberSequence and NumberSequence.new(0.18,0.34) or 0.25,
        col=Color3.fromRGB(240,248,255), acc=-3, spread=24 },
    firefly = { rate=45, speed=NumberRange and NumberRange.new(1,3) or 2,
        life=NumberRange and NumberRange.new(3,6) or 4.5,
        size=NumberSequence and NumberSequence.new(0.12,0.26) or 0.2,
        col=Color3.fromRGB(190,255,150), acc=0.4, spread=60 },
    ash = { rate=110, speed=NumberRange and NumberRange.new(2,5) or 3,
        life=NumberRange and NumberRange.new(3,6) or 4.5,
        size=NumberSequence and NumberSequence.new(0.10,0.22) or 0.16,
        col=Color3.fromRGB(220,110,70), acc=0.8, spread=40 },
    petal = { rate=90, speed=NumberRange and NumberRange.new(2,6) or 4,
        life=NumberRange and NumberRange.new(3.5,6.5) or 5,
        size=NumberSequence and NumberSequence.new(0.16,0.32) or 0.24,
        col=Color3.fromRGB(255,186,214), acc=-1.2, spread=36 },
}
function LM.buildWeather()
    pcall(function()
        if not LM.field or LM.field:FindFirstChild("WeatherRig") then return end
        local rig = Instance.new("Part")
        rig.Name = "WeatherRig" rig.Size = Vector3.new(36,1,36)
        rig.Anchored = true rig.CanCollide = false rig.Transparency = 1
        rig.Parent = LM.field
        LM.weatherRig = rig LM.emitters = {}
        for name, w in pairs(LM.WEATHER) do
            pcall(function()
                local pe = Instance.new("ParticleEmitter")
                pe.Name = name pe.Parent = rig
                pe.Rate = 0 pe.Lifetime = w.life pe.Speed = w.speed
                pe.Size = w.size pe.Color = ColorSequence.new(w.col)
                pe.Acceleration = Vector3.new(LM.wind, w.acc, 0)
                pe.SpreadAngle = Vector2.new(w.spread, w.spread)
                pe.Rotation = NumberRange and NumberRange.new(0,360) or 0
                pe.LightEmission = (name == "firefly") and 0.8 or 0
                pe.Transparency = NumberSequence and NumberSequence.new({
                    NumberSequenceKeypoint.new(0,0.15),
                    NumberSequenceKeypoint.new(1,1)
                }) or 0.4
                pe.Enabled = false
                LM.emitters[name] = pe
            end)
        end
    end)
end
function LM.setWeather(name)
    LM.weather = name or "none"
    pcall(function()
        for k, pe in pairs(LM.emitters) do
            local on = (k == LM.weather)
            pe.Enabled = on
            pe.Rate = on and math.floor((LM.WEATHER[k].rate or 60)*LM.weatherRate) or 0
        end
    end)
end
function LM.setWeatherRate(v)
    LM.weatherRate = clamp(tonumber(v) or 1, 0.1, 3)
    pcall(function() LM.setWeather(LM.weather) end)
end
function LM.setWind(v)
    LM.wind = clamp(tonumber(v) or 0, -20, 20)
    pcall(function()
        for k, pe in pairs(LM.emitters) do
            pe.Acceleration = Vector3.new(LM.wind, LM.WEATHER[k].acc, 0)
        end
    end)
end
print("[界光] seg08 ok / Point+Spot+Surface 真光源 / 5 套真 ParticleEmitter 天气")
-- 段09：单 Heartbeat 总驱动 —— 时间推进 / 双天体 / 光场 / 天气 / 轮播
function LM.setAutoTime(v) LM.autoTime = v == true or v == 1 end
function LM.setTimeSpeed(v) LM.timeSpeed = clamp(tonumber(v) or 1, 0.05, 6) end
function LM.setClock(v)
    LM.clock = clamp(tonumber(v) or 12, 0, 24)
    pcall(function() L.ClockTime = LM.clock end)
end
function LM.setShadows(v)
    LM.shadows = v == true or v == 1
    pcall(function() L.GlobalShadows = LM.shadows end)
    pcall(function()
        for _, b in ipairs({LM.sunBall, LM.moonBall}) do
            if b then local pl = b:FindFirstChildOfClass("PointLight")
                if pl then pl.Shadows = LM.shadows end end
        end
        if LM.spot then LM.spot.Shadows = LM.shadows end
    end)
end
function LM.setDust(v)
    LM.dustOn = v == true or v == 1
    pcall(function() for _, e in ipairs(LM.motes) do e.p.Visible = LM.dustOn end end)
end
function LM.setFollow(v) LM.follow = v == true or v == 1 end
function LM.setSunSpeed(v) LM.sunSpeed = clamp(tonumber(v) or 1, 0.1, 3) end
function LM.resetAnchor()
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    LM.anchor = hrp and hrp.Position or Vector3.new(0,3,0)
end
LM.reg(RS.Heartbeat:Connect(function(dt)
    LM.acc = LM.acc + dt
    local step = 1 / LM.rate
    if LM.acc < step then return end
    local d = LM.acc
    LM.acc = 0
    LM.t = LM.t + d
    local t = LM.t
    if not LM.on or not LM.field then return end
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if LM.follow and hrp then
        LM.anchor = LM.anchor and LM.anchor:Lerp(hrp.Position, clamp(d*2.4,0,1)) or hrp.Position
    end
    local c = LM.anchor or Vector3.new(0,3,0)
    -- 时间推进：ClockTime 连续走，天体按真实时刻升降
    if LM.autoTime then
        LM.clock = (LM.clock + d*LM.timeSpeed*0.42) % 24
        pcall(function() L.ClockTime = LM.clock end)
    end
    local phase = (LM.clock/24)*math.pi*2
    pcall(function()
        local sa = phase*LM.sunSpeed + 0.6
        LM.sunBall.CFrame = CFrame.new(c + Vector3.new(
            math.cos(sa)*48, 20+math.sin(sa)*30, math.sin(sa)*48))
        local ma = sa + math.pi
        LM.moonBall.CFrame = CFrame.new(c + Vector3.new(
            math.cos(ma)*42, 20+math.sin(ma)*26, math.sin(ma)*42))
        local day = clamp(math.sin((LM.clock-6)/12*math.pi), 0, 1)
        local spl = LM.sunBall:FindFirstChildOfClass("PointLight")
        local mpl = LM.moonBall:FindFirstChildOfClass("PointLight")
        if spl then spl.Brightness = 0.7+2.0*day end
        if mpl then mpl.Brightness = 0.25+1.1*(1-day) end
        if LM.lightRig then
            LM.lightRig.CFrame = CFrame.new(c + Vector3.new(0, 26, 0))
        end
        if LM.weatherRig then
            LM.weatherRig.CFrame = CFrame.new(c + Vector3.new(0, 18, 0))
        end
    end)
    for _, e in ipairs(LM.pillars) do
        pcall(function()
            local sway = math.sin(t*0.5+e.ph)*1.5
            e.p.CFrame = CFrame.new(c.X+math.cos(e.a)*e.r+sway, c.Y+12,
                c.Z+math.sin(e.a)*e.r+sway*0.4)
                * CFrame.Angles(math.rad(9)*math.sin(t*0.3+e.ph), e.a,
                    math.rad(7)*math.cos(t*0.4+e.ph))
            e.p.Transparency = 0.72+0.11*math.sin(t*0.8+e.ph)
        end)
    end
    for _, e in ipairs(LM.fins) do
        pcall(function()
            e.p.CFrame = CFrame.new(c + Vector3.new(math.cos(e.a)*e.r, c.Y+4.2,
                math.sin(e.a)*e.r)) * CFrame.Angles(0,-e.a,
                math.rad(10)*math.sin(t*0.35+e.a))
        end)
    end
    for _, e in ipairs(LM.prisms) do
        pcall(function()
            e.p.Visible = LM.prismOn
            e.p.CFrame = CFrame.new(c + Vector3.new(math.cos(e.a+t*0.15)*e.r,
                c.Y+2.4+math.sin(t*0.6+e.a), math.sin(e.a+t*0.15)*e.r))
                * CFrame.Angles(0,-e.a+t*0.3, math.rad(14)*math.sin(t*0.5+e.a))
            e.p.Transparency = 0.36+0.16*math.sin(t*0.9+e.a)
        end)
    end
    for _, e in ipairs(LM.motes) do
        pcall(function()
            e.p.Visible = LM.dustOn
            local a = e.ph + t*0.34
            e.p.CFrame = CFrame.new(c + Vector3.new(math.cos(a)*e.r,
                1.4+2.2*(0.5+0.5*math.sin(a*1.7)), math.sin(a*1.3)*e.r))
            e.p.Transparency = 0.18+0.24*(0.5+0.5*math.sin(t*1.1+e.ph))
        end)
    end
    pcall(function()
        LM.ground.CFrame = CFrame.new(c + Vector3.new(0,c.Y-1.35,0))
        LM.ground.Size = Vector3.new(34+2*math.sin(t*0.3),0.03,34+2*math.sin(t*0.3))
        LM.ground.Transparency = 0.86+0.06*math.sin(t*0.5)
    end)
    if LM.cycle then
        LM.cycleT = LM.cycleT + d
        if LM.cycleT >= 9 then LM.cycleT = 0 pcall(LM.cycleStep) end
    end
end))
print("[界光] seg09 ok / 单连接 / 时间推进·双天体·光场·天气·轮播")
-- 段10：加载 HUD —— 半透明状态镜像层，中央留给 workspace 真 3D 演出
LoadGui = nil
local Bg, CodeText, BarFill, Radar, StatusTxt, LogLines = nil,nil,nil,nil,nil,{}
local function buildLoader()
    if not host then return end
    LoadGui = Instance.new("ScreenGui")
    LoadGui.Name = "SonicLoader" LoadGui.IgnoreGuiInset = true
    LoadGui.DisplayOrder = 9999 LoadGui.ResetOnSpawn = false
    if not pcall(function() LoadGui.Parent = host end) then LoadGui = nil return end
    Bg = Instance.new("Frame", LoadGui)
    Bg.Size = UDim2.fromScale(1,1) Bg.BackgroundColor3 = C.deep
    Bg.BackgroundTransparency = 0.58 Bg.BorderSizePixel = 0
    grad(Bg, Color3.fromRGB(18,10,34), Color3.fromRGB(4,6,14), 90)
    for i = 1, 9 do
        local h = Instance.new("Frame", Bg)
        h.Size = UDim2.new(1,0,0,1) h.Position = UDim2.new(0,0,i/10,0)
        h.BackgroundColor3 = C.violet h.BackgroundTransparency = 0.90 h.BorderSizePixel = 0
        local v = Instance.new("Frame", Bg)
        v.Size = UDim2.new(0,1,1,0) v.Position = UDim2.new(i/10,0,0,0)
        v.BackgroundColor3 = C.violet v.BackgroundTransparency = 0.90 v.BorderSizePixel = 0
    end
    Radar = Instance.new("Frame", Bg)
    Radar.Size = UDim2.new(1,0,0,2) Radar.Position = UDim2.new(0,0,-0.05,0)
    Radar.BackgroundColor3 = C.rose Radar.BorderSizePixel = 0
    Radar.BackgroundTransparency = 0.25
    local Avatar = Instance.new("Frame", Bg)
    Avatar.Size = UDim2.fromOffset(104,104) Avatar.Position = UDim2.new(1,-128,0,26)
    Avatar.BackgroundColor3 = C.card Avatar.BackgroundTransparency = 0.35
    corner(Avatar,52) stroke(Avatar,C.violet,2,0.15)
    local Inner = Instance.new("Frame", Avatar)
    Inner.Size = UDim2.fromOffset(66,66) Inner.Position = UDim2.fromOffset(19,19)
    Inner.BackgroundColor3 = C.violet Inner.BackgroundTransparency = 0.55
    corner(Inner,33) grad(Inner,C.violet,C.rose,45)
    local Scan = Instance.new("Frame", Avatar)
    Scan.Size = UDim2.new(1,0,0,2) Scan.BackgroundColor3 = C.ice
    Scan.BorderSizePixel = 0 Scan.BackgroundTransparency = 0.15
    TS:Create(Scan, TweenInfo.new(1.5, Enum.EasingStyle.Linear,
        Enum.EasingDirection.InOut, -1, true), {Position = UDim2.new(0,0,1,-2)}):Play()
    local Title = Instance.new("TextLabel", Bg)
    Title.Size = UDim2.new(1,0,0,54) Title.Position = UDim2.new(0,0,0.055,0)
    Title.BackgroundTransparency = 1 Title.Text = "S O N I C"
    Title.TextColor3 = C.text Title.Font = Enum.Font.Arcade Title.TextSize = 44
    Title.TextStrokeTransparency = 0.55 Title.TextStrokeColor3 = C.rose
    local Sub = Instance.new("TextLabel", Bg)
    Sub.Size = UDim2.new(1,0,0,20) Sub.Position = UDim2.new(0,0,0.055,52)
    Sub.BackgroundTransparency = 1 Sub.Text = "界 光  ·  L U M E N   E N G I N E"
    Sub.TextColor3 = C.violet Sub.Font = Enum.Font.Gotham Sub.TextSize = 12
    local Term = Instance.new("Frame", Bg)
    Term.Size = UDim2.fromOffset(340,92) Term.Position = UDim2.new(0,20,1,-128)
    Term.BackgroundColor3 = C.ink Term.BackgroundTransparency = 0.35
    corner(Term,10) stroke(Term,C.line,1,0.45)
    CodeText = Instance.new("TextLabel", Term)
    CodeText.Size = UDim2.new(1,-20,1,-14) CodeText.Position = UDim2.fromOffset(10,7)
    CodeText.BackgroundTransparency = 1 CodeText.Text = ""
    CodeText.TextColor3 = C.mint CodeText.Font = Enum.Font.Code
    CodeText.TextSize = 11 CodeText.TextXAlignment = Enum.TextXAlignment.Left
    CodeText.TextYAlignment = Enum.TextYAlignment.Top
    StatusTxt = Instance.new("TextLabel", Bg)
    StatusTxt.Size = UDim2.new(1,-40,0,20) StatusTxt.Position = UDim2.new(0,20,1,-32)
    StatusTxt.BackgroundTransparency = 1 StatusTxt.Text = "准 备 校 准 光 照 场"
    StatusTxt.TextColor3 = C.sub StatusTxt.Font = Enum.Font.Gotham
    StatusTxt.TextSize = 11 StatusTxt.TextXAlignment = Enum.TextXAlignment.Left
    local BarBg = Instance.new("Frame", Bg)
    BarBg.Size = UDim2.new(1,-40,0,5) BarBg.Position = UDim2.new(0,20,1,-14)
    BarBg.BackgroundColor3 = C.ink BarBg.BorderSizePixel = 0 corner(BarBg,3)
    BarFill = Instance.new("Frame", BarBg)
    BarFill.Size = UDim2.fromScale(0,1) BarFill.BorderSizePixel = 0
    corner(BarFill,3) grad(BarFill,C.violet,C.rose,0)
    TS:Create(Radar, TweenInfo.new(1.8, Enum.EasingStyle.Linear,
        Enum.EasingDirection.InOut, -1), {Position = UDim2.new(0,0,1,0)}):Play()
    LogLines = {}
end
function SU.stage(txt, p)
    pcall(function()
        if StatusTxt then StatusTxt.Text = tostring(txt):gsub("^>%s*", "") end
        if CodeText then
            table.insert(LogLines, tostring(txt))
            if #LogLines > 5 then table.remove(LogLines,1) end
            CodeText.Text = table.concat(LogLines,"\n")
        end
        if BarFill then tw(BarFill,"Size",UDim2.fromScale(clamp(p or 0,0,1),1),0.35) end
    end)
end
function SU.resetLoader()
    pcall(function() if LoadGui then LoadGui:Destroy() end end)
    buildLoader()
end
function SU.readyUp()
    if SU.ready then return end
    SU.ready = true
    pcall(function()
        local Flash = Instance.new("Frame", Bg)
        Flash.Size = UDim2.fromScale(1,1) Flash.BackgroundColor3 = C.text
        Flash.BackgroundTransparency = 0.85 Flash.BorderSizePixel = 0
        tw(Flash,"BackgroundTransparency",1,0.42)
        tw(Bg,"BackgroundTransparency",1,0.55)
        Tk.delay(0.58, function() pcall(function()
            if LoadGui then LoadGui:Destroy() end end) end)
    end)
    pcall(function() if SU.showMain then SU.showMain() end end)
end
buildLoader()
print("[界光] seg10 ok / 加载层只是状态 HUD / 主动画全在 workspace")
-- 段11：主窗框架 —— 玻璃渐变 / 悬浮球光环 / 顶栏 / 拖拽 / 缩放 / 最小化
MainGui, FloatGui, NavBar, ContentHolder = nil, nil, nil, nil
local Main, FloatBtn = nil, nil
if host then
    FloatGui = Instance.new("ScreenGui")
    FloatGui.Name = "SonicFloat" FloatGui.ResetOnSpawn = false
    FloatGui.IgnoreGuiInset = true
    pcall(function() FloatGui.Parent = host end)
    FloatBtn = Instance.new("TextButton", FloatGui)
    FloatBtn.Size = UDim2.fromOffset(52,52) FloatBtn.Position = UDim2.new(1,-72,0.5,0)
    FloatBtn.BackgroundColor3 = C.card FloatBtn.BorderSizePixel = 0
    FloatBtn.Text = "刺杀" FloatBtn.TextColor3 = C.text
    FloatBtn.Font = Enum.Font.GothamBold FloatBtn.TextSize = 18 FloatBtn.Visible = false
    corner(FloatBtn,26) grad(FloatBtn,C.violet,C.rose,45)
    stroke(FloatBtn,C.text,1.5,0.45)
    local Halo = Instance.new("Frame", FloatGui)
    Halo.Size = UDim2.fromOffset(64,64) Halo.Position = UDim2.new(1,-78,0.5,-6)
    Halo.BackgroundColor3 = C.violet Halo.BackgroundTransparency = 0.85
    Halo.BorderSizePixel = 0 Halo.Visible = false corner(Halo,32)
    TS:Create(Halo, TweenInfo.new(1.8, Enum.EasingStyle.Sine,
        Enum.EasingDirection.InOut, -1, true), {
        BackgroundTransparency = 0.55, Size = UDim2.fromOffset(72,72)
    }):Play()
    SU.Halo = Halo
    MainGui = Instance.new("ScreenGui")
    MainGui.Name = "SonicFinalUI" MainGui.ResetOnSpawn = false
    MainGui.IgnoreGuiInset = true
    pcall(function() MainGui.Parent = host end)
    Main = Instance.new("Frame", MainGui)
    Main.AnchorPoint = Vector2.new(0.5,0.5) Main.Position = UDim2.new(0.5,0,0.5,0)
    Main.Size = UDim2.fromOffset(576,392) Main.BackgroundColor3 = C.deep
    Main.BackgroundTransparency = 0.12 Main.BorderSizePixel = 0
    Main.ClipsDescendants = true Main.Visible = false
    corner(Main,16) stroke(Main,C.line,1.5,0.30)
    grad(Main, Color3.fromRGB(22,16,40), Color3.fromRGB(9,10,20), 120)
    local Glow = Instance.new("Frame", Main)
    Glow.Size = UDim2.new(1,0,0,2) Glow.BackgroundColor3 = C.violet
    Glow.BorderSizePixel = 0 Glow.BackgroundTransparency = 0.25
    grad(Glow,C.violet,C.rose,0)
    local TopBar = Instance.new("Frame", Main)
    TopBar.Size = UDim2.new(1,0,0,42) TopBar.BackgroundTransparency = 1
    local TitleTxt = Instance.new("TextLabel", TopBar)
    TitleTxt.Size = UDim2.fromOffset(180,42) TitleTxt.Position = UDim2.fromOffset(16,0)
    TitleTxt.BackgroundTransparency = 1 TitleTxt.Text = "S O N I C"
    TitleTxt.TextColor3 = C.text TitleTxt.Font = Enum.Font.Arcade
    TitleTxt.TextSize = 20 TitleTxt.TextXAlignment = Enum.TextXAlignment.Left
    SU.ModeTxt = Instance.new("TextLabel", TopBar)
    SU.ModeTxt.Size = UDim2.fromOffset(190,42) SU.ModeTxt.Position = UDim2.fromOffset(196,0)
    SU.ModeTxt.BackgroundTransparency = 1 SU.ModeTxt.Text = "界光 · 晨光"
    SU.ModeTxt.TextColor3 = C.violet SU.ModeTxt.Font = Enum.Font.Gotham
    SU.ModeTxt.TextSize = 11 SU.ModeTxt.TextXAlignment = Enum.TextXAlignment.Left
    local function topBtn(txt, x, col)
        local b = Instance.new("TextButton", TopBar)
        b.Size = UDim2.fromOffset(26,26) b.Position = UDim2.new(1,-x,0,8)
        b.BackgroundColor3 = C.card b.BackgroundTransparency = 0.35
        b.Text = txt b.TextColor3 = col b.Font = Enum.Font.GothamBold
        b.TextSize = 16 b.BorderSizePixel = 0 corner(b,8)
        return b
    end
    local CloseBtn, MinBtn, ZoomBtn = topBtn("×",36,C.rose), topBtn("−",68,C.text),
        topBtn("⤢",100,C.violet)
    NavBar = Instance.new("Frame", Main)
    NavBar.Size = UDim2.fromOffset(112,332) NavBar.Position = UDim2.fromOffset(10,50)
    NavBar.BackgroundTransparency = 1
    ContentHolder = Instance.new("Frame", Main)
    ContentHolder.Size = UDim2.new(1,-130,1,-60)
    ContentHolder.Position = UDim2.fromOffset(122,50)
    ContentHolder.BackgroundTransparency = 1
    SU.scale = 1
    local function applyScale()
        tw(Main,"Size",UDim2.fromOffset(576*SU.scale,392*SU.scale),0.32,
            Enum.EasingStyle.Back)
    end
    ZoomBtn.MouseButton1Click:Connect(function()
        SU.scale = (SU.scale == 1) and 1.16 or 1
        applyScale()
    end)
    local function toFloat()
        tw(Main,"Size",UDim2.fromOffset(40,40),0.30,Enum.EasingStyle.Back)
        Tk.delay(0.30, function()
            pcall(function()
                Main.Visible = false FloatBtn.Visible = true SU.Halo.Visible = true
                FloatBtn.Size = UDim2.fromOffset(0,0)
                tw(FloatBtn,"Size",UDim2.fromOffset(52,52),0.40,Enum.EasingStyle.Back)
            end)
        end)
    end
    CloseBtn.MouseButton1Click:Connect(toFloat)
    MinBtn.MouseButton1Click:Connect(toFloat)
    FloatBtn.MouseButton1Click:Connect(function()
        pcall(function()
            FloatBtn.Visible = false SU.Halo.Visible = false
            Main.Visible = true Main.Size = UDim2.fromOffset(0,0)
            Main.BackgroundTransparency = 0.12 applyScale()
        end)
    end)
    local dragging, dragInput, dragStart, startPos
    local function MakeDraggable(obj, target)
        obj.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false dragStart = input.Position startPos = target.Position
            end
        end)
        obj.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
        end)
        UIS.InputChanged:Connect(function(input)
            if input == dragInput and dragStart then
                local delta = input.Position - dragStart
                if math.abs(delta.X) > 3 or math.abs(delta.Y) > 3 then dragging = true end
                if dragging then
                    target.Position = UDim2.new(startPos.X.Scale,
                        startPos.X.Offset+delta.X, startPos.Y.Scale,
                        startPos.Y.Offset+delta.Y)
                end
            end
        end)
        UIS.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragStart, dragInput = nil, nil
            end
        end)
    end
    MakeDraggable(TopBar, Main)
    MakeDraggable(FloatBtn, FloatBtn)
end
function SU.showMain()
    pcall(function()
        if not Main or Main.Visible then return end
        Main.Visible = true Main.Size = UDim2.fromOffset(0,0)
        tw(Main,"Size",UDim2.fromOffset(576,392),0.46,Enum.EasingStyle.Back)
        tw(Main,"BackgroundTransparency",0.12,0.40)
    end)
end
print("[界光] seg11 ok / 主窗重做 / 8 页签留位 / 悬浮球呼吸光环")
-- 段12：模块工厂 A —— 页容器 / 分组头 / 数值行 / 按钮 / 开关
local function newPage(name)
    local p = Instance.new("ScrollingFrame", ContentHolder)
    p.Name = name p.Size = UDim2.fromScale(1,1)
    p.BackgroundTransparency = 1 p.BorderSizePixel = 0
    p.ScrollBarThickness = 2 p.ScrollBarImageColor3 = C.line
    p.CanvasSize = UDim2.new(0,0,0,0) p.Visible = false
    local lay = Instance.new("UIListLayout", p)
    lay.SortOrder = Enum.SortOrder.LayoutOrder lay.Padding = UDim.new(0,6)
    local pad = Instance.new("UIPadding", p)
    pad.PaddingLeft = UDim.new(0,4) pad.PaddingRight = UDim.new(0,6) pad.PaddingTop = UDim.new(0,4)
    return { f=p, h=6 }
end
local function add(page, h)
    local f = Instance.new("Frame", page.f)
    f.Size = UDim2.new(1,0,0,h) f.BackgroundColor3 = C.card
    f.BackgroundTransparency = 0.32 f.BorderSizePixel = 0
    corner(f,9) stroke(f,C.line,1,0.62)
    page.h = page.h + h + 6
    page.f.CanvasSize = UDim2.new(0,0,0,page.h+8)
    return f
end
local function label(parent, txt, x, w, h, size, col, bold, y)
    local t = Instance.new("TextLabel", parent)
    t.Size = UDim2.fromOffset(w,h) t.Position = UDim2.fromOffset(x,y or 0)
    t.BackgroundTransparency = 1 t.Text = txt t.TextColor3 = col or C.text
    t.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    t.TextSize = size or 11 t.TextXAlignment = Enum.TextXAlignment.Left
    return t
end
local function head(page, txt)
    local f = add(page,22)
    f.BackgroundTransparency = 1
    pcall(function() f:FindFirstChildOfClass("UIStroke").Transparency = 1 end)
    label(f,txt,6,360,22,11,C.violet,true)
end
local function stat(page, name, getv)
    local f = add(page,28)
    label(f,name,10,200,28,11,C.sub)
    local v = label(f,tostring(getv()),0,170,28,11,C.text,true)
    v.Position = UDim2.new(1,-182,0,0) v.TextXAlignment = Enum.TextXAlignment.Right
    local function rf() pcall(function() v.Text = tostring(getv()) end) end
    table.insert(SU.refreshers, rf)
end
local function btn(page, txt, cb, accent)
    local f = add(page,32)
    local b = Instance.new("TextButton", f)
    b.Size = UDim2.new(1,-12,0,26) b.Position = UDim2.fromOffset(6,3)
    b.BackgroundColor3 = accent or C.lift b.BackgroundTransparency = 0.25
    b.BorderSizePixel = 0 b.Text = txt b.TextColor3 = C.text
    b.Font = Enum.Font.GothamBold b.TextSize = 11 b.AutoButtonColor = false
    corner(b,7)
    local sc = Instance.new("UIScale", b)
    b.MouseEnter:Connect(function() tw(b,"BackgroundTransparency",0.02,0.18) end)
    b.MouseLeave:Connect(function() tw(b,"BackgroundTransparency",0.25,0.18) end)
    b.MouseButton1Down:Connect(function() tw(sc,"Scale",0.94,0.10) end)
    b.MouseButton1Up:Connect(function()
        tw(sc,"Scale",1,0.22,Enum.EasingStyle.Back) pcall(cb)
    end)
end
local function toggle(page, name, getv, setv)
    local f = add(page,30)
    label(f,name,12,220,30,11,C.text)
    local b = Instance.new("TextButton", f)
    b.Size = UDim2.fromOffset(64,22) b.Position = UDim2.new(1,-76,0,4)
    b.BackgroundColor3 = C.lift b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold b.TextSize = 10 b.AutoButtonColor = false
    corner(b,11)
    local function paint()
        local on = getv() == true or getv() == 1
        b.BackgroundColor3 = on and C.violet or C.lift
        b.TextColor3 = on and C.text or C.sub
        b.Text = on and "● 开" or "○ 关"
    end
    paint()
    b.MouseButton1Click:Connect(function()
        pcall(function() setv(not (getv() == true or getv() == 1)) paint() end)
    end)
    table.insert(SU.refreshers, paint)
end
SU.newPage, SU.add, SU.label = newPage, add, label
SU.head, SU.stat, SU.btn, SU.toggle = head, stat, btn, toggle
print("[界光] seg12 ok / 工厂 A / 卡片·数值行·按钮·开关")
-- 段13：模块工厂 B —— 滑块 / 分段 / 网格多选 / 状态刷新
-- 跨 chunk 绑定：段12 把工厂导出到 SU，这里取回当 upvalue 用
local add, label = SU.add, SU.label
local function slider(page, name, getv, setv)
    local f = add(page,42)
    local t = label(f,name,12,220,18,11,C.sub)
    local track = Instance.new("TextButton", f)
    track.Size = UDim2.new(1,-24,0,7) track.Position = UDim2.fromOffset(12,26)
    track.BackgroundColor3 = C.ink track.BorderSizePixel = 0 track.Text = ""
    corner(track,4)
    local fill = Instance.new("Frame", track)
    fill.Size = UDim2.fromScale(0.5,1) fill.BackgroundColor3 = C.violet
    fill.BorderSizePixel = 0 corner(fill,4) grad(fill,C.violet,C.rose,0)
    local dragging = false
    local function apply(x)
        local p = clamp((x-track.AbsolutePosition.X)/math.max(track.AbsoluteSize.X,1),0,1)
        fill.Size = UDim2.fromScale(p,1)
        pcall(function() setv(p) t.Text = name .. "  " .. math.floor(p*100) .. "%" end)
    end
    track.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
            or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true apply(i.Position.X) end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement
            or i.UserInputType == Enum.UserInputType.Touch) then apply(i.Position.X) end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
            or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
end
local function seg(page, name, opts, getv, setv)
    local f = add(page,52)
    label(f,name,12,220,18,11,C.sub)
    local group = {}
    for i, o in ipairs(opts) do
        local b = Instance.new("TextButton", f)
        b.Size = UDim2.new(1/#opts,-8,0,26)
        b.Position = UDim2.new((i-1)/#opts,4,0,22)
        b.BackgroundColor3 = C.lift b.BackgroundTransparency = 0.25
        b.BorderSizePixel = 0 b.Text = o[1] b.TextColor3 = C.sub
        b.Font = Enum.Font.GothamBold b.TextSize = 10 b.AutoButtonColor = false
        corner(b,7)
        local function paint()
            local on = getv() == o[2]
            b.BackgroundColor3 = on and C.violet or C.lift
            b.TextColor3 = on and C.text or C.sub
            b.BackgroundTransparency = on and 0.05 or 0.25
        end
        paint()
        b.MouseButton1Click:Connect(function()
            pcall(function() setv(o[2]) end)
            for _, g in ipairs(group) do g() end
            pcall(SU.refreshAll)
        end)
        table.insert(group, paint)
        table.insert(SU.refreshers, paint)
    end
end
local function grid(page, opts, cols, getv, setv)
    local rows = math.ceil(#opts/cols)
    local f = add(page, rows*26+8)
    local group = {}
    for i, o in ipairs(opts) do
        local b = Instance.new("TextButton", f)
        b.Size = UDim2.new(1/cols,-8,0,22)
        b.Position = UDim2.new(((i-1)%cols)/cols,4,0,4+math.floor((i-1)/cols)*26)
        b.BackgroundColor3 = C.lift b.BackgroundTransparency = 0.30
        b.BorderSizePixel = 0 b.Text = o[1] b.TextColor3 = C.sub
        b.Font = Enum.Font.GothamBold b.TextSize = 10 b.AutoButtonColor = false
        corner(b,6)
        local function paint()
            local on = getv() == o[2]
            b.BackgroundColor3 = on and C.violet or C.lift
            b.TextColor3 = on and C.text or C.sub
            b.BackgroundTransparency = on and 0.05 or 0.30
        end
        paint()
        b.MouseButton1Click:Connect(function()
            pcall(function() setv(o[2]) end)
            for _, g in ipairs(group) do g() end
            pcall(SU.refreshAll)
        end)
        table.insert(group, paint)
        table.insert(SU.refreshers, paint)
    end
end
function SU.refreshAll()
    pcall(function() if SU.ModeTxt then
        local p = LM.presets[LM.mode] or LM.custom[LM.mode]
        SU.ModeTxt.Text = "界光 · " .. (p and p.label or LM.mode)
            .. (LM.on and "" or " · 已关")
    end end)
    for _, f in ipairs(SU.refreshers) do pcall(f) end
end
SU.slider, SU.seg, SU.grid = slider, seg, grid
print("[界光] seg13 ok / 工厂 B / 滑块·分段·网格·状态刷新")
-- 段14：八页签 + 页① 光效（14 套全点）+ 页② 演出
LM.spotOn, LM.surfOn, LM.moonOn = true, true, true
LM.spotPower, LM.surfPower = 3.2, 1.1
function LM.setSpot(v)
    LM.spotOn = v == true or v == 1
    pcall(function() if LM.spot then LM.spot.Enabled = LM.spotOn end end)
end
function LM.setSurf(v)
    LM.surfOn = v == true or v == 1
    pcall(function() if LM.surf then LM.surf.Enabled = LM.surfOn end end)
end
function LM.setMoon(v)
    LM.moonOn = v == true or v == 1
    pcall(function() if LM.moonBall then LM.moonBall.Visible = LM.moonOn end end)
end
function LM.setSpotPower(v)
    LM.spotPower = clamp(tonumber(v) or 3, 0, 12)
    pcall(function() if LM.spot then LM.spot.Brightness = LM.spotPower end end)
end
function LM.setSurfPower(v)
    LM.surfPower = clamp(tonumber(v) or 1, 0, 6)
    pcall(function() if LM.surf then LM.surf.Brightness = LM.surfPower end end)
end
local TABS = { {"光 效","light"},{"演 出","intro"},{"光 源","lamps"},
    {"天 气","weather"},{"时 间","time"},{"后 处 理","post"},
    {"场 景","scene"},{"系 统","sys"} }
if ContentHolder then
    local navHead = Instance.new("TextLabel", NavBar)
    navHead.Size = UDim2.new(1,0,0,20) navHead.BackgroundTransparency = 1
    navHead.Text = "界 光 控 制 台" navHead.TextColor3 = C.sub
    navHead.Font = Enum.Font.GothamBold navHead.TextSize = 9
    for i, t in ipairs(TABS) do
        local b = Instance.new("TextButton", NavBar)
        b.Size = UDim2.new(1,-4,0,32)
        b.Position = UDim2.fromOffset(2,24+(i-1)*37)
        b.BackgroundColor3 = C.card b.BackgroundTransparency = 0.42
        b.BorderSizePixel = 0 b.Text = "  " .. t[1]
        b.TextColor3 = C.sub b.Font = Enum.Font.Gotham
        b.TextSize = 11 b.TextXAlignment = Enum.TextXAlignment.Left
        b.AutoButtonColor = false corner(b,8)
        local bar = Instance.new("Frame", b)
        bar.Size = UDim2.fromOffset(3,20) bar.Position = UDim2.fromOffset(3,6)
        bar.BackgroundColor3 = C.rose bar.BorderSizePixel = 0 bar.Visible = false
        corner(bar,2)
        local page = SU.newPage(t[2])
        SU.pages[t[2]] = page
        SU.tabs[i] = { btn=b, bar=bar, page=page, key=t[2] }
        b.MouseEnter:Connect(function()
            if SU.cur ~= t[2] then tw(b,"BackgroundTransparency",0.14,0.18) end
        end)
        b.MouseLeave:Connect(function()
            if SU.cur ~= t[2] then tw(b,"BackgroundTransparency",0.42,0.18) end
        end)
        b.MouseButton1Click:Connect(function()
            SU.cur = t[2]
            for _, e in ipairs(SU.tabs) do
                local on = e.key == SU.cur
                e.page.f.Visible = on e.bar.Visible = on
                e.btn.BackgroundColor3 = on and C.lift or C.card
                e.btn.TextColor3 = on and C.text or C.sub
                e.btn.Font = on and Enum.Font.GothamBold or Enum.Font.Gotham
                e.btn.BackgroundTransparency = on and 0.10 or 0.42
            end
            pcall(SU.refreshAll)
        end)
    end
    SU.cur = "light"
    SU.pages.light.f.Visible = true
    SU.tabs[1].bar.Visible = true
    SU.tabs[1].btn.BackgroundColor3 = C.lift
    SU.tabs[1].btn.TextColor3 = C.text
    SU.tabs[1].btn.Font = Enum.Font.GothamBold
    SU.tabs[1].btn.BackgroundTransparency = 0.10
end
if SU.pages.light then
    local p = SU.pages.light
    SU.head(p,"十 五 套 光 影 预 设 · 点 即 切")
    local opts = {}
    for _, k in ipairs(LM.presetOrder) do
        table.insert(opts, { LM.presets[k].label, k })
    end
    SU.grid(p, opts, 3, function() return LM.mode end,
        function(v) pcall(_G.LumenSet, v) pcall(SU.refreshAll) end)
    SU.head(p,"实 时 状 态")
    SU.stat(p,"当前预设", function()
        local x = LM.presets[LM.mode] or LM.custom[LM.mode]
        return x and x.label or LM.mode end)
    SU.stat(p,"光影开关", function() return LM.on and "运行中" or "已关闭" end)
    SU.stat(p,"光柱 / 光尘 / 鳍", function()
        return #LM.pillars .. " / " .. #LM.motes .. " / " .. #LM.fins end)
    SU.stat(p,"天气 / 时刻", function()
        return LM.weather .. " / " .. math.floor(LM.clock*10)/10 .. "h" end)
    SU.btn(p,"上 一 套  ·  下 一 套 轮 播", function() pcall(LM.cycleStep) end, C.violet)
    SU.toggle(p,"自 动 轮 播（每 9 秒）", function() return LM.cycle end,
        function(v) LM.cycle = v == true or v == 1 end)
    SU.btn(p,"开 / 关 光 影", function()
        if LM.on then pcall(_G.LumenOff) else pcall(_G.LumenOn) end
        pcall(SU.refreshAll)
    end)
    SU.btn(p,"重 演 启 动 演 出", function() pcall(_G.LumenBoot) end)
end
if SU.pages.intro then
    local p = SU.pages.intro
    SU.head(p,"本 地 物 理 启 动 演 出")
    SU.stat(p,"主动画位置", function() return "workspace · 身前 9 格" end)
    SU.stat(p,"演出件", function() return "16 光柱 / 24 光球 / 36 环段" end)
    SU.stat(p,"真光源", function() return "光柱 4 + 光球 8 + 棱核 1" end)
    SU.btn(p,"重 放 完 整 演 出", function() pcall(_G.LumenBoot) end, C.violet)
    SU.btn(p,"仅 重 装 光 影 栈", function()
        pcall(function() LM.installFX() LM.apply(LM.mode,0.5) LM.buildField() end)
    end)
    SU.head(p,"说 明")
    SU.btn(p,"加载层只是状态 HUD", function()
        print("[界光] 主动画全部是真 3D workspace 零件，加载层不参与演出") end)
    SU.btn(p,"存 当 前 为 自 定 义 槽 1", function() pcall(_G.LumenSave,"1") end)
    SU.btn(p,"载 入 自 定 义 槽 1", function() pcall(_G.LumenLoad,"1") end)
end
print("[界光] seg14 ok / 8 页签 / 15 套预设全点 / 演出页")
-- 段15：页③ 光源 / 页④ 天气 / 页⑤ 时间
if SU.pages.lamps then
    local p = SU.pages.lamps
    SU.head(p,"三 类 真 光 源")
    SU.toggle(p,"PointLight 太阳", function() return LM.on end,
        function(v) if v then pcall(_G.LumenOn) else pcall(_G.LumenOff) end end)
    SU.toggle(p,"SpotLight 体积光锥", function() return LM.spotOn end,
        function(v) pcall(LM.setSpot,v) end)
    SU.toggle(p,"SurfaceLight 地面反照", function() return LM.surfOn end,
        function(v) pcall(LM.setSurf,v) end)
    SU.toggle(p,"月 亮 天 体", function() return LM.moonOn end,
        function(v) pcall(LM.setMoon,v) end)
    SU.toggle(p,"全 局 阴 影", function() return LM.shadows end,
        function(v) pcall(LM.setShadows,v) end)
    SU.head(p,"强 度")
    SU.slider(p,"光 锥 亮 度", function() return LM.spotPower/12 end,
        function(x) pcall(LM.setSpotPower, x*12) end)
    SU.slider(p,"反 照 亮 度", function() return LM.surfPower/6 end,
        function(x) pcall(LM.setSurfPower, x*6) end)
    SU.btn(p,"三 灯 全 开", function()
        pcall(LM.setSpot,true) pcall(LM.setSurf,true) pcall(LM.setMoon,true)
        pcall(SU.refreshAll)
    end, C.violet)
end
if SU.pages.weather then
    local p = SU.pages.weather
    SU.head(p,"真 ParticleEmitter 天 气")
    SU.grid(p, {{"无","none"},{"雨","rain"},{"雪","snow"},
        {"萤火","firefly"},{"灰烬","ash"},{"花瓣","petal"}}, 3,
        function() return LM.weather end,
        function(v) pcall(LM.setWeather,v) pcall(SU.refreshAll) end)
    SU.slider(p,"粒 子 密 度", function() return LM.weatherRate/3 end,
        function(x) pcall(LM.setWeatherRate, x*3) end)
    SU.slider(p,"风 向 / 风 力", function() return (LM.wind+20)/40 end,
        function(x) pcall(LM.setWind, x*40-20) end)
    SU.stat(p,"当前天气", function() return LM.weather end)
    SU.btn(p,"雷 暴 配 套（预设 + 雨）", function()
        pcall(_G.LumenSet,"storm") pcall(LM.setWeather,"rain")
        pcall(SU.refreshAll)
    end, C.violet)
    SU.btn(p,"雪 原 配 套（预设 + 雪）", function()
        pcall(_G.LumenSet,"snow") pcall(LM.setWeather,"snow")
        pcall(SU.refreshAll)
    end)
end
if SU.pages.time then
    local p = SU.pages.time
    SU.head(p,"时 间 推 进")
    SU.toggle(p,"ClockTime 自动推进", function() return LM.autoTime end,
        function(v) pcall(LM.setAutoTime,v) end)
    SU.slider(p,"推 进 速 度", function() return LM.timeSpeed/6 end,
        function(x) pcall(LM.setTimeSpeed, x*6) end)
    SU.seg(p,"直 选 时 刻", {{"晨 6","6"},{"午 12","12"},
        {"昏 18","18"},{"夜 23","23"}},
        function() return tostring(math.floor(LM.clock)) end,
        function(v) pcall(LM.setClock, tonumber(v)) end)
    SU.slider(p,"手 动 时 刻 0~24h", function() return LM.clock/24 end,
        function(x) pcall(LM.setClock, x*24) end)
    SU.slider(p,"太 阳 绕 行 速 度", function() return LM.sunSpeed/3 end,
        function(x) pcall(LM.setSunSpeed, x*3) end)
    SU.stat(p,"当前时刻", function()
        return tostring(math.floor(LM.clock*10)/10) .. " h" end)
    SU.btn(p,"时 刻 归 位 7.2h", function() pcall(LM.setClock,7.2) end)
end
print("[界光] seg15 ok / 三灯独立 / 6 天气 / 时间推进双天体")
-- 段16：页⑥ 后处理 / 页⑦ 场景 / 页⑧ 系统
if SU.pages.post then
    local p = SU.pages.post
    SU.head(p,"后 处 理 逐 项 开 关")
    local switches = {
        {"Bloom 辉光","bloom"},{"ColorCorrection 调色","cc"},
        {"SunRays 日晕","rays"},{"DepthOfField 景深","dof"},
        {"Atmosphere 大气","atm"},{"BlurEffect 模糊","blur"},{"雾 Fog","fog"},
    }
    for _, s in ipairs(switches) do
        local k = s[2]
        SU.toggle(p, s[1], function() return LM.fxOn[k] end,
            function(v) pcall(function()
                LM.fxOn[k] = v == true or v == 1
                LM.apply(LM.mode,0.3)
            end) end)
    end
    SU.head(p,"逐 项 倍 率")
    SU.slider(p,"Bloom 强 度", function() return LM.mods.bloom/3 end,
        function(x) pcall(LM.setMod,"bloom",x*3) end)
    SU.slider(p,"日 晕 强 度", function() return LM.mods.ray/3 end,
        function(x) pcall(LM.setMod,"ray",x*3) end)
    SU.slider(p,"大 气 密 度", function() return LM.mods.atm/3 end,
        function(x) pcall(LM.setMod,"atm",x*3) end)
    SU.slider(p,"模 糊 量", function() return LM.mods.blur/3 end,
        function(x) pcall(LM.setMod,"blur",x*3) end)
    SU.slider(p,"雾 距", function() return LM.mods.fog/3 end,
        function(x) pcall(LM.setMod,"fog",x*3) end)
    SU.slider(p,"亮 度", function() return LM.mods.bright/3 end,
        function(x) pcall(LM.setMod,"bright",x*3) end)
    SU.slider(p,"饱 和 度", function() return LM.mods.sat/3 end,
        function(x) pcall(LM.setMod,"sat",x*3) end)
    SU.slider(p,"对 比 度", function() return LM.mods.con/3 end,
        function(x) pcall(LM.setMod,"con",x*3) end)
    SU.btn(p,"全 部 倍 率 归 中", function()
        for _, k in ipairs({"bloom","ray","dof","atm","fog","bright","sat","con"}) do
            LM.mods[k] = 1
        end
        LM.mods.blur = 0
        pcall(function() LM.apply(LM.mode,0.35) end)
    end, C.violet)
end
if SU.pages.scene then
    local p = SU.pages.scene
    SU.head(p,"场 景 与 跟 随")
    SU.toggle(p,"漂浮光尘", function() return LM.dustOn end,
        function(v) pcall(LM.setDust,v) end)
    SU.toggle(p,"走路平滑跟场", function() return LM.follow end,
        function(v) pcall(LM.setFollow,v) end)
    SU.toggle(p,"棱镜折射片", function() return LM.prismOn end,
        function(v) LM.prismOn = v == true or v == 1 end)
    SU.head(p,"实 时 数 值")
    SU.stat(p,"体积光柱", function() return #LM.pillars .. " 根" end)
    SU.stat(p,"光尘 / 投影鳍", function()
        return #LM.motes .. " / " .. #LM.fins end)
    SU.stat(p,"折射片 / 发射器", function()
        return #LM.prisms .. " / " .. tostring(#LM.presetOrder) .. " 预设" end)
    SU.btn(p,"重 设 光 场 锚 点", function() pcall(LM.resetAnchor) end)
    SU.btn(p,"重 建 整 个 光 场", function()
        pcall(LM.buildField) pcall(SU.refreshAll)
    end, C.violet)
end
if SU.pages.sys then
    local p = SU.pages.sys
    SU.head(p,"运 行 信 息")
    SU.stat(p,"预设", function()
        local x = LM.presets[LM.mode] or LM.custom[LM.mode]
        return x and x.label or LM.mode end)
    SU.stat(p,"强度倍率", function()
        return "x" .. tostring(math.floor(LM.mods.bloom*100)/100) end)
    SU.stat(p,"雾距倍率", function()
        return "x" .. tostring(math.floor(LM.mods.fog*100)/100) end)
    SU.stat(p,"天气 / 时刻", function()
        return LM.weather .. " / " .. math.floor(LM.clock*10)/10 .. "h" end)
    SU.head(p,"操 作")
    SU.btn(p,"打 印 完 整 配 置", function() pcall(_G.LumenCfg) end)
    SU.btn(p,"存 自 定 义 槽 1 / 2", function()
        pcall(_G.LumenSave,"1") pcall(_G.LumenSave,"2") end)
    SU.btn(p,"还 原 原 版 Lighting", function()
        pcall(_G.LumenOff) pcall(SU.refreshAll) end)
    SU.btn(p,"全 部 退 场", function() pcall(_G.LumenUnload) end, C.rose)
end
print("[界光] seg16 ok / 后处理 7 开关 + 9 滑条 / 场景 / 系统")
-- 段17：全局 API / 键位 / 退场还原
function _G.LumenOff()
    LM.on = false
    pcall(function() if LM.field then LM.field:Destroy() LM.field = nil end end)
    pcall(LM.restoreLighting)
    pcall(SU.refreshAll)
    print("[界光] 已关灯 · Lighting 恢复原状")
end
function _G.LumenOn()
    if LM.on and LM.field then return end
    LM.on = true
    pcall(LM.installFX)
    pcall(function() LM.apply(LM.mode,0.5) end)
    pcall(LM.buildField)
    pcall(LM.setWeather, LM.weather)
    pcall(SU.refreshAll)
end
function _G.LumenCfg()
    print("[界光] 预设=" .. LM.mode .. " 开=" .. tostring(LM.on)
        .. " 天气=" .. LM.weather .. " 时刻=" .. tostring(math.floor(LM.clock*10)/10)
        .. " 光柱=" .. #LM.pillars .. " 光尘=" .. #LM.motes
        .. " 鳍=" .. #LM.fins .. " 折射片=" .. #LM.prisms
        .. " 预设数=" .. #LM.presetOrder
        .. " Bloom=x" .. tostring(math.floor(LM.mods.bloom*100)/100)
        .. " 雾距=x" .. tostring(math.floor(LM.mods.fog*100)/100))
end
function _G.LumenUI(on)
    pcall(function() if MainGui then MainGui.Enabled = on == true or on == 1 end end)
end
LM.reg(UIS.InputBegan:Connect(function(inp, gp)
    if gp then return end
    local k = inp.KeyCode.Name
    if k == "J" then pcall(LM.cycleStep)
    elseif k == "K" then pcall(_G.LumenSet, "dusk")
    elseif k == "L" then pcall(_G.LumenSet, "night")
    elseif k == "N" then pcall(_G.LumenSet, "aurora")
    elseif k == "M" then pcall(_G.LumenBoot)
    elseif k == "H" then
        if LM.on then pcall(_G.LumenOff) else pcall(_G.LumenOn) end
    elseif k == "B" then pcall(LM.setAutoTime, not LM.autoTime)
    end
    pcall(SU.refreshAll)
end))
function _G.LumenUnload()
    pcall(_G.LumenOff)
    pcall(LM.finishIntro)
    for _, c in ipairs(LM.conns) do pcall(function() c:Disconnect() end) end
    LM.conns = {}
    for _, g in ipairs({LoadGui, MainGui, FloatGui}) do
        pcall(function() if g then g:Destroy() end end)
    end
    print("[界光] 已退场 / 全部 UI 与光影清空")
end
print("[界光] seg17 ok / 全局 API / J 轮播 K 昏 L 夜 N 极光 M 重演 H 开关 B 时间")
-- 段18：视觉润色 + 自动启动收口
function SU.flare()
    local done = false
    pcall(function()
        if not (LM.field and LM.sunBall) then return end
        if LM.field:FindFirstChild("SunFlare") then done = true return end
        local halo = Instance.new("Part")
        halo.Name = "SunFlare" halo.Size = Vector3.new(15,15,15)
        halo.Shape = Enum.PartType.Ball halo.Color = C.sun
        halo.Material = NEON halo.Transparency = 0.72
        halo.Anchored = true halo.CanCollide = false halo.Massless = true
        halo.CFrame = LM.sunBall.CFrame halo.Parent = LM.field
        local w = Instance.new("WeldConstraint")
        w.Part0 = LM.sunBall w.Part1 = halo w.Parent = LM.field
        TS:Create(halo, TweenInfo.new(2.4, Enum.EasingStyle.Sine,
            Enum.EasingDirection.InOut, -1, true), {
            Size = Vector3.new(19,19,19), Transparency = 0.50
        }):Play()
        for i, e in ipairs(LM.pillars) do
            local dot = Instance.new("Part")
            dot.Name = "PillarPool" dot.Size = Vector3.new(4.2,0.06,4.2)
            dot.Shape = Enum.PartType.Cylinder dot.Color = C.ice
            dot.Material = NEON dot.Transparency = 0.78
            dot.Anchored = true dot.CanCollide = false dot.Massless = true
            dot.CFrame = e.p.CFrame - Vector3.new(0,13.5,0)
            dot.Parent = LM.field
            local w2 = Instance.new("WeldConstraint")
            w2.Part0 = e.p w2.Part1 = dot w2.Parent = LM.field
            TS:Create(dot, TweenInfo.new(1.8+i*0.12, Enum.EasingStyle.Sine,
                Enum.EasingDirection.InOut, -1, true), {
                Size = Vector3.new(5.4,0.06,5.4), Transparency = 0.58
            }):Play()
        end
        done = true
    end)
    return done
end
local function uiPolish()
    pcall(function()
        for _, e in ipairs(SU.tabs) do
            if e.bar then
                TS:Create(e.bar, TweenInfo.new(1.6, Enum.EasingStyle.Sine,
                    Enum.EasingDirection.InOut, -1, true), {
                    BackgroundTransparency = 0.35
                }):Play()
            end
        end
        if SU.ModeTxt then
            TS:Create(SU.ModeTxt, TweenInfo.new(3.0, Enum.EasingStyle.Sine,
                Enum.EasingDirection.InOut, -1, true),
                {TextColor3 = C.rose}):Play()
        end
        if SU.Halo then
            TS:Create(SU.Halo, TweenInfo.new(2.2, Enum.EasingStyle.Sine,
                Enum.EasingDirection.InOut, -1, true), {
                Size = UDim2.fromOffset(78,78), BackgroundTransparency = 0.48
            }):Play()
        end
    end)
end
local oldBoot = _G.LumenBoot
function _G.LumenBoot()
    pcall(oldBoot)
    Tk.delay(3.2, function() pcall(SU.flare) end)
end
Tk.spawn(function()
    Tk.wait(3.0)
    if not SU.flare() then Tk.wait(2.0) pcall(SU.flare) end
    pcall(uiPolish)
end)
Tk.spawn(function() pcall(_G.LumenBoot) end)
Tk.delay(4.2, function() pcall(SU.readyUp) end)
print("[界光] seg18 ok / 18 段全功能就绪 / 太阳耀斑·落地光斑·选中条呼吸")
