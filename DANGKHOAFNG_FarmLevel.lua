--=====================================================================
--   DANGKHOAFNG  ·  BLOX FRUITS  ·  AUTO FARM LEVEL
--   Auto Farm Level · Auto Quest · Kill Aura · Fast Attack · Auto Haki
--   GUI có ảnh DANGKHOAFNG (nhúng sẵn base64, không cần host)
--
--   Dùng: mở executor -> copy toàn bộ file này -> dán -> Execute
--=====================================================================

local Players    = game:GetService("Players")
local RS         = game:GetService("ReplicatedStorage")
local WS         = game:GetService("Workspace")
local UIS        = game:GetService("UserInputService")
local LP         = Players.LocalPlayer

local VIM
pcall(function() VIM = game:GetService("VirtualInputManager") end)

--=========================  CẤU HÌNH  =========================
local CFG = {
    AutoFarm    = true,   -- tự bay tới mob và đánh
    AutoQuest   = true,   -- tự nhận quest theo level
    KillAura    = false,  -- đánh mọi mob quanh người
    FastAttack  = true,   -- bẻ cooldown đòn đánh
    AutoHaki    = false,  -- tự bật Buso Haki (phím Z)
    AutoEquip   = true,   -- tự cầm vũ khí trong balo
    Range       = 450,    -- bán kính tìm mob
    Hitbox      = 70,     -- bán kính kill aura
    MobFilter   = "",     -- để trống = tự theo tên quest
    Hotkey      = Enum.KeyCode.RightShift,
}

local STATS = { Kills = 0, Quest = "-", Level = 1, Target = "-" }

--=========================  ẢNH GUI  =========================
local IMG_B64 = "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"

local B64SET = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local function b64decode(s)
    local out, buf, bits = {}, 0, 0
    for i = 1, #s do
        local ch = string.sub(s, i, i)
        if ch == "=" then break end
        local idx = string.find(B64SET, ch, 1, true)
        if idx then
            buf = buf * 64 + (idx - 1)
            bits = bits + 6
            if bits >= 8 then
                bits = bits - 8
                local div = 2 ^ bits
                out[#out + 1] = string.char(math.floor(buf / div) % 256)
                buf = buf % div
            end
        end
    end
    return table.concat(out)
end

local function loadBanner()
    if type(writefile) ~= "function" then return nil end
    local raw = b64decode(IMG_B64)
    if #raw < 200 then return nil end
    local fname = "DANGKHOAFNG_banner.jpg"
    local ok = pcall(function() writefile(fname, raw) end)
    if not ok then return nil end
    local asset
    if type(getcustomasset) == "function" then
        pcall(function() asset = getcustomasset(fname) end)
    end
    if not asset and type(getsynasset) == "function" then
        pcall(function() asset = getsynasset(fname) end)
    end
    if type(asset) == "string" and #asset > 0 then return asset end
    return nil
end

--=========================  HÀM CƠ BẢN  =========================
local function getChar()
    local c = LP.Character
    if c and c:FindFirstChild("HumanoidRootPart") then return c end
    return nil
end

local function getRoot()
    local c = getChar()
    return c and c:FindFirstChild("HumanoidRootPart") or nil
end

local function getHum()
    local c = getChar()
    return c and c:FindFirstChildOfClass("Humanoid") or nil
end

local function getEnemies()
    return WS:FindFirstChild("Enemies")
end

local function isMob(m)
    if not m:IsA("Model") then return false end
    local hum = m:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    if not m:FindFirstChild("HumanoidRootPart") then return false end
    local filter = CFG.MobFilter
    if filter and filter ~= "" then
        return string.find(string.lower(m.Name), string.lower(filter), 1, true) ~= nil
    end
    return true
end

local function findTarget()
    local folder = getEnemies()
    local root = getRoot()
    if not folder or not root then return nil end
    local myPos = root.Position
    local best, bestDist = nil, math.huge
    for _, m in ipairs(folder:GetChildren()) do
        if isMob(m) then
            local hrp = m:FindFirstChild("HumanoidRootPart")
            local d = (hrp.Position - myPos).Magnitude
            if d < CFG.Range and d < bestDist then
                best, bestDist = m, d
            end
        end
    end
    return best
end

local function tpTo(cf)
    local root = getRoot()
    local hum = getHum()
    if not root then return end
    root.CFrame = cf
    root.AssemblyLinearVelocity = Vector3.zero
    if hum then
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.Freefall) end)
    end
