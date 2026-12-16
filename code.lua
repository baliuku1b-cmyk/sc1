-- ==========================================
-- AUTO 100 PLOT NUMPUK DI GH + AUTO TANAM SEED_CORN DARI STORAGE
-- Pola: 10x10 Tengah | Ke Samping (X) | Ke Depan (Z)
-- ==========================================

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local WS = game:GetService("Workspace")
local SGui = game:GetService("StarterGui")
local UIS = game:GetService("UserInputService")

local plr = Players.LocalPlayer
local pgui = plr:WaitForChild("PlayerGui")
local genv = getgenv and getgenv() or _G
if genv.GHCornStop then pcall(genv.GHCornStop) end

local Remotes = RS:WaitForChild("Remotes")
local Farming = Remotes:WaitForChild("Farming")
local ReqHoe = Farming:WaitForChild("RequestHoe")
local ReqPlant = Farming:WaitForChild("RequestPlant")
local ReqMove = Remotes:WaitForChild("Storage"):WaitForChild("RequestMove")
local GetData = Remotes:WaitForChild("Data"):WaitForChild("GetPlayerData")

-- KONFIGURASI 100 PLOT NUMPUK
local CFG = {
    SeedId = "Seed_Corn",
    SeedCategory = "Consumable",
    TargetPlots = 100,       -- target total plot di GH
    GridStep = 1.6,          -- jarak untuk pola 10x10 Tengah (stud)
    LineStep = 0.22,         -- jarak untuk pola Ke Samping / Ke Depan (stud)
    TileDelay = 0.45,        -- jeda antar petak (detik)
    StorageNames = {"Chest", "Trunk", "Storage"},
    MaxStorageDist = 15,
}

local MODES = {
    {id = "GRID10", label = "🔄 Pola: 10x10 Tengah"},
    {id = "LINE_X", label = "🔄 Pola: Ke Samping (X)"},
    {id = "LINE_Z", label = "🔄 Pola: Ke Depan (Z)"},
}
local modeIdx = 1

local alive, conns = true, {}
local plotOn, plantOn, recOn, open = false, false, false, true
local plotRunId, plantRunId = 0, 0
local hoeMode, plantMode = nil, nil
local learnedHoeArgs, learnedPlantArgs = nil, nil

local C = {
    Bg = Color3.fromHex("0F172A"),
    Cyan = Color3.fromHex("38BDF8"),
    Txt = Color3.fromHex("F8FAFC"),
    Off = Color3.fromHex("1E293B"),
    On = Color3.fromHex("132E2B"),
    Grn = Color3.fromHex("22C55E"),
    Red = Color3.fromHex("EF4444"),
}

local function notify(t, s)
    pcall(function() SGui:SetCore("SendNotification", {Title = t, Text = s, Duration = 5}) end)
    print("[GH 100] " .. t .. ": " .. s)
end

local function st(o, c, th)
    local s = Instance.new("UIStroke", o)
    s.ApplyStrokeMode, s.Color, s.Thickness = Enum.ApplyStrokeMode.Border, c, th
    return s
end
local function cr(o, r) Instance.new("UICorner", o).CornerRadius = UDim.new(0, r) end

-- ---------- UI PANEL SOLID ----------
if pgui:FindFirstChild("GHCornPanel") then pgui.GHCornPanel:Destroy() end
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder, gui.Parent = "GHCornPanel", false, true, 10, pgui

local root = Instance.new("Frame", gui)
root.Size, root.Position, root.BackgroundTransparency = UDim2.new(0, 215, 0, 34), UDim2.new(0, 20, 0, 140), 1

local hdr = Instance.new("TextButton", root)
hdr.Size, hdr.BackgroundColor3, hdr.BackgroundTransparency, hdr.BorderSizePixel, hdr.Text, hdr.AutoButtonColor, hdr.ZIndex =
    UDim2.new(1, 0, 1, 0), C.Bg, 0.05, 0, "", false, 5
cr(hdr, 14); st(hdr, C.Cyan, 1.8)

local title = Instance.new("TextLabel", hdr)
title.Size, title.Position, title.BackgroundTransparency, title.Text, title.TextColor3, title.Font, title.TextSize, title.TextXAlignment, title.ZIndex =
    UDim2.new(1, -36, 1, 0), UDim2.new(0, 12, 0, 0), 1, "GH 100 Plot v", C.Txt, Enum.Font.GothamBlack, 12, Enum.TextXAlignment.Left, 6

