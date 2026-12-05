--=====================================================================
--  DANGKHOAFNG  |  Blox Fruits Script
--  Auto Farm  ·  Kill Aura  ·  Auto Quest  ·  TP Player
--  Dùng: copy toàn bộ code -> dán vào executor -> Execute
--=====================================================================

local cloneref = cloneref or function(o) return o end
local Players = cloneref(game:GetService("Players"))
local RS      = cloneref(game:GetService("ReplicatedStorage"))
local WS      = cloneref(game:GetService("Workspace"))
local LP      = Players.LocalPlayer

local VIM
pcall(function() VIM = cloneref(game:GetService("VirtualInputManager")) end)

--==================== CONFIG ====================
local CFG = {
    AutoFarm  = false,
    KillAura  = false,
    AutoQuest = false,
    MobFilter = "Bandit",
    Height    = 12,
    Delay     = 0.1,
    Hitbox    = 70,
}

local Remotes = RS:FindFirstChild("Remotes")
local CommF   = Remotes and Remotes:FindFirstChild("CommF_")

--==================== HELPERS ====================
local function getChar()
    local c = LP.Character
    if not c then return nil end
    local h = c:FindFirstChildOfClass("Humanoid")
    if h and h.Health > 0 then return c end
    return nil
end

local function getRoot()
    local c = getChar()
    return c and c:FindFirstChild("HumanoidRootPart") or nil
end

local function getEnemies()
    return WS:FindFirstChild("Enemies")
end

local function isMob(m)
    local h = m:FindFirstChildOfClass("Humanoid")
    if not h or h.Health <= 0 then return false end
    if not m:FindFirstChild("HumanoidRootPart") then return false end
    local f = CFG.MobFilter
    if not f or f == "" then return true end
    return string.find(string.lower(m.Name), string.lower(f), 1, true) ~= nil
end

local function findTarget()
    local folder = getEnemies()
    if not folder then return nil end
    local myRoot = getRoot()
    local myPos = myRoot and myRoot.Position or nil
    local best, bestDist = nil, nil
    for _, m in ipairs(folder:GetChildren()) do
        if isMob(m) then
            local p = m.HumanoidRootPart.Position
            local d = myPos and (p - myPos).Magnitude or 0
            if not bestDist or d < bestDist then
                best, bestDist = m, d
            end
        end
    end
    return best
end

local function tpTo(cf)
    local root = getRoot()
    if root then
        pcall(function() root.CFrame = cf end)
    end
end

--==================== VŨ KHÍ ====================
local function equipWeapon()
    local c = getChar()
    if not c then return nil end
    local eq = c:FindFirstChildOfClass("Tool")
    if eq then return eq end
    local bp = LP:FindFirstChild("Backpack")
    if not bp then return nil end
    local pick
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") then
            if t:FindFirstChild("Remote") then
                pick = t
                break
            end
            if not pick then pick = t end
        end
    end
    if pick then
        pcall(function() pick.Parent = c end)
        return pick
    end
    return nil
end

--==================== FAST ATTACK (combat framework) ====================
local AC
pcall(function()
    local mod = require(LP.PlayerScripts:WaitForChild("CombatFramework", 5))
    local up
    if getupvalues then
        up = getupvalues(mod)
    elseif debug and debug.getupvalues then
        up = debug.getupvalues(mod)
    end
    if type(up) == "table" then
        for _, v in pairs(up) do
            if type(v) == "table" and rawget(v, "activeController") then AC = v end
        end
    end
    if not AC and type(mod) == "table" then
        for _, v in pairs(mod) do
            if type(v) == "table" and rawget(v, "activeController") then AC = v end
        end
    end
end)

local function fastAttack()
    local ctrl = AC and AC.activeController
    if not ctrl then return false end
    return pcall(function()
        ctrl.blocking = false
        ctrl.attacking = false
        ctrl.timeToNextAttack = 0
        ctrl.increment = 0
        ctrl.hitboxMagnitude = CFG.Hitbox
        if ctrl.attack then ctrl:attack() end
    end)
end

local function toolAttack(target)
    local tool = equipWeapon()
    if not tool then return end
    local hum = target and target:FindFirstChildOfClass("Humanoid")
    if hum then
        local remote = tool:FindFirstChild("Remote")
        if remote and remote:IsA("RemoteEvent") then
            pcall(function() remote:FireServer(hum) end)
        end
    end
    pcall(function() tool:Activate() end)
end

local function attack(target)
    fastAttack()
    toolAttack(target)
end

--==================== AUTO QUEST ====================
local function stripQuestName(name)
    local n = string.gsub(name, "Quest", "")
    n = string.gsub(n, "%d+", "")
    return n
end

