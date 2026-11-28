-- ============================================================
-- MENU: MinhVuIOS-ShinnCtew (Full Version)
-- Chức năng: Speed, Fly, Teleport, ESP, Buff Damage,
--            Auto Egg, Noclip (2 loại), Auto Farm Quái, Buff Tiền
-- ============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local Config = {
    WalkSpeed = 16,
    JumpPower = 50,
    FlySpeed = 50,
    FlyEnabled = false,
    ESPEnabled = false,
    DamageBuff = false,
    AutoEggEnabled = false,
    SelectedMonster = nil,
    HomePosition = nil,
    EggLoop = false,
    -- Noclip
    NoclipFront = false,   -- Loại 1: xuyên phía trước
    NoclipAll = false,     -- Loại 2: xuyên mọi vật
    NoclipConnection = nil,
    -- Auto Farm
    AutoFarmEnabled = false,
    FarmRadius = 100,
    FarmDelay = 0.5,
    -- Buff Tiền
    MoneyBuff = false,
}

-- ============================================================
-- 1. GIAO DIỆN MENU (mở rộng)
-- ============================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MinhVuIOS_ShinnCtew"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local IconButton = Instance.new("TextButton")
IconButton.Size = UDim2.new(0, 50, 0, 50)
IconButton.Position = UDim2.new(0, 10, 0, 10)
IconButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
IconButton.Text = "MV"
IconButton.TextColor3 = Color3.fromRGB(0, 255, 0)
IconButton.Font = Enum.Font.SourceSansBold
IconButton.TextSize = 20
IconButton.Parent = ScreenGui
IconButton.Draggable = true

-- Khung chính có thanh cuộn dọc
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 340, 0, 600)
MainFrame.Position = UDim2.new(0.5, -170, 0.5, -300)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainFrame.BorderSizePixel = 2
MainFrame.BorderColor3 = Color3.fromRGB(0, 255, 0)
MainFrame.Visible = false
MainFrame.Parent = ScreenGui

local ScrollFrame = Instance.new("ScrollingFrame")
ScrollFrame.Size = UDim2.new(1, 0, 1, -40)
ScrollFrame.Position = UDim2.new(0, 0, 0, 40)
ScrollFrame.BackgroundTransparency = 1
ScrollFrame.ScrollBarThickness = 6
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 900)
ScrollFrame.Parent = MainFrame

local UIList = Instance.new("UIListLayout")
UIList.Padding = UDim.new(0, 5)
UIList.Parent = ScrollFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(0, 100, 0)
Title.Text = "MinhVuIOS-ShinnCtew"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 18
Title.Parent = MainFrame

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -35, 0, 5)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Parent = Title

local function ToggleMenu()
    MainFrame.Visible = not MainFrame.Visible
end
IconButton.MouseButton1Click:Connect(ToggleMenu)
CloseBtn.MouseButton1Click:Connect(ToggleMenu)

-- Hàm tạo nút nhanh
local function MakeButton(text, color, parent)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.9, 0, 0, 30)
    b.BackgroundColor3 = color or Color3.fromRGB(50, 50, 50)
    b.Text = text
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.TextSize = 13
    b.Parent = parent or ScrollFrame
    return b
end

-- Hàm tạo label
local function MakeLabel(text, parent)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(0.9, 0, 0, 20)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Color3.fromRGB(255, 255, 255)
    l.TextSize = 12
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent or ScrollFrame
    return l
end

-- ============================================================
-- 2. TỐC ĐỘ & NHẢY CAO
-- ============================================================
local function GetHumanoid()
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("Humanoid") then return char.Humanoid end
    return nil
end
local function GetRoot()
    local char = LocalPlayer.Character
    if char then return char:FindFirstChild("HumanoidRootPart") end
    return nil
end

MakeLabel("Tốc độ:")
local SpeedBox = Instance.new("TextBox")
SpeedBox.Size = UDim2.new(0.5, 0, 0, 28)
SpeedBox.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
SpeedBox.TextColor3 = Color3.fromRGB(255, 255, 255)
SpeedBox.Text = "16"
SpeedBox.Parent = ScrollFrame
SpeedBox.FocusLost:Connect(function()
    local n = tonumber(SpeedBox.Text)
    if n and n > 0 then
        Config.WalkSpeed = n
        local hum = GetHumanoid(); if hum then hum.WalkSpeed = n end
    end
end)

