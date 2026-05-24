-- ╔══════════════════════════════════════════════════════════════╗
-- ║        CỘNG ĐỒNG VIỆT NAM 🇻🇳 — FULL SCRIPT                ║
-- ║           Chỉ mang tính học thuật / nghiên cứu Lua          ║
-- ╚══════════════════════════════════════════════════════════════╝

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local Workspace        = game:GetService("Workspace")
local VirtualUser      = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local Character   = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local HRP         = Character:WaitForChild("HumanoidRootPart")
local Humanoid    = Character:WaitForChild("Humanoid")

_G.FastAttack = true          -- Bật/Tắt (true = bật)
_G.AttackRange = 60           -- Phạm vi tấn công (studs) - càng lớn càng xa
_G.HitRate = 0.1              -- Tốc độ đánh (thấp = càng nhanh). Ví dụ: 0.05 là rất nhanh
_G.Combo = 2                  -- Số hit mỗi lần (tăng cao hơn sẽ mạnh hơn nhưng dễ lag/kick)

local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local plr = Players.LocalPlayer

local Net = require(RS.Modules.Net)
local Combat = require(RS.Modules.CombatUtil)

local hit = Net:RemoteEvent("RegisterHit", true)
local atk = RS.Modules.Net["RE/RegisterAttack"]

local last = 0

task.spawn(function()
    while task.wait() do
        if not _G.FastAttack then continue end

        local char = plr.Character
        if not char then continue end

        local root = char:FindFirstChild("HumanoidRootPart")
        local tool = char:FindFirstChildOfClass("Tool")

        if not (root and tool) then continue end

        if tick() - last < _G.HitRate then continue end
        last = tick()

        local weapon = Combat:GetWeaponName(tool)
        local id = tostring(plr.UserId):sub(2,4)

        local fired = false

        for _, mob in ipairs(workspace.Enemies:GetChildren()) do
            local hrp = mob:FindFirstChild("HumanoidRootPart")
            local hum = mob:FindFirstChild("Humanoid")

            if hrp and hum and hum.Health > 0 then
                if (hrp.Position - root.Position).Magnitude <= _G.AttackRange then
                    
                    if not fired then
                        atk:FireServer()
                        fired = true
                    end

                    for i = 1, _G.Combo do
                        hit:FireServer(hrp, {{mob, hrp}}, nil, nil, id)
                    end

                    Combat:ApplyDamageHighlight(mob, char, weapon, hrp)
                end
            end
        end
    end
end)

print("✅ Fast Attack đã chạy! Chỉnh _G. ở trên để tùy biến.")
-- ═══════════════════════════════════════
--               CONFIG
-- ═══════════════════════════════════════
local Config = {
    -- Movement
    WalkSpeed     = 16,
    JumpPower     = 50,
    Fly           = false,
    NoClip        = false,
    InfiniteJump  = false,

    -- Auto Work
    AutoWork      = false,
    AutoDrive     = false,

    -- ESP
    PlayerESP     = false,
    VehicleESP    = false,
    ShopESP       = false,

    -- Misc
    AntiAFK       = true,
    ShowFPS       = false,
    CustomFOV     = false,
    FOVValue      = 70,
    TimeOfDay     = false,
    TimeValue     = 14,   -- 0-24
    Fullbright    = false,
}

-- ═══════════════════════════════════════
--            UTILITY
-- ═══════════════════════════════════════
local function notify(title, msg, dur)
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title    = "🇻🇳 " .. title,
        Text     = msg,
        Duration = dur or 3,
    })
end

local function getChar()
    Character = LocalPlayer.Character
    if Character then
        HRP      = Character:FindFirstChild("HumanoidRootPart")
        Humanoid = Character:FindFirstChildOfClass("Humanoid")
    end
    return Character
end

local function getDist(a, b)
    if a and b then return (a.Position - b.Position).Magnitude end
    return math.huge
end

LocalPlayer.CharacterAdded:Connect(function(c)
    Character = c
    HRP       = c:WaitForChild("HumanoidRootPart")
    Humanoid  = c:WaitForChild("Humanoid")
end)

-- ═══════════════════════════════════════
--           MOVEMENT STATS
-- ═══════════════════════════════════════
RunService.Heartbeat:Connect(function()
    local c = getChar()
    if c then
        local h = c:FindFirstChildOfClass("Humanoid")
        if h then
            h.WalkSpeed = Config.WalkSpeed
            h.JumpPower = Config.JumpPower
        end
    end
end)