local xBtn = Instance.new("TextButton", hdr)
xBtn.Size, xBtn.Position, xBtn.BackgroundColor3, xBtn.BorderSizePixel, xBtn.Text, xBtn.TextColor3, xBtn.Font, xBtn.TextSize, xBtn.ZIndex =
    UDim2.new(0, 20, 0, 20), UDim2.new(1, -26, 0.5, -10), C.Red, 0, "X", C.Txt, Enum.Font.GothamBold, 11, 7
cr(xBtn, 10)

local body = Instance.new("Frame", root)
body.Position, body.Size, body.BackgroundColor3, body.BackgroundTransparency, body.BorderSizePixel, body.Visible =
    UDim2.new(0, 0, 0, 40), UDim2.new(1, 0, 0, 224), C.Bg, 0.05, 0, true
cr(body, 12); st(body, C.Cyan, 1.8)

local statusLbl = Instance.new("TextLabel", body)
statusLbl.Size, statusLbl.Position, statusLbl.BackgroundTransparency, statusLbl.Text, statusLbl.TextColor3, statusLbl.Font, statusLbl.TextSize =
    UDim2.new(1, -12, 0, 20), UDim2.new(0, 6, 0, 198), 1, "Plot:? | Soil:0/100 | Seed:0", C.Cyan, Enum.Font.GothamBold, 10

-- DRAG HEADER
do
    local drag, moved, ds, sp
    table.insert(conns, hdr.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag, moved, ds, sp = true, false, i.Position, root.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then
                    if drag and not moved then
                        open = not open
                        body.Visible = open
                        title.Text = open and "GH 100 Plot v" or "GH 100 Plot >"
                    end
                    drag = false
                end
            end)
        end
    end))
    table.insert(conns, UIS.InputChanged:Connect(function(i)
        if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - ds
            if d.Magnitude > 6 then moved = true end
            if moved then root.Position = UDim2.new(0, sp.X.Offset + d.X, 0, sp.Y.Offset + d.Y) end
        end
    end))
end

local btns = {}
local function addBtn(row, label, getOn, fn)
    local b = Instance.new("TextButton", body)
    b.Size, b.Position = UDim2.new(1, -16, 0, 32), UDim2.new(0, 8, 0, 8 + (row - 1) * 37)
    b.BackgroundColor3, b.BorderSizePixel, b.Text, b.TextColor3, b.Font, b.TextSize, b.AutoButtonColor =
        C.Off, 0, label, C.Txt, Enum.Font.GothamBold, 12, false
    cr(b, 8)
    local s = st(b, C.Cyan, 1.5)
    b.MouseButton1Click:Connect(fn)
    table.insert(btns, {b = b, s = s, get = getOn})
    return b
end

genv.GHCornStop = function()
    alive, plotOn, plantOn, recOn = false, false, false, false
    plotRunId += 1; plantRunId += 1
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    if gui.Parent then gui:Destroy() end
end
xBtn.MouseButton1Click:Connect(function() genv.GHCornStop(); notify("GH 100", "Panel ditutup") end)

-- ---------- FUNGSI BANTU ----------
local function getRoot()
    local ch = plr.Character
    local h = ch and ch:FindFirstChildOfClass("Humanoid")
    local r = ch and ch:FindFirstChild("HumanoidRootPart")
    if h and r and h.Health > 0 then return r, ch end
end

local function getPlotId()
    return tonumber(plr:GetAttribute("FarmPlotId"))
end

local function getMyPlot()
    local id = getPlotId()
    local plots = WS:FindFirstChild("Plots")
    return plots and id and plots:FindFirstChild("Plot_" .. id), id
end

local function getSoilFolder()
    local id = getPlotId()
    return id and WS:FindFirstChild("FarmSoils_Plot" .. id) or nil
end

local function getSoilCount()
    local sf = getSoilFolder()
    return sf and #sf:GetChildren() or 0
end

local function getNearestGH()
    local myPlot = getMyPlot()
    local placed = myPlot and myPlot:FindFirstChild("PlacedItems")
    local root = getRoot()
    if not placed or not root then return nil end
    local best, bestDist
    for _, it in ipairs(placed:GetChildren()) do
        if it.Name:lower():find("greenhouse", 1, true) then
            local ok, pv = pcall(function() return it:GetPivot().Position end)
            if ok then
                local d = (pv - root.Position).Magnitude
                if not bestDist or d < bestDist then
                    best, bestDist = it, d
                end
            end
        end
    end
    return best
