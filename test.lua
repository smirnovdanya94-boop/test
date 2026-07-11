
-- ═══════════════════════════════════════════════════════════════
--  AETHER MOBILE — MM2 HvH Suite
--  Optimized for: Delta Mobile, Arceus X, Fluxus Mobile, Hydrogen
--  Usage: loadstring(game:HttpGet("YOUR_LINK"))()
-- ═══════════════════════════════════════════════════════════════

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera

local LP = Players.LocalPlayer
local Char = LP.Character or LP.CharacterAdded:Wait()
local Hum = Char:WaitForChild("Humanoid")
local HRP = Char:WaitForChild("HumanoidRootPart")

LP.CharacterAdded:Connect(function(c)
    Char = c
    Hum = c:WaitForChild("Humanoid")
    HRP = c:WaitForChild("HumanoidRootPart")
end)

-- ═══════════════════════════════════════════════════════════════
--  CONFIG
-- ═══════════════════════════════════════════════════════════════

local CFG = {
    ESP = false,
    KillAura = false,
    AutoFarm = false,
    AutoGrab = false,
    Fly = false,
    Bhop = false,
    Reach = false,
    Speed = 16,
    JumpPower = 50,
    KARange = 15,
    ReachDist = 20,
    ESPDist = 500,
    FlySpd = 50,
    BhopMax = 100,
    BhopInc = 5,
    BhopDec = 0.95
}

-- ═══════════════════════════════════════════════════════════════
--  UTILS
-- ═══════════════════════════════════════════════════════════════

local function Dist(a, b) return (a - b).Magnitude end

local function Near(maxD)
    local near, d = nil, maxD or 9e9
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local x = Dist(HRP.Position, p.Character.HumanoidRootPart.Position)
            if x < d then d, near = x, p end
        end
    end
    return near, d
end

local function Role(c)
    local r, col = "Innocent", Color3.fromRGB(0, 255, 136)
    for _, t in pairs(c:GetChildren()) do
        if t:IsA("Tool") then
            local n = t.Name:lower()
            if n:find("knife") then r, col = "Murderer", Color3.fromRGB(255, 60, 90)
            elseif n:find("gun") or n:find("revolver") then r, col = "Sheriff", Color3.fromRGB(0, 200, 255) end
        end
    end
    return r, col
end

local function Gun() for _, o in pairs(Workspace:GetDescendants()) do if (o:IsA("BasePart") or o:IsA("Tool")) and not o:IsDescendantOf(Char) then local n = o.Name:lower() if n:find("gun") or n:find("revolver") then return o end end end return nil end
local function Coin() for _, o in pairs(Workspace:GetDescendants()) do if o:IsA("BasePart") and (o.Name:lower():find("coin") or o.Name:lower():find("credit")) then return o end end return nil end
local function Tool() return Char:FindFirstChildOfClass("Tool") or LP.Backpack:FindFirstChildOfClass("Tool") end

local function Use(t)
    if t then
        if t.Parent ~= Char then Hum:EquipTool(t) task.wait(0.05) end
        t:Activate()
    end
end

-- ═══════════════════════════════════════════════════════════════
--  ESP
-- ═══════════════════════════════════════════════════════════════

local ESPs = {}
local function Clr() for _, o in pairs(ESPs) do pcall(function() o:Destroy() end) end ESPs = {} end