end

--=========================  VŨ KHÍ  =========================
local WEAPON_KEYWORDS = { "sword", "gun", "fruit", "blade", "katana", "sword", "cursed", "dark" }

local function isWeapon(tool)
    local n = string.lower(tool.Name)
    for _, k in ipairs(WEAPON_KEYWORDS) do
        if string.find(n, k, 1, true) then return true end
    end
    return false
end

local function equipWeapon()
    local c = getChar()
    local hum = getHum()
    if not (c and hum) then return nil end
    local held = c:FindFirstChildOfClass("Tool")
    if held and isWeapon(held) then return held end
    local pack = LP:FindFirstChild("Backpack")
    if not pack then return nil end
    for _, t in ipairs(pack:GetChildren()) do
        if t:IsA("Tool") and isWeapon(t) then
            pcall(function() hum:EquipTool(t) end)
            return t
        end
    end
    return nil
end

--=========================  FAST ATTACK  =========================
local CombatModule, AC
pcall(function()
    local cf = LP.PlayerScripts:WaitForChild("CombatFramework", 5)
    CombatModule = require(cf)
    local up
    if type(getupvalues) == "function" then
        up = getupvalues(CombatModule)
    elseif debug and debug.getupvalues then
        up = debug.getupvalues(CombatModule)
    end
    if up then
        for _, v in pairs(up) do
            if type(v) == "table" and rawget(v, "activeController") then AC = v end
        end
    end
    if not AC and type(CombatModule) == "table" then
        for _, v in pairs(CombatModule) do
            if type(v) == "table" and rawget(v, "activeController") then AC = v end
        end
    end
end)

local function fastAttack()
    if not CFG.FastAttack then return end
    local ctrl = AC and AC.activeController
    if not ctrl then return end
    pcall(function()
        ctrl.blocking = false
        ctrl.attacking = false
        ctrl.timeToNextAttack = 0
        ctrl.increment = 0
        if type(ctrl.attack) == "function" then ctrl:attack(false) end
    end)
end

local function toolAttack()
    local c = getChar()
    local tool = c and c:FindFirstChildOfClass("Tool")
    if not tool then tool = equipWeapon() end
    if not tool then return end
    pcall(function() tool:Activate() end)
end

--=========================  AUTO QUEST  =========================
local CommF
pcall(function()
    local remotes = RS:FindFirstChild("Remotes")
    CommF = remotes and remotes:FindFirstChild("CommF_")
end)

-- Bảng quest mặc định (bản đầu game). Nếu sai/thiếu thì nhập Mob tay trong GUI.
local QUEST_TABLE = {
    { lvl = 1,   quest = "BanditQuest1",        mob = "Bandit" },
    { lvl = 10,  quest = "MonkeyQuest1",        mob = "Monkey" },
    { lvl = 25,  quest = "BruteQuest1",         mob = "Brute" },
    { lvl = 30,  quest = "PirateQuest1",        mob = "Pirate" },
    { lvl = 55,  quest = "DesertBanditQuest1",  mob = "Desert Bandit" },
    { lvl = 60,  quest = "DesertOfficerQuest1", mob = "Desert Officer" },
    { lvl = 75,  quest = "SkyBanditQuest1",     mob = "Sky Bandit" },
    { lvl = 90,  quest = "DarkMasterQuest1",    mob = "Dark Master" },
    { lvl = 100, quest = "SnowBanditQuest1",    mob = "Snow Bandit" },
    { lvl = 110, quest = "SnowFollowerQuest1",  mob = "Snow Follower" },
    { lvl = 120, quest = "FrostBanditQuest1",   mob = "Frost Bandit" },
}

local function getLevel()
    local d = LP:FindFirstChild("Data")
    local lv = d and d:FindFirstChild("Level")
    if lv then return lv.Value end
    local st = LP:FindFirstChild("leaderstats")
    local l2 = st and st:FindFirstChild("Level")
    if l2 then return l2.Value end
    return 1
end