-- ═══════════════════════════════════════
--              FLY MODULE
-- ═══════════════════════════════════════
local flyBV, flyBG, flyActive = nil, nil, false

local function enableFly()
    if flyActive then return end
    flyActive = true
    local c = getChar()
    if not c or not HRP then return end
    local h = c:FindFirstChildOfClass("Humanoid")
    if h then h.PlatformStand = true end

    flyBV = Instance.new("BodyVelocity")
    flyBV.MaxForce = Vector3.new(1e9,1e9,1e9)
    flyBV.Velocity = Vector3.zero
    flyBV.Parent   = HRP

    flyBG = Instance.new("BodyGyro")
    flyBG.MaxTorque = Vector3.new(1e9,1e9,1e9)
    flyBG.D = 100
    flyBG.Parent = HRP

    RunService.RenderStepped:Connect(function()
        if not Config.Fly or not flyActive then
            if flyBV then flyBV:Destroy() end
            if flyBG then flyBG:Destroy() end
            if h then h.PlatformStand = false end
            flyActive = false
            return
        end
        local cam = Workspace.CurrentCamera
        local dir = Vector3.zero
        local spd = Config.WalkSpeed * 2
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0,1,0) end
        flyBV.Velocity  = dir * spd
        flyBG.CFrame    = cam.CFrame
    end)
end

-- ═══════════════════════════════════════
--            NOCLIP MODULE
-- ═══════════════════════════════════════
RunService.Stepped:Connect(function()
    if Config.NoClip then
        local c = getChar()
        if c then
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
        end
    end
end)

-- ═══════════════════════════════════════
--          INFINITE JUMP
-- ═══════════════════════════════════════
UserInputService.JumpRequest:Connect(function()
    if Config.InfiniteJump then
        local c = getChar()
        if c then
            local h = c:FindFirstChildOfClass("Humanoid")
            if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
        end
    end
end)

-- ═══════════════════════════════════════
--           ANTI AFK
-- ═══════════════════════════════════════
LocalPlayer.Idled:Connect(function()
    if Config.AntiAFK then
        VirtualUser:Button2Down(Vector2.zero, Workspace.CurrentCamera.CFrame)
        task.wait(1)
        VirtualUser:Button2Up(Vector2.zero, Workspace.CurrentCamera.CFrame)
    end
end)

-- ═══════════════════════════════════════
--              FOV
-- ═══════════════════════════════════════
RunService.RenderStepped:Connect(function()
    Workspace.CurrentCamera.FieldOfView = Config.CustomFOV and Config.FOVValue or 70
end)

-- ═══════════════════════════════════════
--           FULLBRIGHT
-- ═══════════════════════════════════════
RunService.RenderStepped:Connect(function()
    if Config.Fullbright then
        game:GetService("Lighting").Brightness      = 5
        game:GetService("Lighting").ClockTime       = 14
        game:GetService("Lighting").FogEnd          = 100000
        game:GetService("Lighting").GlobalShadows   = false
        game:GetService("Lighting").Ambient         = Color3.new(1,1,1)
        game:GetService("Lighting").OutdoorAmbient  = Color3.new(1,1,1)
    end
end)

-- ═══════════════════════════════════════
--           TIME OF DAY
-- ═══════════════════════════════════════
RunService.Heartbeat:Connect(function()
    if Config.TimeOfDay then
        game:GetService("Lighting").ClockTime = Config.TimeValue
    end
end)

-- ═══════════════════════════════════════
--              ESP MODULE
-- ═══════════════════════════════════════
local ESPCache = {}

local function makeESP(obj, color, label)
    if ESPCache[obj] then return end
    local bb = Instance.new("BillboardGui")
    bb.AlwaysOnTop  = true
    bb.Size         = UDim2.new(0, 110, 0, 40)
    bb.StudsOffset  = Vector3.new(0, 3.5, 0)

    local bg = Instance.new("Frame", bb)
    bg.BackgroundColor3       = color
    bg.BackgroundTransparency = 0.3
    bg.BorderSizePixel        = 0
    bg.Size                   = UDim2.new(1,0,1,0)
    Instance.new("UICorner", bg).CornerRadius = UDim.new(0,5)

    local txt = Instance.new("TextLabel", bg)
    txt.BackgroundTransparency = 1
    txt.Size       = UDim2.new(1,0,1,0)
    txt.Text       = label or obj.Name
    txt.TextColor3 = Color3.new(1,1,1)
    txt.TextScaled = true
    txt.Font       = Enum.Font.GothamBold

    local root = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart
    if root then
        bb.Adornee  = root
        bb.Parent   = game.CoreGui
        ESPCache[obj] = bb
    end