local function MkESP(tgt, col, txt)
    if not tgt or not tgt.Parent then return end
    local ad = tgt:IsA("Model") and (tgt:FindFirstChild("Head") or tgt.PrimaryPart) or tgt
    if not ad then return end
    
    local bb = Instance.new("BillboardGui")
    bb.AlwaysOnTop = true
    bb.Size = UDim2.new(0, 130, 0, 44)
    bb.StudsOffset = Vector3.new(0, 3.2, 0)
    bb.Adornee = ad
    
    local fr = Instance.new("Frame")
    fr.Size = UDim2.new(1, 0, 1, 0)
    fr.BackgroundColor3 = col
    fr.BackgroundTransparency = 0.3
    fr.BorderSizePixel = 0
    fr.Parent = bb
    
    Instance.new("UICorner", fr).CornerRadius = UDim.new(0, 8)
    
    local st = Instance.new("UIStroke")
    st.Color = col
    st.Thickness = 2
    st.Transparency = 0.15
    st.Parent = fr
    
    local lb = Instance.new("TextLabel")
    lb.Size = UDim2.new(1, -6, 1, -6)
    lb.Position = UDim2.new(0, 3, 0, 3)
    lb.BackgroundTransparency = 1
    lb.Text = txt
    lb.TextColor3 = Color3.new(1, 1, 1)
    lb.TextStrokeTransparency = 0
    lb.TextStrokeColor3 = Color3.new(0, 0, 0)
    lb.TextScaled = true
    lb.Font = Enum.Font.GothamBold
    lb.Parent = fr
    
    bb.Parent = ad
    table.insert(ESPs, bb)
end

local function UpdESP()
    if not CFG.ESP then Clr() return end
    Clr()
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LP and p.Character and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 and p.Character:FindFirstChild("HumanoidRootPart") then
            local d = Dist(HRP.Position, p.Character.HumanoidRootPart.Position)
            if d < CFG.ESPDist then
                local r, c = Role(p.Character)
                MkESP(p.Character, c, r .. " | " .. math.floor(d) .. "m")
            end
        end
    end
    local g = Gun()
    if g then MkESP(g, Color3.fromRGB(255, 200, 0), "GUN") end
    for _, o in pairs(Workspace:GetDescendants()) do
        if o:IsA("BasePart") and (o.Name:lower():find("coin") or o.Name:lower():find("credit")) then
            MkESP(o, Color3.fromRGB(255, 235, 59), "$")
        end
    end
end

-- ═══════════════════════════════════════════════════════════════
--  LOOPS
-- ═══════════════════════════════════════════════════════════════

RunService.Heartbeat:Connect(function()
    if CFG.KillAura then
        local t, d = Near(CFG.KARange)
        if t and t.Character then
            local h = t.Character:FindFirstChild("HumanoidRootPart")
            if h and Dist(HRP.Position, h.Position) < CFG.KARange then
                HRP.CFrame = CFrame.new(HRP.Position, h.Position)
                Use(Tool())
            end
        end
    end
    
    if CFG.Reach then
        local t = Tool()
        if t then
            local h = t:FindFirstChild("Handle")
            if h then h.Size = Vector3.new(CFG.ReachDist, CFG.ReachDist, CFG.ReachDist) end
        end
    end
    
    if CFG.AutoFarm then
        local c = Coin()
        if c and Dist(HRP.Position, c.Position) < 50 then
            HRP.CFrame = CFrame.new(c.Position + Vector3.new(0, 3, 0))
        end
    end
    
    if CFG.AutoGrab then
        local g = Gun()
        if g then HRP.CFrame = CFrame.new(g.Position + Vector3.new(0, 3, 0)) end
    end
    
    if CFG.Bhop then
        local s = Hum:GetState()
        if s == Enum.HumanoidStateType.Jumping or s == Enum.HumanoidStateType.Freefall then
            Hum.WalkSpeed = math.min(Hum.WalkSpeed + CFG.BhopInc, CFG.BhopMax)
        else
            Hum.WalkSpeed = math.max(Hum.WalkSpeed * CFG.BhopDec, CFG.Speed)
        end
    end
    
    if CFG.Fly then
        local dir = Vector3.new(0, 0, 0)
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir = dir - Vector3.new(0, 1, 0) end
        HRP.Velocity = dir.Magnitude > 0 and dir.Unit * CFG.FlySpd or Vector3.new(0, 0, 0)
        Hum:ChangeState(Enum.HumanoidStateType.Physics)
    end
end)