local questBusy = false
local function autoQuestStep()
    if questBusy or not CommF then return end
    questBusy = true
    task.spawn(function()
        pcall(function()
            local lvl = 1
            local d = LP:FindFirstChild("Data")
            if d and d:FindFirstChild("Level") then
                lvl = d.Level.Value
            end
            local quests = CommF:InvokeServer("GetQuests")
            if type(quests) ~= "table" then return end
            local bestName, bestLvl
            for _, q in pairs(quests) do
                if type(q) == "table" then
                    local qn = q.Name or q.QuestName
                    local ql = q.Level or q.RequiredLevel or q.Lvl or 1
                    if type(qn) == "string" and type(ql) == "number" and ql <= lvl + 5 then
                        if not bestLvl or ql > bestLvl then
                            bestName, bestLvl = qn, ql
                        end
                    end
                end
            end
            if bestName then
                CommF:InvokeServer("StartQuest", bestName, bestLvl)
                local mob = stripQuestName(bestName)
                if mob ~= "" then CFG.MobFilter = mob end
            end
        end)
        task.wait(3)
        questBusy = false
    end)
end

--==================== TP NGƯỜI CHƠI ====================
local function tpToPlayer(name)
    if not name or name == "" then return nil end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and string.find(string.lower(p.Name), string.lower(name), 1, true) then
            local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                tpTo(hrp.CFrame * CFrame.new(0, 3, 0))
                return p.Name
            end
        end
    end
    return nil
end

--==================== VÒNG LẶP FARM ====================
task.spawn(function()
    while true do
        local ok = pcall(function()
            if CFG.AutoFarm or CFG.KillAura then
                if getChar() then
                    local target = findTarget()
                    if target then
                        if CFG.AutoFarm then
                            local tr = target:FindFirstChild("HumanoidRootPart")
                            if tr then
                                tpTo(tr.CFrame * CFrame.new(0, CFG.Height, 0))
                            end
                        end
                        attack(target)
                    end
                end
            end
        end)
        task.wait(CFG.Delay)
    end
end)

task.spawn(function()
    while true do
        if CFG.AutoQuest then
            pcall(autoQuestStep)
        end
        task.wait(1)
    end
end)

--==================== ANTI AFK ====================
pcall(function()
    LP.Idled:Connect(function()
        if VIM then
            pcall(function()
                VIM:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
                VIM:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
            end)
        end
    end)
end)

--==================== GUI ====================
local guiParent = LP:FindFirstChild("PlayerGui")
if gethui then
    pcall(function() guiParent = gethui() end)
end
if not guiParent then guiParent = LP:WaitForChild("PlayerGui") end

local old = guiParent:FindFirstChild("DANGKHOAFNG_UI")
if old then old:Destroy() end

local GUI = Instance.new("ScreenGui")
GUI.Name = "DANGKHOAFNG_UI"
GUI.ResetOnSpawn = false
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
GUI.Parent = guiParent

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(250, 300)
main.Position = UDim2.new(0, 20, 0, 90)
main.BackgroundColor3 = Color3.fromRGB(16, 17, 21)
main.BorderSizePixel = 0
main.Active = true
main.Parent = GUI

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(0, 200, 120)
stroke.Thickness = 1
stroke.Transparency = 0.4
stroke.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 34)
title.BackgroundColor3 = Color3.fromRGB(24, 26, 32)
title.BorderSizePixel = 0
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextColor3 = Color3.fromRGB(0, 220, 130)
title.Text = "DANGKHOAFNG  ·  Blox Fruits"
title.Parent = main

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 10)
titleCorner.Parent = title

-- kéo cửa sổ
do
    local dragging, dragStart, startPos
    title.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
        end
    end)
    title.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    main.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

local list = Instance.new("Frame")
list.Size = UDim2.new(1, -20, 0, 250)
list.Position = UDim2.fromOffset(10, 42)
list.BackgroundTransparency = 1
list.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = list

local function styleButton(b)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = b
end

local function makeToggle(text, key)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 32)
    b.BackgroundColor3 = Color3.fromRGB(28, 30, 36)
    b.AutoButtonColor = false
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 13
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.TextColor3 = Color3.fromRGB(225, 227, 232)
    b.Text = "   " .. text
    b.Parent = list
    styleButton(b)

    local dot = Instance.new("Frame")
    dot.Size = UDim2.fromOffset(10, 10)
    dot.Position = UDim2.new(1, -22, 0.5, -5)
    dot.BackgroundColor3 = Color3.fromRGB(80, 82, 90)
    dot.Parent = b
    local dc = Instance.new("UICorner")
    dc.CornerRadius = UDim.new(1, 0)
    dc.Parent = dot

    local function refresh()
        local on = CFG[key]
        dot.BackgroundColor3 = on and Color3.fromRGB(0, 210, 130) or Color3.fromRGB(80, 82, 90)
        b.BackgroundColor3 = on and Color3.fromRGB(26, 44, 36) or Color3.fromRGB(28, 30, 36)
    end

    b.MouseButton1Click:Connect(function()
        CFG[key] = not CFG[key]
        refresh()
    end)
    refresh()
    return b