end

local function terrainY(x, refY, z)
    local p = RaycastParams.new()
    p.FilterType = Enum.RaycastFilterType.Include
    p.FilterDescendantsInstances = {WS.Terrain}
    local hit = WS:Raycast(Vector3.new(x, refY + 12, z), Vector3.new(0, -35, 0), p)
    if hit then return hit.Position.Y end
    return refY - 2.8
end

local function getBagSeeds()
    local ok, res = pcall(function() return GetData:InvokeServer() end)
    if not ok or type(res) ~= "table" then return nil, 0 end
    local inv = res.inventory and res.inventory[CFG.SeedCategory]
    if type(inv) ~= "table" then return nil, 0 end
    local firstSlot, total = nil, 0
    for slot, it in pairs(inv) do
        if type(it) == "table" and it.ItemId == CFG.SeedId and (it.Quantity or 0) > 0 then
            local idx = tonumber(slot)
            if idx then
                total += it.Quantity
                if not firstSlot or idx < firstSlot then firstSlot = idx end
            end
        end
    end
    return firstSlot, total
end

local function findNearestStorage()
    local myPlot = getMyPlot()
    local placed = myPlot and myPlot:FindFirstChild("PlacedItems")
    local root = getRoot()
    if not placed or not root then return nil end
    local best, bestDist, bestName
    for _, d in ipairs(placed:GetChildren()) do
        local match = false
        for _, k in ipairs(CFG.StorageNames) do
            if d.Name:find(k) then match = true break end
        end
        if match and d:GetAttribute("SlotId") then
            local ok, pos = pcall(function() return d:GetPivot().Position end)
            if ok then
                local dist = (pos - root.Position).Magnitude
                if dist <= CFG.MaxStorageDist and (not bestDist or dist < bestDist) then
                    best, bestDist, bestName = tostring(d:GetAttribute("SlotId")), dist, d.Name
                end
            end
        end
    end
    return best, bestName, bestDist
end

local function pullSeedFromStorage()
    local chestId = findNearestStorage()
    if not chestId then
        notify("Storage", "Dekati storage (<=15 stud) & buka tab Consumable")
        return false
    end
    local ui = pgui:FindFirstChild("ThePortalUI")
    local mp = ui and ui:FindFirstChild("InventoryPanel") and ui.InventoryPanel:FindFirstChild("MainPanel")
    local stoPanel = mp and mp:FindFirstChild("StoragePanel")
    local stoCont = stoPanel and stoPanel:FindFirstChild("StorageContainer")
    local consCont = stoCont and (stoCont:FindFirstChild("Consumable_Container") or stoCont:FindFirstChild("Material_Container"))

    local slotIndices = {}
    if consCont then
        for _, s in ipairs(consCont:GetChildren()) do
            if s:IsA("GuiObject") and s.Visible and s.Name:find("Slot_") and not s.Name:find("Template") then
                local idx = tonumber(s.Name:match("(%d+)$")) or s.LayoutOrder
                local cnt = s:FindFirstChild("StackCount", true)
                local txt = (cnt and cnt:IsA("TextLabel")) and cnt.Text or ""
                local n = tonumber(txt:match("(%d+)")) or 0
                if idx and n > 0 then table.insert(slotIndices, idx) end
            end
        end
    end
    if #slotIndices == 0 then
        for i = 1, 25 do table.insert(slotIndices, i) end
    end

    local _, before = getBagSeeds()
    for _, idx in ipairs(slotIndices) do
        if not alive then return false end
        pcall(function()
            ReqMove:FireServer({
                sourceSlot = idx,
                fromStorage = true,
                category = CFG.SeedCategory,
                slotId = chestId,
                itemId = CFG.SeedId,
            })
        end)
        task.wait(0.35)
        local _, after = getBagSeeds()
        if after > before then
            notify("Storage", "Ambil Seed_Corn sukses (" .. after .. " di tas)")
            return true
        end
    end
    return false
end

-- ---------- REKAM FORMAT 1X (TANPA __namecall) ----------
local function deepCopy(v)
    if type(v) ~= "table" then return v end
    local t = {}
    for k, val in pairs(v) do t[k] = deepCopy(val) end
    return t
end

