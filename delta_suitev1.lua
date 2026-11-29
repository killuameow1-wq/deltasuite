--[[
    DeltaSuite — Project Delta (PlaceId: 7336302630)
    Platform : Roblox Mobile (Android) + Delta Executor
    Language : Luau
    Aimbot   : AimV1 logic (camera lerp, prediction, wall/team check, FOV circle, aim button)
    Loot ESP : LootEspV1 logic (3-cat Drawing, arrows, full DB, container hooks)
    Key system: manual — keys validated against GitHub raw list
    Version  : 2.0.0
]]

-- ══════════════════════════════════════════════
--  CONFIG
-- ══════════════════════════════════════════════
local KEY_URL     = "https://raw.githubusercontent.com/kiluameow1-wq/deltasuite/main/keys.txt"
local SCRIPT_NAME = "DeltaSuite"
local VERSION     = "v2.0"
local DISCORD_URL = "discord.gg/YOUR_INVITE"

-- ══════════════════════════════════════════════
--  SERVICES
-- ══════════════════════════════════════════════
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local RS               = game:GetService("ReplicatedStorage")

local lp     = Players.LocalPlayer
local gui    = lp:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

-- ══════════════════════════════════════════════
--  УТИЛИТЫ GUI
-- ══════════════════════════════════════════════
local function tween(obj, props, t, style, dir)
    TweenService:Create(obj,
        TweenInfo.new(t or 0.25, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
        props
    ):Play()
end

local function newCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = parent
    return c
end

local function newStroke(parent, color, thick, trans)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.fromRGB(220, 40, 40)
    s.Thickness = thick or 1
    s.Transparency = trans or 0.5
    s.Parent = parent
    return s
end

local function label(parent, text, size, color, font, xa, ya)
    local l = Instance.new("TextLabel")
    l.Size = size or UDim2.new(1,0,1,0)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextSize = 13
    l.Font = font or Enum.Font.GothamBold
    l.TextColor3 = color or Color3.fromRGB(220,220,220)
    l.TextXAlignment = xa or Enum.TextXAlignment.Left
    l.TextYAlignment = ya or Enum.TextYAlignment.Center
    l.Parent = parent
    return l
end

-- ══════════════════════════════════════════════
--  KEY SYSTEM
-- ══════════════════════════════════════════════
local keyValid = false

local function fetchKeys()
    local ok, raw = pcall(function()
        return game:HttpGet(KEY_URL)
    end)
    if not ok then return {} end
    local keys = {}
    for line in raw:gmatch("[^\r\n]+") do
        local k = line:match("^%s*(.-)%s*$")
        if #k > 0 then keys[k] = true end
    end
    return keys
end

local function validateKey(input)
    local keys = fetchKeys()
    return keys[input] == true
end

-- ══════════════════════════════════════════════
--  KEY GATE UI
-- ══════════════════════════════════════════════
local KeyGate = Instance.new("ScreenGui")
KeyGate.Name = "DeltaKeyGate"
KeyGate.ResetOnSpawn = false
KeyGate.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
KeyGate.Parent = gui

local overlay = Instance.new("Frame")
overlay.Size = UDim2.new(1,0,1,0)
overlay.BackgroundColor3 = Color3.fromRGB(0,0,0)
overlay.BackgroundTransparency = 0.3
overlay.BorderSizePixel = 0
overlay.Parent = KeyGate

local card = Instance.new("Frame")
card.Size = UDim2.new(0, 320, 0, 220)
card.Position = UDim2.new(0.5,-160, 0.5,-110)
card.BackgroundColor3 = Color3.fromRGB(12,12,18)
card.BorderSizePixel = 0
card.Parent = KeyGate
newCorner(card, 12)
newStroke(card, Color3.fromRGB(220,40,40), 1.2, 0.3)

local accentBar = Instance.new("Frame")
accentBar.Size = UDim2.new(1,0,0,3)
accentBar.BackgroundColor3 = Color3.fromRGB(220,40,40)
accentBar.BorderSizePixel = 0
accentBar.Parent = card

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(1,0,0,42)
titleLbl.Position = UDim2.new(0,0,0,3)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "▲ " .. SCRIPT_NAME .. "  " .. VERSION
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 15
titleLbl.TextColor3 = Color3.fromRGB(220,220,220)
titleLbl.Parent = card

local subLbl = Instance.new("TextLabel")
subLbl.Size = UDim2.new(1,-20,0,18)
subLbl.Position = UDim2.new(0,10,0,46)
subLbl.BackgroundTransparency = 1
subLbl.Text = "Project Delta • Введи ключ для доступа"
subLbl.Font = Enum.Font.Gotham
subLbl.TextSize = 11
subLbl.TextColor3 = Color3.fromRGB(140,140,160)
subLbl.TextXAlignment = Enum.TextXAlignment.Left
subLbl.Parent = card

local inputBox = Instance.new("TextBox")
inputBox.Size = UDim2.new(1,-20,0,40)
inputBox.Position = UDim2.new(0,10,0,78)
inputBox.BackgroundColor3 = Color3.fromRGB(20,20,30)
inputBox.BorderSizePixel = 0
inputBox.PlaceholderText = "Вставь ключ сюда..."
inputBox.Text = ""
inputBox.Font = Enum.Font.Gotham
inputBox.TextSize = 12
inputBox.TextColor3 = Color3.fromRGB(220,220,220)
inputBox.PlaceholderColor3 = Color3.fromRGB(90,90,110)
inputBox.ClearTextOnFocus = false
inputBox.Parent = card
newCorner(inputBox, 7)
newStroke(inputBox, Color3.fromRGB(50,50,70), 1, 0)

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1,-20,0,18)
statusLbl.Position = UDim2.new(0,10,0,124)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = ""
statusLbl.Font = Enum.Font.Gotham
statusLbl.TextSize = 11
statusLbl.TextColor3 = Color3.fromRGB(220,60,60)
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.Parent = card

local submitBtn = Instance.new("TextButton")
submitBtn.Size = UDim2.new(1,-20,0,38)
submitBtn.Position = UDim2.new(0,10,0,148)
submitBtn.BackgroundColor3 = Color3.fromRGB(180,30,30)
submitBtn.BorderSizePixel = 0
submitBtn.Text = "АКТИВИРОВАТЬ"
submitBtn.Font = Enum.Font.GothamBold
submitBtn.TextSize = 13
submitBtn.TextColor3 = Color3.fromRGB(255,255,255)
submitBtn.Parent = card
newCorner(submitBtn, 7)

local discLbl = Instance.new("TextLabel")
discLbl.Size = UDim2.new(1,0,0,16)
discLbl.Position = UDim2.new(0,0,1,-20)
discLbl.BackgroundTransparency = 1
discLbl.Text = "Получить ключ: " .. DISCORD_URL
discLbl.Font = Enum.Font.Gotham
discLbl.TextSize = 10
discLbl.TextColor3 = Color3.fromRGB(90,90,120)
discLbl.Parent = card

submitBtn.MouseEnter:Connect(function()
    tween(submitBtn, {BackgroundColor3 = Color3.fromRGB(220,40,40)}, 0.15)
end)
submitBtn.MouseLeave:Connect(function()
    tween(submitBtn, {BackgroundColor3 = Color3.fromRGB(180,30,30)}, 0.15)
end)

local function tryKey()
    local k = inputBox.Text:match("^%s*(.-)%s*$")
    if #k == 0 then
        statusLbl.Text = "⚠ Введи ключ"
        statusLbl.TextColor3 = Color3.fromRGB(220,160,30)
        return
    end
    statusLbl.Text = "⏳ Проверяю..."
    statusLbl.TextColor3 = Color3.fromRGB(140,140,200)
    task.wait(0.3)
    if validateKey(k) then
        keyValid = true
        statusLbl.Text = "✓ Ключ принят"
        statusLbl.TextColor3 = Color3.fromRGB(60,220,100)
        task.wait(0.6)
        KeyGate:Destroy()
        loadMainGui()
    else
        statusLbl.Text = "✗ Неверный ключ"
        statusLbl.TextColor3 = Color3.fromRGB(220,60,60)
        tween(card, {Position = UDim2.new(0.5,-155,0.5,-110)}, 0.05)
        task.wait(0.05)
        tween(card, {Position = UDim2.new(0.5,-165,0.5,-110)}, 0.05)
        task.wait(0.05)
        tween(card, {Position = UDim2.new(0.5,-160,0.5,-110)}, 0.05)
    end