end

makeToggle("Auto Farm", "AutoFarm")
makeToggle("Kill Aura", "KillAura")
makeToggle("Auto Quest", "AutoQuest")

-- hàng nhập mob
local mobRow = Instance.new("Frame")
mobRow.Size = UDim2.new(1, 0, 0, 30)
mobRow.BackgroundTransparency = 1
mobRow.Parent = list

local mobLabel = Instance.new("TextLabel")
mobLabel.Size = UDim2.fromOffset(42, 30)
mobLabel.BackgroundTransparency = 1
mobLabel.Font = Enum.Font.GothamMedium
mobLabel.TextSize = 12
mobLabel.TextColor3 = Color3.fromRGB(160, 165, 175)
mobLabel.TextXAlignment = Enum.TextXAlignment.Left
mobLabel.Text = "Mob:"
mobLabel.Parent = mobRow

local mobBox = Instance.new("TextBox")
mobBox.Size = UDim2.new(1, -46, 0, 30)
mobBox.Position = UDim2.fromOffset(44, 0)
mobBox.BackgroundColor3 = Color3.fromRGB(28, 30, 36)
mobBox.BorderSizePixel = 0
mobBox.Font = Enum.Font.GothamMedium
mobBox.TextSize = 12
mobBox.TextColor3 = Color3.fromRGB(225, 227, 232)
mobBox.PlaceholderText = "tên mob (Bandit, Snow Bandit...)"
mobBox.PlaceholderColor3 = Color3.fromRGB(110, 114, 124)
mobBox.Text = CFG.MobFilter
mobBox.ClearTextOnFocus = false
mobBox.Parent = mobRow
styleButton(mobBox)

mobBox.FocusLost:Connect(function()
    CFG.MobFilter = mobBox.Text
end)

-- hàng TP người chơi
local tpRow = Instance.new("Frame")
tpRow.Size = UDim2.new(1, 0, 0, 30)
tpRow.BackgroundTransparency = 1
tpRow.Parent = list

local tpBox = Instance.new("TextBox")
tpBox.Size = UDim2.new(1, -96, 0, 30)
tpBox.BackgroundColor3 = Color3.fromRGB(28, 30, 36)
tpBox.BorderSizePixel = 0
tpBox.Font = Enum.Font.GothamMedium
tpBox.TextSize = 12
tpBox.TextColor3 = Color3.fromRGB(225, 227, 232)
tpBox.PlaceholderText = "tên người chơi"
tpBox.PlaceholderColor3 = Color3.fromRGB(110, 114, 124)
tpBox.Text = ""
tpBox.ClearTextOnFocus = false
tpBox.Parent = tpRow
styleButton(tpBox)

local tpBtn = Instance.new("TextButton")
tpBtn.Size = UDim2.fromOffset(86, 30)
tpBtn.Position = UDim2.new(1, -86, 0, 0)
tpBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 105)
tpBtn.Font = Enum.Font.GothamBold
tpBtn.TextSize = 12
tpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
tpBtn.Text = "TP tới"
tpBtn.Parent = tpRow
styleButton(tpBtn)

tpBtn.MouseButton1Click:Connect(function()
    local p = tpToPlayer(tpBox.Text)
    tpBtn.Text = p and "Đã tới" or "Không thấy"
    task.delay(1.5, function() tpBtn.Text = "TP tới" end)
end)

-- dòng trạng thái
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, 0, 0, 26)
status.BackgroundTransparency = 1
status.Font = Enum.Font.GothamMedium
status.TextSize = 11
status.TextColor3 = Color3.fromRGB(120, 200, 160)
status.Text = "Sẵn sàng."
status.Parent = list

task.spawn(function()
    while true do
        local running = {}
        if CFG.AutoFarm then table.insert(running, "Farm") end
        if CFG.KillAura then table.insert(running, "Aura") end
        if CFG.AutoQuest then table.insert(running, "Quest") end
        local target = (CFG.AutoFarm or CFG.KillAura) and findTarget()
        status.Text = "Mob: " .. CFG.MobFilter
            .. (target and ("  |  mục tiêu: " .. target.Name) or "  |  chưa có mục tiêu")
            .. "  |  " .. (#running > 0 and table.concat(running, "+") or "OFF")
        task.wait(0.5)
    end
end)

print("[DANGKHOAFNG] loaded")
