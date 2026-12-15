-- FARM HUB v2.8 (FINISH ROCK FIRST THEN FLEE + EXACT ATTR EQUIP [Q] + ANTI-KURSI + 40 HOP)
local Players, RS, WS = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("Workspace")
local Tween, SGui, VU = game:GetService("TweenService"), game:GetService("StarterGui"), game:GetService("VirtualUser")
local UIS = game:GetService("UserInputService")
local okVIM, VIM = pcall(function() return game:GetService("VirtualInputManager") end)

local plr = Players.LocalPlayer
local pgui = plr:WaitForChild("PlayerGui")
local genv = getgenv and getgenv() or _G
if genv.FarmStop then pcall(genv.FarmStop) end
if genv.StoneStop then pcall(genv.StoneStop) end

for _, n in ipairs({"FarmHubPanel", "StonePanel", "WoodPanel"}) do
    local old = pgui:FindFirstChild(n)
    if old then old:Destroy() end
end

local alive, conns = true, {}
local C = {Bg = Color3.fromRGB(15,23,42), Cyan = Color3.fromRGB(56,189,248), Txt = Color3.fromRGB(248,250,252), Off = Color3.fromRGB(30,41,59), On = Color3.fromRGB(19,46,43), Grn = Color3.fromRGB(34,197,94), Red = Color3.fromRGB(239,68,68)}
local function st(o, c, t) local s = Instance.new("UIStroke", o); s.ApplyStrokeMode, s.Color, s.Thickness = Enum.ApplyStrokeMode.Border, c, t; return s end
local function cr(o, r) Instance.new("UICorner", o).CornerRadius = UDim.new(0, r) end
local function msg(t, s) pcall(function() SGui:SetCore("SendNotification", {Title = t, Text = s, Duration = 4}) end) end

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder, gui.Parent = "FarmHubPanel", false, true, 10, pgui

-- LOGO SPLASH
do
    local lg = Instance.new("Frame", gui); lg.AnchorPoint, lg.Position, lg.Size, lg.BackgroundColor3, lg.BorderSizePixel, lg.ZIndex = Vector2.new(0.5,0.5), UDim2.new(0.5,0,0.42,0), UDim2.new(0,210,0,80), C.Bg, 0, 50; cr(lg,12); st(lg,C.Cyan,1.8)
    local t1 = Instance.new("TextLabel", lg); t1.Size, t1.Position, t1.BackgroundTransparency, t1.Text, t1.TextColor3, t1.Font, t1.TextSize, t1.ZIndex = UDim2.new(1,0,0,24), UDim2.new(0,0,0,10), 1, "FARM HUB", C.Txt, Enum.Font.GothamBlack, 15, 51
    local t2 = Instance.new("TextLabel", lg); t2.Size, t2.Position, t2.BackgroundTransparency, t2.Text, t2.TextColor3, t2.Font, t2.TextSize, t2.ZIndex = UDim2.new(1,0,0,16), UDim2.new(0,0,0,34), 1, "v2.8 - Finish First + Flee", C.Cyan, Enum.Font.GothamBold, 10, 51
    local bg = Instance.new("Frame", lg); bg.Size, bg.Position, bg.BackgroundColor3, bg.BorderSizePixel, bg.ZIndex = UDim2.new(0.8,0,0,4), UDim2.new(0.1,0,0,60), C.Off, 0, 51; cr(bg,4)
    local bar = Instance.new("Frame", bg); bar.Size, bar.BackgroundColor3, bar.BorderSizePixel, bar.ZIndex = UDim2.new(0,0,1,0), C.Grn, 0, 52; cr(bar,4)
    Tween:Create(bar, TweenInfo.new(1), {Size = UDim2.new(1,0,1,0)}):Play()
    task.delay(1.2, function() if lg.Parent then lg:Destroy() end end)
end

-- PANEL UI
local root = Instance.new("Frame", gui); root.Size, root.Position, root.BackgroundTransparency = UDim2.new(0,216,0,34), UDim2.new(0,180,0,115), 1
local hdr = Instance.new("TextButton", root); hdr.Size, hdr.BackgroundColor3, hdr.BackgroundTransparency, hdr.BorderSizePixel, hdr.Text, hdr.AutoButtonColor, hdr.ZIndex = UDim2.new(1,0,1,0), C.Bg, 0.1, 0, "", false, 5; cr(hdr,17); st(hdr,C.Cyan,1.5)
local title = Instance.new("TextLabel", hdr); title.Size, title.Position, title.BackgroundTransparency, title.Text, title.TextColor3, title.Font, title.TextSize, title.ZIndex = UDim2.new(1,-36,1,0), UDim2.new(0,12,0,0), 1, "Farm Hub v2.8 v", C.Txt, Enum.Font.GothamBlack, 13, 6
local xBtn = Instance.new("TextButton", hdr); xBtn.Size, xBtn.Position, xBtn.BackgroundColor3, xBtn.BorderSizePixel, xBtn.Text, xBtn.TextColor3, xBtn.Font, xBtn.TextSize, xBtn.ZIndex = UDim2.new(0,22,0,22), UDim2.new(1,-27,0.5,-11), C.Red, 0, "X", C.Txt, Enum.Font.GothamBold, 11, 8; cr(xBtn,11)
local body = Instance.new("Frame", root); body.Position, body.Size, body.BackgroundColor3, body.BackgroundTransparency, body.BorderSizePixel, body.Visible = UDim2.new(0,0,0,40), UDim2.new(1,0,0,98), C.Bg, 0.12, 0, true; cr(body,12); st(body,C.Cyan,1.5)