local function deepFind(inst, name, depth)
    depth = depth or 4
    if not inst then return nil end
    local f = inst:FindFirstChild(name)
    if f then return f end
    if depth <= 0 then return nil end
    for _, c in ipairs(inst:GetChildren()) do
        local r = deepFind(c, name, depth - 1)
        if r then return r end
    end
    return nil
end

local function questTitle()
    local pg = LP:FindFirstChild("PlayerGui")
    local main = pg and pg:FindFirstChild("Main")
    local quest = main and deepFind(main, "Quest", 2)
    if not quest then return nil end
    if quest:IsA("GuiObject") and not quest.Visible then return nil end
    local title = deepFind(quest, "Title", 3)
    if title and title:IsA("TextLabel") and #title.Text > 0 then
        return title.Text
    end
    return nil
end

local function stripQuestName(name)
    local n = string.gsub(name, "Quest", "")
    n = string.gsub(n, "%d+", "")
    return n
end

-- đọc tên quest trên UI -> ra đúng tên mob trong game (có dấu cách)
local function mobFromQuestText(text)
    if not text or text == "" then return nil end
    local compact = string.gsub(string.lower(text), "%s", "")
    local best, bestLen = nil, -1
    for _, q in ipairs(QUEST_TABLE) do
        local cm = string.gsub(string.lower(q.mob), "%s", "")
        if string.find(compact, cm, 1, true) and #cm > bestLen then
            best, bestLen = q.mob, #cm
        end
    end
    if best then return best end
    local s = stripQuestName(text)
    if s == "" then return nil end
    return s
end

local function candidateQuests(lvl)
    local list = {}
    for _, q in ipairs(QUEST_TABLE) do
        if q.lvl <= lvl + 5 then
            table.insert(list, q)
        end
    end
    table.sort(list, function(a, b) return a.lvl > b.lvl end)
    return list
end

