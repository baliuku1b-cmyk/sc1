lua_code = '''-- GRINDING V4 (AUTO EQUIP [Q] + PRIORITAS AURORITE / SOLITE / LUMITE / STONE + AUTO SELL STONE)
local Players, RS, WS = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("Workspace")
local SGui, VU, UIS = game:GetService("StarterGui"), game:GetService("VirtualUser"), game:GetService("UserInputService")
local okVIM, VIM = pcall(function() return game:GetService("VirtualInputManager") end)

local plr = Players.LocalPlayer
local pgui = plr:WaitForChild("PlayerGui")
local genv = getgenv and getgenv() or _G
if genv.GatherStop then pcall(genv.GatherStop) end

local alive, conns = true, {}
local C = {Bg = Color3.fromHex("0F172A"), Cyan = Color3.fromHex("38BDF8"), Txt = Color3.fromHex("F8FAFC"), Off = Color3.fromHex("1E293B"), On = Color3.fromHex("132E2B"), Grn = Color3.fromHex("22C55E"), Red = Color3.fromHex("EF4444")}
local function st(o, c, t) local s = Instance.new("UIStroke", o); s.ApplyStrokeMode, s.Color, s.Thickness = Enum.ApplyStrokeMode.Border, c, t; return s end
local function cr(o, r) Instance.new("UICorner", o).CornerRadius = UDim.new(0, r) end
local function msg(t, s) pcall(function() SGui:SetCore("SendNotification", {Title = t, Text = s, Duration = 4}) end) end

if pgui:FindFirstChild("GatherPanel") then pgui.GatherPanel:Destroy() end
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder, gui.Parent = "GatherPanel", false, true, 1, pgui

-- PANEL UI (5 TOMBOL + PILIHAN AUR / SOL / LUM / STN + REALTIME LABEL)
local root = Instance.new("Frame", gui); root.Size, root.Position, root.BackgroundTransparency = UDim2.new(0, 196, 0, 34), UDim2.new(0, 185, 0, 120), 1
local hdr = Instance.new("TextButton", root); hdr.Size, hdr.BackgroundColor3, hdr.BackgroundTransparency, hdr.BorderSizePixel, hdr.Text, hdr.AutoButtonColor, hdr.ZIndex = UDim2.new(1, 0, 1, 0), C.Bg, 0.12, 0, "", false, 5; cr(hdr, 17); st(hdr, C.Cyan, 1.5)
local title = Instance.new("TextLabel", hdr); title.Size, title.Position, title.BackgroundTransparency, title.Text, title.TextColor3, title.Font, title.TextSize, title.ZIndex = UDim2.new(1, -36, 1, 0), UDim2.new(0, 12, 0, 0), 1, "Grinding V4 v", C.Txt, Enum.Font.GothamBlack, 12, 6
local xBtn = Instance.new("TextButton", hdr); xBtn.Size, xBtn.Position, xBtn.BackgroundColor3, xBtn.BorderSizePixel, xBtn.Text, xBtn.TextColor3, xBtn.Font, xBtn.TextSize, xBtn.ZIndex = UDim2.new(0, 20, 0, 20), UDim2.new(1, -26, 0.5, -10), C.Red, 0, "X", C.Txt, Enum.Font.GothamBold, 11, 7; cr(xBtn, 10)
local body = Instance.new("Frame", root); body.Position, body.Size, body.BackgroundColor3, body.BackgroundTransparency, body.BorderSizePixel, body.Visible = UDim2.new(0, 0, 0, 40), UDim2.new(1, 0, 0, 236), C.Bg, 0.15, 0, true; cr(body, 12); st(body, C.Cyan, 1.5)

local infoLbl = Instance.new("TextLabel", body)
infoLbl.Size, infoLbl.Position, infoLbl.BackgroundTransparency, infoLbl.Text, infoLbl.TextColor3, infoLbl.Font, infoLbl.TextSize = UDim2.new(1, -10, 0, 18), UDim2.new(0, 5, 0, 178), 1, "Aur:0 Sol:0 Lum:0 Stn:0 | P:0", C.Cyan, Enum.Font.GothamBold, 10

local treeOn, mineOn, lootOn, tpOn, sellOn, open, sellBusy = false, false, false, false, false, true, false
local treeId, mineId, lootId, tpId, sellId = 0, 0, 0, 0, 0

-- Pilihan & urutan prioritas batu: Aurorite (4) > Solite (3) > Lumite (2) > Stone (1)
local ORE_TARGETS = {
    Ore_Aurorite = true,
    Ore_Solite = true,
    Ore_Lumite = true,
    Ore_Stone = true
}
local ORE_PRIORITY = {
    Ore_Aurorite = 4,
    Ore_Solite = 3,
    Ore_Lumite = 2,
    Ore_Stone = 1
}

genv.GatherStop = function()
    alive, treeOn, mineOn, lootOn, tpOn, sellOn, sellBusy = false, false, false, false, false, false, false
    treeId += 1; mineId += 1; lootId += 1; tpId += 1; sellId += 1
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    if gui.Parent then gui:Destroy() end
end
xBtn.MouseButton1Click:Connect(function() genv.GatherStop(); msg("Grinding V4", "Script dihapus") end)

do
    local drag, moved, ds, sp
    table.insert(conns, hdr.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag, moved, ds, sp = true, false, i.Position, root.Position
            i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then if drag and not moved then open = not open; body.Visible = open; title.Text = open and "Grinding V4 v" or "Grinding V4 >" end; drag = false end end)
        end
    end))
    table.insert(conns, UIS.InputChanged:Connect(function(i)
        if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - ds; if d.Magnitude > 6 then moved = true end
            if moved then root.Position = UDim2.new(0, sp.X.Offset + d.X, 0, sp.Y.Offset + d.Y) end
        end
    end))
end

local function antiAfkClick() pcall(function() VU:CaptureController(); VU:ClickButton2(Vector2.new(0, 0)) end) end
table.insert(conns, plr.Idled:Connect(antiAfkClick))
task.spawn(function() while alive do task.wait(900); if alive then antiAfkClick() end end end)

local btns = {}
local function addBtn(idx, txt, getOn, fn)
    local col, row = (idx - 1) % 2, math.floor((idx - 1) / 2)
    local b = Instance.new("TextButton", body)
    b.Size, b.Position = UDim2.new(0, 48, 0, 48), UDim2.new(0, 34 + col * 80, 0, 10 + row * 56)
    b.BackgroundColor3, b.BorderSizePixel, b.Text, b.TextColor3, b.Font, b.TextSize, b.AutoButtonColor = C.Off, 0, txt, C.Txt, Enum.Font.GothamBlack, 20, false
    cr(b, 24); local s = st(b, C.Cyan, 1.5); b.MouseButton1Click:Connect(fn); table.insert(btns, {b = b, s = s, get = getOn})
end

local function addOreBtn(idx, label, oreKey)
    local b = Instance.new("TextButton", body)
    b.Size, b.Position = UDim2.new(0, 40, 0, 24), UDim2.new(0, 10 + (idx - 1) * 45, 0, 202)
    b.BackgroundColor3, b.BorderSizePixel, b.Text, b.TextColor3, b.Font, b.TextSize, b.AutoButtonColor = C.Off, 0, label, C.Txt, Enum.Font.GothamBlack, 10, false
    cr(b, 8)
    local s = st(b, C.Cyan, 1.4)
    b.MouseButton1Click:Connect(function()
        ORE_TARGETS[oreKey] = not ORE_TARGETS[oreKey]
    end)
    table.insert(btns, {b = b, s = s, get = function() return ORE_TARGETS[oreKey] end})
end

addOreBtn(1, "AUR", "Ore_Aurorite")
addOreBtn(2, "SOL", "Ore_Solite")
addOreBtn(3, "LUM", "Ore_Lumite")
addOreBtn(4, "STN", "Ore_Stone")

task.spawn(function() while alive do for _, v in ipairs(btns) do local on = v.get(); v.b.BackgroundColor3 = on and C.On or C.Off; v.s.Color = on and C.Grn or C.Cyan end; task.wait(0.2) end end)

local function getRoot() local ch = plr.Character; local h = ch and ch:FindFirstChildOfClass("Humanoid"); local r = ch and ch:FindFirstChild("HumanoidRootPart"); if h and r and h.Health > 0 then return r, ch end end
local function treeFolder() local m = WS:FindFirstChild("Maps"); local v = m and m:FindFirstChild("Vegetation"); return v and v:FindFirstChild("Trees") end
local function oreFolder() local m = WS:FindFirstChild("Maps"); local w = m and m:FindFirstChild("World"); return w and w:FindFirstChild("Spawn_Ore") end

-- AUTO USE PICKAXE / AXE VIA [Q]
local lastQPress = 0
local function pressKey(kc)
    if okVIM and VIM then
        pcall(function() VIM:SendKeyEvent(true, kc, false, game); task.wait(0.1); VIM:SendKeyEvent(false, kc, false, game) end)
    elseif keypress and keyrelease then
        local code = (kc == Enum.KeyCode.Q and 0x51) or (kc == Enum.KeyCode.F and 0x46)
        if code then pcall(function() keypress(code); task.wait(0.1); keyrelease(code) end) end
    end
end

local function getRightHandItem()
    local ch = plr.Character
    local v = plr:GetAttribute("EquippedRightHand")
        or plr:GetAttribute("Equip_RightHand")
        or (ch and (ch:GetAttribute("EquippedRightHand") or ch:GetAttribute("Equip_RightHand")))
    if type(v) == "string" and v ~= "" then return v end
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

local function isToolReady(kind)
    local s = getRightHandItem():lower()
    if s == "" then return false end
    if kind == "PICK" then
        if not (s:find("pick", 1, true) or s:find("mining", 1, true) or s:find("mattock", 1, true) or s:find("drill", 1, true)) then
            return false
        end
    elseif kind == "AXE" then
        if s:find("pick", 1, true) then return false end
        if not (s:find("axe", 1, true) or s:find("hatchet", 1, true) or s:find("chop", 1, true) or s:find("wood", 1, true) or s:find("lumber", 1, true) or s:find("saw", 1, true)) then
            return false
        end
    end
    return isRightHandUnsheathed()
end

local function ensureTool(kind, force)
    if isToolReady(kind) then return true end
    local now = os.clock()
    if not force and (now - lastQPress) < 1.2 then return false end
    lastQPress = now
    local maxTries = force and 3 or 1
    for _ = 1, maxTries do
        local prevRh, prevUn = getRightHandItem(), isRightHandUnsheathed()
        pressKey(Enum.KeyCode.Q)
        local t0 = os.clock()
        while (os.clock() - t0) < 0.9 do
            task.wait(0.05)
            if isToolReady(kind) then return true end
            if getRightHandItem() ~= prevRh or isRightHandUnsheathed() ~= prevUn then
                task.wait(0.08)
                break
            end
        end
        if isToolReady(kind) then return true end
    end
    return isToolReady(kind)
end

local function ground(x, y, z, ch, ignoreFolder)
    local p = RaycastParams.new(); p.FilterType = Enum.RaycastFilterType.Exclude
    local ex = {ch}; if ignoreFolder then table.insert(ex, ignoreFolder) end
    p.FilterDescendantsInstances = ex
    local hit = WS:Raycast(Vector3.new(x, y + 15, z), Vector3.new(0, -60, 0), p)
    if not hit or math.abs(hit.Position.Y - y) > 12 then return nil end
    return hit.Position + Vector3.new(0, 3, 0)
end

local function findLanding(pxPos, rootPos, ch, ignoreFolder, dist)
    local fl = Vector3.new(pxPos.X - rootPos.X, 0, pxPos.Z - rootPos.Z)
    local dir = fl.Magnitude > 0.1 and fl.Unit or Vector3.new(0, 0, 1)
    local dirs = {dir, Vector3.new(1,0,0), Vector3.new(-1,0,0), Vector3.new(0,0,1), Vector3.new(0,0,-1)}
    for _, d in ipairs(dirs) do
        local g = ground(pxPos.X - d.X * dist, pxPos.Y, pxPos.Z - d.Z * dist, ch, ignoreFolder)
        if g then return g end
    end
    return nil
end

local function hasOtherPlayerNear(pos, radius)
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= plr then
            local oroot = other.Character and other.Character:FindFirstChild("HumanoidRootPart")
            if oroot and (oroot.Position - pos).Magnitude <= radius then
                return true
            end
        end
    end
    return false
end

local function pickTarget(list)
    if #list == 0 then return nil end
    table.sort(list, function(a, b)
        local pa, pb = a.prio or 0, b.prio or 0
        if pa ~= pb then return pa > pb end
        return a.dist < b.dist
    end)
    local topPrio = list[1].prio or 0
    local topList = {}
    for i = 1, math.min(3, #list) do
        if (list[i].prio or 0) == topPrio then
            table.insert(topList, list[i])
        end
    end
    local slot = (plr.UserId % #topList) + 1
    return topList[slot]
end

local function triggerF(target)
    local pr = target:FindFirstChildWhichIsA("ProximityPrompt", true)
    if pr and fireproximityprompt then
        pcall(fireproximityprompt, pr)
    elseif okVIM and VIM then
        pcall(function() VIM:SendKeyEvent(true, Enum.KeyCode.F, false, game); task.wait(0.1); VIM:SendKeyEvent(false, Enum.KeyCode.F, false, game) end)
    end
end

local function oreGone(ore, px)
    if not ore or not ore.Parent or not px or not px.Parent then return true end
    local pr = ore:FindFirstChildWhichIsA("ProximityPrompt", true); if pr and not pr.Enabled then return true end
    if ore:IsA("BasePart") and ore ~= px and ore.Transparency >= 0.95 then return true end
    local any = false; for _, d in ipairs(ore:GetDescendants()) do if d:IsA("BasePart") and d ~= px and d.Name ~= "GatherProxy" then any = true; if d.Transparency < 0.95 then return false end end end
    return any
end

local SCAN_RADIUS = 1000
local PLAYER_NEAR_DIST = 5
local MAX_GATHER_TIME = 65

-- UPDATE REALTIME JUMLAH AURORITE, SOLITE, LUMITE, STONE & POHON
task.spawn(function()
    while alive do
        local aurC, solC, lumC, stnC, tCountNow = 0, 0, 0, 0, 0
        local of, tf = oreFolder(), treeFolder()
        if of then
            for _, sp in ipairs(of:GetChildren()) do
                for _, ore in ipairs(sp:GetChildren()) do
                    local px = ore:FindFirstChild("GatherProxy", true)
                    if px and px:IsA("BasePart") and not oreGone(ore, px) then
                        if ore.Name == "Ore_Aurorite" then aurC += 1
                        elseif ore.Name == "Ore_Solite" then solC += 1
                        elseif ore.Name == "Ore_Lumite" then lumC += 1
                        elseif ore.Name == "Ore_Stone" then stnC += 1 end
                    end
                end
            end
        end
        if tf then
            for _, t in ipairs(tf:GetChildren()) do
                if t:GetAttribute("TreeFelled") ~= true and t:FindFirstChild("GatherProxy", true) then tCountNow += 1 end
            end
        end
        infoLbl.Text = string.format("Aur:%d Sol:%d Lum:%d Stn:%d | P:%d", aurC, solC, lumC, stnC, tCountNow)
        task.wait(1)
    end
end)

-- 1. AUTO POHON
local tCount, tSkip = 0, {}
addBtn(1, "🌲", function() return treeOn end, function()
    treeOn = not treeOn; treeId += 1
    if treeOn and mineOn then mineOn = false; mineId += 1 end
    if not treeOn then msg("Auto Pohon", "Mati | Total: " .. tCount); return end
    ensureTool("AXE", true)
    local my = treeId; msg("Auto Pohon", "Aktif")
    task.spawn(function()
        while alive and treeOn and treeId == my do
            if sellBusy then
                task.wait(0.5)
            else
                local root, ch = getRoot()
                if not root then task.wait(1) else
                    if not isToolReady("AXE") then ensureTool("AXE", false) end
                    local f, list, now = treeFolder(), {}, os.clock()
                    if f then
                        for _, t in ipairs(f:GetChildren()) do
                            if t:GetAttribute("TreeFelled") ~= true and not (tSkip[t] and tSkip[t] > now) then
                                local px = t:FindFirstChild("GatherProxy", true)
                                if px and px:IsA("BasePart") and not hasOtherPlayerNear(px.Position, PLAYER_NEAR_DIST) then
                                    local d = (px.Position - root.Position).Magnitude
                                    if d <= SCAN_RADIUS then table.insert(list, {obj = t, px = px, dist = d, prio = 0}) end
                                end
                            end
                        end
                    end
                    local pick = pickTarget(list)
                    if not pick then task.wait(2) else
                        local best, bestP = pick.obj, pick.px
                        local land = findLanding(bestP.Position, root.Position, ch, f, 3)
                        if not land then
                            tSkip[best] = os.clock() + 15
                        else
                            root.CFrame = CFrame.new(land, Vector3.new(bestP.Position.X, land.Y, bestP.Position.Z))
                            root.AssemblyLinearVelocity = Vector3.zero
                            task.wait(0.3)
                            if not isToolReady("AXE") then ensureTool("AXE", true); task.wait(0.15) end
                            triggerF(best)
                            local t0, ok = os.clock(), false
                            while alive and treeOn and treeId == my and not sellBusy do
                                if not best.Parent or best:GetAttribute("TreeFelled") == true then ok = true break end
                                if os.clock() - t0 >= MAX_GATHER_TIME then break end
                                task.wait(0.25)
                            end
                            if alive and treeOn and treeId == my and ok and not sellBusy then tCount += 1; task.wait(1.0) end
                        end
                    end
                end
            end
        end
    end)
end)

-- 2. AUTO BATU (UTAMAKAN AURORITE / SOLITE / LUMITE / STONE + AUTO USE PICKAXE)
local rCount, rSkip = 0, {}
addBtn(2, "⛏️", function() return mineOn end, function()
    mineOn = not mineOn; mineId += 1
    if mineOn and treeOn then treeOn = false; treeId += 1 end
    if not mineOn then msg("Auto Batu", "Mati | Total: " .. rCount); return end
    ensureTool("PICK", true)
    local my = mineId; msg("Auto Batu", "Aktif")
    task.spawn(function()
        while alive and mineOn and mineId == my do
            if sellBusy then
                task.wait(0.5)
            else
                local root, ch = getRoot()
                if not root then task.wait(1) else
                    if not isToolReady("PICK") then ensureTool("PICK", false) end
                    local anyFilterOn = ORE_TARGETS.Ore_Aurorite or ORE_TARGETS.Ore_Solite or ORE_TARGETS.Ore_Lumite or ORE_TARGETS.Ore_Stone
                    local f, list, now = oreFolder(), {}, os.clock()
                    if f then
                        for _, sp in ipairs(f:GetChildren()) do
                            for _, ore in ipairs(sp:GetChildren()) do
                                local allowed = (not anyFilterOn) or (ORE_TARGETS[ore.Name] == true)
                                if allowed and not (rSkip[ore] and rSkip[ore] > now) then
                                    local px = ore:FindFirstChild("GatherProxy", true)
                                    if px and px:IsA("BasePart") and not oreGone(ore, px) and not hasOtherPlayerNear(px.Position, PLAYER_NEAR_DIST) then
                                        local d = (px.Position - root.Position).Magnitude
                                        if d <= SCAN_RADIUS then
                                            table.insert(list, {
                                                obj = ore,
                                                px = px,
                                                dist = d,
                                                prio = ORE_PRIORITY[ore.Name] or 0
                                            })
                                        end
                                    end
                                end
                            end
                        end
                    end
                    local pick = pickTarget(list)
                    if not pick then task.wait(2) else
                        local best, bestP = pick.obj, pick.px
                        local land = findLanding(bestP.Position, root.Position, ch, f, 4)
                        if not land then
                            rSkip[best] = os.clock() + 15
                        else
                            root.CFrame = CFrame.new(land, Vector3.new(bestP.Position.X, land.Y, bestP.Position.Z))
                            root.AssemblyLinearVelocity = Vector3.zero
                            task.wait(0.3)
                            if not isToolReady("PICK") then ensureTool("PICK", true); task.wait(0.15) end
                            triggerF(best)
                            local t0, ok = os.clock(), false
                            while alive and mineOn and mineId == my and not sellBusy do
                                if oreGone(best, bestP) then ok = true break end
                                if os.clock() - t0 >= MAX_GATHER_TIME then break end
                                task.wait(0.25)
                            end
                            if alive and mineOn and mineId == my and ok and not sellBusy then rCount += 1; task.wait(1.0) end
                        end
                    end
                end
            end
        end
    end)
end)

-- 3. AUTO LOOT
local function getPickupId(it)
    local pid = it:GetAttribute("PickupId"); if pid then return pid end
    for _, v in pairs(it:GetAttributes()) do if type(v) == "string" and v:find("^pickup_") then return v end end
    for _, c in ipairs(it:GetDescendants()) do if c:IsA("StringValue") and c.Value:find("^pickup_") then return c.Value end end
end
addBtn(3, "🎁", function() return lootOn end, function()
    lootOn = not lootOn; lootId += 1; if not lootOn then msg("Auto Loot", "Mati"); return end
    local my = lootId; msg("Auto Loot", "Aktif")
    local rem = RS:FindFirstChild("Remotes") and RS.Remotes:FindFirstChild("Inventory") and RS.Remotes.Inventory:FindFirstChild("RequestPickupItem")
    task.spawn(function()
        while alive and lootOn and lootId == my do
            if sellBusy then
                task.wait(0.5)
            else
                local wi, root = WS:FindFirstChild("WorldItems"), getRoot()
                if wi and root and rem then
                    for _, it in ipairs(wi:GetChildren()) do
                        if sellBusy or not (alive and lootOn and lootId == my) then break end
                        local p = it:IsA("BasePart") and it or (it:IsA("Model") and (it.PrimaryPart or it:FindFirstChildWhichIsA("BasePart")))
                        if p and (p.Position - root.Position).Magnitude <= 12 then
                            local pid = getPickupId(it)
                            if pid then pcall(function() rem:FireServer({pickupId = pid}) end); task.wait(0.1) end
                        end
                    end
                end
            end
            task.wait(0.25)
        end
    end)
end)

-- 4. TP PLOT
addBtn(4, "🏠", function() return tpOn end, function()
    if tpOn then tpOn = false; tpId += 1; return end
    local id = tonumber(plr:GetAttribute("FarmPlotId")); local plots = WS:FindFirstChild("Plots")
    local pm = plots and id and plots:FindFirstChild("Plot_" .. id)
    local ok, pos = pcall(function() return pm:GetPivot().Position end)
    if not (ok and pos) then msg("TP Plot", "Plot tidak ketemu"); return end
    local target = pos + Vector3.new(0, 5, 0); tpOn = true; tpId += 1; msg("TP Plot", "Menuju Plot...")
    local root = getRoot()
    if root then
        root.CFrame = CFrame.new(target)
        root.AssemblyLinearVelocity = Vector3.zero
        msg("TP Plot", "Sampai di Plot")
    end
    tpOn = false
end)

-- 5. AUTO SELL STONE (FULL 25/25 SLOT MATERIAL, HANYA JUAL Mat_Stone KE NPC TERDEKAT)
local NPC_DEFS = {
    {name = "Arlette", pos = Vector3.new(-159, 14, 65)},
    {name = "Breda", pos = Vector3.new(41, -6, 23)},
    {name = "Hogan", pos = Vector3.new(-106, 14, 92)},
    {name = "Leaf", pos = Vector3.new(-150, 22, 133)},
    {name = "Rendal", pos = Vector3.new(104, 31, -15)}
}
local function getMat()
    local d = RS:FindFirstChild("Remotes") and RS.Remotes:FindFirstChild("Data")
    local g = d and d:FindFirstChild("GetPlayerData")
    if not g then return nil end
    local ok, res = pcall(function() return g:InvokeServer() end)
    if not ok or type(res) ~= "table" then return nil end
    return res.inventory and res.inventory.Material or {}
end
local function sellStones()
    local root, ch = getRoot()
    if not root then return end
    local mat = getMat()
    if not mat then return end
    local cnt = 0
    for _ in pairs(mat) do cnt += 1 end
    if cnt < 25 then return end

    local stList = {}
    for slot, it in pairs(mat) do
        if type(it) == "table" and it.ItemId == "Mat_Stone" and (it.Quantity or 0) > 0 then
            table.insert(stList, {slot = tonumber(slot), qty = it.Quantity})
        end
    end
    if #stList == 0 then return end

    local folder = WS:FindFirstChild("NPCs")
    if not folder then return end
    local act = {}
    for _, def in ipairs(NPC_DEFS) do
        local n = folder:FindFirstChild(def.name)
        if n then
            local ok, p = pcall(function() return n:GetPivot().Position end)
            if ok and p and (p - def.pos).Magnitude <= 20 then
                table.insert(act, {name = def.name, pos = p, dist = (p - root.Position).Magnitude})
            end
        end
    end
    if #act == 0 then return end
    table.sort(act, function(a, b) return a.dist < b.dist end)
    local tg = act[1]
    local land = findLanding(tg.pos, root.Position, ch, nil, 4)
    if not land then return end

    sellBusy = true
    pcall(function()
        task.wait(0.4)
        root.CFrame = CFrame.new(land, Vector3.new(tg.pos.X, land.Y, tg.pos.Z))
        root.AssemblyLinearVelocity = Vector3.zero
        task.wait(0.4)
        local rem = RS:FindFirstChild("Remotes") and RS.Remotes:FindFirstChild("Shop") and RS.Remotes.Shop:FindFirstChild("RequestShopSell")
        if rem then
            for _, s in ipairs(stList) do
                if not (sellOn and alive) then break end
                rem:FireServer({npcId = tg.name, quantity = s.qty, category = "Material", slot = s.slot, itemId = "Mat_Stone"})
                task.wait(0.3)
            end
        end
    end)
    sellBusy = false
end

addBtn(5, "💰", function() return sellOn end, function()
    sellOn = not sellOn; sellId += 1
    if not sellOn then msg("Auto Sell", "Mati"); return end
    local my = sellId; local last = 0
    msg("Auto Sell", "Aktif (25/25 Mat_Stone)")
    task.spawn(function()
        while alive and sellOn and sellId == my do
            if not sellBusy and os.clock() - last >= 5 then
                last = os.clock()
                pcall(sellStones)
            end
            task.wait(3)
        end
    end)
end)
'''

with open("grinding_v4_3.lua", "w", encoding="utf-8", newline="\n") as f:
    f.write(lua_code)

print("Saved grinding_v4_3.lua:", len(lua_code.encode("utf-8")), "bytes")