local mode, taskId, lootOn, open, oreCount, woodCount = "NONE", 0, false, true, 0, 0
local TARGETS = {Ore_Stone = false, Ore_Lumite = true, Ore_Solite = true, Ore_Aurorite = true}
local PRIORITY = {Ore_Aurorite = 4, Ore_Solite = 3, Ore_Lumite = 2, Ore_Stone = 1}
local skipUntil = setmetatable({}, {__mode = "k"})
local avoidOrigin, avoidUntil = nil, 0

genv.FarmStop = function() alive, mode, lootOn = false, "NONE", false; taskId = taskId + 1; for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end; if gui.Parent then gui:Destroy() end end
xBtn.MouseButton1Click:Connect(function() genv.FarmStop(); msg("Farm Hub v2.8", "Script dihapus") end)

do
    local drag, moved, ds, sp = false, false, nil, nil
    hdr.MouseButton1Click:Connect(function() if not moved then open = not open; body.Visible = open; title.Text = open and "Farm Hub v2.8 v" or "Farm Hub v2.8 >" end end)
    table.insert(conns, hdr.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag, moved, ds, sp = true, false, i.Position, root.Position end end))
    table.insert(conns, UIS.InputChanged:Connect(function(i) if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then local d = i.Position - ds; if d.Magnitude > 14 then moved = true end; if moved then root.Position = UDim2.new(0, sp.X.Offset + d.X, 0, sp.Y.Offset + d.Y) end end end))
    table.insert(conns, UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false; task.defer(function() moved = false end) end end))
end
table.insert(conns, plr.Idled:Connect(function() pcall(function() VU:CaptureController(); VU:ClickButton2(Vector2.zero) end) end))

local btns = {}
local function makeBtn(x, y, w, h, r, txt, sz, getOn, fn)
    local b = Instance.new("TextButton", body); b.Size, b.Position, b.BackgroundColor3, b.BorderSizePixel, b.Text, b.TextColor3, b.Font, b.TextSize, b.AutoButtonColor, b.ZIndex = UDim2.new(0,w,0,h), UDim2.new(0,x,0,y), C.Off, 0, txt, C.Txt, Enum.Font.GothamBlack, sz, false, 6
    cr(b,r); local s = st(b,C.Cyan,1.4); b.MouseButton1Click:Connect(fn); table.insert(btns, {b = b, s = s, get = getOn})
end
task.spawn(function() while alive do for _, v in ipairs(btns) do local on = v.get(); v.b.BackgroundColor3 = on and C.On or C.Off; v.s.Color = on and C.Grn or C.Cyan end; task.wait(0.2) end end)

for i, f in ipairs({{"STN","Ore_Stone"},{"LUM","Ore_Lumite"},{"SOL","Ore_Solite"},{"AUR","Ore_Aurorite"}}) do
    makeBtn(10+(i-1)*50, 62, (i == 4 and 46 or 45), 26, 8, f[1], 10, function() return TARGETS[f[2]] end, function() TARGETS[f[2]] = not TARGETS[f[2]] end)
end

local function getRoot()
    local ch = plr.Character
    local h = ch and ch:FindFirstChildOfClass("Humanoid")
    local r = ch and ch:FindFirstChild("HumanoidRootPart")
    if h and r and h.Health > 0 then return r, ch, h end
end
local function oreFolder() local m = WS:FindFirstChild("Maps"); local w = m and m:FindFirstChild("World"); return w and w:FindFirstChild("Spawn_Ore") end
local function treeFolder() local m = WS:FindFirstChild("Maps"); local v = m and m:FindFirstChild("Vegetation"); return v and v:FindFirstChild("Trees") end

local function pressKey(kc, hold)
    if okVIM and VIM then
        pcall(function()
            VIM:SendKeyEvent(true, kc, false, game)
            task.wait(hold or 0.12)
            VIM:SendKeyEvent(false, kc, false, game)
        end)
    elseif keypress and keyrelease then
        local code = (kc == Enum.KeyCode.Q and 0x51) or (kc == Enum.KeyCode.F and 0x46)
        if code then
            pcall(function()
                keypress(code)
                task.wait(hold or 0.12)
                keyrelease(code)
            end)
        end
    end
