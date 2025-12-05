local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local mouse = player:GetMouse()

-- НАСТРОЙКИ
local cfg = {
    aimbot = false,
    esp = true,
    teamcheck = false,
    hitbox = false,
    fly = true,
    flyspeed = 100,
    hitboxsize = 3.0,
    fov = 180,
    aimkey = Enum.KeyCode.Q,
    flykey = Enum.KeyCode.E,
    holdaim = false,
    holdfly = false,
    choosingaim = false,
    choosingfly = false
}

-- ESP
local esp = {}
local function addesp(p)
    if p == player or esp[p] then return end
    esp[p] = {box = Drawing.new("Square"), name = Drawing.new("Text")}
    esp[p].box.Thickness = 1.5
    esp[p].box.Color = Color3.fromRGB(200, 0, 255)
    esp[p].box.Filled = false
    esp[p].box.Transparency = 1
    esp[p].name.Size = 15
    esp[p].name.Color = Color3.fromRGB(200, 0, 255)
    esp[p].name.Outline = true
    esp[p].name.Center = true
end
local function remesp(p)
    if esp[p] then
        esp[p].box:Remove()
        esp[p].name:Remove()
        esp[p] = nil
    end
end

-- HITBOX EXPANDER
local function updatehitbox()
    if not cfg.hitbox then return end
    for _, p in Players:GetPlayers() do
        if p ~= player and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            local head = p.Character:FindFirstChild("Head")
            if hrp then
                hrp.Size = Vector3.new(cfg.hitboxsize*2, cfg.hitboxsize*5, cfg.hitboxsize*2)
                hrp.Transparency = 0.7
                hrp.CanCollide = false
            end
            if head then
                head.Size = Vector3.new(cfg.hitboxsize*1.6, cfg.hitboxsize*1.6, cfg.hitboxsize*1.6)
                head.Transparency = 0.6
                head.CanCollide = false
            end
        end
    end
end

-- FLY — CFrame + Noclip (не кикает)
local flyloop, nocliploop
local function startfly()
    if flyloop then return end
    local char = player.Character or player.CharacterAdded:Wait()
    local root = char:WaitForChild("HumanoidRootPart")

    flyloop = RunService.Heartbeat:Connect(function(dt)
        if not cfg.holdfly then return end
        local dir = Vector3.new(0,0,0)
        local look = camera.CFrame.LookVector
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += look end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= look end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0,1,0) end
        if dir.Magnitude > 0 then
            root.CFrame = root.CFrame + dir.Unit * cfg.flyspeed * dt * 60
        end
    end)

    nocliploop = RunService.Stepped:Connect(function()
        if cfg.holdfly and player.Character then
            for _, part in player.Character:GetDescendants() do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end)
end
local function stopfly()
    if flyloop then flyloop:Disconnect() flyloop = nil end
    if nocliploop then nocliploop:Disconnect() nocliploop = nil end
end

-- GUI — NURSULTAN STYLE
local gui = Instance.new("ScreenGui")
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0, 800, 0, 500)
main.Position = UDim2.new(0.5, -400, 0.5, -250)
main.BackgroundColor3 = Color3.fromRGB(15, 10, 25)
main.BackgroundTransparency = 0.1
main.BorderSizePixel = 0
main.Visible = false

local mainc = Instance.new("UICorner", main)
mainc.CornerRadius = UDim.new(0, 12)

local maing = Instance.new("UIGradient", main)
maing.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 15, 40)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 5, 20))
}

local title = Instance.new("TextLabel", main)
title.Size = UDim2.new(1, 0, 0, 60)
title.BackgroundTransparency = 1
title.Text = "NURSULTAN CLIENT 2025"
title.TextColor3 = Color3.fromRGB(180, 0, 255)
title.TextSize = 32
title.Font = Enum.Font.GothamBold

local close = Instance.new("TextButton", main)
close.Size = UDim2.new(0, 36, 0, 36)
close.Position = UDim2.new(1, -46, 0, 10)
close.BackgroundTransparency = 1
close.Text = "×"
close.TextColor3 = Color3.fromRGB(255, 100, 100)
close.TextSize = 36
close.MouseButton1Click:Connect(function()
    main.Visible = not main.Visible
end)

-- ТАБЫ
local tabs = {"Combat", "Movement", "Visuals", "Player", "Miscellaneous"}
local active = "Combat"
local tabframes = {}