local SpeedBtn = MakeButton("Chạy Nhanh", Color3.fromRGB(0, 150, 0))
SpeedBtn.MouseButton1Click:Connect(function()
    local hum = GetHumanoid(); if hum then hum.WalkSpeed = Config.WalkSpeed end
end)

MakeLabel("Lực nhảy:")
local JumpBox = Instance.new("TextBox")
JumpBox.Size = UDim2.new(0.5, 0, 0, 28)
JumpBox.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
JumpBox.TextColor3 = Color3.fromRGB(255, 255, 255)
JumpBox.Text = "50"
JumpBox.Parent = ScrollFrame
JumpBox.FocusLost:Connect(function()
    local n = tonumber(JumpBox.Text)
    if n and n > 0 then
        Config.JumpPower = n
        local hum = GetHumanoid(); if hum then hum.JumpPower = n end
    end
end)

local JumpBtn = MakeButton("Nhảy Cao", Color3.fromRGB(0, 150, 0))
JumpBtn.MouseButton1Click:Connect(function()
    local hum = GetHumanoid()
    if hum then hum.JumpPower = Config.JumpPower; hum.UseJumpPower = true end
end)

-- ============================================================
-- 3. FLY
-- ============================================================
local FlyBtn = MakeButton("Bật/Tắt Fly", Color3.fromRGB(150, 0, 150))
local FlyConn
FlyBtn.MouseButton1Click:Connect(function()
    Config.FlyEnabled = not Config.FlyEnabled
    local hum = GetHumanoid()
    local root = GetRoot()
    if Config.FlyEnabled and hum and root then
        FlyBtn.Text = "Fly: ĐANG BẬT"
        hum.PlatformStand = true
        FlyConn = RunService.RenderStepped:Connect(function()
            if not Config.FlyEnabled or not root or not hum then return end
            local dir = Vector3.new()
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + workspace.CurrentCamera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - workspace.CurrentCamera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - workspace.CurrentCamera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + workspace.CurrentCamera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0,1,0) end
            root.Velocity = dir.Magnitude > 0 and dir.Unit * Config.FlySpeed or Vector3.new(0,0,0)
        end)
    else
        FlyBtn.Text = "Bật/Tắt Fly"
        if hum then hum.PlatformStand = false end
        if FlyConn then FlyConn:Disconnect() end
    end
end)

-- ============================================================
-- 4. TELEPORT TỚI CHUỘT
-- ============================================================
local TpBtn = MakeButton("Teleport tới chuột", Color3.fromRGB(0, 100, 150))
TpBtn.MouseButton1Click:Connect(function()
    local root = GetRoot()
    if root then
        local pos = Mouse.Hit.p
        if pos then root.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0)) end
    end
end)

-- ============================================================
-- 5. ESP
-- ============================================================
local EspBtn = MakeButton("Bật/Tắt ESP", Color3.fromRGB(200, 100, 0))

local function CreateHighlight(obj, color)
    if not obj then return end
    local old = obj:FindFirstChild("MinhVuESP")
    if old then old:Destroy() end
    local hl = Instance.new("Highlight")
    hl.Name = "MinhVuESP"
    hl.Adornee = obj
    hl.FillColor = color
    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
    hl.FillTransparency = 0.5
    hl.OutlineTransparency = 0
    hl.Parent = obj
end

local function UpdateESP()
    if not Config.ESPEnabled then return end
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            CreateHighlight(plr.Character, Color3.fromRGB(255, 0, 0))
        end
    end
    for _, obj in pairs(workspace:GetChildren()) do
        if obj ~= LocalPlayer.Character and obj:FindFirstChild("Humanoid") and obj:FindFirstChild("HumanoidRootPart") then
            local isPlayer = false
            for _, p in pairs(Players:GetPlayers()) do
                if p.Character == obj then isPlayer = true; break end
            end
            if not isPlayer then CreateHighlight(obj, Color3.fromRGB(0, 255, 0)) end
        end
    end
end

EspBtn.MouseButton1Click:Connect(function()
    Config.ESPEnabled = not Config.ESPEnabled
    EspBtn.Text = Config.ESPEnabled and "ESP: ĐANG BẬT" or "Bật/Tắt ESP"
    if Config.ESPEnabled then
        task.spawn(function()
            while Config.ESPEnabled do UpdateESP(); task.wait(1) end
        end)
    else
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj.Name == "MinhVuESP" then obj:Destroy() end
        end
    end
end)