end

-- 1. DETEKSI & AUTO-EQUIP PICKAXE / AXE BERDASARKAN ATTRIBUTE ASLI GAME
local lastQPress = 0

local function getRightHandItem()
    local ch = plr.Character
    local v = plr:GetAttribute("EquippedRightHand")
        or plr:GetAttribute("Equip_RightHand")
        or (ch and (ch:GetAttribute("EquippedRightHand") or ch:GetAttribute("Equip_RightHand")))
    if type(v) == "string" and v ~= "" then
        return v
    end
    if ch then
        local t = ch:FindFirstChildWhichIsA("Tool")
        if t then return t.Name end
    end
    return ""
end

local function isRightHandUnsheathed()
    local ch = plr.Character
    local u = plr:GetAttribute("IsUnsheathed")
    if u == nil and ch then u = ch:GetAttribute("IsUnsheathed") end
    if type(u) == "boolean" then return u end
    return true
end

local function matchToolKeyword(str, kind)
    if type(str) ~= "string" or str == "" then return false end
    local s = str:lower()
    if kind == "PICK" then
        return s:find("pick", 1, true) ~= nil
            or s:find("mining", 1, true) ~= nil
            or s:find("mattock", 1, true) ~= nil
            or s:find("drill", 1, true) ~= nil
    elseif kind == "AXE" then
        if s:find("pick", 1, true) ~= nil then return false end
        return s:find("axe", 1, true) ~= nil
            or s:find("hatchet", 1, true) ~= nil
            or s:find("chop", 1, true) ~= nil
            or s:find("wood", 1, true) ~= nil
            or s:find("lumber", 1, true) ~= nil
            or s:find("saw", 1, true) ~= nil
    end
    return false
end

local function isGatheringToolEquipped(kind)
    local rh = getRightHandItem()
    if not matchToolKeyword(rh, kind) then
        return false
    end
    return isRightHandUnsheathed()
end

local function ensureToolViaQ(kind, force)
    if isGatheringToolEquipped(kind) then
        return true, false
    end
    local now = os.clock()
    if not force and (now - lastQPress) < 1.2 then
        return false, false
    end
    lastQPress = now

    local maxTries = force and 3 or 1
    for attempt = 1, maxTries do
        local prevRh = getRightHandItem()
        local prevUn = isRightHandUnsheathed()

        pressKey(Enum.KeyCode.Q, 0.12)

        local t0 = os.clock()
        while (os.clock() - t0) < 0.95 do
            task.wait(0.05)
            if isGatheringToolEquipped(kind) then
                return true, true
            end
            local curRh = getRightHandItem()
            local curUn = isRightHandUnsheathed()
            if curRh ~= prevRh or curUn ~= prevUn then
                task.wait(0.08)
                break
            end
        end

        if isGatheringToolEquipped(kind) then
            return true, true
        end
    end

    return isGatheringToolEquipped(kind), true
end

-- 2. ANTI-KURSI (HANYA UBAH CFRAME JIKA BENAR-BENAR DUDUK)
local function isChairPrompt(pr)
    if not pr or not pr:IsA("ProximityPrompt") then return false end
    if pr.Name == "GatherProxy" or (pr.Parent and pr.Parent.Name == "GatherProxy") then return false end
    local of, tf = oreFolder(), treeFolder()
    if (of and pr:IsDescendantOf(of)) or (tf and pr:IsDescendantOf(tf)) then return false end
    local txt = ((pr.ActionText or "") .. " " .. (pr.ObjectText or "") .. " " .. pr.Name .. " " .. (pr.Parent and pr.Parent.Name or "")):lower()
    return txt:find("sit", 1, true) ~= nil
        or txt:find("chair", 1, true) ~= nil
        or txt:find("bench", 1, true) ~= nil
        or txt:find("seat", 1, true) ~= nil
        or txt:find("stool", 1, true) ~= nil
        or txt:find("kursi", 1, true) ~= nil
        or txt:find("duduk", 1, true) ~= nil
end

local function disableNearbyChairs(centerPos)
    if not centerPos then return end
    local ov = OverlapParams.new()
    ov.FilterType = Enum.RaycastFilterType.Exclude
    local _, ch = getRoot()
    if ch then ov.FilterDescendantsInstances = {ch} end
    local okParts, parts = pcall(function() return WS:GetPartBoundsInRadius(centerPos, 24, ov) end)
    if okParts and parts then
        for _, part in ipairs(parts) do
            if part:IsA("Seat") or part:IsA("VehicleSeat") then
                pcall(function() part.Disabled = true end)
            end
            for _, d in ipairs(part:GetDescendants()) do
                if d:IsA("ProximityPrompt") and isChairPrompt(d) then
                    pcall(function() d.Enabled = false end)
                end
            end
        end
    end
end