end

local function removeESP(obj)
    if ESPCache[obj] then
        ESPCache[obj]:Destroy()
        ESPCache[obj] = nil
    end
end

local function clearESP()
    for obj, gui in pairs(ESPCache) do
        gui:Destroy()
        ESPCache[obj] = nil
    end
end

-- ESP Loop
RunService.RenderStepped:Connect(function()
    -- Player ESP
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            if Config.PlayerESP then
                local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                local dist = hrp and HRP and math.floor(getDist(HRP, hrp)) or 0
                makeESP(p.Character, Color3.fromRGB(220,60,60), p.Name .. " [" .. dist .. "m]")
            else
                removeESP(p.Character)
            end
        end
    end

    -- Vehicle ESP
    if Config.VehicleESP then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("Model") and (
                obj.Name:lower():find("xe") or
                obj.Name:lower():find("car") or
                obj.Name:lower():find("truck") or
                obj.Name:lower():find("bus") or
                obj.Name:lower():find("motor")
            ) then
                makeESP(obj, Color3.fromRGB(50,200,255), "🚗 " .. obj.Name)
            end
        end
    end

    -- Shop ESP
    if Config.ShopESP then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("Model") and (
                obj.Name:lower():find("shop") or
                obj.Name:lower():find("cua hang") or
                obj.Name:lower():find("ngan hang") or
                obj.Name:lower():find("bank") or
                obj.Name:lower():find("atm") or
                obj.Name:lower():find("sieu thi")
            ) then
                makeESP(obj, Color3.fromRGB(255,200,0), "🏪 " .. obj.Name)
            end
        end
    end
end)

-- ═══════════════════════════════════════
--          TELEPORT LOCATIONS
-- ═══════════════════════════════════════
local Locations = {
    -- Địa điểm phổ biến (tìm dynamic qua Workspace)
    ["Ngân Hàng"]     = function() return findByName("NganHang", "Bank") end,
    ["Siêu Thị"]      = function() return findByName("SieuThi", "Shop") end,
    ["Bệnh Viện"]     = function() return findByName("BenhVien", "Hospital") end,
    ["Sở Cảnh Sát"]   = function() return findByName("CanhSat", "Police") end,
    ["Trường Học"]    = function() return findByName("TruongHoc", "School") end,
    ["Spawn"]         = Vector3.new(0, 5, 0),
}

local function findByName(...)
    local keys = {...}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") or obj:IsA("Model") then
            for _, k in ipairs(keys) do
                if obj.Name:lower():find(k:lower()) then
                    local p = obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildOfClass("BasePart")) or obj
                    if p then return p.Position + Vector3.new(0, 4, 0) end
                end
            end
        end
    end
    return nil
end

local function tpTo(pos)
    if not HRP then return end
    if typeof(pos) == "Vector3" then
        HRP.CFrame = CFrame.new(pos)
    elseif type(pos) == "function" then
        local result = pos()
        if result then
            HRP.CFrame = CFrame.new(result)
            notify("Teleport", "Đã đến nơi!")
        else
            notify("Teleport", "Không tìm thấy địa điểm trong map!")
        end
    end
end

-- ═══════════════════════════════════════
--         AUTO WORK (Generic)
-- ═══════════════════════════════════════
-- Tự nhấn E/F liên tục khi đứng gần NPC làm việc
local autoWorkConn

local function startAutoWork()
    if autoWorkConn then autoWorkConn:Disconnect() end
    autoWorkConn = RunService.Heartbeat:Connect(function()
        if not Config.AutoWork then return end
        -- Giả lập nhấn E (interact)
        VirtualUser:Button1Down(Vector2.new(
            Workspace.CurrentCamera.ViewportSize.X / 2,
            Workspace.CurrentCamera.ViewportSize.Y / 2
        ), Workspace.CurrentCamera.CFrame)
        task.wait(0.05)
        VirtualUser:Button1Up(Vector2.new(
            Workspace.CurrentCamera.ViewportSize.X / 2,
            Workspace.CurrentCamera.ViewportSize.Y / 2
        ), Workspace.CurrentCamera.CFrame)
    end)
end

startAutoWork()