task.spawn(function()
    while true do
        if CFG.ESP then UpdESP() end
        task.wait(0.5)
    end
end)

-- ═══════════════════════════════════════════════════════════════
--  AETHER MOBILE UI
--  Touch-optimized, compact, cyberpunk theme
-- ═══════════════════════════════════════════════════════════════

local C = {
    BG = Color3.fromRGB(8, 6, 16),
    SF = Color3.fromRGB(18, 14, 32),
    SL = Color3.fromRGB(28, 22, 48),
    BR = Color3.fromRGB(48, 36, 80),
    CY = Color3.fromRGB(0, 255, 220),
    CD = Color3.fromRGB(0, 180, 160),
    PR = Color3.fromRGB(180, 80, 255),
    RD = Color3.fromRGB(255, 60, 90),
    GN = Color3.fromRGB(0, 255, 136),
    YL = Color3.fromRGB(255, 220, 60),
    TX = Color3.fromRGB(240, 240, 255),
    TD = Color3.fromRGB(140, 130, 170)
}

local TF = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TS = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local SG = Instance.new("ScreenGui")
SG.Name = "AetherM"
SG.ResetOnSpawn = false
SG.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
SG.Parent = LP:WaitForChild("PlayerGui")

-- Toggle Button
local TB = Instance.new("TextButton")
TB.Size = UDim2.new(0, 52, 0, 52)
TB.Position = UDim2.new(0, 12, 0.5, -26)
TB.BackgroundColor3 = C.CY
TB.Text = "A"
TB.TextColor3 = C.BG
TB.Font = Enum.Font.GothamBlack
TB.TextSize = 24
TB.AutoButtonColor = false
TB.BorderSizePixel = 0
TB.Parent = SG

Instance.new("UICorner", TB).CornerRadius = UDim.new(1, 0)

local TBS = Instance.new("UIStroke")
TBS.Color = C.CD
TBS.Thickness = 2
TBS.Parent = TB

TB.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch then
        TweenService:Create(TB, TF, {Size = UDim2.new(0, 58, 0, 58), Position = UDim2.new(0, 9, 0.5, -29)}):Play()
    end
end)

TB.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch then
        TweenService:Create(TB, TF, {Size = UDim2.new(0, 52, 0, 52), Position = UDim2.new(0, 12, 0.5, -26)}):Play()
    end
end)

-- Main Frame
local MF = Instance.new("Frame")
MF.Size = UDim2.new(0, 300, 0, 400)
MF.Position = UDim2.new(0.5, -150, 0.5, -200)
MF.BackgroundColor3 = C.BG
MF.BorderSizePixel = 0
MF.Active = true
MF.ClipsDescendants = true
MF.Parent = SG

Instance.new("UICorner", MF).CornerRadius = UDim.new(0, 16)

local MFS = Instance.new("UIStroke")
MFS.Color = C.BR
MFS.Thickness = 1.5
MFS.Transparency = 0.4
MFS.Parent = MF

-- Shadow
local Sh = Instance.new("ImageLabel")
Sh.AnchorPoint = Vector2.new(0.5, 0.5)
Sh.Position = UDim2.new(0.5, 0, 0.5, 4)
Sh.Size = UDim2.new(1, 30, 1, 30)
Sh.BackgroundTransparency = 1
Sh.Image = "rbxassetid://1316045217"
Sh.ImageColor3 = Color3.new(0, 0, 0)
Sh.ImageTransparency = 0.6
Sh.ScaleType = Enum.ScaleType.Slice
Sh.SliceCenter = Rect.new(10, 10, 118, 118)
Sh.ZIndex = -1
Sh.Parent = MF

-- Title
local Tit = Instance.new("Frame")
Tit.Size = UDim2.new(1, 0, 0, 48)
Tit.BackgroundColor3 = C.SF
Tit.BorderSizePixel = 0
Tit.Parent = MF

