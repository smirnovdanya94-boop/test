-- ═══════════════════════════════════════════════════════════════
--  AETHER HEADLESS — MM2 HvH Suite (No GUI)
--  Keybind control only. Minimal, fast, zero UI overhead.
--  Compatible: PC & Mobile executors
-- ═══════════════════════════════════════════════════════════════

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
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
--  STATE (all off by default)
-- ═══════════════════════════════════════════════════════════════

local State = {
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
    if not State.ESP then Clr() return end
    Clr()
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LP and p.Character and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 and p.Character:FindFirstChild("HumanoidRootPart") then
            local d = Dist(HRP.Position, p.Character.HumanoidRootPart.Position)
            if d < State.ESPDist then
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
--  MAIN LOOP
-- ═══════════════════════════════════════════════════════════════

RunService.Heartbeat:Connect(function()
    if State.KillAura then
        local t, d = Near(State.KARange)
        if t and t.Character then
            local h = t.Character:FindFirstChild("HumanoidRootPart")
            if h and Dist(HRP.Position, h.Position) < State.KARange then
                HRP.CFrame = CFrame.new(HRP.Position, h.Position)
                Use(Tool())
            end
        end
    end
    
    if State.Reach then
        local t = Tool()
        if t then
            local h = t:FindFirstChild("Handle")
            if h then h.Size = Vector3.new(State.ReachDist, State.ReachDist, State.ReachDist) end
        end
    end
    
    if State.AutoFarm then
        local c = Coin()
        if c and Dist(HRP.Position, c.Position) < 50 then
            HRP.CFrame = CFrame.new(c.Position + Vector3.new(0, 3, 0))
        end
    end
    
    if State.AutoGrab then
        local g = Gun()
        if g then HRP.CFrame = CFrame.new(g.Position + Vector3.new(0, 3, 0)) end
    end
    
    if State.Bhop then
        local s = Hum:GetState()
        if s == Enum.HumanoidStateType.Jumping or s == Enum.HumanoidStateType.Freefall then
            Hum.WalkSpeed = math.min(Hum.WalkSpeed + State.BhopInc, State.BhopMax)
        else
            Hum.WalkSpeed = math.max(Hum.WalkSpeed * State.BhopDec, State.Speed)
        end
    end
    
    if State.Fly then
        local dir = Vector3.new(0, 0, 0)
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir = dir - Vector3.new(0, 1, 0) end
        HRP.Velocity = dir.Magnitude > 0 and dir.Unit * State.FlySpd or Vector3.new(0, 0, 0)
        Hum:ChangeState(Enum.HumanoidStateType.Physics)
    end
end)

task.spawn(function()
    while true do
        if State.ESP then UpdESP() end
        task.wait(0.5)
    end
end)

-- ═══════════════════════════════════════════════════════════════
--  KEYBINDS
-- ═══════════════════════════════════════════════════════════════

UserInputService.InputBegan:Connect(function(i, g)
    if g then return end
    
    -- Toggle features
    if i.KeyCode == Enum.KeyCode.F then
        State.Fly = not State.Fly
        if not State.Fly and Hum then Hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
        print("[AETHER] Fly:", State.Fly)
    end
    
    if i.KeyCode == Enum.KeyCode.K then
        State.KillAura = not State.KillAura
        print("[AETHER] KillAura:", State.KillAura)
    end
    
    if i.KeyCode == Enum.KeyCode.R then
        State.Reach = not State.Reach
        print("[AETHER] Reach:", State.Reach)
    end
    
    if i.KeyCode == Enum.KeyCode.E then
        State.ESP = not State.ESP
        if not State.ESP then Clr() end
        print("[AETHER] ESP:", State.ESP)
    end
    
    if i.KeyCode == Enum.KeyCode.B then
        State.Bhop = not State.Bhop
        print("[AETHER] Bhop:", State.Bhop)
    end
    
    if i.KeyCode == Enum.KeyCode.N then
        State.AutoFarm = not State.AutoFarm
        print("[AETHER] AutoFarm:", State.AutoFarm)
    end
    
    if i.KeyCode == Enum.KeyCode.G then
        State.AutoGrab = not State.AutoGrab
        print("[AETHER] AutoGrab:", State.AutoGrab)
    end
    
    -- Speed/Jump modifiers
    if i.KeyCode == Enum.KeyCode.Plus or i.KeyCode == Enum.KeyCode.Equals then
        State.Speed = math.min(State.Speed + 5, 200)
        if Hum then Hum.WalkSpeed = State.Speed end
        print("[AETHER] Speed:", State.Speed)
    end
    
    if i.KeyCode == Enum.KeyCode.Minus then
        State.Speed = math.max(State.Speed - 5, 16)
        if Hum then Hum.WalkSpeed = State.Speed end
        print("[AETHER] Speed:", State.Speed)
    end
    
    if i.KeyCode == Enum.KeyCode.PageUp then
        State.JumpPower = math.min(State.JumpPower + 10, 200)
        if Hum then Hum.JumpPower = State.JumpPower end
        print("[AETHER] Jump:", State.JumpPower)
    end
    
    if i.KeyCode == Enum.KeyCode.PageDown then
        State.JumpPower = math.max(State.JumpPower - 10, 50)
        if Hum then Hum.JumpPower = State.JumpPower end
        print("[AETHER] Jump:", State.JumpPower)
    end
end)

-- ═══════════════════════════════════════════════════════════════
--  ANTI-AFK
-- ═══════════════════════════════════════════════════════════════

LP.Idled:Connect(function()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new(0, 0))
end)

-- ═══════════════════════════════════════════════════════════════
--  LOAD MESSAGE
-- ═══════════════════════════════════════════════════════════════

print("═══════════════════════════════════════")
print("  AETHER HEADLESS v2.0 LOADED")
print("═══════════════════════════════════════")
print("  F  - Fly")
print("  K  - Kill Aura")
print("  R  - Reach")
print("  E  - ESP")
print("  B  - Bunny Hop")
print("  N  - Auto Farm")
print("  G  - Auto Grab Gun")
print("  +  - Speed Up")
print("  -  - Speed Down")
print("  PgUp - Jump Up")
print("  PgDn - Jump Down")
print("═══════════════════════════════════════")

-- ═══════════════════════════════════════════════════════════════
--  END
-- ═══════════════════════════════════════════════════════════════