-- ═══════════════════════════════════════
--              GUI
-- ═══════════════════════════════════════
local old = game.CoreGui:FindFirstChild("CDVN_Hub")
if old then old:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name           = "CDVN_Hub"
ScreenGui.ResetOnSpawn   = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent         = game.CoreGui

-- Main Window
local Main = Instance.new("Frame")
Main.Name             = "Main"
Main.Size             = UDim2.new(0, 540, 0, 400)
Main.Position         = UDim2.new(0.5,-270,0.5,-200)
Main.BackgroundColor3 = Color3.fromRGB(13, 17, 30)
Main.BorderSizePixel  = 0
Main.Active           = true
Main.Draggable        = true
Main.Parent           = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0,10)
local stroke = Instance.new("UIStroke", Main)
stroke.Color     = Color3.fromRGB(218,165,32)
stroke.Thickness = 1.5

-- Title
local TitleBar = Instance.new("Frame")
TitleBar.Size             = UDim2.new(1,0,0,40)
TitleBar.BackgroundColor3 = Color3.fromRGB(218,165,32)
TitleBar.BorderSizePixel  = 0
TitleBar.Parent           = Main
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0,10)
local fix = Instance.new("Frame", TitleBar)
fix.Size             = UDim2.new(1,0,0.5,0)
fix.Position         = UDim2.new(0,0,0.5,0)
fix.BackgroundColor3 = Color3.fromRGB(218,165,32)
fix.BorderSizePixel  = 0

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size                   = UDim2.new(1,-80,1,0)
TitleLbl.Position               = UDim2.new(0,12,0,0)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Text                   = "🇻🇳  Cộng Đồng Việt Nam Hub"
TitleLbl.TextColor3             = Color3.fromRGB(13,17,30)
TitleLbl.TextSize               = 14
TitleLbl.Font                   = Enum.Font.GothamBold
TitleLbl.TextXAlignment         = Enum.TextXAlignment.Left
TitleLbl.Parent                 = TitleBar

-- Close btn
local function makeTopBtn(text, color, xOffset, callback)
    local b = Instance.new("TextButton")
    b.Size             = UDim2.new(0,28,0,28)
    b.Position         = UDim2.new(1,xOffset,0,6)
    b.BackgroundColor3 = color
    b.Text             = text
    b.TextColor3       = Color3.new(1,1,1)
    b.TextSize         = 13
    b.Font             = Enum.Font.GothamBold
    b.BorderSizePixel  = 0
    b.Parent           = TitleBar
    Instance.new("UICorner", b).CornerRadius = UDim.new(0,6)
    b.MouseButton1Click:Connect(callback)
    return b
end

makeTopBtn("✕", Color3.fromRGB(200,50,50), -34, function()
    Main.Visible = not Main.Visible
end)

local minimized = false
makeTopBtn("–", Color3.fromRGB(160,120,0), -66, function()
    minimized = not minimized
    TweenService:Create(Main, TweenInfo.new(0.25), {
        Size = minimized and UDim2.new(0,540,0,40) or UDim2.new(0,540,0,400)
    }):Play()
end)

-- Tab sidebar
local TabSide = Instance.new("Frame")
TabSide.Size             = UDim2.new(0,110,1,-48)
TabSide.Position         = UDim2.new(0,0,0,44)
TabSide.BackgroundColor3 = Color3.fromRGB(18,22,38)
TabSide.BorderSizePixel  = 0
TabSide.Parent           = Main
local tList = Instance.new("UIListLayout", TabSide)
tList.Padding   = UDim.new(0,4)
tList.SortOrder = Enum.SortOrder.LayoutOrder
Instance.new("UIPadding", TabSide).PaddingTop = UDim.new(0,8)

-- Content area
local ContentArea = Instance.new("Frame")
ContentArea.Size                   = UDim2.new(1,-118,1,-48)
ContentArea.Position               = UDim2.new(0,114,0,44)
ContentArea.BackgroundTransparency = 1
ContentArea.Parent                 = Main

-- ── Tab / Page builders ──────────────────────────────────────
local tabBtns, tabPages = {}, {}
local activeTab = nil