for i, name in ipairs(tabs) do
    local btn = Instance.new("TextButton", main)
    btn.Size = UDim2.new(0, 140, 0, 45)
    btn.Position = UDim2.new(0, 20 + (i-1)*150, 0, 70)
    btn.BackgroundColor3 = Color3.fromRGB(35, 20, 55)
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(200, 200, 255)
    btn.TextSize = 18
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    btn.MouseButton1Click:Connect(function()
        active = name
        for _, f in pairs(tabframes) do
            f.Visible = (f.Name == name)
        end
    end)
end

-- Создание табов
local function newtab(name)
    local f = Instance.new("Frame", main)
    f.Size = UDim2.new(1, -40, 1, -130)
    f.Position = UDim2.new(0, 20, 0, 130)
    f.BackgroundTransparency = 1
    f.Name = name
    f.Visible = (name == "Combat")
    table.insert(tabframes, f)
    return f
end

local combat = newtab("Combat")
local movement = newtab("Movement")
local visuals = newtab("Visuals")

-- Чекбокс и слайдер (коротко)
local y = 20
local function check(p, t, k)
    local b = Instance.new("TextButton", p)
    b.Size = UDim2.new(1, -20, 0, 40)
    b.Position = UDim2.new(0, 10, 0, y)
    b.BackgroundColor3 = Color3.fromRGB(30, 20, 50)
    b.Text = t
    b.TextColor3 = cfg[k] and Color3.fromRGB(200, 0, 255) or Color3.fromRGB(150, 150, 150)
    b.TextXAlignment = "Left"
    b.TextSize = 16
    Instance.new("UICorner", b)
    local i = Instance.new("Frame", b)
    i.Size = UDim2.new(0, 24, 0, 24)
    i.Position = UDim2.new(1, -34, 0.5, -12)
    i.BackgroundColor3 = cfg[k] and Color3.fromRGB(200, 0, 255) or Color3.fromRGB(60, 40, 80)
    Instance.new("UICorner", i)
    b.MouseButton1Click:Connect(function()
        cfg[k] = not cfg[k]
        i.BackgroundColor3 = cfg[k] and Color3.fromRGB(200, 0, 255) or Color3.fromRGB(60, 40, 80)
        b.TextColor3 = cfg[k] and Color3.fromRGB(200, 0, 255) or Color3.fromRGB(150, 150, 150)
    end)
    y += 50
end