local questBusy, lastQuestTry = false, 0
local function tryQuest()
    if questBusy or not CommF then return end
    if tick() - lastQuestTry < 4 then return end
    lastQuestTry = tick()

    local lvl = getLevel()
    STATS.Level = lvl

    -- đang có quest rồi thì thôi
    local active = questTitle()
    if active and #active > 0 then
        STATS.Quest = active
        local mob = mobFromQuestText(active)
        if CFG.MobFilter == "" and mob and mob ~= "" then CFG.MobFilter = mob end
        return
    end

    questBusy = true
    task.spawn(function()
        pcall(function()
            local list = candidateQuests(lvl)
            for i = 1, math.min(#list, 4) do
                local q = list[i]
                CommF:InvokeServer("StartQuest", q.quest, 1)
                task.wait(0.45)
                local got = questTitle()
                if got and string.find(string.lower(got), string.lower(q.mob), 1, true) then
                    STATS.Quest = got
                    CFG.MobFilter = q.mob
                    break
                end
            end
        end)
        task.wait(1)
        questBusy = false
    end)
end

--=========================  ĐÁNH  =========================
local function faceMob(mob)
    local cam = WS.CurrentCamera
    local hrp = mob and mob:FindFirstChild("HumanoidRootPart")
    if cam and hrp then
        pcall(function() cam.CFrame = CFrame.new(cam.CFrame.Position, hrp.Position) end)
    end
end

local function attackMob(mob)
    local root = getRoot()
    local mhrp = mob and mob:FindFirstChild("HumanoidRootPart")
    local mhum = mob and mob:FindFirstChildOfClass("Humanoid")
    if not (root and mhrp and mhum) or mhum.Health <= 0 then return false end
    if CFG.AutoEquip then equipWeapon() end
    tpTo(CFrame.new(mhrp.Position + Vector3.new(0, 6, 3), mhrp.Position))
    task.wait(0.06)
    faceMob(mob)
    fastAttack()
    toolAttack()
    if mhum.Health <= 0 then
        STATS.Kills = STATS.Kills + 1
        return true
    end
    return false
end

--=========================  KILL AURA  =========================
local function killAura()
    local folder = getEnemies()
    local root = getRoot()
    if not folder or not root then return end
    local myPos = root.Position
    local hit = 0
    for _, m in ipairs(folder:GetChildren()) do
        if hit >= 3 then break end
        if isMob(m) then
            local hrp = m:FindFirstChild("HumanoidRootPart")
            local hum = m:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 and (hrp.Position - myPos).Magnitude <= CFG.Hitbox then
                -- tăng hitbox quanh người để đòn đánh chạm mob
                local myHrp = getRoot()
                if myHrp then
                    pcall(function() myHrp.Size = Vector3.new(18, 18, 18) end)
                end
                attackMob(m)
                hit = hit + 1
            end
        end
    end
end

--=========================  VÒNG LẶP  =========================
task.spawn(function()
    local noTarget = 0
    while true do
        local ok = pcall(function()
            STATS.Level = getLevel()
            if CFG.AutoQuest then tryQuest() end
            if CFG.AutoFarm then
                local target = findTarget()
                if target then
                    noTarget = 0
                    STATS.Target = target.Name
                    attackMob(target)
                else
                    noTarget = noTarget + 1
                    STATS.Target = "không thấy mob"
                    -- kẹt quá lâu do lọc sai tên mob -> bỏ lọc để farm mob gần nhất
                    if noTarget >= 25 and CFG.MobFilter ~= "" then
                        CFG.MobFilter = ""
                        noTarget = 0
                    end
                    task.wait(0.4)
                end
            else
                task.wait(0.3)
            end
        end)
        if not ok then task.wait(1) end
        task.wait(0.12)
    end
end)

task.spawn(function()
    while true do
        if CFG.KillAura then pcall(killAura) end
        task.wait(0.35)
    end
end)

task.spawn(function()
    while true do
        if CFG.AutoHaki then
            pcall(function()
                if VIM then
                    VIM:SendKeyEvent(true, Enum.KeyCode.Z, false, game)
                    task.wait(0.05)
                    VIM:SendKeyEvent(false, Enum.KeyCode.Z, false, game)
                elseif type(keypress) == "function" then
                    keypress(0x5A)
                    task.wait(0.05)
                    keyrelease(0x5A)
                end
            end)
        end
        task.wait(6)
    end
end)

pcall(function()
    LP.Idled:Connect(function()
        pcall(function()
            if VIM then
                VIM:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
                task.wait(0.05)
                VIM:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
            elseif type(keypress) == "function" then
                keypress(0x20)
                task.wait(0.05)
                keyrelease(0x20)
            end
        end)
    end)
end)

--=========================  GUI  =========================
local guiParent = LP:FindFirstChild("PlayerGui")
if type(gethui) == "function" then
    pcall(function() guiParent = gethui() end)
end
if not guiParent then guiParent = LP:WaitForChild("PlayerGui") end

local old = guiParent:FindFirstChild("DANGKHOAFNG_FARMUI")
if old then old:Destroy() end

local GUI = Instance.new("ScreenGui")
GUI.Name = "DANGKHOAFNG_FARMUI"
GUI.ResetOnSpawn = false
GUI.IgnoreGuiInset = true
GUI.DisplayOrder = 999
GUI.Parent = guiParent

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(268, 486)
main.Position = UDim2.new(0, 24, 0, 80)
main.BackgroundColor3 = Color3.fromRGB(14, 15, 19)
main.BorderSizePixel = 0
main.Active = true
main.ClipsDescendants = true
main.Parent = GUI

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = main

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(0, 210, 130)
mainStroke.Thickness = 1
mainStroke.Transparency = 0.35
mainStroke.Parent = main

-- ảnh banner
local banner = Instance.new("ImageLabel")
banner.Size = UDim2.new(1, 0, 0, 118)
banner.Position = UDim2.fromOffset(0, 0)
banner.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
banner.BorderSizePixel = 0
banner.ScaleType = Enum.ScaleType.Crop
banner.ImageTransparency = 0.15
banner.Parent = main

local bannerAsset = loadBanner()
if bannerAsset then
    banner.Image = bannerAsset
else
    local warn = Instance.new("TextLabel")
    warn.Size = UDim2.new(1, -20, 1, -20)
    warn.Position = UDim2.fromOffset(10, 10)
    warn.BackgroundTransparency = 1
    warn.Font = Enum.Font.GothamMedium
    warn.TextSize = 10
    warn.TextWrapped = true
    warn.TextColor3 = Color3.fromRGB(150, 155, 165)
    warn.Text = "Executor không hỗ trợ ảnh cục bộ — script vẫn chạy bình thường."
    warn.Parent = banner
end

-- gradient tối dưới banner cho dễ đọc chữ
local shade = Instance.new("Frame")
shade.Size = UDim2.new(1, 0, 0, 56)
shade.Position = UDim2.new(0, 0, 1, -56)
shade.BackgroundColor3 = Color3.fromRGB(10, 11, 14)
shade.BackgroundTransparency = 0.25
shade.BorderSizePixel = 0
shade.Parent = banner

local names = Instance.new("TextLabel")
names.Size = UDim2.new(1, -24, 0, 22)
names.Position = UDim2.new(0, 12, 1, -50)
names.BackgroundTransparency = 1
names.Font = Enum.Font.GothamBold
names.TextSize = 16
names.TextXAlignment = Enum.TextXAlignment.Left
names.TextColor3 = Color3.fromRGB(0, 235, 150)
names.Text = "DANGKHOAFNG"
names.Parent = banner

local sub = Instance.new("TextLabel")
sub.Size = UDim2.new(1, -24, 0, 16)
sub.Position = UDim2.new(0, 12, 1, -28)
sub.BackgroundTransparency = 1
sub.Font = Enum.Font.GothamMedium
sub.TextSize = 10
sub.TextXAlignment = Enum.TextXAlignment.Left
sub.TextColor3 = Color3.fromRGB(200, 205, 215)
sub.Text = "BLOX FRUITS · AUTO FARM LEVEL"
sub.Parent = banner

-- nút thu nhỏ
local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(22, 22)
minBtn.Position = UDim2.new(1, -30, 0, 6)
minBtn.BackgroundColor3 = Color3.fromRGB(18, 20, 25)
minBtn.BackgroundTransparency = 0.25
minBtn.BorderSizePixel = 0
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 13
minBtn.TextColor3 = Color3.fromRGB(225, 228, 235)
minBtn.Text = "-"
minBtn.Parent = banner

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 6)
minCorner.Parent = minBtn