local function patchHoeArgs(tpl, pos, rotY)
    local args = deepCopy(tpl)
    for i, a in ipairs(args) do
        if typeof(a) == "Vector3" then
            args[i] = pos
        elseif typeof(a) == "CFrame" then
            args[i] = CFrame.new(pos) * CFrame.Angles(0, rotY, 0)
        elseif type(a) == "table" then
            for k, v in pairs(a) do
                local kl = tostring(k):lower()
                if typeof(v) == "Vector3" then a[k] = pos
                elseif typeof(v) == "CFrame" then a[k] = CFrame.new(pos) * CFrame.Angles(0, rotY, 0)
                elseif kl == "x" or kl == "posx" then a[k] = pos.X
                elseif kl == "y" or kl == "posy" then a[k] = pos.Y
                elseif kl == "z" or kl == "posz" then a[k] = pos.Z
                elseif kl:find("rot") then a[k] = rotY end
            end
        end
    end
    return args
end

local function patchPlantArgs(tpl, soilId, seedSlot)
    local args = deepCopy(tpl)
    for i, a in ipairs(args) do
        if type(a) == "string" and a:find("^soil_") then
            args[i] = soilId
        elseif type(a) == "table" then
            for k, v in pairs(a) do
                local kl = tostring(k):lower()
                if kl:find("soil") then a[k] = soilId
                elseif kl:find("seed") or kl:find("item") then a[k] = CFG.SeedId
                elseif kl:find("slot") and type(v) == "number" then a[k] = seedSlot end
            end
        end
    end
    return args
end

local hookInstalled = false
local function startRecord()
    if recOn then recOn = false; notify("Rekam", "Dimatikan"); return end
    if not hookfunction then
        notify("Rekam", "Executor tidak mendukung hookfunction")
        return
    end
    recOn = true
    notify("Rekam Aktif", "Cangkul 1 petak + tanam 1 Seed_Corn manual sekarang!")
    if not hookInstalled then
        hookInstalled = true
        local oldFire
        oldFire = hookfunction(ReqHoe.FireServer, function(self, ...)
            if recOn then
                if self == ReqHoe then
                    learnedHoeArgs = deepCopy({...})
                    hoeMode = "LEARNED"
                    notify("Terekam!", "Format Cangkul tersimpan!")
                elseif self == ReqPlant then
                    learnedPlantArgs = deepCopy({...})
                    plantMode = "LEARNED"
                    notify("Terekam!", "Format Tanam tersimpan!")
                end
            end
            return oldFire(self, ...)
        end)
    end
end

-- ---------- EKSEKUSI HOE (DETEKSI JUMLAH SOIL BERTAMBAH) ----------
local function waitSoilIncrease(beforeCount, timeout)
    local t0 = os.clock()
    while os.clock() - t0 < (timeout or 0.8) do
        if getSoilCount() > beforeCount then return true end
        task.wait(0.08)
    end
    return getSoilCount() > beforeCount
end

local function fireHoeAt(pos, rotY)
    local before = getSoilCount()
    if hoeMode == "LEARNED" and learnedHoeArgs then
        local a = patchHoeArgs(learnedHoeArgs, pos, rotY)
        pcall(function() ReqHoe:FireServer(table.unpack(a)) end)
        return waitSoilIncrease(before, 0.8)
    end

    local candidates = {
        {name = "tbl_pos", fn = function() ReqHoe:FireServer({position = pos, rotationY = rotY}) end},
        {name = "tbl_pos2", fn = function() ReqHoe:FireServer({pos = pos, rotationY = rotY}) end},
        {name = "tbl_xyz", fn = function() ReqHoe:FireServer({x = pos.X, y = pos.Y, z = pos.Z, rotationY = rotY}) end},
        {name = "vec3", fn = function() ReqHoe:FireServer(pos, rotY) end},
    }

    if hoeMode then
        for _, c in ipairs(candidates) do
            if c.name == hoeMode then
                pcall(c.fn)
                return waitSoilIncrease(before, 0.8)
            end
        end
    end

    for _, c in ipairs(candidates) do
        pcall(c.fn)
        if waitSoilIncrease(before, 0.7) then
            hoeMode = c.name
            return true
        end
    end
    return false
end

local function isPlanted(soil)
    local sid = soil:GetAttribute("SeedId")
    return type(sid) == "string" and sid ~= ""
end