local function slide(p, t, k, min, max, def)
    local l = Instance.new("TextLabel", p)
    l.Size = UDim2.new(1, -20, 0, 30)
    l.Position = UDim2.new(0, 10, 0, y)
    l.BackgroundTransparency = 1
    l.Text = t .. def
    l.TextColor3 = Color3.fromRGB(200, 200, 255)
    l.TextXAlignment = "Left"
    l.TextSize = 16

    local bar = Instance.new("Frame", p)
    bar.Size = UDim2.new(1, -20, 0, 12)
    bar.Position = UDim2.new(0, 10, 0, y + 35)
    bar.BackgroundColor3 = Color3.fromRGB(50, 30, 70)
    Instance.new("UICorner", bar)

    local fill = Instance.new("Frame", bar)
    fill.Size = UDim2.new((def - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(200, 0, 255)
    Instance.new("UICorner", fill)

    local d = false
    bar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then d = true end end)
    UserInputService.InputChanged:Connect(function(i)
        if d and i.UserInputType == Enum.UserInputType.MouseMovement then
            local r = math.clamp((i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
            local v = math.floor(min + r * (max - min))
            if k == "fov" then cfg.fov = v elseif k == "flyspeed" then cfg.flyspeed = v elseif k == "hitboxsize" then cfg.hitboxsize = v / 10 end
            l.Text = t .. v
            fill.Size = UDim2.new(r, 0, 1, 0)
        end
    end)
    UserInputService.InputEnded:Connect(function() d = false end)
    y += 70
end

-- Заполнение
y = 20
check(combat, "Aimbot", "aimbot")
check(combat, "Hit Boxes", "hitbox")
check(combat, "Team Check", "teamcheck")

y = 20
check(movement, "Flight", "fly")
slide(movement, "Fly Speed: ", "flyspeed", 20, 300, 100)

y = 20
check(visuals, "ESP", "esp")
slide(visuals, "FOV: ", "fov", 50, 600, 180)

-- БИНДЫ
local aimbind = Instance.new("TextButton", main)
aimbind.Size = UDim2.new(0, 170, 0, 40)
aimbind.Position = UDim2.new(0, 20, 1, -60)
aimbind.BackgroundColor3 = Color3.fromRGB(40, 20, 60)
aimbind.Text = "AIM KEY: Q"
aimbind.TextColor3 = Color3.fromRGB(200, 200, 255)
Instance.new("UICorner", aimbind)
aimbind.MouseButton1Click:Connect(function()
    cfg.choosingaim = true
    aimbind.Text = "PRESS KEY..."
    aimbind.BackgroundColor3 = Color3.fromRGB(255, 180, 0)
end)

local flybind = Instance.new("TextButton", main)
flybind.Size = UDim2.new(0, 170, 0, 40)
flybind.Position = UDim2.new(0, 200, 1, -60)
flybind.BackgroundColor3 = Color3.fromRGB(40, 20, 60)
flybind.Text = "FLY KEY: E"
flybind.TextColor3 = Color3.fromRGB(200, 200, 255)
Instance.new("UICorner", flybind)
flybind.MouseButton1Click:Connect(function()
    cfg.choosingfly = true
    flybind.Text = "PRESS KEY..."
    flybind.BackgroundColor3 = Color3.fromRGB(255, 180, 0)
end)

-- ОСНОВНОЙ ЦИКЛ
RunService.RenderStepped:Connect(function()
    updatehitbox()

    -- ESP
    if cfg.esp then
        for p, e in pairs(esp) do
            local c = p.Character
            if c and c:FindFirstChild("Head") then
                if cfg.teamcheck and p.Team == player.Team then
                    e.box.Visible = false
                    e.name.Visible = false
                    continue
                end
                local pos, on = camera:WorldToViewportPoint(c.Head.Position)
                if on and pos.Z > 0 then
                    local s = 1000 / pos.Z
                    e.box.Size = Vector2.new(s, s * 2)
                    e.box.Position = Vector2.new(pos.X - s / 2, pos.Y - s)
                    e.box.Visible = true
                    e.name.Text = p.DisplayName
                    e.name.Position = Vector2.new(pos.X, pos.Y - s - 20)
                    e.name.Visible = true
                else
                    e.box.Visible = false
                    e.name.Visible = false
                end
            end
        end
    end

    -- AIMBOT — 100% РАБОЧИЙ
    if cfg.aimbot and cfg.holdaim then
        local best, bestd = nil, cfg.fov
        for _, p in Players:GetPlayers() do
            if p ~= player and p.Character and p.Character:FindFirstChild("Head") then
                if cfg.teamcheck and p.Team == player.Team then continue end
                local head = p.Character.Head
                local screenPos, onScreen = camera:WorldToViewportPoint(head.Position)
                if onScreen then
                    local dist = (Vector2.new(screenPos.X, screenPos.Y) - Vector2.new(mouse.X, mouse.Y)).Magnitude
                    if dist < bestd then
                        bestd = dist
                        best = head
                    end
                end
            end
        end
        if best then
            camera.CFrame = CFrame.new(camera.CFrame.Position, best.Position)
        end
    end
end)

-- УПРАВЛЕНИЕ
UserInputService.InputBegan:Connect(function(i, g)
    if g then return end
    if i.KeyCode == Enum.KeyCode.RightShift then main.Visible = not main.Visible end
    if cfg.choosingaim then
        cfg.aimkey = i.KeyCode
        aimbind.Text = "AIM KEY: " .. i.KeyCode.Name
        cfg.choosingaim = false
        aimbind.BackgroundColor3 = Color3.fromRGB(40, 20, 60)
    end
    if cfg.choosingfly then
        cfg.flykey = i.KeyCode
        flybind.Text = "FLY KEY: " .. i.KeyCode.Name
        cfg.choosingfly = false
        flybind.BackgroundColor3 = Color3.fromRGB(40, 20, 60)
    end
    if i.KeyCode == cfg.aimkey then cfg.holdaim = true end
    if i.KeyCode == cfg.flykey then cfg.holdfly = true startfly() end
end)

UserInputService.InputEnded:Connect(function(i)
    if i.KeyCode == cfg.aimkey then cfg.holdaim = false end
    if i.KeyCode == cfg.flykey then cfg.holdfly = false end
end)

-- ESP подключение
for _, p in Players:GetPlayers() do
    if p ~= player then addesp(p) end
end
Players.PlayerAdded:Connect(addesp)
Players.PlayerRemoving:Connect(remesp)

print("run")