local function newTab(icon, name, order)
    local btn = Instance.new("TextButton")
    btn.Size             = UDim2.new(0,100,0,34)
    btn.BackgroundColor3 = Color3.fromRGB(28,32,50)
    btn.Text             = icon .. " " .. name
    btn.TextColor3       = Color3.fromRGB(180,180,200)
    btn.TextSize         = 12
    btn.Font             = Enum.Font.GothamSemibold
    btn.BorderSizePixel  = 0
    btn.LayoutOrder      = order
    btn.Parent           = TabSide
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0,6)

    local page = Instance.new("ScrollingFrame")
    page.Size                   = UDim2.new(1,0,1,0)
    page.BackgroundTransparency = 1
    page.ScrollBarThickness     = 3
    page.ScrollBarImageColor3   = Color3.fromRGB(218,165,32)
    page.BorderSizePixel        = 0
    page.Visible                = false
    page.Parent                 = ContentArea
    local ll = Instance.new("UIListLayout", page)
    ll.Padding   = UDim.new(0,5)
    ll.SortOrder = Enum.SortOrder.LayoutOrder
    Instance.new("UIPadding", page).PaddingTop = UDim.new(0,6)

    btn.MouseButton1Click:Connect(function()
        if activeTab then
            tabBtns[activeTab].BackgroundColor3 = Color3.fromRGB(28,32,50)
            tabBtns[activeTab].TextColor3       = Color3.fromRGB(180,180,200)
            tabPages[activeTab].Visible         = false
        end
        activeTab                    = name
        btn.BackgroundColor3         = Color3.fromRGB(218,165,32)
        btn.TextColor3               = Color3.fromRGB(13,17,30)
        page.Visible                 = true
    end)

    tabBtns[name]  = btn
    tabPages[name] = page
    return page
end

-- ── Helpers ──────────────────────────────────────────────────
local function newSection(parent, text, order)
    local l = Instance.new("TextLabel")
    l.Size                   = UDim2.new(1,-10,0,18)
    l.BackgroundTransparency = 1
    l.Text                   = "── " .. text .. " ──"
    l.TextColor3             = Color3.fromRGB(218,165,32)
    l.TextSize               = 11
    l.Font                   = Enum.Font.GothamBold
    l.TextXAlignment         = Enum.TextXAlignment.Left
    l.LayoutOrder            = order
    l.Parent                 = parent
end

local function newToggle(parent, label, key, order, cb)
    local row = Instance.new("Frame")
    row.Size             = UDim2.new(1,-10,0,32)
    row.BackgroundColor3 = Color3.fromRGB(24,28,46)
    row.BorderSizePixel  = 0
    row.LayoutOrder      = order
    row.Parent           = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0,7)

    local lbl = Instance.new("TextLabel", row)
    lbl.Size                   = UDim2.new(1,-60,1,0)
    lbl.Position               = UDim2.new(0,10,0,0)
    lbl.BackgroundTransparency = 1
    lbl.Text                   = label
    lbl.TextColor3             = Color3.fromRGB(210,210,225)
    lbl.TextSize               = 12
    lbl.Font                   = Enum.Font.Gotham
    lbl.TextXAlignment         = Enum.TextXAlignment.Left

    local bg = Instance.new("Frame", row)
    bg.Size             = UDim2.new(0,40,0,20)
    bg.Position         = UDim2.new(1,-48,0.5,-10)
    bg.BackgroundColor3 = Color3.fromRGB(60,60,80)
    bg.BorderSizePixel  = 0
    Instance.new("UICorner", bg).CornerRadius = UDim.new(1,0)

    local knob = Instance.new("Frame", bg)
    knob.Size             = UDim2.new(0,16,0,16)
    knob.Position         = UDim2.new(0,2,0.5,-8)
    knob.BackgroundColor3 = Color3.new(1,1,1)
    knob.BorderSizePixel  = 0
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1,0)

    local state = Config[key] or false
    local function refresh()
        if state then
            TweenService:Create(bg,   TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(218,165,32)}):Play()
            TweenService:Create(knob, TweenInfo.new(0.15), {Position = UDim2.new(0,22,0.5,-8)}):Play()
        else
            TweenService:Create(bg,   TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(60,60,80)}):Play()
            TweenService:Create(knob, TweenInfo.new(0.15), {Position = UDim2.new(0,2,0.5,-8)}):Play()
        end
    end
    refresh()

    local click = Instance.new("TextButton", row)
    click.Size                   = UDim2.new(1,0,1,0)
    click.BackgroundTransparency = 1
    click.Text                   = ""
    click.MouseButton1Click:Connect(function()
        state          = not state
        Config[key]    = state
        refresh()
        if cb then cb(state) end
    end)
end