local function isSitting(hum)
    if not hum then return false end
    return hum.Sit == true or hum.SeatPart ~= nil
end

local function standUpFromChair(px)
    local root, _, hum = getRoot()
    if not (root and hum) then return false end
    if not isSitting(hum) then
        disableNearbyChairs(root.Position)
        return false
    end
    hum.Sit = false
    hum.Jump = true
    task.wait(0.22)
    disableNearbyChairs(root.Position)
    if px and px.Parent then
        disableNearbyChairs(px.Position)
        local fl = Vector3.new(px.Position.X - root.Position.X, 0, px.Position.Z - root.Position.Z)
        local dir = fl.Magnitude > 0.1 and fl.Unit or root.CFrame.LookVector
        local pos = Vector3.new(px.Position.X - dir.X * 3.0, root.Position.Y, px.Position.Z - dir.Z * 3.0)
        if (pos - root.Position).Magnitude <= 40 then
            root.CFrame = CFrame.new(pos, Vector3.new(px.Position.X, root.Position.Y, px.Position.Z))
            root.AssemblyLinearVelocity = Vector3.zero
        end
    end
    return true
end

-- 3. DETEKSI AYUNAN / PROSES MUKUL
local DEFAULT_ANIMS = {idle = true, walk = true, run = true, jump = true, fall = true, climb = true, swim = true}
local CORE_ROBLOX_IDS = {
    ["180435571"] = true, ["180435792"] = true, ["180426354"] = true, ["125750702"] = true,
    ["180436148"] = true, ["180436334"] = true, ["125750800"] = true, ["125750618"] = true,
    ["507766388"] = true, ["507766666"] = true, ["507767714"] = true, ["507765000"] = true,
    ["507765644"] = true, ["507767968"] = true, ["507768375"] = true, ["2506281703"] = true,
    ["913402848"] = true, ["913376220"] = true, ["507770239"] = true, ["507770453"] = true
}

local function isActionAnimPlaying(hum)
    if not hum or isSitting(hum) then return false end
    local anim = hum:FindFirstChildOfClass("Animator") or hum
    local okTracks, tracks = pcall(function() return anim:GetPlayingAnimationTracks() end)
    if okTracks and tracks then
        for _, tr in ipairs(tracks) do
            if tr.IsPlaying then
                local pr = tr.Priority
                if pr == Enum.AnimationPriority.Action or pr == Enum.AnimationPriority.Action2 or pr == Enum.AnimationPriority.Action3 or pr == Enum.AnimationPriority.Action4 then
                    return true
                end
                local nm = (tr.Name or ""):lower()
                if nm:find("sit", 1, true) then
                    -- abaikan animasi duduk
                elseif nm:find("mine", 1, true) or nm:find("chop", 1, true) or nm:find("gather", 1, true) or nm:find("hit", 1, true)
                    or nm:find("swing", 1, true) or nm:find("slash", 1, true) or nm:find("dig", 1, true) or nm:find("work", 1, true)
                    or nm:find("pick", 1, true) or nm:find("axe", 1, true) then
                    return true
                elseif not DEFAULT_ANIMS[nm] then
                    local rawId = tr.Animation and tr.Animation.AnimationId or ""
                    local numId = tostring(rawId):match("%d+")
                    if numId and not CORE_ROBLOX_IDS[numId] then
                        return true
                    end
                end
            end
        end
    end
    return false
end

local function getNodeHp(node)
    if not node or not node.Parent then return nil end
    local hp = node:GetAttribute("Health") or node:GetAttribute("HP") or node:GetAttribute("Durability")
    if type(hp) == "number" then return hp end
    for _, d in ipairs(node:GetChildren()) do
        if d:IsA("NumberValue") or d:IsA("IntValue") then
            local nm = d.Name:lower()
            if nm == "health" or nm == "hp" or nm == "durability" then return d.Value end
        end
    end
    return nil
end

local function getNodeProg(node)
    if not node or not node.Parent then return 0 end
    local pr = node:GetAttribute("Progress") or node:GetAttribute("MineProgress") or node:GetAttribute("Hits") or node:GetAttribute("Damage")
    if type(pr) == "number" then return pr end
    for _, d in ipairs(node:GetChildren()) do
        if d:IsA("NumberValue") or d:IsA("IntValue") then
            local nm = d.Name:lower()
            if nm == "progress" or nm == "mineprogress" or nm == "hits" or nm == "damage" then return d.Value end
        end
    end
    return 0
end

local function hasVisibleNodeFeedback(node, px)
    for _, target in ipairs({node, px}) do
        if target and target.Parent then
            for _, d in ipairs(target:GetDescendants()) do
                if d:IsA("BillboardGui") and d.Enabled then
                    for _, c in ipairs(d:GetDescendants()) do
                        if c:IsA("GuiObject") and c.Visible then return true end
                    end
                elseif d:IsA("ParticleEmitter") and d.Enabled then
                    return true
                end
            end
        end
    end
    return false