-- ============================================================
-- 6. BUFF DAMAGE
-- ============================================================
local DmgBtn = MakeButton("Buff Damage 999999+", Color3.fromRGB(200, 0, 0))
local function HookDamage()
    pcall(function()
        local old
        old = hookmetamethod(game, "__namecall", function(self, ...)
            local method = getnamecallmethod()
            local args = {...}
            if not checkcaller() and (method == "FireServer" or method == "InvokeServer") then
                for i, v in pairs(args) do
                    if type(v) == "number" and v > 0 and v < 1000 then args[i] = 999999999 end
                end
            end
            return old(self, unpack(args))
        end)
    end)
end
DmgBtn.MouseButton1Click:Connect(function()
    Config.DamageBuff = not Config.DamageBuff
    if Config.DamageBuff then DmgBtn.Text = "Damage: ĐANG BUFF"; HookDamage()
    else DmgBtn.Text = "Buff Damage 999999+" end
end)

-- ============================================================
-- 7. AUTO LẤY TRỨNG (giữ nguyên từ trước)
-- ============================================================
local MonsterFrame = Instance.new("ScrollingFrame")
MonsterFrame.Size = UDim2.new(0.9, 0, 0, 100)
MonsterFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MonsterFrame.Visible = false
MonsterFrame.ScrollBarThickness = 6
MonsterFrame.Parent = ScrollFrame

local MonsterList = Instance.new("UIListLayout")
MonsterList.Parent = MonsterFrame

local SelectMonsterBtn = MakeButton("Chọn quái lấy trứng", Color3.fromRGB(100, 100, 0))
SelectMonsterBtn.MouseButton1Click:Connect(function()
    for _, c in pairs(MonsterFrame:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    local count = 0
    for _, obj in pairs(workspace:GetChildren()) do
        if obj:FindFirstChild("Humanoid") and obj:FindFirstChild("HumanoidRootPart") and obj ~= LocalPlayer.Character then
            local isPlayer = false
            for _, p in pairs(Players:GetPlayers()) do
                if p.Character == obj then isPlayer = true; break end
            end
            if not isPlayer then
                count = count + 1
                local b = Instance.new("TextButton")
                b.Size = UDim2.new(1, 0, 0, 25)
                b.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
                b.Text = obj.Name
                b.TextColor3 = Color3.fromRGB(255, 255, 255)
                b.TextSize = 12
                b.Parent = MonsterFrame
                b.MouseButton1Click:Connect(function()
                    Config.SelectedMonster = obj
                    SelectMonsterBtn.Text = "Đã chọn: " .. obj.Name
                    MonsterFrame.Visible = false
                end)
            end
        end
    end
    MonsterFrame.Visible = true
    MonsterFrame.CanvasSize = UDim2.new(0, 0, 0, count * 27)
end)

local SaveHomeBtn = MakeButton("Lưu vị trí chuồng", Color3.fromRGB(0, 100, 100))
SaveHomeBtn.MouseButton1Click:Connect(function()
    local root = GetRoot()
    if root then Config.HomePosition = root.Position end
end)

local AutoEggBtn = MakeButton("Auto Lấy Trứng", Color3.fromRGB(0, 150, 50))
local EggLoopBtn = MakeButton("Lặp lại: TẮT", Color3.fromRGB(50, 50, 150))
EggLoopBtn.MouseButton1Click:Connect(function()
    Config.EggLoop = not Config.EggLoop
    EggLoopBtn.Text = Config.EggLoop and "Lặp lại: BẬT" or "Lặp lại: TẮT"
end)

local function TeleportTo(pos)
    local root = GetRoot()
    if root then root.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0)); task.wait(0.2) end
end

local function AutoGetEgg()
    if not Config.SelectedMonster or not Config.HomePosition then return end
    local m = Config.SelectedMonster
    if not m or not m.Parent then Config.SelectedMonster = nil; return end
    local mr = m:FindFirstChild("HumanoidRootPart")
    if not mr then return end
    TeleportTo(mr.Position)
    task.wait(0.3)
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") and obj.Enabled then
            local p = obj.Parent
            if p and p:IsA("BasePart") then
                if (p.Position - GetRoot().Position).Magnitude < 20 then
                    fireproximityprompt(obj)
                    task.wait(0.2)
                end
            end
        end
    end
    task.wait(0.5)
    TeleportTo(Config.HomePosition)
end