-- danh sách điều khiển
local list = Instance.new("Frame")
list.Size = UDim2.new(1, -20, 1, -186)
list.Position = UDim2.fromOffset(10, 126)
list.BackgroundTransparency = 1
list.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = list

local function round(inst, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 7)
    c.Parent = inst
    return c
end

local function makeToggle(text, key, order)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 30)
    b.BackgroundColor3 = Color3.fromRGB(26, 28, 34)
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 12
    b.TextColor3 = Color3.fromRGB(220, 224, 232)
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.Text = "  " .. text
    b.LayoutOrder = order
    b.Parent = list
    round(b)

    local dot = Instance.new("Frame")
    dot.Size = UDim2.fromOffset(8, 8)
    dot.Position = UDim2.new(1, -18, 0.5, -4)
    dot.BackgroundColor3 = Color3.fromRGB(90, 94, 104)
    dot.BorderSizePixel = 0
    dot.Parent = b
    round(dot, 4)

    local function refresh()
        local on = CFG[key]
        b.BackgroundColor3 = on and Color3.fromRGB(18, 62, 44) or Color3.fromRGB(26, 28, 34)
        b.TextColor3 = on and Color3.fromRGB(110, 245, 180) or Color3.fromRGB(200, 204, 212)
        dot.BackgroundColor3 = on and Color3.fromRGB(0, 225, 140) or Color3.fromRGB(90, 94, 104)
    end

    b.MouseButton1Click:Connect(function()
        CFG[key] = not CFG[key]
        refresh()
    end)
    refresh()
    return b
end

makeToggle("AUTO FARM LEVEL", "AutoFarm", 1)
makeToggle("AUTO QUEST", "AutoQuest", 2)
makeToggle("KILL AURA", "KillAura", 3)
makeToggle("FAST ATTACK", "FastAttack", 4)
makeToggle("AUTO HAKI (Z)", "AutoHaki", 5)
makeToggle("TỰ CẦM VŨ KHÍ", "AutoEquip", 6)

-- ô nhập mob
local mobRow = Instance.new("Frame")
mobRow.Size = UDim2.new(1, 0, 0, 30)
mobRow.BackgroundColor3 = Color3.fromRGB(20, 22, 27)
mobRow.BorderSizePixel = 0
mobRow.LayoutOrder = 7
mobRow.Parent = list
round(mobRow)