end

local function isSwingingNow(hum, root, node, px, initHp, initProg)
    if not (hum and root and node and px) then return false end
    if isSitting(hum) then return false end
    local dist = (px.Position - root.Position).Magnitude
    if dist > 11 then return false end
    if isActionAnimPlaying(hum) then return true end
    local curHp = getNodeHp(node)
    if initHp and curHp and curHp < initHp then return true end
    local curProg = getNodeProg(node)
    if curProg > initProg then return true end
    if hasVisibleNodeFeedback(node, px) and dist <= 9.5 then return true end
    local pr = node:FindFirstChildWhichIsA("ProximityPrompt", true)
    if pr and not pr.Enabled and dist <= 8.5 then return true end
    return false
end

-- 4. DETEKSI PLAYER LAIN DI BATU / POHON
local function isPlayerAtNode(hum, hrp, nodePos, maxDist)
    local dist = (hrp.Position - nodePos).Magnitude
    if dist > (maxDist or 11.0) then return false end
    if isActionAnimPlaying(hum) then return true end
    local flatVel = Vector3.new(hrp.AssemblyLinearVelocity.X, 0, hrp.AssemblyLinearVelocity.Z).Magnitude
    if dist <= math.min(8.5, maxDist or 8.5) and flatVel < 2.5 then return true end
    return false
end

local function findOtherPlayerAt(nodePos, maxDist)
    if not nodePos then return nil, nil end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= plr and p.Character then
            local h = p.Character:FindFirstChildOfClass("Humanoid")
            local r = p.Character:FindFirstChild("HumanoidRootPart")
            if h and r and h.Health > 0 and isPlayerAtNode(h, r, nodePos, maxDist) then
                return p, r.Position
            end
        end
    end
    return nil, nil
end

local function findAnyPlayerNear(pos, radius)
    if not pos then return nil, nil end
    local nearestP, nearestPos, nearestD = nil, nil, radius + 1
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= plr and p.Character then
            local h = p.Character:FindFirstChildOfClass("Humanoid")
            local r = p.Character:FindFirstChild("HumanoidRootPart")
            if h and r and h.Health > 0 then
                local d = (r.Position - pos).Magnitude
                if d <= radius and d < nearestD then
                    nearestP, nearestPos, nearestD = p, r.Position, d
                end
            end
        end
    end
    return nearestP, nearestPos
end

local function isDamagedByOther(node)
    if not node or not node.Parent then return false end
    if node:GetAttribute("InUse") == true or node:GetAttribute("Occupied") == true or node:GetAttribute("Busy") == true then return true end
    local owner = node:GetAttribute("Owner") or node:GetAttribute("Miner") or node:GetAttribute("UserId") or node:GetAttribute("Player")
    if owner ~= nil and tostring(owner) ~= "" and tostring(owner) ~= plr.Name and tostring(owner) ~= tostring(plr.UserId) then return true end
    local hp = node:GetAttribute("Health") or node:GetAttribute("HP") or node:GetAttribute("Durability")
    local maxHp = node:GetAttribute("MaxHealth") or node:GetAttribute("MaxHP") or node:GetAttribute("MaxDurability")
    if type(hp) == "number" and type(maxHp) == "number" and maxHp > 0 and hp < maxHp then return true end
    if getNodeProg(node) > 0 then return true end
    for _, d in ipairs(node:GetChildren()) do
        if d:IsA("NumberValue") or d:IsA("IntValue") then
            local nm = d.Name:lower()
            if nm == "health" or nm == "hp" or nm == "durability" then
                local mx = node:FindFirstChild("Max" .. d.Name) or node:FindFirstChild("MaxHealth") or node:FindFirstChild("MaxHP")
                if mx and (mx:IsA("NumberValue") or mx:IsA("IntValue")) and mx.Value > 0 and d.Value < mx.Value then return true end
            end
        elseif d:IsA("BoolValue") then
            local nm = d.Name:lower()
            if (nm == "inuse" or nm == "occupied" or nm == "busy") and d.Value == true then return true end
        end
    end
    return false
end

local function isTaken(node, px)
    if skipUntil[node] and os.clock() < skipUntil[node] then return true end
    if avoidOrigin and os.clock() < avoidUntil and (px.Position - avoidOrigin).Magnitude <= 55 then return true end
    if findOtherPlayerAt(px.Position, 11.0) then return true end
    if isDamagedByOther(node) then return true end
    return false
end

local function safeY(x, yRef, z, ch)
    local p = RaycastParams.new(); p.FilterType = Enum.RaycastFilterType.Exclude
    local ex = {ch}; local of = oreFolder(); if of then table.insert(ex, of) end; local tf = treeFolder(); if tf then table.insert(ex, tf) end
    p.FilterDescendantsInstances = ex
    local hit = WS:Raycast(Vector3.new(x, yRef + 60, z), Vector3.new(0, -180, 0), p)
    return hit and (hit.Position.Y + 3.5) or (yRef + 4)