Instance.new("UICorner", Tit).CornerRadius = UDim.new(0, 16)

local TFx = Instance.new("Frame")
TFx.Size = UDim2.new(1, 0, 0, 16)
TFx.Position = UDim2.new(0, 0, 1, -16)
TFx.BackgroundColor3 = C.SF
TFx.BorderSizePixel = 0
TFx.Parent = Tit

local AL = Instance.new("Frame")
AL.Size = UDim2.new(1, 0, 0, 2)
AL.Position = UDim2.new(0, 0, 1, -2)
AL.BackgroundColor3 = C.CY
AL.BorderSizePixel = 0
AL.Parent = Tit

local Tt = Instance.new("TextLabel")
Tt.Size = UDim2.new(0, 200, 1, 0)
Tt.Position = UDim2.new(0, 14, 0, 0)
Tt.BackgroundTransparency = 1
Tt.Text = "AETHER"
Tt.TextColor3 = C.TX
Tt.TextXAlignment = Enum.TextXAlignment.Left
Tt.Font = Enum.Font.GothamBlack
Tt.TextSize = 20
Tt.Parent = Tit

local Tt2 = Instance.new("TextLabel")
Tt2.Size = UDim2.new(0, 80, 1, 0)
Tt2.Position = UDim2.new(0, 90, 0, 0)
Tt2.BackgroundTransparency = 1
Tt2.Text = "M"
Tt2.TextColor3 = C.CY
Tt2.TextXAlignment = Enum.TextXAlignment.Left
Tt2.Font = Enum.Font.GothamBlack
Tt2.TextSize = 20
Tt2.Parent = Tit

local Ver = Instance.new("TextLabel")
Ver.Size = UDim2.new(0, 60, 0, 14)
Ver.Position = UDim2.new(0, 14, 0, 30)
Ver.BackgroundTransparency = 1
Ver.Text = "v2.0"
Ver.TextColor3 = C.TD
Ver.TextXAlignment = Enum.TextXAlignment.Left
Ver.Font = Enum.Font.Gotham
Ver.TextSize = 10
Ver.Parent = Tit

-- Close
local Cl = Instance.new("TextButton")
Cl.Size = UDim2.new(0, 32, 0, 32)
Cl.Position = UDim2.new(1, -40, 0, 8)
Cl.BackgroundColor3 = C.SL
Cl.Text = ""
Cl.AutoButtonColor = false
Cl.Parent = Tit

Instance.new("UICorner", Cl).CornerRadius = UDim.new(0, 8)

local ClI = Instance.new("TextLabel")
ClI.Size = UDim2.new(1, 0, 1, 0)
ClI.BackgroundTransparency = 1
ClI.Text = "×"
ClI.TextColor3 = C.RD
ClI.Font = Enum.Font.GothamBlack
ClI.TextSize = 24
ClI.Parent = Cl

Cl.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch then
        TweenService:Create(Cl, TF, {BackgroundColor3 = C.RD}):Play()
        TweenService:Create(ClI, TF, {TextColor3 = C.TX}):Play()
    end
end)

Cl.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch then
        TweenService:Create(Cl, TF, {BackgroundColor3 = C.SL}):Play()
        TweenService:Create(ClI, TF, {TextColor3 = C.RD}):Play()
    end
end)

-- Tabs
local TBar = Instance.new("Frame")
TBar.Size = UDim2.new(1, 0, 0, 38)
TBar.Position = UDim2.new(0, 0, 0, 48)
TBar.BackgroundColor3 = C.BG
TBar.BorderSizePixel = 0
TBar.Parent = MF

local TL = Instance.new("UIListLayout")
TL.FillDirection = Enum.FillDirection.Horizontal
TL.HorizontalAlignment = Enum.HorizontalAlignment.Center
TL.Padding = UDim.new(0, 4)
TL.Parent = TBar