end

submitBtn.MouseButton1Click:Connect(tryKey)
inputBox.FocusLost:Connect(function(enter)
    if enter then tryKey() end
end)

-- ══════════════════════════════════════════════
--  СОСТОЯНИЕ ФИЧ
-- ══════════════════════════════════════════════
local State = {
    -- Combat (aimbot)
    Aimbot          = false,
    AimbotFOV       = 120,       -- адаптивный, слайдер — масштабный коэффициент
    Smoothness      = 0.18,
    JitterMag       = 0.06,
    AimSkipChance   = 0.08,
    WindupTime      = 0.18,
    Prediction      = true,
    PredFactor      = 0.08,
    WallCheck       = true,
    TeamCheck       = true,
    HitPart         = "Head",
    SilentAim       = false,
    TriggerBot      = false,
    NoRecoil        = false,
    NoSpread        = false,

    -- Visuals
    PlayerESP       = false,
    NpcESP          = false,
    CorpseESP       = false,
    ContainerESP    = false,
    DroppedESP      = false,
    ShowMap         = false,
    ShowFovCircle   = true,

    -- Loot ESP (Drawing)
    LootEnabled        = true,
    LootMaxDist        = 300,
    TextMaxDist        = 300,
    MaxLootVisible     = 60,
    LootFadeStart      = 0.70,
    LootTextNear       = 13,
    LootTextFar        = 9,
    LootDotRadius      = 5,
    MinValue           = 0,
    ShowContainers     = true,
    ShowCorpses        = true,
    ShowDrops          = true,
    ShowExits          = true,
    ShowQuests         = true,
    ShowMilitary       = true,
    ShowMedical        = true,
    ShowHidden         = true,
    RemoveWhenOpened   = true,
    ShowLootLines      = false,
    ShowArrows         = true,
    ArrowOnlyImportant = true,
    ColMilitary = Color3.fromRGB(255, 215, 0),
    ColMedical  = Color3.fromRGB(50,  255, 80),
    ColHidden   = Color3.fromRGB(255, 45,  45),
    ColExit     = Color3.fromRGB(50,  255, 80),
    ColQuest    = Color3.fromRGB(190, 100, 255),

    -- World
    NoGrass         = false,
    NoMines         = false,
    FullBright      = false,

    -- Misc
    FastTrade       = false,
    PanicMode       = false,
    SpeedBoost      = false,
    SpeedValue      = 24,
}

-- ══════════════════════════════════════════════
--  AIMBOT (из AimV1)
-- ══════════════════════════════════════════════
local aiming        = false
local lockedTarget  = nil
local windupStart   = 0
local fovFrame      = nil
local fovGui_inst   = nil
local aimBtn        = nil

local function isAlive(char)
    if not char then return false end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChild("Humanoid")
    return hrp and hum and hum.Health > 0
end

local function isSameTeam(player)
    if not State.TeamCheck then return false end
    if not lp.Team then return false end
    return player.Team == lp.Team
end

local function isVisible(origin, part)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local excluded = {camera}
    if isAlive(lp.Character) then
        excluded[#excluded + 1] = lp.Character
    end
    params.FilterDescendantsInstances = excluded
    local result = workspace:Raycast(origin, part.Position - origin, params)
    return result and result.Instance and result.Instance:IsDescendantOf(part.Parent)
end

local function getAdaptiveFov()
    local minDim = math.min(camera.ViewportSize.X, camera.ViewportSize.Y)
    return math.clamp(minDim * 0.35, 120, 350)
end

local function screenCenterDist(part)
    local sp, on = camera:WorldToViewportPoint(part.Position)
    if not on then return nil end
    local center = camera.ViewportSize / 2
    return (Vector2.new(sp.X, sp.Y) - center).Magnitude
end

local function getClosestTarget()
    if not State.Aimbot or not aiming then return nil end
    local fov = getAdaptiveFov()
    local best, bestDist = nil, fov
    local origin = camera.CFrame.Position
    for _, p in ipairs(Players:GetPlayers()) do
        if p == lp or not isAlive(p.Character) or isSameTeam(p) then continue end
        local part = p.Character:FindFirstChild(State.HitPart)
        if not part then continue end
        local dist = screenCenterDist(part)
        if dist and dist < bestDist then
            if State.WallCheck and not isVisible(origin, part) then continue end
            bestDist, best = dist, part
        end
    end
    return best
end

local function getTargetPosition(part)
    if not State.Prediction then return part.Position end
    local vel = part.AssemblyLinearVelocity or Vector3.zero
    if vel.Magnitude < 1 then return part.Position end
    return part.Position + vel * State.PredFactor
end

local function aimAt(target, dt)
    local targetPos = getTargetPosition(target)
    local currentCF = camera.CFrame
    local jitter = Vector3.new(
        (math.random() - 0.5) * 2 * State.JitterMag,
        (math.random() - 0.5) * 2 * State.JitterMag,
        (math.random() - 0.5) * 2 * State.JitterMag
    )
    targetPos = targetPos + jitter
    local now = os.clock()
    if not lockedTarget or lockedTarget ~= target then
        lockedTarget = target
        windupStart  = now
    end
    local elapsed      = now - windupStart
    local speedMul     = math.clamp(elapsed / State.WindupTime, 0, 1)
    local effSmooth    = State.Smoothness * (0.3 + 0.7 * speedMul)
    local desiredCF    = CFrame.new(currentCF.Position, targetPos)
    local alpha        = 1 - math.exp(-effSmooth * 60 * dt)
    camera.CFrame      = currentCF:Lerp(desiredCF, alpha)
end

-- Aim loop
RunService.RenderStepped:Connect(function(dt)
    if not State.Aimbot then lockedTarget = nil; return end
    if math.random() < State.AimSkipChance then return end
    local target = getClosestTarget()
    if target then aimAt(target, dt)
    else lockedTarget = nil end
end)

-- FOV circle
local function createFovGui()
    if fovGui_inst then return end
    fovGui_inst = Instance.new("ScreenGui")
    fovGui_inst.Name = "DeltaFov"
    fovGui_inst.IgnoreGuiInset = true
    fovGui_inst.ResetOnSpawn = false
    fovGui_inst.DisplayOrder = 50
    fovGui_inst.Parent = gui

    fovFrame = Instance.new("Frame")
    fovFrame.Name = "FovCircle"
    fovFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    fovFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
    fovFrame.Size = UDim2.new(0, 0, 0, 0)
    fovFrame.BackgroundTransparency = 1
    fovFrame.BorderSizePixel = 0
    fovFrame.Visible = false
    fovFrame.Parent = fovGui_inst

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(1, 0)
    c.Parent = fovFrame

    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(220, 40, 40)
    s.Thickness = 1.5
    s.Transparency = 0.2
    s.Parent = fovFrame
end

RunService.Heartbeat:Connect(function()
    if not State.ShowFovCircle then
        if fovFrame then fovFrame.Visible = false end
        return
    end
    if not fovFrame then createFovGui() end
    local fov = getAdaptiveFov()
    local d = fov * 2
    fovFrame.Size = UDim2.new(0, d, 0, d)
    fovFrame.Visible = true
end)

-- Aim button (мобильная кнопка, создаётся после прохождения ключа в loadMainGui)
local function createAimButton()
    if aimBtn then return end
    local abGui = Instance.new("ScreenGui")
    abGui.Name = "DeltaAimBtn"
    abGui.IgnoreGuiInset = true
    abGui.ResetOnSpawn = false
    abGui.DisplayOrder = 999
    abGui.Parent = gui

    aimBtn = Instance.new("TextButton")
    aimBtn.Size = UDim2.new(0, 70, 0, 70)
    aimBtn.Position = UDim2.new(1, -100, 1, -200)
    aimBtn.BackgroundColor3 = Color3.fromRGB(220, 40, 40)
    aimBtn.BackgroundTransparency = 0.3
    aimBtn.Text = "AIM"
    aimBtn.TextColor3 = Color3.new(1,1,1)
    aimBtn.TextSize = 16
    aimBtn.Font = Enum.Font.GothamBold
    aimBtn.BorderSizePixel = 0
    aimBtn.AutoButtonColor = false
    aimBtn.Parent = abGui
    newCorner(aimBtn, 35)

    local dragging, dragStart, startPos = false
    aimBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or
           input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging  = true
            aiming    = true
            dragStart = input.Position
            startPos  = aimBtn.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    aiming   = false
                end
            end)
        end
    end)
    aimBtn.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch or
                         input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - dragStart
            aimBtn.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