local function newSlider(parent, label, key, minV, maxV, order, cb)
    local row = Instance.new("Frame")
    row.Size             = UDim2.new(1,-10,0,48)
    row.BackgroundColor3 = Color3.fromRGB(24,28,46)
    row.BorderSizePixel  = 0
    row.LayoutOrder      = order
    row.Parent           = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0,7)

    local lbl = Instance.new("TextLabel", row)
    lbl.Size                   = UDim2.new(1,-10,0,20)
    lbl.Position               = UDim2.new(0,10,0,4)
    lbl.BackgroundTransparency = 1
    lbl.Text                   = label .. ": " .. tostring(Config[key])
    lbl.TextColor3             = Color3.fromRGB(210,210,225)
    lbl.TextSize               = 12
    lbl.Font                   = Enum.Font.Gotham
    lbl.TextXAlignment         = Enum.TextXAlignment.Left

    local track = Instance.new("Frame", row)
    track.Size             = UDim2.new(1,-20,0,6)
    track.Position         = UDim2.new(0,10,0,32)
    track.BackgroundColor3 = Color3.fromRGB(60,60,80)
    track.BorderSizePixel  = 0
    Instance.new("UICorner", track).CornerRadius = UDim.new(1,0)

    local fill = Instance.new("Frame", track)
    fill.Size             = UDim2.new((Config[key]-minV)/(maxV-minV),0,1,0)
    fill.BackgroundColor3 = Color3.fromRGB(218,165,32)
    fill.BorderSizePixel  = 0
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1,0)

    local drag = false
    track.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = true end end)
    track.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end end)
    UserInputService.InputChanged:Connect(function(i)
        if drag and i.UserInputType == Enum.UserInputType.MouseMovement then
            local r = math.clamp((i.Position.X - track.AbsolutePosition.X)/track.AbsoluteSize.X, 0, 1)
            local v = math.floor(minV + (maxV-minV)*r)
            Config[key] = v
            fill.Size   = UDim2.new(r,0,1,0)
            lbl.Text    = label .. ": " .. v
            if cb then cb(v) end
        end
    end)
end

local function newButton(parent, label, order, cb)
    local btn = Instance.new("TextButton")
    btn.Size             = UDim2.new(1,-10,0,30)
    btn.BackgroundColor3 = Color3.fromRGB(218,165,32)
    btn.Text             = label
    btn.TextColor3       = Color3.fromRGB(13,17,30)
    btn.TextSize         = 12
    btn.Font             = Enum.Font.GothamBold
    btn.BorderSizePixel  = 0
    btn.LayoutOrder      = order
    btn.Parent           = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0,7)
    btn.MouseButton1Click:Connect(function() if cb then cb() end end)
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(180,135,20)}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(218,165,32)}):Play()
    end)
end

-- ═══════════════════════════════════════
--            BUILD TABS
-- ═══════════════════════════════════════

-- ── Tab: PLAYER ────────────────────────────────────────────────
local pPage = newTab("🏃", "Nhân Vật", 1)
newSection(pPage, "Di Chuyển", 1)
newSlider(pPage,  "Tốc Độ Chạy", "WalkSpeed", 16, 500, 2)
newSlider(pPage,  "Lực Nhảy",    "JumpPower",  50, 500, 3)
newToggle(pPage,  "Bay (Fly)",   "Fly", 4, function(v)
    if v then enableFly()
    else Config.Fly = false end
end)
newToggle(pPage, "Xuyên Tường (NoClip)",  "NoClip",       5)
newToggle(pPage, "Nhảy Vô Hạn",           "InfiniteJump", 6)
newSection(pPage, "Hồi Phục", 7)
newButton(pPage, "Reset Speed & Jump", 8, function()
    Config.WalkSpeed = 16
    Config.JumpPower = 50
    notify("Nhân Vật", "Đã reset tốc độ về mặc định")
end)