local Cont = Instance.new("Frame")
Cont.Size = UDim2.new(1, -16, 1, -94)
Cont.Position = UDim2.new(0, 8, 0, 88)
Cont.BackgroundTransparency = 1
Cont.BorderSizePixel = 0
Cont.Parent = MF

local Tabs = {}
local AT = nil

local function MkTab(name, icon)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 90, 0, 32)
    btn.BackgroundColor3 = C.SF
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = TBar
    
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    
    local ic = Instance.new("TextLabel")
    ic.Size = UDim2.new(0, 18, 1, 0)
    ic.Position = UDim2.new(0, 6, 0, 0)
    ic.BackgroundTransparency = 1
    ic.Text = icon
    ic.TextColor3 = C.TD
    ic.Font = Enum.Font.GothamBold
    ic.TextSize = 12
    ic.Parent = btn
    
    local lb = Instance.new("TextLabel")
    lb.Size = UDim2.new(1, -26, 1, 0)
    lb.Position = UDim2.new(0, 24, 0, 0)
    lb.BackgroundTransparency = 1
    lb.Text = name
    lb.TextColor3 = C.TD
    lb.TextXAlignment = Enum.TextXAlignment.Left
    lb.Font = Enum.Font.GothamBold
    lb.TextSize = 10
    lb.Parent = btn
    
    local cnt = Instance.new("ScrollingFrame")
    cnt.Size = UDim2.new(1, 0, 1, 0)
    cnt.BackgroundTransparency = 1
    cnt.BorderSizePixel = 0
    cnt.ScrollBarThickness = 3
    cnt.ScrollBarImageColor3 = C.CY
    cnt.ScrollingDirection = Enum.ScrollingDirection.Y
    cnt.AutomaticCanvasSize = Enum.AutomaticSize.Y
    cnt.CanvasSize = UDim2.new(0, 0, 0, 0)
    cnt.Visible = false
    cnt.Parent = Cont
    
    local lay = Instance.new("UIListLayout")
    lay.Padding = UDim.new(0, 8)
    lay.Parent = cnt
    
    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 4)
    pad.PaddingBottom = UDim.new(0, 4)
    pad.Parent = cnt
    
    Tabs[name] = {Button = btn, Content = cnt, Icon = ic, Label = lb}
    
    btn.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch and AT ~= name then
            if AT and Tabs[AT] then
                local o = Tabs[AT]
                TweenService:Create(o.Button, TF, {BackgroundColor3 = C.SF}):Play()
                TweenService:Create(o.Icon, TF, {TextColor3 = C.TD}):Play()
                TweenService:Create(o.Label, TF, {TextColor3 = C.TD}):Play()
                o.Content.Visible = false
            end
            AT = name
            TweenService:Create(btn, TF, {BackgroundColor3 = C.SL}):Play()
            TweenService:Create(ic, TF, {TextColor3 = C.CY}):Play()
            TweenService:Create(lb, TF, {TextColor3 = C.TX}):Play()
            cnt.Visible = true
        end
    end)
    
    return cnt
end

local CbT = MkTab("Combat", "⚔")
local VsT = MkTab("Visual", "◉")
local MsT = MkTab("Misc", "⚙")

-- ═══════════════════════════════════════════════════════════════
--  COMPONENTS
-- ═══════════════════════════════════════════════════════════════