end

-- ATURAN LOMPAT TETAP SAMA: 40 STUD PER LANGKAH (0.22 DETIK)
local function hopTo(goal, look, runFn)
    while runFn() do
        local root, ch = getRoot(); if not root then return false end
        local fl = Vector3.new(goal.X - root.Position.X, 0, goal.Z - root.Position.Z); local yRef = math.max(root.Position.Y, goal.Y)
        if fl.Magnitude <= 40 then
            local gy = safeY(goal.X, yRef, goal.Z, ch); local fin = Vector3.new(goal.X, gy, goal.Z)
            root.CFrame = CFrame.new(fin, look and Vector3.new(look.X, gy, look.Z) or (fin + root.CFrame.LookVector)); root.AssemblyLinearVelocity = Vector3.zero; return true
        end
        local dir = fl.Unit; local nx, nz = root.Position.X + dir.X * 40, root.Position.Z + dir.Z * 40
        local gy = safeY(nx, yRef, nz, ch); local np = Vector3.new(nx, gy, nz)
        root.CFrame = CFrame.new(np, look and Vector3.new(look.X, gy, look.Z) or (np + dir)); root.AssemblyLinearVelocity = Vector3.zero; task.wait(0.22)
    end
    return false
end

local function gone(node, px)
    if not node or not node.Parent or not px or not px.Parent then return true end
    if node:GetAttribute("Depleted") == true or node:GetAttribute("Mined") == true or node:GetAttribute("Chopped") == true or node:GetAttribute("Broken") == true then return true end
    local pr = node:FindFirstChildWhichIsA("ProximityPrompt", true)
    if pr and not pr.Enabled then
        local anyVis = false
        for _, d in ipairs(node:GetDescendants()) do
            if d:IsA("BasePart") and d ~= px and d.Name ~= "GatherProxy" and d.Transparency < 0.95 then anyVis = true break end
        end
        if not anyVis then return true end
    end
    if node:IsA("BasePart") and node ~= px and node.Transparency >= 0.95 then return true end
    local any = false; for _, d in ipairs(node:GetDescendants()) do if d:IsA("BasePart") and d ~= px and d.Name ~= "GatherProxy" then any = true; if d.Transparency < 0.95 then return false end end end
    return any
end

local function pressF()
    pressKey(Enum.KeyCode.F, 0.14)
end

local function sweepLoot()
    local wi, root = WS:FindFirstChild("WorldItems"), getRoot()
    local rem = RS:FindFirstChild("Remotes") and RS.Remotes:FindFirstChild("Inventory") and RS.Remotes.Inventory:FindFirstChild("RequestPickupItem")
    if not (wi and root and rem) then return end
    for _, it in ipairs(wi:GetChildren()) do
        local p = it:IsA("BasePart") and it or (it:IsA("Model") and (it.PrimaryPart or it:FindFirstChildWhichIsA("BasePart")))
        if p and (p.Position - root.Position).Magnitude <= 14 then
            local pid = it:GetAttribute("PickupId")
            if not pid then for _, v in pairs(it:GetAttributes()) do if type(v) == "string" and v:find("^pickup_") then pid = v break end end end
            if pid then pcall(function() rem:FireServer({pickupId = pid}) end); task.wait(0.08) end
        end
    end
end