local function firePlantOn(soil, seedSlot)
    local soilId = tostring(soil:GetAttribute("SoilId") or soil.Name)
    if plantMode == "LEARNED" and learnedPlantArgs then
        local a = patchPlantArgs(learnedPlantArgs, soilId, seedSlot)
        pcall(function() ReqPlant:FireServer(table.unpack(a)) end)
        task.wait(0.4)
        return isPlanted(soil)
    end

    local candidates = {
        {name = "tbl_seed_slot", fn = function() ReqPlant:FireServer({soilId = soilId, seedId = CFG.SeedId, slot = seedSlot}) end},
        {name = "tbl_item_slot", fn = function() ReqPlant:FireServer({soilId = soilId, itemId = CFG.SeedId, slot = seedSlot}) end},
        {name = "tbl_seed", fn = function() ReqPlant:FireServer({soilId = soilId, seedId = CFG.SeedId}) end},
        {name = "raw_args", fn = function() ReqPlant:FireServer(soilId, CFG.SeedId) end},
    }

    if plantMode then
        for _, c in ipairs(candidates) do
            if c.name == plantMode then
                pcall(c.fn)
                task.wait(0.4)
                return isPlanted(soil)
            end
        end
    end

    for _, c in ipairs(candidates) do
        pcall(c.fn)
        task.wait(0.4)
        if isPlanted(soil) then
            plantMode = c.name
            return true
        end
    end
    return false
end

-- ---------- GENERATE 100 TITIK DI TENGAH GH ----------
local function buildTargetPoints(baseCF, refY, modeId)
    local pts = {}
    if modeId == "GRID10" then
        for r = 1, 10 do
            for c = 1, 10 do
                local lx = (c - 5.5) * CFG.GridStep
                local lz = (r - 5.5) * CFG.GridStep
                local wp = (baseCF * CFrame.new(lx, 0, lz)).Position
                table.insert(pts, Vector3.new(wp.X, terrainY(wp.X, refY, wp.Z), wp.Z))
            end
        end
    elseif modeId == "LINE_X" then
        local half = (CFG.TargetPlots + 1) / 2
        for i = 1, CFG.TargetPlots do
            local lx = (i - half) * CFG.LineStep
            local wp = (baseCF * CFrame.new(lx, 0, 0)).Position
            table.insert(pts, Vector3.new(wp.X, terrainY(wp.X, refY, wp.Z), wp.Z))
        end
    else -- LINE_Z
        local half = (CFG.TargetPlots + 1) / 2
        for i = 1, CFG.TargetPlots do
            local lz = (i - half) * CFG.LineStep
            local wp = (baseCF * CFrame.new(0, 0, lz)).Position
            table.insert(pts, Vector3.new(wp.X, terrainY(wp.X, refY, wp.Z), wp.Z))
        end
    end
    return pts
end