local autoEggRunning = false
AutoEggBtn.MouseButton1Click:Connect(function()
    autoEggRunning = not autoEggRunning
    if autoEggRunning then
        AutoEggBtn.Text = "DỪNG Auto Lấy Trứng"
        AutoEggBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
        task.spawn(function()
            while autoEggRunning do
                AutoGetEgg()
                task.wait(1)
                if not Config.EggLoop then autoEggRunning = false; break end
            end
            AutoEggBtn.Text = "Auto Lấy Trứng"
            AutoEggBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 50)
        end)
    else
        AutoEggBtn.Text = "Auto Lấy Trứng"
        AutoEggBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 50)
    end
end)

-- ============================================================
-- 8. NOCLIP 2 LOẠI (MỚI)
-- ============================================================
MakeLabel("── Noclip ──")

-- Hàm bật/tắt va chạm toàn bộ bộ phận cơ thể
local function SetCollide(state)
    local char = LocalPlayer.Character
    if not char then return end
    for _, part in pairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = state
        end
    end
end

-- Loại 1: Xuyên phía trước (chỉ tắt va chạm khi đang di chuyển)
local NoclipFrontBtn = MakeButton("Noclip Phía Trước: TẮT", Color3.fromRGB(80, 80, 200))
NoclipFrontBtn.MouseButton1Click:Connect(function()
    Config.NoclipFront = not Config.NoclipFront
    NoclipFrontBtn.Text = Config.NoclipFront and "Noclip Phía Trước: BẬT" or "Noclip Phía Trước: TẮT"
    if Config.NoclipFront then
        -- Chỉ tắt va chạm của HumanoidRootPart để xuyên phía trước
        task.spawn(function()
            while Config.NoclipFront do
                local char = LocalPlayer.Character
                if char then
                    local root = char:FindFirstChild("HumanoidRootPart")
                    local hum = char:FindFirstChild("Humanoid")
                    if root and hum then
                        -- Nếu đang di chuyển thì tắt va chạm root, ngược lại bật lại
                        if hum.MoveDirection.Magnitude > 0.1 then
                            root.CanCollide = false
                        else
                            root.CanCollide = true
                        end
                    end
                end
                task.wait(0.1)
            end
            -- Khi tắt, bật lại va chạm
            SetCollide(true)
        end)
    else
        SetCollide(true)
    end
end)

-- Loại 2: Xuyên mọi vật cản (tắt va chạm toàn bộ, kể cả địa hình)
local NoclipAllBtn = MakeButton("Noclip Toàn Phần: TẮT", Color3.fromRGB(200, 80, 80))
NoclipAllBtn.MouseButton1Click:Connect(function()
    Config.NoclipAll = not Config.NoclipAll
    NoclipAllBtn.Text = Config.NoclipAll and "Noclip Toàn Phần: BẬT" or "Noclip Toàn Phần: TẮT"
    if Config.NoclipAll then
        -- Tắt va chạm liên tục mỗi frame (vì một số game tự bật lại)
        Config.NoclipConnection = RunService.Stepped:Connect(function()
            if Config.NoclipAll then SetCollide(false) end
        end)
    else
        if Config.NoclipConnection then Config.NoclipConnection:Disconnect() end
        SetCollide(true)
    end
end)

-- ============================================================
-- 9. AUTO FARM QUÁI (MỚI)
-- ============================================================
MakeLabel("── Auto Farm Quái ──")

MakeLabel("Bán kính farm (m):")
local RadiusBox = Instance.new("TextBox")
RadiusBox.Size = UDim2.new(0.5, 0, 0, 28)
RadiusBox.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
RadiusBox.TextColor3 = Color3.fromRGB(255, 255, 255)
RadiusBox.Text = "100"
RadiusBox.Parent = ScrollFrame
RadiusBox.FocusLost:Connect(function()
    local n = tonumber(RadiusBox.Text)
    if n and n > 0 then Config.FarmRadius = n end
end)

MakeLabel("Tốc độ farm (giây):")
local DelayBox = Instance.new("TextBox")
DelayBox.Size = UDim2.new(0.5, 0, 0, 28)
DelayBox.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
DelayBox.TextColor3 = Color3.fromRGB(255, 255, 255)
DelayBox.Text = "0.5"
DelayBox.Parent = ScrollFrame
DelayBox.FocusLost:Connect(function()
    local n = tonumber(DelayBox.Text)
    if n and n > 0 then Config.FarmDelay = n end
end)

local FarmBtn = MakeButton("Bật Auto Farm Quái", Color3.fromRGB(150, 50, 200))