local mobBox = Instance.new("TextBox")
mobBox.Size = UDim2.new(1, -16, 1, 0)
mobBox.Position = UDim2.fromOffset(10, 0)
mobBox.BackgroundTransparency = 1
mobBox.Font = Enum.Font.GothamMedium
mobBox.TextSize = 12
mobBox.TextColor3 = Color3.fromRGB(225, 228, 235)
mobBox.PlaceholderText = "Tên mob (để trống = theo quest)"
mobBox.PlaceholderColor3 = Color3.fromRGB(110, 115, 125)
mobBox.Text = CFG.MobFilter
mobBox.ClearTextOnFocus = false
mobBox.TextXAlignment = Enum.TextXAlignment.Left
mobBox.Parent = mobRow

mobBox.FocusLost:Connect(function() CFG.MobFilter = mobBox.Text end)

-- hàng nút
local row = Instance.new("Frame")
row.Size = UDim2.new(1, 0, 0, 32)
row.BackgroundTransparency = 1
row.LayoutOrder = 8
row.Parent = list

local function makeBtn(text, x, w, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(w, 0, 1, 0)
    b.Position = UDim2.new(x, 0, 0, 0)
    b.BackgroundColor3 = color
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Text = text
    b.Parent = row
    round(b)
    return b
end

local tpBtn  = makeBtn("TP TỚI NGƯỜI", 0, 0.5, Color3.fromRGB(0, 165, 105))
local rngBtn = makeBtn("TẦM XA 450", 0.51, 0.49, Color3.fromRGB(46, 50, 62))

tpBtn.MouseButton1Click:Connect(function()
    local target
    local best = math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            local root = getRoot()
            if hrp and root then
                local d = (hrp.Position - root.Position).Magnitude
                if d < best then best, target = d, hrp end
            end
        end
    end
    if target then
        tpTo(target.CFrame * CFrame.new(0, 3, 0))
        tpBtn.Text = "ĐÃ TỚI"
    else
        tpBtn.Text = "KHÔNG THẤY"
    end
    task.delay(1.5, function() tpBtn.Text = "TP TỚI NGƯỜI" end)
end)

rngBtn.MouseButton1Click:Connect(function()
    CFG.Range = CFG.Range >= 1200 and 450 or CFG.Range + 250
    rngBtn.Text = "TẦM XA " .. tostring(CFG.Range)
end)

-- thanh trạng thái
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, 0, 0, 46)
status.BackgroundColor3 = Color3.fromRGB(18, 20, 25)
status.BorderSizePixel = 0
status.Font = Enum.Font.Code
status.TextSize = 11
status.TextWrapped = true
status.TextColor3 = Color3.fromRGB(120, 215, 165)
status.TextXAlignment = Enum.TextXAlignment.Left
status.Text = "  Đang khởi động..."
status.Parent = main

local statusPos = UDim2.new(0, 10, 1, -56)
status.Position = statusPos
status.Size = UDim2.new(1, -20, 0, 46)
round(status)

task.spawn(function()
    while true do
        status.Text = string.format("  Lv %d   |   Kills %d\n  Quest: %s\n  Target: %s",
            STATS.Level, STATS.Kills,
            string.sub(tostring(STATS.Quest), 1, 26),
            string.sub(tostring(STATS.Target), 1, 24))
        task.wait(0.5)
    end
end)

-- kéo cửa sổ
do
    local dragging, startPos, startInput
    local function bindDrag(handle)
        handle.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                startInput = i.Position
                startPos = main.Position
            end
        end)
    end
    bindDrag(banner)
    bindDrag(names)
    bindDrag(sub)

    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local delta = i.Position - startInput
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                                      startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

-- thu nhỏ
local minimized = false
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    main.Size = minimized and UDim2.fromOffset(268, 118) or UDim2.fromOffset(268, 486)
    minBtn.Text = minimized and "+" or "-"
end)

-- phím tắt bật/tắt menu
UIS.InputBegan:Connect(function(input, busy)
    if busy then return end
    if input.KeyCode == CFG.Hotkey then
        main.Visible = not main.Visible
    end
end)

print("[DANGKHOAFNG] Auto Farm Level loaded — nhấn RightShift để ẩn/hiện menu")