-- RETURN: status ("DONE" | "FLEE" | "SKIP"), fleeAfter (boolean: true jika selesai mukul & ada player dekat -> pindah menjauh)
local function gatherNode(node, px, runFn, kind)
    local root = getRoot(); if not root then return "SKIP", false end

    if not isGatheringToolEquipped(kind) then
        ensureToolViaQ(kind, true)
    end

    -- 1. Sebelum berangkat: kalau batu ini SUDAH ada yang mukul duluan, langsung cari batu lain
    local h1, h1Pos = findOtherPlayerAt(px.Position, 11.0)
    if h1 or isDamagedByOther(node) then
        skipUntil[node] = os.clock() + 10
        avoidOrigin, avoidUntil = (h1Pos or px.Position), os.clock() + 14
        return "FLEE", true
    end

    local fl = Vector3.new(px.Position.X - root.Position.X, 0, px.Position.Z - root.Position.Z)
    local dir = fl.Magnitude > 0.1 and fl.Unit or root.CFrame.LookVector
    local goal = Vector3.new(px.Position.X - dir.X * 3.2, px.Position.Y, px.Position.Z - dir.Z * 3.2)

    -- 2. Di tengah jalan hop 40 stud: kalau ada player lain duluan sampai sebelum kita mulai mukul, langsung belok cari batu lain
    local fled = false
    local okHop = hopTo(goal, px.Position, function()
        if not runFn() or gone(node, px) then return false end
        local hp, hPos = findOtherPlayerAt(px.Position, 11.0)
        if hp or isDamagedByOther(node) then
            skipUntil[node] = os.clock() + 10
            avoidOrigin, avoidUntil = (hPos or px.Position), os.clock() + 14
            fled = true
            return false
        end
        return true
    end)
    if fled then return "FLEE", true end
    if not okHop then return "SKIP", false end

    -- 3. Sesaat sebelum tekan F: kalau ternyata sudah keduluan player lain, batal sebelum mulai mukul
    local h2, h2Pos = findOtherPlayerAt(px.Position, 10.5)
    if h2 or isDamagedByOther(node) then
        skipUntil[node] = os.clock() + 10
        avoidOrigin, avoidUntil = (h2Pos or px.Position), os.clock() + 14
        return "FLEE", true
    end

    disableNearbyChairs(px.Position)
    if not isGatheringToolEquipped(kind) then
        ensureToolViaQ(kind, true)
    end

    task.wait(0.32)
    pressF()

    local nodeStartTime = os.clock()
    local landTime = nodeStartTime
    local lastSwingTime = nodeStartTime
    local initHp, initProg = getNodeHp(node), getNodeProg(node)
    local startedHitting = false
    local retriedOnce = false

    -- Catat player lain yang datang mendekat SELAMA kita mukul (tapi JANGAN pindah dulu sebelum selesai mukul!)
    local nearbyPlayerPosDuringHit = nil

    while runFn() do
        local curRoot, _, curHum = getRoot()
        if gone(node, px) or not curRoot then break end

        -- Anti-Kursi: hanya berdiri jika karakter benar-benar duduk
        if isSitting(curHum) then
            standUpFromChair(px)
            task.wait(0.18)
            pressF()
            landTime = os.clock()
            lastSwingTime = os.clock()
            startedHitting = false
            retriedOnce = false
        end

        -- Pantau apakah ada player lain di dekat batu/kita saat sedang mukul -> tandai untuk pindah MENJAUH setelah batu selesai pecah
        local nearP, nearPos = findAnyPlayerNear(px.Position, 16.0)
        if nearP and nearPos then
            nearbyPlayerPosDuringHit = nearPos
        end

        -- Pantau pukulan sampai batu benar-benar pecah
        local swinging = isSwingingNow(curHum, curRoot, node, px, initHp, initProg)
        local now = os.clock()

        if swinging then
            startedHitting = true
            lastSwingTime = now
        else
            if startedHitting then
                if not retriedOnce and (now - lastSwingTime >= 14.0) then
                    retriedOnce = true
                    pressF()
                end
            else
                if not retriedOnce and (now - landTime >= 6.5) then
                    retriedOnce = true
                    if not isGatheringToolEquipped(kind) then
                        ensureToolViaQ(kind, true)
                    end
                    pressF()
                end
            end
        end

        if now - nodeStartTime >= 75.0 then
            skipUntil[node] = os.clock() + 10
            break
        end

        task.wait(0.18)
    end

    local isBroken = gone(node, px)

    -- Setelah batu selesai pecah: ambil loot dulu jika aktif, lalu cek apakah ada player dekat untuk pindah menjauh
    if runFn() and isBroken then
        task.wait(0.45)
        if lootOn then sweepLoot() end
    end

    local finalNearP, finalNearPos = findAnyPlayerNear(px.Position, 18.0)
    local fleePos = finalNearPos or nearbyPlayerPosDuringHit
    if fleePos then
        avoidOrigin, avoidUntil = fleePos, os.clock() + 15
    end

    if runFn() and isBroken then
        return "DONE", (fleePos ~= nil)
    end
    return "SKIP", (fleePos ~= nil)
end

-- 1. AUTO ORE
makeBtn(10, 10, 45, 44, 14, "ORE", 11, function() return mode == "ORE" end, function()
    taskId = taskId + 1; if mode == "ORE" then mode = "NONE"; msg("Auto Ore", "Mati | Total: " .. oreCount); return end
    mode = "ORE"; local my = taskId; local preferFarthest = false
    if isGatheringToolEquipped("PICK") then
        msg("Auto Ore", "Pickaxe Aktif (" .. getRightHandItem() .. ")")
    else
        local okQ = ensureToolViaQ("PICK", true)
        msg("Auto Ore", okQ and ("Pickaxe Equip: " .. getRightHandItem()) or ("Tangan: " .. getRightHandItem()))
    end
    task.spawn(function()
        while alive and mode == "ORE" and taskId == my do
            local root = getRoot(); if not root then task.wait(1) else
                if not isGatheringToolEquipped("PICK") then ensureToolViaQ("PICK", false) end
                local f, best, bestP, bestD, bestPr = oreFolder(), nil, nil, nil, 0
                local refPos = (preferFarthest and avoidOrigin) or root.Position
                if f then
                    for _, sp in ipairs(f:GetChildren()) do
                        for _, ore in ipairs(sp:GetChildren()) do
                            if TARGETS[ore.Name] then
                                local px = ore:FindFirstChild("GatherProxy", true)
                                if px and px:IsA("BasePart") and not gone(ore, px) and not isTaken(ore, px) then
                                    local d = (px.Position - refPos).Magnitude
                                    local pr = PRIORITY[ore.Name] or 0
                                    if d <= 800 then
                                        if preferFarthest then
                                            if not best or pr > bestPr or (pr == bestPr and d > bestD) then
                                                best, bestP, bestD, bestPr = ore, px, d, pr
                                            end
                                        else
                                            if not best or pr > bestPr or (pr == bestPr and d < bestD) then
                                                best, bestP, bestD, bestPr = ore, px, d, pr
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
                if not best then
                    preferFarthest = false
                    task.wait(1.0)
                else
                    local res, shouldFlee = gatherNode(best, bestP, function() return alive and mode == "ORE" and taskId == my end, "PICK")
                    if res == "DONE" then
                        oreCount = oreCount + 1
                    end
                    preferFarthest = shouldFlee and true or false
                end
            end
        end
    end)
end)