-- Клавиша E для эмуляторов
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.E then aiming = true end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.E then aiming = false end
end)

-- ══════════════════════════════════════════════
--  LOOT ESP — базы данных (из LootEspV1)
-- ══════════════════════════════════════════════
local D = Drawing
local CIRCLE_OK = pcall(function() local c = D.new("Circle"); c.Filled = true; c:Destroy() end)

local FONT = 2
pcall(function()
    if Drawing.Fonts.Plex        then FONT = Drawing.Fonts.Plex
    elseif Drawing.Fonts.Monospace then FONT = Drawing.Fonts.Monospace
    elseif Drawing.Fonts.UI        then FONT = Drawing.Fonts.UI end
end)

local HIDDEN_EXACT = {
    ["hidden cache"]=true,["hidden stash"]=true,["stash"]=true,
    ["secret cache"]=true,["buried cache"]=true,["hidden box"]=true,
    ["safe"]=true,["cash register"]=true,
    ["helix case"]=true,["organ cooler"]=true,
    ["serum case"]=true,["stim box"]=true,
    ["kgb satchel bag"]=true,["kgb satchel"]=true,
    ["weapon harness"]=true,["rucksack"]=true,
    ["keychain"]=true,
    ["gift box"]=true,["small gift box"]=true,
    ["medium gift box"]=true,["large gift box"]=true,
    ["large abpopa box"]=true,["large abpopa crate"]=true,
    ["small abpopa box"]=true,["small abpopa crate"]=true,
    ["abpopa box"]=true,["abpopa crate"]=true,
    ["pc"]=true,["computer"]=true,["computer case"]=true,
    ["system unit"]=true,["pc case"]=true,["server"]=true,
    ["server rack"]=true,["hacker computer"]=true,
    ["laptop"]=true,["electronics"]=true,
    ["military supply drop"]=true,["edf supply drop"]=true,
}
local HIDDEN_KEYS = {
    "hidden","cache","stash","secret","buried",
    "safe","register","helix","organ","serum","stim",
    "kgb satchel","abpopa","gift box",
    "weapon harness","rucksack","keychain",
    "supply drop","military supply",
    "laptop","hacker","server rack","server",
    "pc case","system unit","electronics",
}

local MILITARY_EXACT = {
    ["military box"]=true,["military crate"]=true,
    ["large military box"]=true,["small military box"]=true,
    ["weapon box"]=true,["weapon crate"]=true,
    ["ammo box"]=true,["ammo crate"]=true,
    ["grenade crate"]=true,["grenade box"]=true,
    ["satchel bag"]=true,["kgb bag"]=true,["sports bag"]=true,
    ["toolbox"]=true,["tool box"]=true,
    ["modification station"]=true,["modification bench"]=true,
    ["filing cabinet"]=true,["locker"]=true,
    ["shipping crate"]=true,
    ["large shipping crate"]=true,["small shipping crate"]=true,
    ["air drop"]=true,["edf supply"]=true,["edf supply drop"]=true,
    ["military supply"]=true,["arsenal"]=true,["armory"]=true,
    ["gun case"]=true,["rifle case"]=true,["pistol case"]=true,
    ["tactical bag"]=true,["army bag"]=true,
    ["bench"]=true,["station"]=true,
}
local MILITARY_KEYS = {
    "military box","military crate","military supply",
    "weapon box","weapon crate","ammo box","ammo crate",
    "grenade crate","grenade box",
    "satchel bag","sports bag",
    "toolbox","tool box",
    "modification station","modification bench",
    "filing cabinet","locker",
    "shipping crate","air drop","edf supply",
    "arsenal","armory","gun case","rifle case","pistol case",
    "tactical bag","army bag",
}

local MEDICAL_EXACT = {
    ["med bag"]=true,["medical bag"]=true,["medkit"]=true,
    ["first aid"]=true,["first aid kit"]=true,
    ["crash bag"]=true,["lunchbox"]=true,
    ["food crate"]=true,["ration"]=true,["provisions"]=true,
    ["medical supply"]=true,["pharmacy"]=true,
    ["fridge"]=true,["freezer"]=true,
}
local MEDICAL_KEYS = {
    "med bag","medical bag","medkit","first aid","crash bag",
    "lunchbox","food crate","ration","provision",
    "medical supply","pharmacy","fridge","freezer",
    "medical","food","water","heal","health","aid","drink",
    "kitchen","grocery","drug","consumable",
}

local KNOWN_EXACT = {} -- объединение для isLootContainer
do
    for k in pairs(HIDDEN_EXACT)   do KNOWN_EXACT[k] = true end
    for k in pairs(MILITARY_EXACT) do KNOWN_EXACT[k] = true end
    for k in pairs(MEDICAL_EXACT)  do KNOWN_EXACT[k] = true end
end

local function containerCategory(name)
    if not name then return "military" end
    local lo = name:lower()
    if HIDDEN_EXACT[lo]   then return "hidden"   end
    if MEDICAL_EXACT[lo]  then return "medical"  end
    if MILITARY_EXACT[lo] then return "military" end
    for _, k in ipairs(HIDDEN_KEYS)   do if lo:find(k,1,true) then return "hidden"   end end
    for _, k in ipairs(MEDICAL_KEYS)  do if lo:find(k,1,true) then return "medical"  end end
    for _, k in ipairs(MILITARY_KEYS) do if lo:find(k,1,true) then return "military" end end
    return "military"
end

local function catColor(cat)
    if cat == "hidden"  then return State.ColHidden  end
    if cat == "medical" then return State.ColMedical  end
    return State.ColMilitary
end

-- ── Loot utils ──
local LootCam = nil
local function refreshCam() LootCam = workspace.CurrentCamera end

local function w2s(world)
    if not LootCam then return Vector2.new(), false end
    local sp = LootCam:WorldToViewportPoint(world)
    if sp.Z <= 0 then return Vector2.new(sp.X, sp.Y), false end
    return Vector2.new(sp.X, sp.Y), true
end

local function getPos(o)
    if not o or not o.Parent then return nil end
    if o:IsA("Model") then
        local ok, p = pcall(function() return o:GetPivot().Position end)
        if ok and p then return p end
        local b = o:FindFirstChildWhichIsA("BasePart", true)
        return b and b.Position
    elseif o:IsA("BasePart") then
        return o.Position
    end
end

local function cleanName(attr, fallback)
    local s = attr and tostring(attr) or ""
    if s == "" or s == "?" or s:match("^%s*$") then s = fallback or "Unknown" end
    if #s > 24 and s:match("^%d+$") then s = fallback or "Unknown" end
    return s
end

local _hrpPos = nil
local function refreshHRP()
    local char = lp.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    _hrpPos    = hrp and hrp.Position or nil
end

local function distFrom(pos)
    if not _hrpPos then return 99999 end
    return math.round((_hrpPos - pos).Magnitude)
end