-- ── Tab: TELEPORT ──────────────────────────────────────────────
local tpPage = newTab("🌀", "Teleport", 2)
newSection(tpPage, "Địa Điểm Chính", 1)
local tpList = {
    {"🏦 Ngân Hàng",   function() tpTo(findByName("NganHang","Bank","ngan_hang")) end},
    {"🏪 Siêu Thị",    function() tpTo(findByName("SieuThi","Shop","store")) end},
    {"🏥 Bệnh Viện",   function() tpTo(findByName("BenhVien","Hospital","benh_vien")) end},
    {"👮 Cảnh Sát",    function() tpTo(findByName("CanhSat","Police","canh_sat")) end},
    {"🏫 Trường Học",  function() tpTo(findByName("TruongHoc","School","truong")) end},
    {"🏠 Nhà Ở",       function() tpTo(findByName("NhaO","House","nha")) end},
    {"🚗 Bãi Xe",      function() tpTo(findByName("BaiXe","Garage","garage","bai_xe")) end},
    {"⛽ Cây Xăng",    function() tpTo(findByName("XangDau","Gas","petrol","xang")) end},
    {"🍜 Nhà Hàng",    function() tpTo(findByName("NhaHang","Restaurant","food")) end},
    {"🏛️ Toà Thị Chính",function() tpTo(findByName("ToaThiChinh","CityHall","city")) end},
}
for i, v in ipairs(tpList) do
    local name, fn = v[1], v[2]
    newButton(tpPage, name, i+1, fn)
end
newSection(tpPage, "Teleport Tới Người Chơi", #tpList+2)
newButton(tpPage, "TP tới người chơi ngẫu nhiên", #tpList+3, function()
    local list = Players:GetPlayers()
    for _, p in ipairs(list) do
        if p ~= LocalPlayer and p.Character then
            local r = p.Character:FindFirstChild("HumanoidRootPart")
            if r and HRP then
                HRP.CFrame = r.CFrame * CFrame.new(2,0,2)
                notify("Teleport","Đã TP tới " .. p.Name)
                return
            end
        end
    end
    notify("Teleport","Không có ai trong server!")
end)

-- ── Tab: ESP ───────────────────────────────────────────────────
local ePage = newTab("👁️", "ESP", 3)
newSection(ePage, "Hiển Thị", 1)
newToggle(ePage, "ESP Người Chơi",  "PlayerESP",  2)
newToggle(ePage, "ESP Phương Tiện", "VehicleESP", 3)
newToggle(ePage, "ESP Cửa Hàng",   "ShopESP",    4)
newSection(ePage, "Hành Động", 5)
newButton(ePage, "Xoá Tất Cả ESP", 6, function()
    clearESP()
    notify("ESP","Đã xoá tất cả ESP")
end)

-- ── Tab: CÔNG VIỆC ─────────────────────────────────────────────
local wPage = newTab("💼", "Công Việc", 4)
newSection(wPage, "Auto Làm Việc", 1)
newToggle(wPage, "Auto Tương Tác (E/Click)", "AutoWork", 2, function(v)
    notify("Công Việc", v and "Đã bật Auto Work!" or "Đã tắt Auto Work")
end)
newSection(wPage, "Ghi Chú", 3)
-- Info label
local info = Instance.new("TextLabel")
info.Size                   = UDim2.new(1,-10,0,60)
info.BackgroundColor3       = Color3.fromRGB(24,28,46)
info.BackgroundTransparency = 0
info.Text                   = "Auto Work sẽ tự động click\nvào vị trí trung tâm màn hình.\nHãy đứng gần NPC làm việc!"
info.TextColor3             = Color3.fromRGB(180,180,180)
info.TextSize               = 11
info.Font                   = Enum.Font.Gotham
info.TextWrapped            = true
info.BorderSizePixel        = 0
info.LayoutOrder            = 4
info.Parent                 = wPage
Instance.new("UICorner", info).CornerRadius = UDim.new(0,7)

-- ── Tab: MÔI TRƯỜNG ────────────────────────────────────────────
local envPage = newTab("🌤️", "Môi Trường", 5)
newSection(envPage, "Ánh Sáng & Thời Gian", 1)
newToggle(envPage, "Fullbright (Sáng Tối Đa)", "Fullbright", 2)
newToggle(envPage, "Tùy Chỉnh Giờ",             "TimeOfDay",  3)
newSlider(envPage, "Giờ Trong Game",             "TimeValue", 0, 24, 4)
newSection(envPage, "Camera", 5)
newToggle(envPage, "Custom FOV", "CustomFOV", 6)
newSlider(envPage, "FOV Value",  "FOVValue", 30, 120, 7)

-- ── Tab: TIỆN ÍCH ──────────────────────────────────────────────
local mPage = newTab("⚙️", "Tiện Ích", 6)
newSection(mPage, "Hệ Thống", 1)
newToggle(mPage, "Anti AFK",  "AntiAFK",  2)
newToggle(mPage, "Hiện FPS",  "ShowFPS",  3)
newSection(mPage, "Server", 4)
newButton(mPage, "Copy Server ID", 5, function()
    setclipboard(game.JobId)
    notify("Server","Đã copy Server ID!")
end)
newButton(mPage, "Rejoin Server", 6, function()
    game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer)
end)
newSection(mPage, "Thông Tin", 7)
newButton(mPage, "ℹ️  CDVN Hub v1.0  🇻🇳", 8, function()
    notify("CDVN Hub","Version 1.0 — Cộng Đồng Việt Nam Script")
end)