local function Sec(parent, title)
    local s = Instance.new("Frame")
    s.Size = UDim2.new(1, 0, 0, 0)
    s.AutomaticSize = Enum.AutomaticSize.Y
    s.BackgroundColor3 = C.SF
    s.BorderSizePixel = 0
    s.Parent = parent
    
    Instance.new("UICorner", s).CornerRadius = UDim.new(0, 10)
    
    local ss = Instance.new("UIStroke")
    ss.Color = C.BR
    ss.Thickness = 1
    ss.Transparency = 0.5
    ss.Parent = s
    
    local st = Instance.new("TextLabel")
    st.Size = UDim2.new(1, -12, 0, 24)
    st.Position = UDim2.new(0, 6, 0, 4)
    st.BackgroundTransparency = 1
    st.Text = title
    st.TextColor3 = C.CY
    st.TextXAlignment = Enum.TextXAlignment.Left
    st.Font = Enum.Font.GothamBlack
    st.TextSize = 11
    st.Parent = s
    
    local sc = Instance.new("Frame")
    sc.Size = UDim2.new(1, -12, 0, 0)
    sc.Position = UDim2.new(0, 6, 0, 28)
    sc.AutomaticSize = Enum.AutomaticSize.Y
    sc.BackgroundTransparency = 1
    sc.BorderSizePixel = 0
    sc.Parent = s
    
    Instance.new("UIListLayout", sc).Padding = UDim.new(0, 6)
    
    return sc
end

local function Tog(parent, text, key, col, cb)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, 40)
    f.BackgroundTransparency = 1
    f.Parent = parent
    
    local lb = Instance.new("TextLabel")
    lb.Size = UDim2.new(1, -70, 1, 0)
    lb.BackgroundTransparency = 1
    lb.Text = text
    lb.TextColor3 = C.TX
    lb.TextXAlignment = Enum.TextXAlignment.Left
    lb.Font = Enum.Font.GothamBold
    lb.TextSize = 11
    lb.Parent = f
    
    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(0, 50, 0, 26)
    bg.Position = UDim2.new(1, -54, 0.5, -13)
    bg.BackgroundColor3 = C.SL
    bg.BorderSizePixel = 0
    bg.Parent = f
    
    Instance.new("UICorner", bg).CornerRadius = UDim.new(1, 0)
    
    local kn = Instance.new("Frame")
    kn.Size = UDim2.new(0, 22, 0, 22)
    kn.Position = UDim2.new(0, 2, 0.5, -11)
    kn.BackgroundColor3 = C.TD
    kn.BorderSizePixel = 0
    kn.Parent = bg
    
    Instance.new("UICorner", kn).CornerRadius = UDim.new(1, 0)
    
    local on = CFG[key] or false
    
    local function Upd()
        if on then
            TweenService:Create(bg, TF, {BackgroundColor3 = col or C.CY}):Play()
            TweenService:Create(kn, TF, {Position = UDim2.new(0, 26, 0.5, -11), BackgroundColor3 = C.TX}):Play()
        else
            TweenService:Create(bg, TF, {BackgroundColor3 = C.SL}):Play()
            TweenService:Create(kn, TF, {Position = UDim2.new(0, 2, 0.5, -11), BackgroundColor3 = C.TD}):Play()
        end
    end
    
    local hit = Instance.new("TextButton")
    hit.Size = UDim2.new(1, 0, 1, 0)
    hit.BackgroundTransparency = 1
    hit.Text = ""
    hit.Parent = f
    
    hit.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch then
            on = not on
            CFG[key] = on
            Upd()
            if cb then cb(on) end
        end
    end)
    
    Upd()
    return f
end

local function Sld(parent, text, key, min, max)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, 52)
    f.BackgroundTransparency = 1
    f.Parent = parent
    
    local lb = Instance.new("TextLabel")
    lb.Size = UDim2.new(1, -50, 0, 16)
    lb.BackgroundTransparency = 1
    lb.Text = text .. ": " .. CFG[key]
    lb.TextColor3 = C.TX
    lb.TextXAlignment = Enum.TextXAlignment.Left
    lb.Font = Enum.Font.GothamBold
    lb.TextSize = 11
    lb.Parent = f
    
    local tr = Instance.new("Frame")
    tr.Size = UDim2.new(1, 0, 0, 8)
    tr.Position = UDim2.new(0, 0, 0, 28)
    tr.BackgroundColor3 = C.SL
    tr.BorderSizePixel = 0
    tr.Parent = f
    
    Instance.new("UICorner", tr).CornerRadius = UDim.new(1, 0)
    
    