local lastErrWarn = 0
local function safeCall(fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok and tick() - lastErrWarn > 5 then
        lastErrWarn = tick()
        warn("[DeltaSuite/LootESP] " .. tostring(err))
    end
end

local ItemsListCache = nil
local function getItemsList()
    if not ItemsListCache or not ItemsListCache.Parent then
        ItemsListCache = RS:FindFirstChild("ItemsList")
    end
    return ItemsListCache
end

-- ── Loot state ──
local LootCache         = {}
local LootDraw          = {}
local WatchedContainers = {}
local WatchedCorpses    = {}
local AttrConns         = {}
local PromptConns       = {}
local OpenedContainers  = setmetatable({}, {__mode="k"})
local PlayerOpened      = setmetatable({}, {__mode="k"})
local lastWatchClean    = 0
local WATCH_CLEAN_INT   = 4

local function killDraw(obj)
    local d = LootDraw[obj]; if not d then return end
    if d.circle  then pcall(function() d.circle.obj:Destroy()  end) end
    if d.ring    then pcall(function() d.ring.obj:Destroy()    end) end
    if d.lbl     then pcall(function() d.lbl.obj:Destroy()     end) end
    if d.bg      then pcall(function() d.bg.obj:Destroy()      end) end
    if d.line    then pcall(function() d.line.obj:Destroy()    end) end
    if d.arrow   then pcall(function() d.arrow.obj:Destroy()   end) end
    if d.arrowBg then pcall(function() d.arrowBg.obj:Destroy() end) end
    LootDraw[obj] = nil
end

local function killDrawDead()
    for obj in pairs(LootDraw) do
        if not LootCache[obj] then killDraw(obj) end
    end
end

local function purgeContainer(obj, markOpened)
    if not obj then return end
    if markOpened then OpenedContainers[obj] = true end
    PlayerOpened[obj] = nil
    LootCache[obj]    = nil
    killDraw(obj)
end

local function hookPrompt(c)
    if PromptConns[c] and #PromptConns[c] > 0 then return true end
    local connected = false
    local prompt = c:FindFirstChildWhichIsA("ProximityPrompt", true)
    if prompt then
        pcall(function()
            if not PromptConns[c] then PromptConns[c] = {} end
            table.insert(PromptConns[c], prompt.PromptTriggered:Connect(function()
                PlayerOpened[c] = true; purgeContainer(c, true)
            end))
            table.insert(PromptConns[c], prompt.PromptButtonHoldBegan:Connect(function()
                PlayerOpened[c] = true; purgeContainer(c, true)
            end))
        end)
        connected = true
    end
    local cd = c:FindFirstChildWhichIsA("ClickDetector", true)
    if cd then
        pcall(function()
            if not PromptConns[c] then PromptConns[c] = {} end
            table.insert(PromptConns[c], cd.MouseClick:Connect(function()
                PlayerOpened[c] = true; purgeContainer(c, true)
            end))
        end)
        connected = true
    end
    return connected
end

local function hookContainerAttrs(c)
    if WatchedContainers[c] then return end
    WatchedContainers[c] = true
    if not AttrConns[c] then AttrConns[c] = {} end
    pcall(function()
        table.insert(AttrConns[c], c:GetAttributeChangedSignal("CanSpawnLoot"):Connect(function()
            if c:GetAttribute("CanSpawnLoot") == false then purgeContainer(c, true) end
        end))
    end)
    pcall(function()
        table.insert(AttrConns[c], c:GetAttributeChangedSignal("IsOpened"):Connect(function()
            if c:GetAttribute("IsOpened") == true then purgeContainer(c, true) end
        end))
    end)
    local inv = c:FindFirstChild("Inventory")
    if inv then
        local initializing = true
        task.delay(2, function() initializing = false end)
        local function onInvChanged()
            if initializing then return end
            purgeContainer(c, true)
        end
        pcall(function()
            table.insert(AttrConns[c], inv.ChildAdded:Connect(onInvChanged))
            table.insert(AttrConns[c], inv.ChildRemoved:Connect(onInvChanged))
        end)
    end
    pcall(function()
        table.insert(AttrConns[c], c.AncestryChanged:Connect(function()
            if not c.Parent then task.defer(function() purgeContainer(c, false) end) end
        end))
    end)
end

local function watchContainer(c) hookContainerAttrs(c); hookPrompt(c) end

local function watchCorpseInv(corpse)
    if WatchedCorpses[corpse] then return end
    WatchedCorpses[corpse] = true
    local inv = corpse:FindFirstChild("Inventory")
    if not inv then return end
    if not AttrConns[corpse] then AttrConns[corpse] = {} end
    pcall(function()
        table.insert(AttrConns[corpse], inv.ChildRemoved:Connect(function()
            if not State.RemoveWhenOpened then return end
            if #inv:GetChildren() == 0 then purgeContainer(corpse, true) end
        end))
    end)
end

local function cleanWatchedContainers()
    local now = tick()
    if now - lastWatchClean < WATCH_CLEAN_INT then return end
    lastWatchClean = now
    for c in pairs(WatchedContainers) do
        if not c or not c.Parent then
            WatchedContainers[c] = nil
            OpenedContainers[c]  = nil
            PlayerOpened[c]      = nil
            LootCache[c]         = nil
            killDraw(c)
            if PromptConns[c] then
                for _, cn in ipairs(PromptConns[c]) do pcall(function() cn:Disconnect() end) end
                PromptConns[c] = nil
            end
            if AttrConns[c] then
                for _, cn in ipairs(AttrConns[c]) do pcall(function() cn:Disconnect() end) end
                AttrConns[c] = nil
            end
        end
    end
    for corpse in pairs(WatchedCorpses) do
        if not corpse or not corpse.Parent then
            WatchedCorpses[corpse] = nil
            if AttrConns[corpse] then
                for _, cn in ipairs(AttrConns[corpse]) do pcall(function() cn:Disconnect() end) end
                AttrConns[corpse] = nil
            end
        end
    end
end

local function isLootContainer(obj)
    if not obj:IsA("Model") and not obj:IsA("BasePart") then return false end
    if obj:GetAttribute("CanSpawnLoot") ~= nil then return true end
    local lo = obj.Name:lower()
    if KNOWN_EXACT[lo] then return true end
    if obj:FindFirstChild("Inventory") then return true end
    return false
end

local CONTAINER_SCAN_ROOTS = {
    "Containers","Map","World","Level","Props","Loot",
    "Objects","Interactables","Buildings","Lootables","Items","Static",
}

local function scanFolder(folder, newCache, maxD, depth)
    if not folder or depth > 4 then return end
    for _, c in ipairs(folder:GetChildren()) do
        if OpenedContainers[c] then continue end
        if not isLootContainer(c) then
            if c:IsA("Folder") or c:IsA("Model") then
                scanFolder(c, newCache, maxD, depth + 1)
            end
            continue
        end
        safeCall(watchContainer, c)
        if State.RemoveWhenOpened and
           (c:GetAttribute("CanSpawnLoot") == false or c:GetAttribute("IsOpened") == true) then
            OpenedContainers[c] = true; killDraw(c); continue
        end
        local pos = getPos(c); if not pos then continue end
        local d   = distFrom(pos); if d > maxD then continue end
        local cname = cleanName(c:GetAttribute("DisplayName"), c.Name)
        local cat   = containerCategory(cname)
        if cat == "military" and not State.ShowMilitary then continue end
        if cat == "medical"  and not State.ShowMedical  then continue end
        if cat == "hidden"   and not State.ShowHidden   then continue end
        newCache[c] = {pos=pos, col=catColor(cat), ltype="container",
                       cat=cat, dist=d, distStr=d.."m"}
    end
end

local function tryScanFallback(newCache, maxD)
    for _ in pairs(newCache) do return end
    for _, child in ipairs(workspace:GetChildren()) do
        if child:IsA("Folder") or child:IsA("Model") then
            local lo = child.Name:lower()
            if lo == "camera" or lo == "terrain" or lo == "nocollision" then continue end
            scanFolder(child, newCache, maxD, 1)
        end
    end
end

local function updateLootCache()
    if not State.LootEnabled then return end
    refreshHRP()
    local newCache = {}
    local maxD = State.LootMaxDist

    if State.ShowContainers then
        for _, rootName in ipairs(CONTAINER_SCAN_ROOTS) do
            scanFolder(workspace:FindFirstChild(rootName), newCache, maxD, 1)
        end
        safeCall(tryScanFallback, newCache, maxD)
    end

    local droots = workspace:FindFirstChild("DroppedItems")
    if droots then
        for _, dr in ipairs(droots:GetChildren()) do
            if OpenedContainers[dr] then continue end
            local pos = getPos(dr); if not pos then continue end
            local dm  = distFrom(pos); if dm > maxD then continue end
            local name = cleanName(dr:GetAttribute("DisplayName"), dr.Name)
            local nlo  = name:lower()
            local isCorpse = dr:FindFirstChildOfClass("Humanoid") ~= nil
                          or nlo:find("corpse") or nlo:find("body")
                          or nlo:find("bandit") or nlo:find("scav")
                          or nlo:find("enemy")  or nlo:find("npc")
            if isCorpse then
                if not State.ShowCorpses then continue end
                safeCall(watchContainer, dr)
                safeCall(watchCorpseInv, dr)
                if State.RemoveWhenOpened and dr:GetAttribute("CanSpawnLoot") == false then
                    OpenedContainers[dr] = true; killDraw(dr); continue
                end
                local inv = dr:FindFirstChild("Inventory")
                local cnt = inv and #inv:GetChildren() or 0
                newCache[dr] = {pos=pos, col=State.ColHidden, ltype="corpse",
                                cat="hidden", dist=dm, distStr=dm.."m",
                                label=name.." ("..cnt..")", arrow=true}
            else
                if not State.ShowDrops then continue end
                local v    = 0
                local list = getItemsList()
                if list then
                    local item = list:FindFirstChild(name)
                    if item and item:FindFirstChild("ItemProperties") then
                        v = item.ItemProperties:GetAttribute("Price") or 0
                    end
                end
                if State.MinValue > 0 and v < State.MinValue then continue end
                local cat = containerCategory(name)
                newCache[dr] = {pos=pos, col=catColor(cat), ltype="drop",
                                cat=cat, dist=dm, distStr=dm.."m",
                                label=name.." ("..(v > 0 and v.."₽" or "?")..")"}
            end
        end
    end

    local no = workspace:FindFirstChild("NoCollision")
    local ex = no and no:FindFirstChild("ExitLocations")
    if ex and State.ShowExits then
        for _, e in ipairs(ex:GetChildren()) do
            local pos = getPos(e); if not pos then continue end
            local dm  = distFrom(pos); if dm > maxD then continue end
            local ename = cleanName(e:GetAttribute("DisplayName"), e.Name)
            if ename == "Unknown" or ename == "" then ename = "EXIT" end
            newCache[e] = {pos=pos, col=State.ColExit, ltype="exit",
                           dist=dm, distStr=dm.."m", label=ename, arrow=true}
        end
    end

    local qroot = workspace:FindFirstChild("QuestItems")
    if qroot and State.ShowQuests then
        for _, q in ipairs(qroot:GetChildren()) do
            if q:GetAttribute("Hidden") == true then continue end
            local pos = getPos(q); if not pos then continue end
            local dm  = distFrom(pos); if dm > maxD then continue end
            local qname = cleanName(q:GetAttribute("DisplayName"), q.Name)
            newCache[q] = {pos=pos, col=State.ColQuest, ltype="quest",
                           dist=dm, distStr=dm.."m", label=qname, arrow=true}
        end
    end

    LootCache = newCache
    cleanWatchedContainers()
end

-- ── Drawing layer ──
local _sortBuf = {}
local _sortN   = 0

local function lootAlpha(dist, maxDist)
    local t  = math.clamp(dist / math.max(maxDist, 1), 0, 1)
    local fs = math.clamp(State.LootFadeStart, 0, 0.99)
    local fadeT = math.clamp((t - fs) / math.max(1 - fs, 0.01), 0, 1)
    local alpha = math.max(0.15, 1 - fadeT * fadeT)
    local sz    = math.floor(State.LootTextNear + (State.LootTextFar - State.LootTextNear) * t + 0.5)
    return alpha, sz
end

local function edgeArrow(worldPos)
    if not LootCam then return nil end
    local vp     = LootCam.ViewportSize
    local cx, cy = vp.X * 0.5, vp.Y * 0.5
    local margin = 28
    local sp     = LootCam:WorldToViewportPoint(worldPos)
    local dx, dy = sp.X - cx, sp.Y - cy
    local len    = math.sqrt(dx*dx + dy*dy)
    if len < 1 then return nil end
    dx, dy = dx/len, dy/len
    local maxX = vp.X * 0.5 - margin
    local maxY = vp.Y * 0.5 - margin
    local scale = math.min(maxX / math.abs(dx + 0.001), maxY / math.abs(dy + 0.001))
    return Vector2.new(cx + dx * scale, cy + dy * scale), math.atan2(dy, dx)
end

local function ensureDraw(obj, col)
    if LootDraw[obj] then return end
    local cobj = CIRCLE_OK and D.new("Circle") or D.new("Square")
    if CIRCLE_OK then cobj.NumSides = 20
    else cobj.Size = Vector2.new(State.LootDotRadius*2, State.LootDotRadius*2) end
    cobj.Filled = true; cobj.Color = col; cobj.Visible = false

    local ring = CIRCLE_OK and D.new("Circle") or D.new("Square")
    if CIRCLE_OK then ring.NumSides = 20; ring.Filled = false; ring.Thickness = 1.5
    else ring.Size = Vector2.new(State.LootDotRadius*2+3, State.LootDotRadius*2+3) end
    ring.Color = Color3.new(0,0,0); ring.Visible = false

    local lobj = D.new("Text")
    lobj.Text = ""; lobj.Center = true; lobj.Outline = true
    lobj.OutlineColor = Color3.new(0,0,0); lobj.Font = FONT
    lobj.Color = col; lobj.Visible = false

    local bg = D.new("Square")
    bg.Filled = true; bg.Color = Color3.new(0,0,0); bg.Visible = false

    local lineObj = D.new("Line")
    lineObj.Thickness = 1; lineObj.Visible = false

    local arr = D.new("Triangle")
    arr.Filled = true; arr.Color = col; arr.Visible = false

    local arrBg = D.new("Triangle")
    arrBg.Filled = false; arrBg.Color = Color3.new(0,0,0)
    arrBg.Thickness = 1.5; arrBg.Visible = false

    LootDraw[obj] = {
        circle  = {obj=cobj},
        ring    = {obj=ring},
        lbl     = {obj=lobj},
        bg      = {obj=bg},
        line    = {obj=lineObj},
        arrow   = {obj=arr},
        arrowBg = {obj=arrBg},
        lastTW  = 0, lastTH = 0,
    }
end

local function hideAll(dd)
    dd.circle.obj.Visible  = false; dd.ring.obj.Visible    = false
    dd.lbl.obj.Visible     = false; dd.bg.obj.Visible      = false
    dd.line.obj.Visible    = false; dd.arrow.obj.Visible   = false
    dd.arrowBg.obj.Visible = false
end

local ARROW_HALF = 8
local ARROW_LEN  = 14

local function drawArrow(dd, pos2d, angle, col, alpha)
    local tipX = pos2d.X + math.cos(angle) * ARROW_LEN
    local tipY = pos2d.Y + math.sin(angle) * ARROW_LEN
    local b1X  = pos2d.X + math.cos(angle + math.pi*0.75) * ARROW_HALF
    local b1Y  = pos2d.Y + math.sin(angle + math.pi*0.75) * ARROW_HALF
    local b2X  = pos2d.X + math.cos(angle - math.pi*0.75) * ARROW_HALF
    local b2Y  = pos2d.Y + math.sin(angle - math.pi*0.75) * ARROW_HALF
    dd.arrow.obj.PointA = Vector2.new(tipX, tipY)
    dd.arrow.obj.PointB = Vector2.new(b1X,  b1Y)
    dd.arrow.obj.PointC = Vector2.new(b2X,  b2Y)
    dd.arrow.obj.Color  = col
    dd.arrow.obj.Transparency = 1 - (alpha * 0.85)
    dd.arrow.obj.Visible = true
    dd.arrowBg.obj.PointA = Vector2.new(tipX, tipY)
    dd.arrowBg.obj.PointB = Vector2.new(b1X,  b1Y)
    dd.arrowBg.obj.PointC = Vector2.new(b2X,  b2Y)
    dd.arrowBg.obj.Transparency = 1 - (alpha * 0.5)
    dd.arrowBg.obj.Visible = true
end

local function drawLootLayer()
    if not LootCam or not State.LootEnabled then return end
    killDrawDead()
    _sortN = 0
    for obj, data in pairs(LootCache) do
        _sortN = _sortN + 1
        _sortBuf[_sortN] = {obj=obj, data=data}
    end
    for i = _sortN + 1, #_sortBuf do _sortBuf[i] = nil end
    if _sortN > 1 then
        table.sort(_sortBuf, function(a, b)
            return (a and a.data and a.data.dist or 0) > (b and b.data and b.data.dist or 0)
        end)
    end
    local maxV   = State.MaxLootVisible
    local startI = _sortN > maxV and (_sortN - maxV + 1) or 1
    local maxD   = State.LootMaxDist
    local textMax= State.TextMaxDist
    local vp     = LootCam.ViewportSize

    for idx = 1, _sortN do
        local entry = _sortBuf[idx]; if not entry then continue end
        local obj, data = entry.obj, entry.data
        ensureDraw(obj, data.col)
        local dd = LootDraw[obj]
        if idx < startI then hideAll(dd); continue end

        local dist = data.dist or 0
        local col  = data.col
        local alpha, textSz = lootAlpha(dist, maxD)
        local rad  = State.LootDotRadius
        local cat  = data.cat or ""
        if cat == "hidden" or data.ltype == "corpse" then rad = rad + 2 end

        local sp, onScreen = w2s(data.pos + Vector3.new(0, 1.5, 0))

        if not onScreen then
            local wantArrow = State.ShowArrows and data.arrow
            if not wantArrow and State.ShowArrows and not State.ArrowOnlyImportant then
                wantArrow = true
            end
            if wantArrow then
                local ap, angle = edgeArrow(data.pos + Vector3.new(0,1.5,0))
                if ap then
                    hideAll(dd)
                    drawArrow(dd, ap, angle, col, math.max(0.4, alpha))
                    dd.lbl.obj.Text         = data.distStr or (dist.."m")
                    dd.lbl.obj.Color        = col
                    dd.lbl.obj.Position     = Vector2.new(ap.X, ap.Y - 14)
                    dd.lbl.obj.Size         = textSz
                    dd.lbl.obj.Transparency = 1 - math.max(0.4, alpha)
                    dd.lbl.obj.Visible      = true
                    continue
                end
            end
            hideAll(dd); continue
        end

        dd.arrow.obj.Visible   = false
        dd.arrowBg.obj.Visible = false
        dd.line.obj.Visible    = false

        local circleTrans = 1 - alpha
        dd.circle.obj.Color        = col
        dd.circle.obj.Transparency = circleTrans
        dd.circle.obj.Visible      = true
        if CIRCLE_OK then
            dd.circle.obj.Position = sp
            dd.circle.obj.Radius   = rad
            dd.ring.obj.Position   = sp
            dd.ring.obj.Radius     = rad + 1.5
        else
            local sz2 = rad * 2
            dd.circle.obj.Size     = Vector2.new(sz2, sz2)
            dd.circle.obj.Position = Vector2.new(sp.X - rad, sp.Y - rad)
            dd.ring.obj.Size       = Vector2.new(sz2+3, sz2+3)
            dd.ring.obj.Position   = Vector2.new(sp.X - rad - 1.5, sp.Y - rad - 1.5)
        end
        dd.ring.obj.Transparency = math.min(1, circleTrans + 0.25)
        dd.ring.obj.Visible      = true

        if State.ShowLootLines and data.ltype == "drop" then
            dd.line.obj.From        = Vector2.new(vp.X * 0.5, vp.Y - 4)
            dd.line.obj.To          = sp
            dd.line.obj.Color       = col
            dd.line.obj.Transparency = math.clamp(circleTrans + 0.15, 0.1, 0.75)
            dd.line.obj.Visible     = true
        end

        if dist <= textMax then
            local tb = dd.lbl.obj.TextBounds
            if tb and tb.X > 0 and tb.Y > 0 then
                dd.lastTW = tb.X; dd.lastTH = tb.Y
            elseif dd.lastTW == 0 then
                dd.lastTW = #(data.distStr or "000m") * (textSz * 0.58)
                dd.lastTH = textSz
            end
            local tw, th = dd.lastTW, dd.lastTH
            local pad    = 2
            local ty     = sp.Y + rad + 3 + th * 0.5
            dd.lbl.obj.Text         = data.distStr or (dist.."m")
            dd.lbl.obj.Color        = col
            dd.lbl.obj.Position     = Vector2.new(sp.X, ty)
            dd.lbl.obj.Size         = textSz
            dd.lbl.obj.Transparency = circleTrans
            dd.lbl.obj.Visible      = true
            dd.bg.obj.Size          = Vector2.new(tw + pad*2, th + pad*2)
            dd.bg.obj.Position      = Vector2.new(sp.X - (tw + pad*2)*0.5, ty - th*0.5 - pad)
            dd.bg.obj.Transparency  = math.min(1, circleTrans + 0.4)
            dd.bg.obj.Visible       = true
        else
            dd.lbl.obj.Visible = false
            dd.bg.obj.Visible  = false
        end
    end
end

-- Loot render loop — запускается всегда после прогрузки игры
local lastLoot = 0
local LOOT_INT = 0.45

RunService.RenderStepped:Connect(function()
    refreshCam()
    if not LootCam then return end
    local now = tick()
    if now - lastLoot >= LOOT_INT then
        lastLoot = now
        safeCall(updateLootCache)
    end
    safeCall(drawLootLayer)
end)

-- ══════════════════════════════════════════════
--  ГЛАВНЫЙ GUI
-- ══════════════════════════════════════════════
function loadMainGui()
    createAimButton()

    local Root = Instance.new("ScreenGui")
    Root.Name = "DeltaSuiteMain"
    Root.ResetOnSpawn = false
    Root.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    Root.Parent = gui

    -- Watermark
    local wm = Instance.new("Frame")
    wm.Size = UDim2.new(0,180,0,22)
    wm.Position = UDim2.new(0,8,0,8)
    wm.BackgroundColor3 = Color3.fromRGB(12,12,18)
    wm.BorderSizePixel = 0
    wm.Parent = Root
    newCorner(wm,5)
    newStroke(wm, Color3.fromRGB(220,40,40), 1, 0.5)
    local wmLbl = label(wm,
        "▲ " .. SCRIPT_NAME .. " " .. VERSION .. "  |  Project Delta",
        UDim2.new(1,-8,1,0),
        Color3.fromRGB(180,180,200),
        Enum.Font.Gotham
    )
    wmLbl.TextSize = 10
    wmLbl.Position = UDim2.new(0,6,0,0)

    -- Главное окно
    local Win = Instance.new("Frame")
    Win.Name = "Window"
    Win.Size = UDim2.new(0,250,0,420)
    Win.Position = UDim2.new(0.5,-125,0.5,-210)
    Win.BackgroundColor3 = Color3.fromRGB(12,12,18)
    Win.BorderSizePixel = 0
    Win.Active = true
    Win.Parent = Root
    newCorner(Win,10)
    newStroke(Win, Color3.fromRGB(220,40,40), 1, 0.3)

    local TBar = Instance.new("Frame")
    TBar.Size = UDim2.new(1,0,0,36)
    TBar.BackgroundColor3 = Color3.fromRGB(18,18,27)
    TBar.BorderSizePixel = 0
    TBar.Parent = Win
    newCorner(TBar,10)

    local TBarFix = Instance.new("Frame")
    TBarFix.Size = UDim2.new(1,0,0,12)
    TBarFix.Position = UDim2.new(0,0,1,-12)
    TBarFix.BackgroundColor3 = Color3.fromRGB(18,18,27)
    TBarFix.BorderSizePixel = 0
    TBarFix.Parent = TBar

    local TTitle = label(TBar,
        "▲ DELTASUITE  //  PROJECT DELTA",
        UDim2.new(1,-38,1,0),
        Color3.fromRGB(220,60,60),
        Enum.Font.GothamBold
    )
    TTitle.Position = UDim2.new(0,10,0,0)
    TTitle.TextSize = 11

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0,26,0,26)
    closeBtn.Position = UDim2.new(1,-30,0,5)
    closeBtn.BackgroundColor3 = Color3.fromRGB(160,25,25)
    closeBtn.Text = "✕"
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 11
    closeBtn.TextColor3 = Color3.fromRGB(255,255,255)
    closeBtn.BorderSizePixel = 0
    closeBtn.Parent = TBar
    newCorner(closeBtn,5)
    closeBtn.MouseButton1Click:Connect(function() Win.Visible = false end)

    local accent = Instance.new("Frame")
    accent.Size = UDim2.new(1,0,0,2)
    accent.Position = UDim2.new(0,0,0,36)
    accent.BackgroundColor3 = Color3.fromRGB(220,40,40)
    accent.BorderSizePixel = 0
    accent.Parent = Win

    -- Tab bar
    local tabBar = Instance.new("Frame")
    tabBar.Size = UDim2.new(1,-16,0,30)
    tabBar.Position = UDim2.new(0,8,0,44)
    tabBar.BackgroundTransparency = 1
    tabBar.Parent = Win

    local tabList = Instance.new("UIListLayout")
    tabList.FillDirection = Enum.FillDirection.Horizontal
    tabList.SortOrder = Enum.SortOrder.LayoutOrder
    tabList.Padding = UDim.new(0,3)
    tabList.Parent = tabBar

    local content = Instance.new("Frame")
    content.Size = UDim2.new(1,-16,1,-82)
    content.Position = UDim2.new(0,8,0,80)
    content.BackgroundTransparency = 1
    content.ClipsDescendants = true
    content.Parent = Win

    local tabs     = {}
    local tabPages = {}

    -- 5 табов: Combat, Visuals, Loot, World, Misc
    local TAB_NAMES = {"Combat","Visuals","Loot","World","Misc"}
    local TAB_COLORS = {
        Combat  = Color3.fromRGB(220,60,60),
        Visuals = Color3.fromRGB(60,160,220),
        Loot    = Color3.fromRGB(255,200,30),
        World   = Color3.fromRGB(60,200,120),
        Misc    = Color3.fromRGB(180,120,220),
    }

    local function switchTab(name)
        for n, pg in pairs(tabPages) do pg.Visible = (n == name) end
        for n, btn in pairs(tabs) do
            if n == name then
                tween(btn, {BackgroundColor3 = TAB_COLORS[name]}, 0.15)
                btn.TextColor3 = Color3.fromRGB(255,255,255)
            else
                tween(btn, {BackgroundColor3 = Color3.fromRGB(22,22,32)}, 0.15)
                btn.TextColor3 = Color3.fromRGB(140,140,160)
            end
        end
    end

    for i, name in ipairs(TAB_NAMES) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0,44,1,0)
        btn.BackgroundColor3 = Color3.fromRGB(22,22,32)
        btn.Text = name
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 9
        btn.TextColor3 = Color3.fromRGB(140,140,160)
        btn.BorderSizePixel = 0
        btn.LayoutOrder = i
        btn.Parent = tabBar
        newCorner(btn,5)
        tabs[name] = btn

        local pg = Instance.new("ScrollingFrame")
        pg.Size = UDim2.new(1,0,1,0)
        pg.BackgroundTransparency = 1
        pg.BorderSizePixel = 0
        pg.ScrollBarThickness = 2
        pg.ScrollBarImageColor3 = Color3.fromRGB(220,40,40)
        pg.CanvasSize = UDim2.new(0,0,0,0)
        pg.AutomaticCanvasSize = Enum.AutomaticSize.Y
        pg.Visible = false
        pg.Parent = content
        tabPages[name] = pg

        local pgList = Instance.new("UIListLayout")
        pgList.SortOrder = Enum.SortOrder.LayoutOrder
        pgList.Padding = UDim.new(0,5)
        pgList.Parent = pg

        btn.MouseButton1Click:Connect(function() switchTab(name) end)
    end

    -- ── Виджеты ──
    local function makeToggle(parent, labelText, stateKey, order, callback)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1,0,0,36)
        row.BackgroundColor3 = Color3.fromRGB(18,18,28)
        row.BorderSizePixel = 0
        row.LayoutOrder = order
        row.Parent = parent
        newCorner(row,6)

        local lbl = label(row, labelText, UDim2.new(1,-52,1,0),
            Color3.fromRGB(200,200,200), Enum.Font.Gotham)
        lbl.Position = UDim2.new(0,10,0,0)
        lbl.TextSize = 12

        local track = Instance.new("TextButton")
        track.Size = UDim2.new(0,38,0,20)
        track.Position = UDim2.new(1,-46,0.5,-10)
        track.BorderSizePixel = 0
        track.Text = ""
        track.Parent = row
        newCorner(track,10)

        local function refresh()
            local on = State[stateKey]
            tween(track, {
                BackgroundColor3 = on
                    and Color3.fromRGB(220,40,40)
                    or  Color3.fromRGB(40,40,55)
            }, 0.15)
        end
        refresh()

        track.MouseButton1Click:Connect(function()
            State[stateKey] = not State[stateKey]
            refresh()
            if callback then callback(State[stateKey]) end
        end)
        return row
    end

    local function makeSlider(parent, labelText, stateKey, minV, maxV, order, callback)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1,0,0,52)
        row.BackgroundColor3 = Color3.fromRGB(18,18,28)
        row.BorderSizePixel = 0
        row.LayoutOrder = order
        row.Parent = parent
        newCorner(row,6)

        local lbl = label(row, labelText, UDim2.new(1,-50,0,22),
            Color3.fromRGB(200,200,200), Enum.Font.Gotham)
        lbl.Position = UDim2.new(0,10,0,4)
        lbl.TextSize = 12

        local valLbl = label(row, tostring(State[stateKey]),
            UDim2.new(0,38,0,22),
            Color3.fromRGB(220,60,60),
            Enum.Font.GothamBold)
        valLbl.Position = UDim2.new(1,-46,0,4)
        valLbl.TextXAlignment = Enum.TextXAlignment.Right
        valLbl.TextSize = 12

        local track = Instance.new("Frame")
        track.Size = UDim2.new(1,-20,0,6)
        track.Position = UDim2.new(0,10,0,32)
        track.BackgroundColor3 = Color3.fromRGB(35,35,50)
        track.BorderSizePixel = 0
        track.Parent = row
        newCorner(track,3)

        local fill = Instance.new("Frame")
        fill.Size = UDim2.new((State[stateKey]-minV)/(maxV-minV),0,1,0)
        fill.BackgroundColor3 = Color3.fromRGB(220,40,40)
        fill.BorderSizePixel = 0
        fill.Parent = track
        newCorner(fill,3)

        local dragging = false
        track.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.Touch or
               inp.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = true
            end
        end)
        UserInputService.InputEnded:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.Touch or
               inp.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = false
            end
        end)
        UserInputService.InputChanged:Connect(function(inp)
            if dragging and (inp.UserInputType == Enum.UserInputType.Touch or
                             inp.UserInputType == Enum.UserInputType.MouseMovement) then
                local pos = inp.Position
                local abs = track.AbsolutePosition
                local sz  = track.AbsoluteSize
                local t   = math.clamp((pos.X - abs.X) / sz.X, 0, 1)
                local val = math.floor(minV + t * (maxV - minV) + 0.5)
                State[stateKey] = val
                fill.Size = UDim2.new(t,0,1,0)
                valLbl.Text = tostring(val)
                if callback then callback(val) end
            end
        end)
        return row
    end

    local function makeSectionHeader(parent, text, order)
        local h = Instance.new("Frame")
        h.Size = UDim2.new(1,0,0,22)
        h.BackgroundTransparency = 1
        h.LayoutOrder = order
        h.Parent = parent
        local l = label(h, "── " .. text, UDim2.new(1,0,1,0),
            Color3.fromRGB(220,60,60), Enum.Font.GothamBold)
        l.TextSize = 10
        return h
    end

    -- ── COMBAT ─────────────────────────────────
    local cp = tabPages["Combat"]
    makeSectionHeader(cp, "AIMBOT", 1)
    makeToggle(cp, "⚡ Aimbot", "Aimbot", 2)
    makeSlider(cp, "Smoothness", "Smoothness", 1, 100, 3, function(v)
        State.Smoothness = v / 100
    end)
    makeSlider(cp, "Wind-up (ms)", "WindupTime", 50, 500, 4, function(v)
        State.WindupTime = v / 1000
    end)
    makeSlider(cp, "Skip Chance (%)", "AimSkipChance", 0, 30, 5, function(v)
        State.AimSkipChance = v / 100
    end)
    makeSlider(cp, "Jitter", "JitterMag", 0, 40, 6, function(v)
        State.JitterMag = v / 100
    end)
    makeToggle(cp, "🔭 Prediction", "Prediction", 7)
    makeToggle(cp, "🧱 Wall Check", "WallCheck", 8)
    makeToggle(cp, "👥 Team Check", "TeamCheck", 9)
    makeToggle(cp, "👁 FOV Circle", "ShowFovCircle", 10)
    makeSectionHeader(cp, "ОРУЖИЕ", 11)
    makeToggle(cp, "🎯 Silent Aim", "SilentAim", 12)
    makeToggle(cp, "🔁 TriggerBot", "TriggerBot", 13)
    makeToggle(cp, "🔫 No Recoil", "NoRecoil", 14)
    makeToggle(cp, "✳ No Spread", "NoSpread", 15)

    -- ── VISUALS ────────────────────────────────
    local vp = tabPages["Visuals"]
    makeSectionHeader(vp, "PLAYER ESP", 1)
    makeToggle(vp, "👤 Player ESP", "PlayerESP", 2)
    makeToggle(vp, "🤖 NPC ESP", "NpcESP", 3)
    makeToggle(vp, "🗺 Тактическая карта", "ShowMap", 4)

    -- ── LOOT ───────────────────────────────────
    local lp_tab = tabPages["Loot"]
    makeSectionHeader(lp_tab, "LOOT ESP", 1)
    makeToggle(lp_tab, "🎒 Loot ESP", "LootEnabled", 2)
    makeSlider(lp_tab, "Max Dist", "LootMaxDist", 50, 1000, 3)
    makeSlider(lp_tab, "Max Visible", "MaxLootVisible", 5, 200, 4)
    makeSlider(lp_tab, "Min Price ₽", "MinValue", 0, 10000, 5)
    makeSectionHeader(lp_tab, "ТИПЫ", 6)
    makeToggle(lp_tab, "📦 Контейнеры",  "ShowContainers", 7)
    makeToggle(lp_tab, "💀 Трупы",        "ShowCorpses",    8)
    makeToggle(lp_tab, "🎒 Дропы",        "ShowDrops",      9)
    makeToggle(lp_tab, "🚪 Выходы",       "ShowExits",      10)
    makeToggle(lp_tab, "❓ Квесты",       "ShowQuests",     11)
    makeSectionHeader(lp_tab, "КАТЕГОРИИ", 12)
    makeToggle(lp_tab, "🟡 Military",    "ShowMilitary",   13)
    makeToggle(lp_tab, "🟢 Medical",     "ShowMedical",    14)
    makeToggle(lp_tab, "🔴 Hidden/Rich", "ShowHidden",     15)
    makeSectionHeader(lp_tab, "ОПЦИИ", 16)
    makeToggle(lp_tab, "🗑 Убирать открытые", "RemoveWhenOpened", 17)
    makeToggle(lp_tab, "➡ Стрелки",          "ShowArrows",       18)
    makeToggle(lp_tab, "➡ Только важные",    "ArrowOnlyImportant",19)
    makeToggle(lp_tab, "— Линии (дропы)",     "ShowLootLines",    20)
    makeSlider(lp_tab, "Text Dist",    "TextMaxDist",   20, 1000, 21)
    makeSlider(lp_tab, "Fade Start %", "LootFadeStart", 0,  90,   22, function(v)
        State.LootFadeStart = v / 100
    end)
    makeSlider(lp_tab, "Dot Size",     "LootDotRadius", 2,  16,   23)

    -- ── WORLD ──────────────────────────────────
    local wp = tabPages["World"]
    makeSectionHeader(wp, "ОКРУЖЕНИЕ", 1)
    makeToggle(wp, "🌿 No Grass", "NoGrass", 2, function(on)
        workspace.Terrain.Decoration = not on
    end)
    makeToggle(wp, "💣 No Mines", "NoMines", 3)
    makeToggle(wp, "☀ FullBright", "FullBright", 4, function(on)
        local L = game:GetService("Lighting")
        L.Brightness = on and 10 or 1
        L.FogEnd     = on and 1e6 or 1000
    end)
    makeToggle(wp, "👁 Render Players", "PlayerESP", 5)

    -- ── MISC ───────────────────────────────────
    local mp = tabPages["Misc"]
    makeSectionHeader(mp, "ИГРОК", 1)
    makeToggle(mp, "🏃 Speed Boost", "SpeedBoost", 2, function(on)
        local char = lp.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then hum.WalkSpeed = on and State.SpeedValue or 16 end
        end
    end)
    makeSlider(mp, "Speed Value", "SpeedValue", 16, 100, 3, function(val)
        if State.SpeedBoost then
            local char = lp.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then hum.WalkSpeed = val end
            end
        end
    end)
    makeSectionHeader(mp, "УТИЛИТЫ", 4)
    makeToggle(mp, "⚡ Fast Trade", "FastTrade", 5)
    makeToggle(mp, "🚨 Panic Mode", "PanicMode", 6, function(on)
        Win.Visible = not on
        wm.Visible  = not on
    end)

    -- ── Drag ───────────────────────────────────
    do
        local dragging, dragInput, dragStart, startPos = false
        TBar.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.Touch or
               inp.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging  = true
                dragStart = inp.Position
                startPos  = Win.Position
                inp.Changed:Connect(function()
                    if inp.UserInputState == Enum.UserInputState.End then
                        dragging = false
                    end
                end)
            end
        end)
        TBar.InputChanged:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.Touch or
               inp.UserInputType == Enum.UserInputType.MouseMovement then
                dragInput = inp
            end
        end)
        UserInputService.InputChanged:Connect(function(inp)
            if inp == dragInput and dragging then
                local d = inp.Position - dragStart
                Win.Position = UDim2.new(
                    startPos.X.Scale, startPos.X.Offset + d.X,
                    startPos.Y.Scale, startPos.Y.Offset + d.Y
                )
            end
        end)
    end

    -- ── Клавиши ────────────────────────────────
    UserInputService.InputBegan:Connect(function(inp, gpe)
        if gpe then return end
        if inp.KeyCode == Enum.KeyCode.End then
            State.PanicMode = not State.PanicMode
            Win.Visible = not State.PanicMode
            wm.Visible  = not State.PanicMode
        end
        if inp.KeyCode == Enum.KeyCode.RightControl then
            Win.Visible = not Win.Visible
        end
    end)

    -- ── Player ESP loop ─────────────────────────
    local espObjects = {}
    local function makeHighlight(char, color)
        local h = Instance.new("Highlight")
        h.FillColor = color or Color3.fromRGB(220,40,40)
        h.FillTransparency = 0.6
        h.OutlineColor = color or Color3.fromRGB(220,40,40)
        h.OutlineTransparency = 0
        h.Adornee = char
        h.Parent = char
        return h
    end

    RunService.Heartbeat:Connect(function()
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= lp and plr.Character then
                local char = plr.Character
                local id   = plr.UserId
                if State.PlayerESP then
                    if not espObjects[id] then
                        espObjects[id] = {}
                        espObjects[id].hl = makeHighlight(char, Color3.fromRGB(220,40,40))
                    end
                else
                    if espObjects[id] and espObjects[id].hl then
                        pcall(function() espObjects[id].hl:Destroy() end)
                        espObjects[id] = nil
                    end
                end
            end
        end
    end)

    switchTab("Combat")
end

-- ══════════════════════════════════════════════
--  PlaceId guard
-- ══════════════════════════════════════════════
if game.PlaceId ~= 7336302630 then
    warn("[DeltaSuite] Не та игра. PlaceId: " .. game.PlaceId)
end