-- ── FPS Counter ────────────────────────────────────────────────
local fpsLbl = Instance.new("TextLabel")
fpsLbl.Size                   = UDim2.new(0,80,0,18)
fpsLbl.Position               = UDim2.new(1,-85,1,-22)
fpsLbl.BackgroundTransparency = 1
fpsLbl.TextColor3             = Color3.fromRGB(218,165,32)
fpsLbl.TextSize               = 11
fpsLbl.Font                   = Enum.Font.GothamBold
fpsLbl.Text                   = ""
fpsLbl.TextXAlignment         = Enum.TextXAlignment.Right
fpsLbl.Parent                 = Main

local frames, last = 0, tick()
RunService.RenderStepped:Connect(function()
    frames += 1
    if tick()-last >= 1 then
        fpsLbl.Text = Config.ShowFPS and ("FPS: "..frames) or ""
        frames, last = 0, tick()
    end
end)

-- ── Activate first tab ─────────────────────────────────────────
activeTab = "Nhân Vật"
tabBtns["Nhân Vật"].BackgroundColor3 = Color3.fromRGB(218,165,32)
tabBtns["Nhân Vật"].TextColor3       = Color3.fromRGB(13,17,30)
tabPages["Nhân Vật"].Visible         = true

-- ── Toggle key: RightShift ─────────────────────────────────────
UserInputService.InputBegan:Connect(function(i, gp)
    if not gp and i.KeyCode == Enum.KeyCode.RightShift then
        Main.Visible = not Main.Visible
    end
end)

_G.FastAttack = true          -- Bật/Tắt (true = bật)
_G.AttackRange = 60           -- Phạm vi tấn công (studs) - càng lớn càng xa
_G.HitRate = 0.1              -- Tốc độ đánh (thấp = càng nhanh). Ví dụ: 0.05 là rất nhanh
_G.Combo = 2                  -- Số hit mỗi lần (tăng cao hơn sẽ mạnh hơn nhưng dễ lag/kick)

local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local plr = Players.LocalPlayer

local Net = require(RS.Modules.Net)
local Combat = require(RS.Modules.CombatUtil)

local hit = Net:RemoteEvent("RegisterHit", true)
local atk = RS.Modules.Net["RE/RegisterAttack"]

local last = 0

task.spawn(function()
    while task.wait() do
        if not _G.FastAttack then continue end

        local char = plr.Character
        if not char then continue end

        local root = char:FindFirstChild("HumanoidRootPart")
        local tool = char:FindFirstChildOfClass("Tool")

        if not (root and tool) then continue end

        if tick() - last < _G.HitRate then continue end
        last = tick()

        local weapon = Combat:GetWeaponName(tool)
        local id = tostring(plr.UserId):sub(2,4)

        local fired = false

        for _, mob in ipairs(workspace.Enemies:GetChildren()) do
            local hrp = mob:FindFirstChild("HumanoidRootPart")
            local hum = mob:FindFirstChild("Humanoid")

            if hrp and hum and hum.Health > 0 then
                if (hrp.Position - root.Position).Magnitude <= _G.AttackRange then
                    
                    if not fired then
                        atk:FireServer()
                        fired = true
                    end

                    for i = 1, _G.Combo do
                        hit:FireServer(hrp, {{mob, hrp}}, nil, nil, id)
                    end

                    Combat:ApplyDamageHighlight(mob, char, weapon, hrp)
                end
            end
        end
    end
end)

print("✅ Fast Attack đã chạy! Chỉnh _G. ở trên để tùy biến.")

-- ── Startup ────────────────────────────────────────────────────
notify("CDVN Hub", "Script đã tải! Nhấn RightShift để ẩn/hiện GUI 🇻🇳", 5)
print([[
╔══════════════════════════════════════════╗
║  🇻🇳  CỘNG ĐỒNG VIỆT NAM HUB v1.0       ║
║  RightShift = Toggle GUI                 ║
║  Tabs: Nhân Vật | Teleport | ESP         ║
║        Công Việc | Môi Trường | Tiện Ích ║
╚══════════════════════════════════════════╝
]])