-- Tìm quái gần nhất trong bán kính
local function FindNearestMonster()
    local root = GetRoot()
    if not root then return nil end
    local nearest, minDist = nil, Config.FarmRadius
    for _, obj in pairs(workspace:GetChildren()) do
        if obj ~= LocalPlayer.Character and obj:FindFirstChild("Humanoid") and obj:FindFirstChild("HumanoidRootPart") then
            local isPlayer = false
            for _, p in pairs(Players:GetPlayers()) do
                if p.Character == obj then isPlayer = true; break end
            end
            if not isPlayer and obj.Humanoid.Health > 0 then
                local dist = (obj.HumanoidRootPart.Position - root.Position).Magnitude
                if dist < minDist then minDist = dist; nearest = obj end
            end
        end
    end
    return nearest
end

-- Kích hoạt tool đang cầm (đánh quái)
local function ActivateTool()
    local char = LocalPlayer.Character
    if not char then return end
    local tool = char:FindFirstChildOfClass("Tool")
    if tool then
        pcall(function() tool:Activate() end)
    end
end

FarmBtn.MouseButton1Click:Connect(function()
    Config.AutoFarmEnabled = not Config.AutoFarmEnabled
    if Config.AutoFarmEnabled then
        FarmBtn.Text = "DỪNG Auto Farm"
        FarmBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
        task.spawn(function()
            while Config.AutoFarmEnabled do
                local monster = FindNearestMonster()
                if monster and monster:FindFirstChild("HumanoidRootPart") then
                    -- Tele đến quái
                    local root = GetRoot()
                    if root then
                        root.CFrame = CFrame.new(monster.HumanoidRootPart.Position + Vector3.new(0, 3, 3))
                        task.wait(0.1)
                        -- Đánh nhiều lần
                        for i = 1, 3 do
                            ActivateTool()
                            task.wait(0.05)
                        end
                    end
                end
                task.wait(Config.FarmDelay)
            end
            FarmBtn.Text = "Bật Auto Farm Quái"
            FarmBtn.BackgroundColor3 = Color3.fromRGB(150, 50, 200)
        end)
    else
        FarmBtn.Text = "Bật Auto Farm Quái"
        FarmBtn.BackgroundColor3 = Color3.fromRGB(150, 50, 200)
    end
end)

-- ============================================================
-- 10. BUFF TIỀN (MỚI)
-- ============================================================
MakeLabel("── Buff Tiền ──")

local MoneyBtn = MakeButton("Buff Tiền 999999999+", Color3.fromRGB(0, 180, 0))

-- Hook metamethod để sửa số tiền nhận được
local function EnableMoneyBuff()
    pcall(function()
        local old
        old = hookmetamethod(game, "__namecall", function(self, ...)
            local method = getnamecallmethod()
            local args = {...}
            -- Chỉ can thiệp khi gọi remote liên quan đến tiền
            if not checkcaller() and (method == "FireServer" or method == "InvokeServer") then
                local name = tostring(self.Name):lower()
                if name:find("money") or name:find("coin") or name:find("cash") or name:find("reward") or name:find("claim") then
                    for i, v in pairs(args) do
                        if type(v) == "number" and v > 0 and v < 100000 then
                            args[i] = 999999999
                        end
                    end
                end
            end
            return old(self, unpack(args))
        end)
    end)
    print("Money Buff: Đã hook")
end

MoneyBtn.MouseButton1Click:Connect(function()
    Config.MoneyBuff = not Config.MoneyBuff
    if Config.MoneyBuff then
        MoneyBtn.Text = "Tiền: ĐANG BUFF"
        EnableMoneyBuff()
    else
        MoneyBtn.Text = "Buff Tiền 999999999+"
    end
end)

-- ============================================================
-- 11. CỬ CHỈ 3 NGÓN
-- ============================================================
local touchCount = 0
UserInputService.TouchStarted:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    touchCount = touchCount + 1
    if touchCount >= 3 then ToggleMenu(); touchCount = 0 end
end)
UserInputService.TouchEnded:Connect(function(input, gameProcessed)
    touchCount = math.max(0, touchCount - 1)
end)

-- ============================================================
-- 12. KHỞI TẠO
-- ============================================================
LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(1)
    local hum = char:WaitForChild("Humanoid")
    if hum then
        hum.WalkSpeed = Config.WalkSpeed
        hum.JumpPower = Config.JumpPower
    end
end)

print("✅ Menu MinhVuIOS-ShinnCtew (Full) đã load!")