-- ---------- 1. PILIH POLA ----------
local modeBtn
modeBtn = addBtn(1, MODES[modeIdx].label, function() return false end, function()
    modeIdx = (modeIdx % #MODES) + 1
    modeBtn.Text = MODES[modeIdx].label
end)

-- ---------- 2. AUTO 100 PLOT NUMPUK ----------
addBtn(2, "🟫 Auto 100 Plot GH", function() return plotOn end, function()
    plotOn = not plotOn; plotRunId += 1
    if not plotOn then notify("Auto Plot", "Dihentikan"); return end
    local my = plotRunId
    task.spawn(function()
        local gh = getNearestGH()
        local root = getRoot()
        if not gh or not root then
            notify("Auto Plot", "Deco_Greenhouse tidak ketemu")
            plotOn = false; return
        end
        local boxCF = gh:GetBoundingBox()
        local _, rotY = boxCF:ToEulerAnglesYXZ()
        local baseCF = CFrame.new(boxCF.Position) * CFrame.Angles(0, rotY, 0)
        local curMode = MODES[modeIdx]
        local pts = buildTargetPoints(baseCF, root.Position.Y, curMode.id)

        local created, fails = 0, 0
        notify("Auto 100 Plot", "Mulai (" .. curMode.id .. ")...")

        for _, targetPos in ipairs(pts) do
            if not (alive and plotOn and plotRunId == my) then return end
            if getSoilCount() >= CFG.TargetPlots then
                notify("Auto 100 Plot", "Sudah mencapai " .. CFG.TargetPlots .. " plot!")
                break
            end

            local rt = getRoot()
            if not rt then break end
            rt.CFrame = CFrame.new(targetPos + Vector3.new(0, 3.2, 2.0), targetPos + Vector3.new(0, 2, 0))
            rt.AssemblyLinearVelocity = Vector3.zero
            task.wait(0.15)

            if fireHoeAt(targetPos, rotY) then
                created += 1
                fails = 0
            else
                fails += 1
                if fails >= 3 then
                    notify("Auto 100 Plot", "Gagal 3x! Klik '🎯 Rekam 1x' lalu cangkul 1 petak manual (atau server menolak jarak terlalu rapat).")
                    plotOn = false; return
                end
            end
            task.wait(CFG.TileDelay)
        end
        plotOn = false
        notify("Auto 100 Plot", "Selesai! Baru dibuat: " .. created .. " | Total: " .. getSoilCount())
    end)
end)

-- ---------- 3. AUTO TANAM SEED_CORN (+ AMBIL STORAGE) ----------
addBtn(3, "🌱 Auto Tanam Corn", function() return plantOn end, function()
    plantOn = not plantOn; plantRunId += 1
    if not plantOn then notify("Auto Tanam", "Dihentikan"); return end
    local my = plantRunId
    task.spawn(function()
        local gh = getNearestGH()
        local sf = getSoilFolder()
        if not gh or not sf then
            notify("Auto Tanam", "GH atau FarmSoils tidak ketemu")
            plantOn = false; return
        end
        local boxCF, boxSz = gh:GetBoundingBox()
        local planted, fails = 0, 0
        notify("Auto Tanam", "Mulai tanam Seed_Corn di GH...")

        for _, soil in ipairs(sf:GetChildren()) do
            if not (alive and plantOn and plantRunId == my) then return end
            if not isPlanted(soil) then
                local okP, pos = pcall(function() return soil:GetPivot().Position end)
                if okP then
                    local rel = boxCF:PointToObjectSpace(pos)
                    if math.abs(rel.X) <= (boxSz.X * 0.52) and math.abs(rel.Z) <= (boxSz.Z * 0.52) then
                        local slot, qty = getBagSeeds()
                        if not slot or qty <= 0 then
                            notify("Auto Tanam", "Bibit tas habis, ambil dari storage...")
                            if not pullSeedFromStorage() then
                                notify("Auto Tanam", "Seed_Corn habis di tas & storage")
                                plantOn = false; return
                            end
                            slot, qty = getBagSeeds()
                            if not slot or qty <= 0 then plantOn = false; return end
                        end

                        local rt = getRoot()
                        if not rt then break end
                        rt.CFrame = CFrame.new(pos + Vector3.new(0, 3.2, 1.5), pos + Vector3.new(0, 1.5, 0))
                        rt.AssemblyLinearVelocity = Vector3.zero
                        task.wait(0.15)

                        if firePlantOn(soil, slot) then
                            planted += 1
                            fails = 0
                        else
                            fails += 1
                            if fails >= 3 then
                                notify("Auto Tanam", "Gagal 3x! Klik '🎯 Rekam 1x' lalu tanam 1 bibit manual.")
                                plantOn = false; return
                            end
                        end
                        task.wait(CFG.TileDelay)
                    end
                end
            end
        end
        plantOn = false
        notify("Auto Tanam", "Selesai! Tertanam: " .. planted .. " jagung")
    end)
end)

-- ---------- 4. AMBIL BIBIT DARI STORAGE ----------
addBtn(4, "📦 Ambil Seed Storage", function() return false end, function()
    task.spawn(pullSeedFromStorage)
end)

-- ---------- 5. REKAM FORMAT 1X ----------
addBtn(5, "🎯 Rekam 1x (Jika Gagal)", function() return recOn end, startRecord)

-- UPDATE STATUS UI
task.spawn(function()
    while alive do
        for _, v in ipairs(btns) do
            local on = v.get()
            v.b.BackgroundColor3 = on and C.On or C.Off
            v.s.Color = on and C.Grn or C.Cyan
        end
        local _, seedN = getBagSeeds()
        statusLbl.Text = string.format("Plot:%s | Soil:%d/%d | Seed:%d", tostring(getPlotId() or "?"), getSoilCount(), CFG.TargetPlots, seedN)
        task.wait(1.2)
    end
end)

notify("GH 100 Plot", "Aktif! Pilih pola lalu jalankan Auto 100 Plot / Auto Tanam.")