-- 2. AUTO WOOD
makeBtn(60, 10, 45, 44, 14, "WOOD", 11, function() return mode == "WOOD" end, function()
    taskId = taskId + 1; if mode == "WOOD" then mode = "NONE"; msg("Auto Wood", "Mati | Total: " .. woodCount); return end
    mode = "WOOD"; local my = taskId; local preferFarthest = false
    if isGatheringToolEquipped("AXE") then
        msg("Auto Wood", "Axe Aktif (" .. getRightHandItem() .. ")")
    else
        local okQ = ensureToolViaQ("AXE", true)
        msg("Auto Wood", okQ and ("Axe Equip: " .. getRightHandItem()) or ("Tangan: " .. getRightHandItem()))
    end
    task.spawn(function()
        while alive and mode == "WOOD" and taskId == my do
            local root = getRoot(); if not root then task.wait(1) else
                if not isGatheringToolEquipped("AXE") then ensureToolViaQ("AXE", false) end
                local tf, best, bestP, bestD = treeFolder(), nil, nil, nil
                local refPos = (preferFarthest and avoidOrigin) or root.Position
                if tf then
                    for _, desc in ipairs(tf:GetDescendants()) do
                        if desc.Name == "GatherProxy" and desc:IsA("BasePart") then
                            local tree = desc.Parent
                            if tree and tree:IsA("BasePart") and tree.Parent and tree.Parent ~= tf and not tree.Parent.Name:find("^SP") then tree = tree.Parent end
                            if tree and not gone(tree, desc) and not isTaken(tree, desc) then
                                local d = (desc.Position - refPos).Magnitude
                                if d <= 800 then
                                    if preferFarthest then
                                        if not bestD or d > bestD then best, bestP, bestD = tree, desc, d end
                                    else
                                        if not bestD or d < bestD then best, bestP, bestD = tree, desc, d end
                                    end
                                end
                            end
                        end
                    end
                end
                if not best then
                    preferFarthest = false
                    task.wait(1.0)
                else
                    local res, shouldFlee = gatherNode(best, bestP, function() return alive and mode == "WOOD" and taskId == my end, "AXE")
                    if res == "DONE" then
                        woodCount = woodCount + 1
                    end
                    preferFarthest = shouldFlee and true or false
                end
            end
        end
    end)
end)

-- 3. AUTO LOOT
local lootId = 0
makeBtn(110, 10, 45, 44, 14, "LOOT", 11, function() return lootOn end, function()
    lootOn = not lootOn; lootId = lootId + 1; if not lootOn then msg("Auto Loot", "Mati"); return end
    local my = lootId; msg("Auto Loot", "Aktif")
    task.spawn(function() while alive and lootOn and lootId == my do sweepLoot(); task.wait(0.25) end end)
end)

-- 4. TP PLOT
makeBtn(160, 10, 46, 44, 14, "PLOT", 11, function() return mode == "PLOT" end, function()
    taskId = taskId + 1; if mode == "PLOT" then mode = "NONE"; return end
    local id = tonumber(plr:GetAttribute("FarmPlotId")); local plots = WS:FindFirstChild("Plots")
    local pm = plots and id and plots:FindFirstChild("Plot_" .. id)
    local ok, pos = pcall(function() return pm:GetPivot().Position end)
    if not (ok and pos) then mode = "NONE"; msg("TP Plot", "Plot tidak ketemu"); return end
    mode = "PLOT"; local my = taskId; msg("TP Plot", "Menuju Plot (Hop 40 stud)...")
    task.spawn(function()
        if hopTo(pos, nil, function() return alive and mode == "PLOT" and taskId == my end) then msg("TP Plot", "Sampai di Plot") end
        if taskId == my then mode = "NONE" end
    end)
end)
