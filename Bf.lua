-- KAY BLOX | base para Blox Fruits usando KayUI
local URL = "https://raw.githubusercontent.com/Kaka9191/KayUi/refs/heads/main/kayUI.lua"
local okU, KayUI = pcall(function() return loadstring(game:HttpGet(URL))() end)
if not okU or not KayUI then return warn("[KAY BLOX] Falha ao carregar KayUI:", KayUI) end

local function S(n) return game:GetService(n) end
local Players, WS, RS, UIS, VU = S"Players", S"Workspace", S"RunService", S"UserInputService", S"VirtualUser"
local LP = Players.LocalPlayer

local function Log(m) print("[KAY BLOX]", m) end
local function char() return LP.Character end
local function root() local c = char() return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = char() return c and c:FindFirstChildOfClass("Humanoid") end

local W = KayUI:CreateWindow{Name = "KAY BLOX", Theme = "Blue", Width = 540, Height = 430}

-- ===== estado =====
local State = {
    speed = 16, jump = 50,
    walk = false, infJump = false, noclip = false,
    autoClick = false, autoFruit = false, esp = false,
    -- [HITBOX] novos campos
    hitboxOn = false,         -- hitbox aumentado
    hitboxRange = 65,         -- raio do hitbox
    hitboxHeight = 10,        -- altura sobre o mob
    hitboxMultiHit = 3,       -- quantas vezes envia o hit
    hitboxInterval = 0.03,    -- intervalo entre ataques
}

-- ===== [HITBOX] helper de detecção de UI =====
local function IsMouseOverUI()
    local mouse = UIS:GetMouseLocation()
    local main = W.Main
    if main and main.Visible then
        local pos = main.AbsolutePosition
        local size = main.AbsoluteSize
        if mouse.X >= pos.X and mouse.X <= pos.X + size.X
        and mouse.Y >= pos.Y and mouse.Y <= pos.Y + size.Y then
            return true
        end
    end
    return false
end

-- ===== [HITBOX] remotes de ataque =====
local Net = S"ReplicatedStorage":FindFirstChild("Modules")
local NetFolder = Net and Net:FindFirstChild("Net")
local RegisterAttack = NetFolder and (NetFolder:FindFirstChild("RE/RegisterAttack") or NetFolder:FindFirstChild("RegisterAttack"))
local RegisterHit = NetFolder and (NetFolder:FindFirstChild("RE/RegisterHit") or NetFolder:FindFirstChild("RegisterHit"))

-- ===== aba PLAYER =====
local Pl = W:CreateTab("PLAYER")
Pl:AddSection("MOVIMENTO")
Pl:AddToggle{Name = "Aplicar velocidade/pulo", Default = false, Callback = function(v) State.walk = v end}
Pl:AddSlider{Name = "Velocidade", Min = 16, Max = 200, Default = 16, Callback = function(v) State.speed = v end}
Pl:AddSlider{Name = "Força do pulo", Min = 50, Max = 250, Default = 50, Callback = function(v) State.jump = v end}
Pl:AddToggle{Name = "Pulo infinito", Default = false, Callback = function(v) State.infJump = v end}
Pl:AddToggle{Name = "Noclip", Default = false, Callback = function(v) State.noclip = v end}

Pl:AddSection("UTILIDADES")
Pl:AddButton{Name = "Anti-AFK (ativar)", Callback = function()
    LP.Idled:Connect(function()
        VU:CaptureController()
        VU:ClickButton2(Vector2.new())
    end)
    Log("Anti-AFK ativo.")
end}

-- ===== aba COMBATE =====
local Cb = W:CreateTab("COMBATE")
Cb:AddSection("AUTO CLICK")
Cb:AddLabel("Clica sozinho com a arma equipada.")
local clickDelay = 0.15
Cb:AddSlider{Name = "Delay do clique (x100 ms)", Min = 5, Max = 100, Default = 15, Callback = function(v) clickDelay = v / 100 end}
Cb:AddToggle{Name = "Auto click", Default = false, Callback = function(v) State.autoClick = v end}

-- ===== aba FRUTAS =====
local Fr = W:CreateTab("FRUTAS")
Fr:AddSection("FRUTAS NO MAPA")
local fruitL = Fr:AddLabel("Frutas no mapa: ...")

local function fruits()
    local list = {}
    for _, o in ipairs(WS:GetChildren()) do
        if o:IsA("Tool") and o.Name:find("Fruit") and o:FindFirstChild("Handle") then
            list[#list + 1] = o
        end
    end
    return list
end

local function nearestFruit()
    local r, best, bd = root(), nil, math.huge
    if not r then return end
    for _, f in ipairs(fruits()) do
        local d = (f.Handle.Position - r.Position).Magnitude
        if d < bd then best, bd = f, d end
    end
    return best
end

Fr:AddButton{Name = "Teleportar até a fruta mais próxima", Callback = function()
    local f, r = nearestFruit(), root()
    if f and r then r.CFrame = f.Handle.CFrame + Vector3.new(0, 3, 0) else Log("Nenhuma fruta no mapa.") end
end}
Fr:AddToggle{Name = "Auto coletar frutas", Default = false, Callback = function(v) State.autoFruit = v end}

task.spawn(function()
    while task.wait(1) do
        local list = fruits()
        local names = {}
        for _, f in ipairs(list) do names[#names + 1] = f.Name end
        fruitL.Text = "Frutas no mapa: " .. #list .. (#list > 0 and " | " .. table.concat(names, ", ") or "")
    end
end)

-- ===== aba TELEPORTE =====
local Tp = W:CreateTab("TELEPORTE")
Tp:AddSection("ILHAS")
local ISLANDS = {
    -- {"Exemplo", Vector3.new(0, 100, 0)},
}
if #ISLANDS == 0 then
    Tp:AddLabel("Lista vazia: edite a tabela ISLANDS no script.")
end
for _, isl in ipairs(ISLANDS) do
    Tp:AddButton{Name = isl[1], Callback = function()
        local r = root()
        if r then r.CFrame = CFrame.new(isl[2]) end
    end}
end

-- ===== aba VISUAL =====
local Vi = W:CreateTab("VISUAL")
Vi:AddSection("ESP")
local hls = {}
local function clearESP()
    for _, h in pairs(hls) do pcall(function() h:Destroy() end) end
    hls = {}
end
Vi:AddToggle{Name = "ESP de jogadores", Default = false, Callback = function(v)
    State.esp = v
    if not v then clearESP() end
end}

task.spawn(function()
    while task.wait(1) do
        if State.esp then
            for _, p in ipairs(Players:GetPlayers()) do
                local c = p.Character
                if p ~= LP and c and not hls[p] then
                    local ok, h = pcall(function()
                        local h = Instance.new("Highlight")
                        h.FillColor = Color3.fromRGB(255, 80, 80)
                        h.FillTransparency = 0.6
                        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                        h.Adornee = c
                        h.Parent = c
                        return h
                    end)
                    if ok then hls[p] = h end
                elseif hls[p] and (not c or hls[p].Adornee ~= c) then
                    pcall(function() hls[p]:Destroy() end)
                    hls[p] = nil
                end
            end
        end
    end
end)

-- ===== aba FARM =====
local CFG = {
    MobName   = "",
    Weapon    = "Melee",
    Height    = 8,
    QuestName = "",
    QuestIdx  = 1,
    CommFPath = {"Remotes", "CommF_"},
}
State.farm = false

local Fm = W:CreateTab("FARM")
Fm:AddSection("AUTO FARM")
local farmL = Fm:AddLabel("Alvo: nenhum")
Fm:AddToggle{Name = "Auto farm", Default = false, Callback = function(v) State.farm = v end}
Fm:AddSlider{Name = "Altura sobre o mob", Min = 3, Max = 25, Default = 8, Callback = function(v) CFG.Height = v end}

-- ===== [HITBOX] SEÇÃO DE HITBOX AUMENTADO =====
Fm:AddSection("HITBOX AUMENTADO")

Fm:AddToggle{
    Name = "Hitbox aumentado (RegisterHit em área)",
    Default = false,
    Callback = function(v)
        State.hitboxOn = v
        Log("Hitbox aumentado: " .. (v and "ON" or "OFF"))
    end
}

Fm:AddSlider{
    Name = "Raio do hitbox (studs)",
    Min = 20, Max = 200, Default = 65,
    Callback = function(v) State.hitboxRange = v end
}

Fm:AddSlider{
    Name = "Altura sobre o mob (hitbox)",
    Min = 3, Max = 40, Default = 10,
    Callback = function(v) State.hitboxHeight = v end
}

Fm:AddSlider{
    Name = "Multi-hit (envios por frame)",
    Min = 1, Max = 8, Default = 3,
    Callback = function(v) State.hitboxMultiHit = v end
}

Fm:AddLabel("Hitbox funciona mesmo com o personagem alto: envia todas as partes do mob.")

-- ===== [HITBOX] função principal de hitbox =====
local function HitNearby(mobName, originPos, maxRange)
    if not RegisterAttack or not RegisterHit then return false end
    local Enemies = WS:FindFirstChild("Enemies")
    if not Enemies then return false end

    local hits, primary, closest = {}, nil, math.huge
    local prefix = mobName and (mobName .. " [") or nil

    for _, enemy in ipairs(Enemies:GetChildren()) do
        if enemy:IsA("Model") then
            local eh = enemy:FindFirstChildOfClass("Humanoid")
            local er = enemy:FindFirstChild("HumanoidRootPart")
            if eh and er and eh.Health > 0 then
                local dist = (er.Position - originPos).Magnitude
                local nameMatch = mobName == nil
                    or enemy.Name == mobName
                    or (prefix and enemy.Name:sub(1, #prefix) == prefix)
                    or enemy.Name:find(mobName, 1, true) ~= nil

                local inRange = dist <= maxRange
                local primaryRange = dist <= math.min(maxRange, 45)

                if (nameMatch and inRange) or primaryRange then
                    if dist < closest then
                        closest = dist
                        primary = enemy:FindFirstChild("Head") or er
                    end
                    -- [HITBOX] pega TODAS as partes do mob (não só 1-2)
                    for _, part in ipairs(enemy:GetDescendants()) do
                        if part:IsA("BasePart") then
                            hits[#hits + 1] = {enemy, part}
                        end
                    end
                end
            end
        end
    end

    if primary and #hits > 0 then
        -- [HITBOX] envia N vezes para garantir registro
        for _ = 1, State.hitboxMultiHit do
            pcall(function()
                RegisterAttack:FireServer(0.0001)
                RegisterHit:FireServer(primary, hits)
            end)
        end
        return true
    end
    return false
end

-- ===== [HITBOX] click seguro (não clica na UI) =====
local function SafeClick()
    if IsMouseOverUI() then return end
    pcall(function()
        local cam = WS.CurrentCamera
        if not cam then return end
        local vp = cam.ViewportSize
        local cx, cy = math.floor(vp.X * 0.5), math.floor(vp.Y * 0.5)
        VU:CaptureController()
        VU:Button1Down(Vector2.new(cx, cy), cam.CFrame)
        task.wait(0.02)
        VU:Button1Up(Vector2.new(cx, cy), cam.CFrame)
    end)
end

-- ===== [HITBOX] loop de hitbox =====
task.spawn(function()
    while task.wait(State.hitboxInterval) do
        if not State.hitboxOn then continue end
        local r = root()
        if not r then continue end
        -- Se o auto farm estiver on, o hitbox usa o alvo atual; senão, ataca quem estiver perto
        local targetName = State.farm and CFG.MobName or nil
        if targetName == "" then targetName = nil end
        HitNearby(targetName, r.Position, State.hitboxRange)
    end
end)

-- ===== [HITBOX] altura efetiva no ataque =====
local function EffectiveHeight(mobPos, playerPos)
    -- Permite altura configurada; só limita se o mob estiver MUITO longe verticalmente
    if math.abs(playerPos.Y - mobPos.Y) > State.hitboxRange * 0.9 then
        return math.min(State.hitboxHeight, 12)
    end
    return State.hitboxHeight
end

-- ===== armas =====
local weapons = {"Melee", "Sword", "Blox Fruit", "Gun"}
local wi = 1
local weaponL = Fm:AddLabel("Arma: " .. CFG.Weapon)
Fm:AddButton{Name = "Trocar tipo de arma", Callback = function()
    wi = wi % #weapons + 1
    CFG.Weapon = weapons[wi]
    weaponL.Text = "Arma: " .. CFG.Weapon
end}

Fm:AddSection("ALVO")
local mobL = Fm:AddLabel("Mob alvo: qualquer")
local function enemies()
    local f = WS:FindFirstChild("Enemies")
    return f and f:GetChildren() or {}
end
local function nearestMob(anyName)
    local r = root()
    if not r then return end
    local best, bd
    for _, m in ipairs(enemies()) do
        local h = m:FindFirstChildOfClass("Humanoid")
        local mr = m:FindFirstChild("HumanoidRootPart")
        if h and mr and h.Health > 0 and (anyName or CFG.MobName == "" or m.Name:find(CFG.MobName, 1, true)) then
            local d = (mr.Position - r.Position).Magnitude
            if not bd or d < bd then best, bd = m, d end
        end
    end
    return best
end
Fm:AddButton{Name = "Usar mob mais próximo como alvo", Callback = function()
    local m = nearestMob(true)
    if m then
        CFG.MobName = m.Name:gsub("%s*%[Lv%.?%s*%d+%]", "")
        mobL.Text = "Mob alvo: " .. CFG.MobName
        Log("Alvo: " .. CFG.MobName)
    else Log("Nenhum mob em workspace.Enemies.") end
end}
Fm:AddButton{Name = "Alvo: qualquer mob", Callback = function()
    CFG.MobName = ""
    mobL.Text = "Mob alvo: qualquer"
end}

Fm:AddSection("QUEST")
Fm:AddLabel("Edite CFG.QuestName/QuestIdx no script.")
local function CommF()
    local o = S"ReplicatedStorage"
    for _, n in ipairs(CFG.CommFPath) do o = o and o:FindFirstChild(n) end
    return o
end
local lastQuest = 0
local function ensureQuest()
    if CFG.QuestName == "" or os.clock() - lastQuest < 30 then return end
    lastQuest = os.clock()
    local rm = CommF()
    if rm then
        pcall(function() rm:InvokeServer("StartQuest", CFG.QuestName, CFG.QuestIdx) end)
    end
end

local function equip()
    local c, h = char(), hum()
    if not c or not h then return end
    local cur = c:FindFirstChildOfClass("Tool")
    if cur and cur.ToolTip == CFG.Weapon then return end
    for _, t in ipairs(LP.Backpack:GetChildren()) do
        if t:IsA("Tool") and t.ToolTip == CFG.Weapon then h:EquipTool(t) return end
    end
end

-- ===== [HITBOX] attack modificado =====
local function attack(mob)
    local r = root()
    if not r or not mob then return end
    local mr = mob:FindFirstChild("HumanoidRootPart")
    if not mr then return end

    -- Se hitbox on, usa posicionamento elevado + RegisterHit em área
    if State.hitboxOn then
        local ch = EffectiveHeight(mr.Position, r.Position)
        r.CFrame = CFrame.new(mr.Position + Vector3.new(0, ch, 0), mr.Position)
        r.AssemblyLinearVelocity = Vector3.zero
        HitNearby(mob.Name, r.Position, State.hitboxRange)
        SafeClick()
        return
    end

    -- Fallback: clique normal
    pcall(function()
        VU:CaptureController()
        VU:Button1Down(Vector2.new(0, 0), WS.CurrentCamera.CFrame)
        task.wait(0.03)
        VU:Button1Up(Vector2.new(0, 0), WS.CurrentCamera.CFrame)
    end)
end

task.spawn(function()
    while task.wait(0.1) do
        if State.farm then
            local ok, err = pcall(function()
                ensureQuest()
                local r, m = root(), nearestMob()
                if not r or not m then farmL.Text = "Alvo: nenhum (esperando spawn)" return end
                local mr = m:FindFirstChild("HumanoidRootPart")
                farmL.Text = "Alvo: " .. m.Name
                equip()
                if State.hitboxOn then
                    local ch = EffectiveHeight(mr.Position, r.Position)
                    r.CFrame = CFrame.new(mr.Position + Vector3.new(0, ch, 0), mr.Position)
                    r.AssemblyLinearVelocity = Vector3.zero
                else
                    r.CFrame = CFrame.new(mr.Position + Vector3.new(0, CFG.Height, 0), mr.Position)
                    r.AssemblyLinearVelocity = Vector3.zero
                end
                attack(m)
            end)
            if not ok then Log("Farm erro: " .. tostring(err)) end
        end
    end
end)

-- ===== AUTO FARM LEVEL =====
local TS = S"TweenService"
local SEA = ({
    [2753915549] = "sea1", [85211729168715] = "sea1",
    [4442272183] = "sea2", [79091703265657] = "sea2",
    [7449423635] = "sea3", [100117331123089] = "sea3",
})[game.PlaceId]
local INF = math.huge
local Q = {
 sea1 = {
  {1,9,"Bandit","BanditQuest1",1,1045.96,27.00,1560.82},
  {10,14,"Monkey","JungleQuest",1,-1448.51,67.85,11.46},
  {15,29,"Gorilla","JungleQuest",2,-1129.88,40.46,-525.42},
  {30,39,"Pirate","BuggyQuest1",1,-1103.51,13.75,3896.09},
  {40,59,"Brute","BuggyQuest1",2,-1140.08,14.80,4322.92},
  {60,74,"Desert Bandit","DesertQuest",1,924.79,6.44,4481.58},
  {75,89,"Desert Officer","DesertQuest",2,1608.28,8.61,4371.00},
  {90,99,"Snow Bandit","SnowQuest",1,1354.34,87.27,-1393.94},
  {100,119,"Snowman","SnowQuest",2,1201.64,144.57,-1550.06},
  {120,149,"Chief Petty Officer","MarineQuest2",1,-4881.23,22.65,4273.75},
  {150,174,"Sky Bandit","SkyQuest",1,-4953.20,295.74,-2899.22},
  {175,189,"Dark Master","SkyQuest",2,-5259.84,391.39,-2229.03},
  {190,209,"Prisoner","PrisonerQuest",1,5098.97,-0.32,474.23},
  {210,249,"Dangerous Prisoner","PrisonerQuest",2,5654.56,15.63,866.29},
  {250,274,"Toga Warrior","ColosseumQuest",1,-1820.21,51.68,-2740.66},
  {275,299,"Gladiator","ColosseumQuest",2,-1292.83,56.38,-3339.03},
  {300,324,"Military Soldier","MagmaQuest",1,-5411.16,11.08,8454.29},
  {325,374,"Military Spy","MagmaQuest",2,-5802.86,86.26,8828.85},
  {375,399,"Fishman Warrior","FishmanQuest",1,60878.30,18.48,1543.75},
  {400,449,"Fishman Commando","FishmanQuest",2,61922.63,18.48,1493.93},
  {450,474,"God's Guard","SkyExp1Quest",1,-4710.04,845.27,-1927.30},
  {475,524,"Shanda","SkyExp1Quest",2,-7678.48,5566.40,-497.21},
  {525,549,"Royal Squad","SkyExp2Quest",1,-7624.25,5658.13,-1467.35},
  {550,624,"Royal Soldier","SkyExp2Quest",2,-7836.75,5645.66,-1790.62},
  {625,649,"Galley Pirate","FountainQuest",1,5551.02,78.90,3930.41},
  {650,INF,"Galley Captain","FountainQuest",2,5441.95,42.50,4950.09},
 },
 sea2 = {
  {700,724,"Raider","Area1Quest",1,-728.32,52.77,2345.77},
  {725,774,"Mercenary","Area1Quest",2,-1004.32,80.15,1424.61},
  {775,799,"Swan Pirate","Area2Quest",1,1068.66,137.61,1322.10},
  {800,874,"Factory Staff","Area2Quest",2,73.07,81.86,-27.47},
  {875,899,"Marine Lieutenant","MarineQuest3",1,-2821.37,75.89,-3070.08},
  {900,949,"Marine Captain","MarineQuest3",2,-1861.23,80.17,-3254.69},
  {950,974,"Zombie","ZombieQuest",1,-5657.77,78.96,-928.68},
  {975,999,"Vampire","ZombieQuest",2,-6037.66,32.18,-1340.65},
  {1000,1049,"Snow Trooper","SnowMountainQuest",1,549.14,427.38,-5563.69},
  {1050,1099,"Winter Warrior","SnowMountainQuest",2,1142.74,475.63,-5199.41},
  {1100,1124,"Lab Subordinate","IceSideQuest",1,-5707.47,15.95,-4513.39},
  {1125,1174,"Horned Warrior","IceSideQuest",2,-6341.36,15.95,-5723.16},
  {1175,1199,"Magma Ninja","FireSideQuest",1,-5449.67,76.65,-5808.20},
  {1200,1249,"Lava Pirate","FireSideQuest",2,-5213.33,49.73,-4701.45},
  {1250,1274,"Ship Deckhand","ShipQuest1",1,1206.06,149.57,33092.49},
  {1275,1299,"Ship Engineer","ShipQuest1",2,1036.78,64.28,33074.14},
  {1300,1324,"Ship Steward","ShipQuest2",1,1006.88,149.01,33366.95},
  {1325,1349,"Ship Officer","ShipQuest2",2,1182.53,204.90,33445.61},
  {1350,1374,"Arctic Warrior","FrostQuest",1,5966.24,62.97,-6179.38},
  {1375,1424,"Snow Lurker","FrostQuest",2,5407.07,69.19,-6880.88},
  {1425,1449,"Sea Soldier","ForgottenQuest",1,-2898.78,27.01,-9776.41},
  {1450,INF,"Water Fighter","ForgottenQuest",2,-3309.07,325.17,-10422.44},
 },
 sea3 = {
  {1500,1524,"Pirate Millionaire","PiratePortQuest",1,-246.00,47.31,5584.10},
  {1525,1574,"Pistol Billionaire","PiratePortQuest",2,-187.33,86.24,6013.51},
  {1575,1599,"Dragon Crew Warrior","DragonCrewQuest",1,7014.84,196.36,-1024.29},
  {1600,1624,"Dragon Crew Archer","DragonCrewQuest",2,6792.60,535.42,454.47},
  {1625,1649,"Hydra Enforcer","VenomCrewQuest",1,4704.02,1043.86,679.61},
  {1650,1699,"Venomous Assailant","VenomCrewQuest",2,4731.27,1090.17,1078.17},
  {1700,1724,"Marine Commodore","MarineTreeIsland",1,2286.00,73.13,-7159.80},
  {1725,1774,"Marine Rear Admiral","MarineTreeIsland",2,3656.77,160.52,-7001.59},
  {1775,1824,"Fishman Raider","DeepForestIsland3",1,-10407.52,331.76,-8368.51},
  {1825,1849,"Forest Pirate","DeepForestIsland",1,-13274.47,332.37,-7769.58},
  {1850,1899,"Mythological Pirate","DeepForestIsland",2,-13680.60,501.08,-6991.18},
  {1900,1924,"Jungle Pirate","DeepForestIsland2",1,-12256.16,331.73,-10485.83},
  {1925,1974,"Musketeer Pirate","DeepForestIsland2",2,-13457.90,391.54,-9859.17},
  {1975,1999,"Reborn Skeleton","HauntedQuest1",1,-8763.72,165.72,6159.86},
  {2000,2024,"Living Zombie","HauntedQuest1",2,-10144.13,138.62,5838.08},
  {2025,2049,"Demonic Soul","HauntedQuest2",1,-9505.87,172.10,6158.99},
  {2050,2074,"Posessed Mummy","HauntedQuest2",2,-9582.02,6.25,6205.47},
  {2075,2099,"Peanut Scout","NutsIslandQuest",1,-2143.24,47.72,-10029.99},
  {2100,2124,"Peanut President","NutsIslandQuest",2,-1859.35,38.10,-10422.42},
  {2125,2149,"Ice Cream Chef","IceCreamIslandQuest",1,-872.24,65.81,-10919.95},
  {2150,2199,"Ice Cream Commander","IceCreamIslandQuest",2,-558.06,112.04,-11290.77},
  {2200,2224,"Cookie Crafter","CakeQuest1",1,-2374.13,37.79,-12125.30},
  {2225,2249,"Cake Guard","CakeQuest1",2,-1598.30,43.77,-12244.58},
  {2250,2274,"Baking Staff","CakeQuest2",1,-1887.80,77.61,-12998.35},
  {2275,2299,"Head Baker","CakeQuest2",2,-2216.18,82.88,-12869.29},
  {2300,2324,"Cocoa Warrior","ChocQuest1",1,-21.55,80.57,-12352.38},
  {2325,2349,"Chocolate Bar Battler","ChocQuest1",2,582.59,77.18,-12463.16},
  {2350,2374,"Sweet Thief","ChocQuest2",1,165.18,76.05,-12600.83},
  {2375,2399,"Candy Rebel","ChocQuest2",2,134.86,77.24,-12876.54},
  {2400,2449,"Candy Pirate","CandyQuest1",1,-1310.50,26.01,-14562.40},
  {2450,2474,"Isle Outlaw","TikiQuest1",1,-16303.14,188.16,-268.92},
  {2475,2524,"Island Boy","TikiQuest1",2,-16303.14,188.16,-268.92},
  {2525,2549,"Isle Champion","TikiQuest2",2,-16748.46,94.38,1129.71},
  {2550,2599,"Serpent Hunter","TikiQuest3",1,-16959.27,110.61,1669.60},
  {2600,2624,"Reef Bandit","SubmergedQuest1",1,11106,-2058,9154},
  {2625,2649,"Coral Pirate","SubmergedQuest1",2,10655,-2018,9254},
  {2650,2674,"Sea Chanter","SubmergedQuest2",1,10699,-1988,9995},
  {2675,2699,"Ocean Prophet","SubmergedQuest2",2,11110,-1950,10128},
  {2700,INF,"Grand Devotee","SubmergedQuest3",2,9577,-1928,9936},
 },
}

local ENT = {}
local fishE = Vector3.new(61163.85, 11.68, 1819.78)
ENT["Fishman Warrior"], ENT["Fishman Commando"] = fishE, fishE
ENT["God's Guard"] = Vector3.new(-4607.82, 872.54, -1667.56)
ENT["Shanda"] = Vector3.new(-7894.62, 5547.14, -380.29)
local shipE = Vector3.new(923.21, 126.98, 32852.83)
for _, n in ipairs{"Ship Deckhand", "Ship Engineer", "Ship Steward", "Ship Officer"} do ENT[n] = shipE end
ENT["Arctic Warrior"] = Vector3.new(-6508.56, 5000.03, -132.84)

State.farmLvl = false
local lvlSpeed, lvlHeight, bringDist, bringOn, hakiOn = 100, 25, 250, true, true
local lvlTarget

Fm:AddSection("AUTO FARM LEVEL")
local lvlL = Fm:AddLabel(SEA and "Nível: ..." or "Mar não reconhecido (PlaceId)")
Fm:AddToggle{Name = "Auto farm LEVEL (quest automática)", Default = false, Callback = function(v)
    State.farmLvl = v and SEA ~= nil
    if not v then lvlTarget = nil end
end}
Fm:AddSlider{Name = "Velocidade de viagem", Min = 50, Max = 250, Default = 100, Callback = function(v) lvlSpeed = v end}
Fm:AddSlider{Name = "Altura sobre o mob (level)", Min = 5, Max = 40, Default = 25, Callback = function(v) lvlHeight = v end}
Fm:AddToggle{Name = "Bring mob (juntar mobs)", Default = true, Callback = function(v) bringOn = v end}
Fm:AddSlider{Name = "Distância do bring", Min = 50, Max = 350, Default = 250, Callback = function(v) bringDist = v end}
Fm:AddToggle{Name = "Auto Buso Haki", Default = true, Callback = function(v) hakiOn = v end}

local function myLevel()
    local d = LP:FindFirstChild("Data")
    local v = d and d:FindFirstChild("Level")
    return v and v.Value or 1
end
local function curQuest()
    local lv = myLevel()
    for _, q in ipairs(Q[SEA] or {}) do
        if lv >= q[1] and lv <= q[2] then return q end
    end
end
local function questShown()
    local pg = LP:FindFirstChildOfClass("PlayerGui")
    local m = pg and pg:FindFirstChild("Main")
    local f = m and m:FindFirstChild("Quest")
    return (f and f:IsA("GuiObject") and f.Visible) or false
end

local lastQ, lastHaki = 0, 0
local function ensureQuestLvl(q)
    if questShown() or os.clock() - lastQ < 5 then return end
    lastQ = os.clock()
    local rm = CommF()
    if rm then pcall(function() rm:InvokeServer("StartQuest", q[4], q[5]) end) end
end
local function autoHaki()
    local c = char()
    if hakiOn and c and not c:FindFirstChild("HasBuso") and os.clock() - lastHaki > 3 then
        lastHaki = os.clock()
        local rm = CommF()
        if rm then pcall(function() rm:InvokeServer("Buso") end) end
    end
end

local function findMobLvl(name)
    local r = root()
    if not r then return end
    local best, bd, prefix = nil, math.huge, name .. " ["
    for _, m in ipairs(enemies()) do
        if m.Name == name or m.Name:sub(1, #prefix) == prefix then
            local h = m:FindFirstChildOfClass("Humanoid")
            local p = m:FindFirstChild("HumanoidRootPart")
            if h and p and h.Health > 0 then
                local d = (p.Position - r.Position).Magnitude
                if d < bd then best, bd = m, d end
            end
        end
    end
    return best
end

local function stepTo(goal)
    local r = root()
    if not r then return false end
    local d = goal - r.Position
    local dist = d.Magnitude
    if dist <= 6 then return true end
    if dist <= 60 then
        r.CFrame = CFrame.new(goal)
        return true
    end
    local len = math.min(dist, 60)
    local t = len / lvlSpeed
    local tw = TS:Create(r, TweenInfo.new(t, Enum.EasingStyle.Linear), {CFrame = CFrame.new(r.Position + d.Unit * len)})
    tw:Play()
    task.wait(t + 0.03)
    tw:Cancel()
    return false
end

task.spawn(function()
    while task.wait(0.1) do
        if State.farmLvl then
            local ok, err = pcall(function()
                local q, r = curQuest(), root()
                if not q or not r then lvlTarget = nil return end
                autoHaki()
                equip()
                ensureQuestLvl(q)
                local mob = findMobLvl(q[3])
                lvlTarget = mob
                local mr = mob and mob:FindFirstChild("HumanoidRootPart")
                local goal = mr and (mr.Position + Vector3.new(0, lvlHeight, 0)) or Vector3.new(q[6], q[7] + lvlHeight, q[8])
                lvlL.Text = ("Lv %d | %s | %s%s"):format(myLevel(), q[4], q[3], mob and "" or " (indo...)")
                local ent = ENT[q[3]]
                if ent and (goal - r.Position).Magnitude > 10000 then
                    local rm = CommF()
                    if rm then pcall(function() rm:InvokeServer("requestEntrance", ent) end) end
                    task.wait(1)
                    return
                end
                if stepTo(goal) and mr then
                    r.CFrame = CFrame.new(r.Position, mr.Position)
                    r.AssemblyLinearVelocity = Vector3.zero
                end
            end)
            if not ok then Log("Farm level erro: " .. tostring(err)) end
        end
    end
end)

task.spawn(function()
    while task.wait(0.12) do
        if State.farmLvl and lvlTarget and lvlTarget.Parent then attack(lvlTarget) end
    end
end)

task.spawn(function()
    while task.wait(0.1) do
        if State.farmLvl and bringOn and lvlTarget and lvlTarget.Parent then
            pcall(function()
                local tr = lvlTarget:FindFirstChild("HumanoidRootPart")
                if not tr then return end
                if sethiddenproperty then pcall(sethiddenproperty, LP, "SimulationRadius", math.huge) end
                for _, m in ipairs(enemies()) do
                    if m ~= lvlTarget and m.Name == lvlTarget.Name then
                        local p = m:FindFirstChild("HumanoidRootPart")
                        local h = m:FindFirstChildOfClass("Humanoid")
                        if p and h and h.Health > 0 and (p.Position - tr.Position).Magnitude <= bringDist then
                            p.CFrame = tr.CFrame
                            p.CanCollide = false
                        end
                    end
                end
            end)
        end
    end
end)

-- ===== aba TRAVEL =====
local RepS, CoreGui = S"ReplicatedStorage", S"CoreGui"

local function getCommF()
    local r = RepS:FindFirstChild("Remotes")
    return r and r:FindFirstChild("CommF_")
end
local function getSpawns()
    local wo = WS:FindFirstChild("_WorldOrigin")
    return wo and wo:FindFirstChild("PlayerSpawns")
end
local function teamName()
    return LP.Team and LP.Team.Name or "Pirates"
end
local function spawnList()
    local names = {"Random"}
    local ps = getSpawns()
    local folder = ps and (ps:FindFirstChild(teamName()) or ps:FindFirstChild("Pirates"))
    if folder then
        for _, s in ipairs(folder:GetChildren()) do names[#names + 1] = s.Name end
    end
    return names
end

local function showOverlay()
    local old = CoreGui:FindFirstChild("FastTravelOverlay")
    if old then old:Destroy() end
    local gui = Instance.new("ScreenGui")
    gui.Name = "FastTravelOverlay"
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = (gethui and gethui()) or CoreGui
    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(1, 0, 1, 0)
    bg.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    bg.BackgroundTransparency = 0.4
    bg.BorderSizePixel = 0
    bg.Parent = gui
    local tl = Instance.new("TextLabel")
    tl.Size = UDim2.new(0, 400, 0, 120)
    tl.AnchorPoint = Vector2.new(0.5, 0.5)
    tl.Position = UDim2.new(0.5, 0, 0.5, 0)
    tl.BackgroundTransparency = 1
    tl.Font = Enum.Font.GothamBold
    tl.TextSize = 26
    tl.TextColor3 = Color3.new(1, 1, 1)
    tl.Text = "Fast Traveling...\n3.5s"
    tl.Parent = bg
    return gui, tl
end

local traveling = false
local function fastTravel(target)
    if traveling then return Log("Já está viajando.") end
    local CommF_ = getCommF()
    local c = char()
    local h = c and c:FindFirstChildOfClass("Humanoid")
    local head = c and c:FindFirstChild("Head")
    if not (CommF_ and h and head) then return Log("CommF_ ou personagem indisponível.") end
    if h.Health <= 0 then return end
    traveling = true

    local overlay, tl = showOverlay()
    local active = true
    task.spawn(function()
        local left = 3.5
        while active and left > 0 do
            tl.Text = string.format("Fast Traveling...\n%.1fs", left)
            task.wait(0.1)
            left -= 0.1
        end
        if active then tl.Text = "Respawning..." end
    end)

    local ok, err = pcall(function()
        CommF_:InvokeServer("SetLastSpawnPoint", target)
        task.wait((LP:GetNetworkPing() * 2) + (1 / 60))
        head:Destroy()
        task.wait()
        c:Destroy()
        LP.CharacterAdded:Wait()
    end)

    active = false
    if overlay then overlay:Destroy() end
    traveling = false
    Log(ok and ("Fast travel: " .. tostring(target)) or ("Fast travel falhou: " .. tostring(err)))
end

local Tr = W:CreateTab("TRAVEL")
Tr:AddSection("SPAWN")
local spawns, si = spawnList(), 1
local spawnL = Tr:AddLabel("Spawn: " .. spawns[si])
local function showSpawn() spawnL.Text = "Spawn: " .. spawns[si] .. " (" .. si .. "/" .. #spawns .. ")" end
showSpawn()

Tr:AddButton{Name = "◀ Spawn anterior", Callback = function()
    si = si - 1
    if si < 1 then si = #spawns end
    showSpawn()
end}
Tr:AddButton{Name = "Próximo spawn ▶", Callback = function()
    si = si % #spawns + 1
    showSpawn()
end}
Tr:AddButton{Name = "Atualizar lista de spawns", Callback = function()
    spawns, si = spawnList(), 1
    showSpawn()
    Log("Spawns: " .. (#spawns - 1))
end}

Tr:AddSection("VIAJAR")
Tr:AddButton{Name = "Fast travel para o spawn selecionado", Callback = function()
    local target = spawns[si]
    if target == "Random" then
        if #spawns < 2 then return Log("Nenhum spawn encontrado.") end
        target = spawns[math.random(2, #spawns)]
    end
    task.spawn(fastTravel, target)
end}
Tr:AddButton{Name = "Forçar respawn (SetTeam2)", Callback = function()
    local CommF_ = getCommF()
    if CommF_ then
        task.spawn(function() pcall(function() CommF_:InvokeServer("SetTeam2", teamName()) end) end)
    end
end}

local function comm(...)
    local a = {...}
    task.spawn(function()
        local rm = CommF()
        if rm then
            local ok, res = pcall(function() return rm:InvokeServer(unpack(a)) end)
            if not ok then Log("CommF_ falhou: " .. tostring(res)) end
        end
    end)
end

-- ===== aba STATS =====
local St = W:CreateTab("STATS")
St:AddSection("AUTO STATS")
local ptsL = St:AddLabel("Pontos: ...")
local statOn = {Melee = false, Defense = false, Sword = false, Gun = false, ["Demon Fruit"] = false}
local ptsPer = 1
St:AddSlider{Name = "Pontos por vez", Min = 1, Max = 100, Default = 1, Callback = function(v) ptsPer = v end}
for _, s in ipairs{"Melee", "Defense", "Sword", "Gun", "Demon Fruit"} do
    St:AddToggle{Name = "Auto " .. s, Default = false, Callback = function(v) statOn[s] = v end}
end
task.spawn(function()
    while task.wait(0.5) do
        pcall(function()
            local pts = LP.Data.Points.Value
            ptsL.Text = "Pontos: " .. pts
            for s, on in pairs(statOn) do
                if on and pts >= ptsPer then
                    comm("AddPoint", s, ptsPer)
                    pts = pts - ptsPer
                end
            end
        end)
    end
end)

-- ===== aba SHOP =====
local Sh = W:CreateTab("SHOP")
Sh:AddSection("HABILIDADES")
Sh:AddButton{Name = "Geppo", Callback = function() comm("BuyHaki", "Geppo") end}
Sh:AddButton{Name = "Buso Haki", Callback = function() comm("BuyHaki", "Buso") end}
Sh:AddButton{Name = "Soru", Callback = function() comm("BuyHaki", "Soru") end}
Sh:AddButton{Name = "Observation Haki", Callback = function() comm("KenTalk", "Buy") end}
Sh:AddSection("ESTILOS DE LUTA")
for _, s in ipairs{
    {"Black Leg", "BuyBlackLeg"}, {"Electro", "BuyElectro"}, {"Fishman Karate", "BuyFishmanKarate"},
    {"Superhuman", "BuySuperhuman"}, {"Death Step", "BuyDeathStep"}, {"Sharkman Karate", "BuySharkmanKarate"},
    {"Electric Claw", "BuyElectricClaw"}, {"Dragon Talon", "BuyDragonTalon"}, {"Godhuman", "BuyGodhuman"},
} do
    Sh:AddButton{Name = s[1], Callback = function() comm(s[2]) end}
end
Sh:AddButton{Name = "Dragon Claw (fragmentos)", Callback = function()
    comm("BlackbeardReward", "DragonClaw", "1")
    comm("BlackbeardReward", "DragonClaw", "2")
end}
Sh:AddSection("FRUTAS")
Sh:AddButton{Name = "Fruta aleatória (Cousin)", Callback = function() comm("Cousin", "Buy") end}
Sh:AddButton{Name = "Guardar todas as frutas", Callback = function()
    local function store(container)
        for _, t in ipairs(container:GetChildren()) do
            if t:IsA("Tool") and t.Name:find("Fruit") then
                comm("StoreFruit", t:GetAttribute("OriginalName"), t)
            end
        end
    end
    store(LP.Backpack)
    if char() then store(char()) end
end}

-- ===== aba MISC =====
local Mi = W:CreateTab("MISC")
Mi:AddSection("MARES")
Mi:AddButton{Name = "Ir para o 1º Mar", Callback = function() comm("TravelMain") end}
Mi:AddButton{Name = "Ir para o 2º Mar", Callback = function() comm("TravelDressrosa") end}
Mi:AddButton{Name = "Ir para o 3º Mar", Callback = function() comm("TravelZou") end}
Mi:AddSection("CONTA")
Mi:AddButton{Name = "Definir ponto de spawn aqui", Callback = function() comm("SetSpawnPoint") end}
Mi:AddButton{Name = "Entrar no time Pirates", Callback = function() comm("SetTeam", "Pirates") end}
Mi:AddButton{Name = "Entrar no time Marines", Callback = function() comm("SetTeam", "Marines") end}
Mi:AddSection("SERVIDOR")
Mi:AddButton{Name = "Reentrar (rejoin)", Callback = function()
    pcall(function() S"TeleportService":Teleport(game.PlaceId, LP) end)
end}
Mi:AddButton{Name = "Server hop", Callback = function()
    local ok, res = pcall(function()
        return S"HttpService":JSONDecode(game:HttpGet(
            "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
    end)
    if not ok or not res or not res.data then return Log("Falha ao listar servidores.") end
    for _, s in ipairs(res.data) do
        if s.playing < s.maxPlayers and s.id ~= game.JobId then
            pcall(function() S"TeleportService":TeleportToPlaceInstance(game.PlaceId, s.id, LP) end)
            return
        end
    end
    Log("Nenhum servidor livre encontrado.")
end}
Mi:AddSection("DESEMPENHO")
Mi:AddButton{Name = "FPS boost", Callback = function()
    pcall(function()
        local l = S"Lighting"
        l.GlobalShadows = false
        l.FogEnd = 9e9
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        for _, v in ipairs(WS:GetDescendants()) do
            if v:IsA("Decal") or v:IsA("Texture") then v.Transparency = 1
            elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then v.Enabled = false end
        end
    end)
    Log("FPS boost aplicado.")
end}
Mi:AddButton{Name = "Remover névoa", Callback = function() S"Lighting".FogEnd = 9e9 end}
Mi:AddButton{Name = "Desbloquear FPS", Callback = function() if setfpscap then setfpscap(999) end end}

-- ===== Pick =====
local function Pick(tab, title, list, onChange)
    local i = 1
    local lbl = tab:AddLabel(title .. ": " .. tostring(list[1] or "-"))
    local function show()
        lbl.Text = title .. ": " .. tostring(list[i] or "-") .. " (" .. i .. "/" .. #list .. ")"
        if onChange then onChange(list[i]) end
    end
    tab:AddButton{Name = "◀ " .. title, Callback = function()
        if #list == 0 then return end
        i = i - 1
        if i < 1 then i = #list end
        show()
    end}
    tab:AddButton{Name = title .. " ▶", Callback = function()
        if #list == 0 then return end
        i = i % #list + 1
        show()
    end}
    return {
        get = function() return list[i] end,
        set = function(l) list = l i = 1 show() end,
    }
end

-- ===== ENGINE DE CAÇA =====
local V = Vector3.new
local VIM = S"VirtualInputManager"
local hunts, huntKeys = {}, {}
local killAt, lastSkill = 30, 0
local skillOn = {Z = true, X = true, C = true, V = true}
State.huntOn = false

local function matchName(n, list)
    for _, x in ipairs(list) do
        if n == x or n:sub(1, #x + 2) == x .. " [" then return true end
    end
end
local function nearestOf(list)
    local r = root()
    if not r then return end
    local best, bd
    for _, m in ipairs(enemies()) do
        if matchName(m.Name, list) then
            local h = m:FindFirstChildOfClass("Humanoid")
            local p = m:FindFirstChild("HumanoidRootPart")
            if h and p and h.Health > 0 then
                local d = (p.Position - r.Position).Magnitude
                if not bd or d < bd then best, bd = m, d end
            end
        end
    end
    return best
end
local function equipTip(tip)
    local c, h = char(), hum()
    if not c or not h then return end
    local cur = c:FindFirstChildOfClass("Tool")
    if cur and cur.ToolTip == tip then return end
    for _, t in ipairs(LP.Backpack:GetChildren()) do
        if t:IsA("Tool") and t.ToolTip == tip then h:EquipTool(t) return end
    end
end
local function pressSkills()
    if os.clock() - lastSkill < 0.6 then return end
    lastSkill = os.clock()
    task.spawn(function()
        for k, on in pairs(skillOn) do
            if on then
                pcall(function()
                    VIM:SendKeyEvent(true, k, false, game)
                    task.wait(0.05)
                    VIM:SendKeyEvent(false, k, false, game)
                end)
                task.wait(0.1)
            end
        end
    end)
end

local function Hunt(tab, label, key, cfg)
    State[key] = false
    hunts[key] = cfg
    huntKeys[#huntKeys + 1] = key
    tab:AddToggle{Name = label, Default = false, Callback = function(v)
        State[key] = v
        if not v and not State.farmLvl then lvlTarget = nil end
    end}
end

task.spawn(function()
    while task.wait(0.1) do
        local active
        for _, k in ipairs(huntKeys) do
            if State[k] then active = k break end
        end
        State.huntOn = active ~= nil
        if active and not State.farmLvl then
            local cfg = hunts[active]
            local ok, err = pcall(function()
                local r = root()
                if not r then return end
                autoHaki()
                if cfg.pre and cfg.pre() then return end
                local names = type(cfg.names) == "function" and cfg.names() or cfg.names
                if not names or #names == 0 then return end
                local mob = nearestOf(names)
                lvlTarget = mob
                if mob then
                    local mr = mob:FindFirstChild("HumanoidRootPart")
                    local h = mob:FindFirstChildOfClass("Humanoid")
                    if cfg.skills and h and h.MaxHealth > 0 and h.Health / h.MaxHealth * 100 <= killAt then
                        equipTip("Blox Fruit")
                        pressSkills()
                    elseif cfg.tip then equipTip(cfg.tip)
                    else equip() end
                    if stepTo(mr.Position + Vector3.new(0, lvlHeight, 0)) then
                        r.CFrame = CFrame.new(r.Position, mr.Position)
                        r.AssemblyLinearVelocity = Vector3.zero
                    end
                    return
                end
                for _, n in ipairs(names) do
                    for _, m in ipairs(RepS:GetChildren()) do
                        local p = m:FindFirstChild("HumanoidRootPart")
                        if p and matchName(m.Name, {n}) then
                            stepTo(p.Position + Vector3.new(0, lvlHeight, 0))
                            return
                        end
                    end
                end
                if cfg.entrance and (cfg.entrance - r.Position).Magnitude > 200 then
                    comm("requestEntrance", cfg.entrance)
                    task.wait(1)
                    return
                end
                local home = type(cfg.home) == "function" and cfg.home() or cfg.home
                if home then
                    local ent = ENT[names[1]]
                    if ent and (home - r.Position).Magnitude > 10000 then
                        comm("requestEntrance", ent)
                        task.wait(1)
                        return
                    end
                    stepTo(home + Vector3.new(0, lvlHeight, 0))
                end
            end)
            if not ok then Log("Hunt erro: " .. tostring(err)) end
        elseif not active and not State.farmLvl then
            lvlTarget = nil
        end
    end
end)

-- ===== aba HUNT =====
local Hu = W:CreateTab("HUNT")
Hu:AddSection("CONFIG")
Hu:AddLabel("Ligue só UM farm por vez (o primeiro ligado manda).")
Hu:AddSlider{Name = "Usar fruta abaixo de (% vida do mob)", Min = 0, Max = 100, Default = 30, Callback = function(v) killAt = v end}
for _, k in ipairs{"Z", "X", "C", "V"} do
    Hu:AddToggle{Name = "Skill " .. k, Default = true, Callback = function(v) skillOn[k] = v end}
end

Hu:AddSection("BOSS")
local BOSSES = {"The Gorilla King", "Bobby", "The Saw", "Yeti", "Mob Leader", "Vice Admiral", "Warden", "Chief Warden",
    "Swan", "Saber Expert", "Magma Admiral", "Fishman Lord", "Wysper", "Thunder God", "Cyborg", "Greybeard", "Diamond",
    "Jeremy", "Fajita", "Don Swan", "Smoke Admiral", "Awakened Ice Admiral", "Tide Keeper", "Order", "Darkbeard",
    "Cursed Captain", "Stone", "Island Empress", "Kilo Admiral", "Captain Elephant", "Beautiful Pirate", "Longma",
    "Cake Queen", "Soul Reaper", "rip_indra", "Cake Prince", "Dough King"}
local bossPick = Pick(Hu, "Boss", BOSSES)
Hunt(Hu, "Auto farm boss selecionado", "bossSel", {names = function() return {bossPick.get()} end})
Hunt(Hu, "Auto farm TODOS os bosses", "bossAll", {names = BOSSES})

Hu:AddSection("BOSS DE ITEM (do seu mar)")
for _, b in ipairs{
    {"sea1", "Greybeard", "Greybeard", V(-5023.38, 28.65, 4332.38)},
    {"sea1", "Chief Warden (Waden)", "Chief Warden", V(5186.15, 24.87, 832.19)},
    {"sea1", "Thunder God (Pole)", "Thunder God", V(-7748.02, 5606.81, -2305.90)},
    {"sea1", "The Saw (Shark Saw)", "The Saw", V(-690.33, 15.09, 1582.24)},
    {"sea2", "Don Swan (Swan Glasses)", "Don Swan", V(2284.91, 15.54, 905.48), V(2284.91, 15.54, 905.48)},
    {"sea2", "Tide Keeper (Trident)", "Tide Keeper", V(-3914.83, 123.29, -11516.86)},
    {"sea3", "Longma (Tushita)", "Longma", V(-10238.88, 389.79, -9549.79)},
    {"sea3", "Beautiful Pirate (Cavender)", "Beautiful Pirate", V(5311.07, 426.02, 165.13)},
    {"sea3", "Captain Elephant (Twin Hooks)", "Captain Elephant", V(-13348.07, 405.89, -8570.63)},
    {"sea3", "Cake Queen (Buddy Sword)", "Cake Queen", V(-731.20, 381.57, -11198.50)},
    {"sea3", "rip_indra", "rip_indra", V(-5344.82, 423.99, -2725.09)},
    {"sea3", "Dough King", "Dough King", V(-2662.82, 1062.35, -11853.70)},
} do
    if b[1] == SEA then
        Hunt(Hu, "Farm " .. b[2], "ib_" .. b[3], {names = {b[3]}, home = b[4], entrance = b[5]})
    end
end

Hu:AddSection("MATERIAIS (do seu mar)")
for _, m in ipairs{
    {"sea2", "Radioactive", {"Factory Staff"}, V(-507.79, 72.99, -126.46)},
    {"sea2", "Mystic Droplet", {"Water Fighter"}, V(-3352.90, 285.02, -10534.84)},
    {"sea1", "Magma Ore", {"Military Spy"}, V(-5850.28, 77.29, 8848.67)},
    {"sea2", "Magma Ore", {"Lava Pirate"}, V(-5234.61, 51.95, -4732.28)},
    {"sea1", "Angel Wing", {"Royal Soldier"}, V(-7827.16, 5606.91, -1705.58)},
    {"sea1", "Leather", {"Pirate"}, V(-1211.88, 4.79, 3916.83)},
    {"sea2", "Leather", {"Marine Captain"}, V(-2010.51, 73.00, -3326.62)},
    {"sea3", "Leather", {"Jungle Pirate"}, V(-11975.79, 331.77, -10620.03)},
    {"sea1", "Scrap Metal", {"Brute"}, V(-1132.42, 14.84, 4293.31)},
    {"sea2", "Scrap Metal", {"Mercenary"}, V(-972.31, 73.04, 1419.29)},
    {"sea3", "Scrap Metal", {"Pirate Millionaire"}, V(-289.63, 43.83, 5583.66)},
    {"sea3", "Conjured Cocoa", {"Chocolate Bar Battler"}, V(744.79, 24.77, -12637.73)},
    {"sea3", "Dragon Scale", {"Dragon Crew Warrior"}, V(5824.07, 51.39, -1106.69)},
    {"sea3", "Gunpowder", {"Pistol Billionaire"}, V(-379.61, 73.84, 5928.53)},
    {"sea3", "Fish Tail", {"Fishman Captain"}, V(-10961.01, 331.80, -8914.29)},
    {"sea3", "Mini Tusk", {"Mythological Pirate"}, V(-13516.05, 469.82, -6899.16)},
    {"sea2", "Ectoplasm", {"Ship Deckhand", "Ship Engineer", "Ship Steward", "Ship Officer"}, V(911.36, 125.96, 33159.54)},
} do
    if m[1] == SEA then Hunt(Hu, "Farm " .. m[2], "mat_" .. m[2], {names = m[3], home = m[4]}) end
end

Hu:AddSection("MONSTROS")
local MONS = {
    sea1 = {"Bandit", "Monkey", "Gorilla", "Pirate", "Brute", "Desert Bandit", "Desert Officer", "Snow Bandit", "Snowman",
        "Chief Petty Officer", "Sky Bandit", "Dark Master", "Toga Warrior", "Gladiator", "Military Soldier", "Military Spy",
        "Fishman Warrior", "Fishman Commando", "God's Guard", "Shanda", "Royal Squad", "Royal Soldier", "Galley Pirate", "Galley Captain"},
    sea2 = {"Raider", "Mercenary", "Swan Pirate", "Factory Staff", "Marine Lieutenant", "Marine Captain", "Zombie", "Vampire",
        "Snow Trooper", "Winter Warrior", "Lab Subordinate", "Horned Warrior", "Magma Ninja", "Lava Pirate", "Ship Deckhand",
        "Ship Engineer", "Ship Steward", "Ship Officer", "Arctic Warrior", "Snow Lurker", "Sea Soldier", "Water Fighter"},
    sea3 = {"Pirate Millionaire", "Pistol Billionaire", "Dragon Crew Warrior", "Dragon Crew Archer", "Hydra Enforcer",
        "Venomous Assailant", "Marine Commodore", "Marine Rear Admiral", "Fishman Raider", "Fishman Captain", "Forest Pirate",
        "Mythological Pirate", "Jungle Pirate", "Musketeer Pirate", "Reborn Skeleton", "Living Zombie", "Demonic Soul",
        "Posessed Mummy", "Peanut Scout", "Peanut President", "Ice Cream Chef", "Ice Cream Commander", "Cookie Crafter",
        "Cake Guard", "Baking Staff", "Head Baker", "Cocoa Warrior", "Chocolate Bar Battler", "Sweet Thief", "Candy Rebel",
        "Candy Pirate", "Isle Outlaw", "Island Boy", "Isle Champion", "Serpent Hunter"},
}
local monPick = Pick(Hu, "Monstro", MONS[SEA] or {})
Hunt(Hu, "Auto farm monstro selecionado", "monSel", {names = function() return {monPick.get()} end})

local function questMob()
    local q = curQuest()
    return q and {q[3]} or {}
end
local function questHome()
    local q = curQuest()
    return q and V(q[6], q[7], q[8])
end
Hunt(Hu, "Mastery de Fruta (mobs do seu nível)", "masF", {names = questMob, home = questHome, skills = true})
Hunt(Hu, "Mastery de Espada (mobs do seu nível)", "masS", {names = questMob, home = questHome, tip = "Sword"})

if SEA == "sea3" then
    Hu:AddSection("BONE / ELITE (mar 3)")
    local boneL = Hu:AddLabel("Bones: ...")
    Hunt(Hu, "Auto farm Bone", "bone", {
        names = {"Reborn Skeleton", "Living Zombie", "Demonic Soul", "Posessed Mummy"},
        home = V(-9506.23, 172.13, 6117.08),
    })
    Hu:AddToggle{Name = "Auto random Bone", Default = false, Callback = function(v) State.randBone = v end}
    task.spawn(function()
        while task.wait(1) do
            local rm = CommF()
            if rm then
                local ok, res = pcall(function() return rm:InvokeServer("Bones", "Check") end)
                if ok then boneL.Text = "Bones: " .. tostring(res) end
                if State.randBone then comm("Bones", "Buy", 1, 1) end
            end
        end
    end)
    local ELITE = V(-5418.89, 313.74, -2826.23)
    Hunt(Hu, "Auto Elite Hunter", "elite", {
        names = {"Diablo", "Deandre", "Urban"},
        home = ELITE,
        pre = function()
            if questShown() then return false end
            local r = root()
            if (ELITE - r.Position).Magnitude > 10 then stepTo(ELITE)
            else comm("EliteHunter") task.wait(1.5) end
            return true
        end,
    })
end

-- ===== aba PVP =====
local Pv = W:CreateTab("PVP")
Pv:AddSection("JOGADOR ALVO")
local function otherNames()
    local t = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then t[#t + 1] = p.Name end
    end
    return t
end
local plPick = Pick(Pv, "Jogador", otherNames())
Pv:AddButton{Name = "Atualizar lista de jogadores", Callback = function() plPick.set(otherNames()) end}
local function selPlayer()
    local n = plPick.get()
    return n and Players:FindFirstChild(n)
end
Pv:AddToggle{Name = "Espectar jogador", Default = false, Callback = function(v)
    State.spec = v
    task.spawn(function()
        while State.spec do
            local p = selPlayer()
            local h = p and p.Character and p.Character:FindFirstChildOfClass("Humanoid")
            if h and WS.CurrentCamera then WS.CurrentCamera.CameraSubject = h end
            task.wait(0.2)
        end
        local mh = hum()
        if mh and WS.CurrentCamera then WS.CurrentCamera.CameraSubject = mh end
    end)
end}
Pv:AddButton{Name = "Teleportar até o jogador", Callback = function()
    local p = selPlayer()
    local t = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    local r = root()
    if t and r then r.CFrame = t.CFrame * CFrame.new(0, 0, 4) end
end}
local function clickOnce()
    pcall(function()
        VU:CaptureController()
        VU:Button1Down(Vector2.new(0, 0), WS.CurrentCamera.CFrame)
        task.wait(0.03)
        VU:Button1Up(Vector2.new(0, 0), WS.CurrentCamera.CFrame)
    end)
end
Pv:AddToggle{Name = "Auto kill jogador selecionado", Default = false, Callback = function(v) State.killPly = v end}
task.spawn(function()
    while task.wait(0.1) do
        if State.killPly then
            pcall(function()
                local p = selPlayer()
                local c = p and p.Character
                local h = c and c:FindFirstChildOfClass("Humanoid")
                local t = c and c:FindFirstChild("HumanoidRootPart")
                if not (h and t and root()) or h.Health <= 0 then return end
                autoHaki()
                equip()
                stepTo(t.Position + Vector3.new(0, 6, 0))
                clickOnce()
                pressSkills()
            end)
        end
    end
end)

Pv:AddSection("QUEST DE CAÇAR JOGADOR")
Pv:AddButton{Name = "Pegar quest (Player Hunter)", Callback = function() comm("PlayerHunter") end}
Pv:AddButton{Name = "Ativar PVP", Callback = function() comm("EnablePvp") end}
Pv:AddToggle{Name = "Auto quest Player Hunter", Default = false, Callback = function(v) State.phunt = v end}
local function questTitle()
    local ok, t = pcall(function() return LP.PlayerGui.Main.Quest.Container.QuestTitle.Title.Text end)
    return ok and t or ""
end
task.spawn(function()
    while task.wait(0.15) do
        if State.phunt then
            pcall(function()
                if not questShown() then comm("PlayerHunter") task.wait(1) return end
                local title = questTitle()
                local chars = WS:FindFirstChild("Characters")
                if not chars then return end
                for _, c in ipairs(chars:GetChildren()) do
                    if c ~= char() and title:find(c.Name, 1, true) then
                        local h = c:FindFirstChildOfClass("Humanoid")
                        local t = c:FindFirstChild("HumanoidRootPart")
                        if h and t then
                            if h.Health <= 0 then comm("AbandonQuest") return end
                            autoHaki()
                            equip()
                            stepTo(t.Position + Vector3.new(1, 7, 3))
                            clickOnce()
                            pressSkills()
                            return
                        end
                    end
                end
            end)
        end
    end
end)

-- ===== utilidades =====
local function posOf(o)
    if not o then return end
    if o:IsA("PVInstance") then return o:GetPivot().Position end
end
local travelId = 0
local function travel(dest)
    travelId = travelId + 1
    local my = travelId
    task.spawn(function()
        if dest.entrance then comm("requestEntrance", dest.entrance) return end
        while travelId == my and root() do
            if stepTo(dest.pos) then break end
        end
    end)
end

-- ===== ESP extra =====
Vi:AddSection("ESP COM DISTÂNCIA")
local function bp(o)
    if o:IsA("BasePart") then return o end
    return o:FindFirstChildWhichIsA("BasePart", true)
end
local function locations()
    local wo = WS:FindFirstChild("_WorldOrigin")
    return wo and wo:FindFirstChild("Locations")
end
local espOn, espTags = {}, {}
local espDefs = {
    {"Jogadores", "pl", Color3.fromRGB(255, 80, 80), function()
        local t = {}
        for _, p in ipairs(Players:GetPlayers()) do
            local hd = p ~= LP and p.Character and p.Character:FindFirstChild("Head")
            if hd then t[#t + 1] = {p, hd, p.Name} end
        end
        return t
    end},
    {"Baús", "chest", Color3.fromRGB(255, 220, 80), function()
        local t = {}
        for _, o in ipairs(WS:GetChildren()) do
            if o.Name:find("Chest") and bp(o) then t[#t + 1] = {o, bp(o), o.Name} end
        end
        return t
    end},
    {"Flores", "flower", Color3.fromRGB(255, 120, 200), function()
        local t = {}
        for _, o in ipairs(WS:GetChildren()) do
            if (o.Name == "Flower1" or o.Name == "Flower2") and bp(o) then
                t[#t + 1] = {o, bp(o), o.Name == "Flower1" and "Flor azul" or "Flor vermelha"}
            end
        end
        return t
    end},
    {"Frutas", "fruit", Color3.fromRGB(255, 255, 255), function()
        local t = {}
        for _, o in ipairs(WS:GetChildren()) do
            local h = o:IsA("Tool") and o.Name:find("Fruit") and o:FindFirstChild("Handle")
            if h then t[#t + 1] = {o, h, o.Name} end
        end
        return t
    end},
    {"Ilhas", "island", Color3.fromRGB(7, 236, 240), function()
        local t, loc = {}, locations()
        for _, o in ipairs(loc and loc:GetChildren() or {}) do
            if o.Name ~= "Sea" and bp(o) then t[#t + 1] = {o, bp(o), o.Name} end
        end
        return t
    end},
    {"Mobs", "mob", Color3.fromRGB(255, 150, 60), function()
        local t = {}
        for _, m in ipairs(enemies()) do
            local p = m:FindFirstChild("HumanoidRootPart")
            if p then t[#t + 1] = {m, p, m.Name} end
        end
        return t
    end},
    {"NPCs", "npc", Color3.fromRGB(120, 255, 160), function()
        local t, f = {}, WS:FindFirstChild("NPCs")
        for _, m in ipairs(f and f:GetChildren() or {}) do
            local p = m:FindFirstChild("HumanoidRootPart")
            if p then t[#t + 1] = {m, p, m.Name} end
        end
        return t
    end},
    {"Sea Beasts", "beast", Color3.fromRGB(80, 160, 255), function()
        local t, f = {}, WS:FindFirstChild("SeaBeasts")
        for _, m in ipairs(f and f:GetChildren() or {}) do
            local p = m:FindFirstChild("HumanoidRootPart")
            if p then t[#t + 1] = {m, p, m.Name} end
        end
        return t
    end},
}
for _, d in ipairs(espDefs) do
    Vi:AddToggle{Name = "ESP " .. d[1], Default = false, Callback = function(v) espOn[d[2]] = v end}
end
task.spawn(function()
    while task.wait(1) do
        for _, d in ipairs(espDefs) do
            local key = d[2]
            espTags[key] = espTags[key] or {}
            local tg = espTags[key]
            local seen = {}
            if espOn[key] then
                local ok, list = pcall(d[4])
                for _, e in ipairs(ok and list or {}) do
                    local inst, part, text = e[1], e[2], e[3]
                    seen[inst] = true
                    local g = tg[inst]
                    if not g or not g.gui.Parent then
                        local b = Instance.new("BillboardGui")
                        b.Name = "KayESP"
                        b.AlwaysOnTop = true
                        b.Size = UDim2.new(0, 200, 0, 40)
                        b.StudsOffset = Vector3.new(0, 2.5, 0)
                        b.Adornee = part
                        local l = Instance.new("TextLabel")
                        l.BackgroundTransparency = 1
                        l.Size = UDim2.new(1, 0, 1, 0)
                        l.Font = Enum.Font.GothamBold
                        l.TextSize = 13
                        l.TextColor3 = d[3]
                        l.TextStrokeTransparency = 0.5
                        l.Parent = b
                        b.Parent = part
                        g = {gui = b, lbl = l}
                        tg[inst] = g
                    end
                    local r = root()
                    g.lbl.Text = text .. "\n" .. (r and math.floor((r.Position - part.Position).Magnitude) or 0) .. " studs"
                end
            end
            for inst, g in pairs(tg) do
                if not seen[inst] then
                    pcall(function() g.gui:Destroy() end)
                    tg[inst] = nil
                end
            end
        end
    end
end)

-- ===== TELEPORTE: ilhas e NPCs =====
Tp:AddSection("ILHAS E NPCs (do seu mar)")
local ISL = {
    sea1 = {
        {"WindMill", 979.80, 16.52, 1429.05}, {"Marine", -2566.43, 6.86, 2045.26}, {"Middle Town", -690.33, 15.09, 1582.24},
        {"Jungle", -1612.80, 36.85, 149.13}, {"Pirate Village", -1181.31, 4.75, 3803.55}, {"Desert", 944.16, 20.92, 4373.30},
        {"Snow Island", 1347.81, 104.67, -1319.74}, {"MarineFord", -4914.82, 50.96, 4281.03}, {"Colosseum", -1427.62, 7.29, -2792.77},
        {"Sky Island 1", -4869.10, 733.46, -2667.02}, {"Sky Island 2", -4607.82, 872.54, -1667.56, true},
        {"Sky Island 3", -7894.62, 5547.14, -380.29, true}, {"Prison", 4875.33, 5.65, 734.85},
        {"Magma Village", -5247.72, 12.88, 8504.97}, {"Under Water Island", 61163.85, 11.68, 1819.78, true},
        {"Fountain City", 5127.13, 59.50, 4105.45}, {"Shank Room", -1442.17, 29.88, -28.35}, {"Mob Island", -2850.20, 7.39, 5354.99},
    },
    sea2 = {
        {"The Cafe", -380.48, 77.22, 255.83}, {"First Spot", -11.31, 29.28, 2771.52}, {"Dark Area", 3780.03, 22.65, -3498.59},
        {"Flamingo Mansion", -483.73, 332.04, 595.33}, {"Flamingo Room", 2284.41, 15.15, 875.73}, {"Green Zone", -2448.53, 73.02, -3210.63},
        {"Factory", 424.13, 211.16, -427.54}, {"Colosseum", -1503.62, 219.80, 1369.31}, {"Zombie Island", -5622.03, 492.20, -781.79},
        {"Two Snow Mountain", 753.14, 408.24, -5274.61}, {"Punk Hazard", -6127.65, 15.95, -5040.29},
        {"Cursed Ship", 923.40, 125.06, 32885.88}, {"Ice Castle", 6148.41, 294.39, -6741.12},
        {"Forgotten Island", -3032.76, 317.90, -10075.37}, {"Ussop Island", 4816.86, 8.46, 2863.82},
        {"Mini Sky Island", -288.74, 49326.32, -35248.59},
    },
    sea3 = {
        {"Mansion", -12471.17, 374.94, -7551.68, true}, {"Port Town", -290.74, 6.73, 5343.55}, {"Great Tree", 2681.27, 1682.81, -7190.99},
        {"Castle On The Sea", -5074.46, 314.52, -2991.05}, {"MiniSky", -260.66, 49325.80, -35253.57}, {"Hydra Island", 5228.88, 604.23, 345.04},
        {"Floating Turtle", -13274.53, 531.82, -7579.22}, {"Haunted Castle", -9515.37, 164.01, 5786.06},
        {"Ice Cream Island", -902.57, 79.93, -10988.85}, {"Peanut Island", -2062.75, 50.47, -10232.57},
        {"Cake Island", -1884.77, 19.33, -11666.90}, {"Cocoa Island", 87.94, 73.55, -12319.46},
        {"Candy Island", -1014.42, 149.11, -14555.96}, {"Tiki Outpost", -1149.33, 13.58, -14445.61},
    },
}
local NPCS = {
    sea1 = {
        {"Random Devil Fruit", -1436.20, 61.88, 4.75}, {"Blox Fruits Dealer", -923.26, 7.68, 1608.61},
        {"Remove Devil Fruit", 5664.80, 64.68, 867.86}, {"Ability Teacher", -1057.68, 9.65, 1799.49},
        {"Dark Step", -987.87, 13.78, 3989.50}, {"Electro", -5389.50, 13.28, -2149.80}, {"Fishman Karate", 61581.80, 18.90, 987.83},
    },
    sea2 = {
        {"Dargon Berath", 703.37, 186.99, 654.52}, {"Mysterious Man", -2574.43, 1627.92, -3739.36},
        {"Mysterious Scientist", -6437.88, 250.65, -4498.93}, {"Awakening Expert", -408.10, 16.05, 247.43},
        {"Nerd", -401.78, 73.09, 262.31}, {"Bar Manager", -385.85, 73.05, 316.09}, {"Blox Fruits Dealer", -450.73, 73.05, 355.64},
        {"Trevor", -341.50, 331.89, 643.02}, {"Enhancement Editor", -346.82, 72.99, 1194.36},
        {"Pirate Recruiter", -428.07, 72.95, 1445.32}, {"Marines Recruiter", -1349.77, 72.99, -1045.13},
        {"Chemist", -2777.45, 72.99, -3572.26}, {"Ghoul Mark", 635.17, 125.98, 33219.83}, {"Cyborg", 629.15, 312.31, -531.62},
        {"Guashiem", 937.95, 181.08, 33277.93}, {"El Admin", 1322.81, 126.35, 33135.88}, {"El Rodolfo", 941.23, 40.47, 32778.99},
        {"Arowe", -1994.51, 125.52, -72.26},
    },
    sea3 = {
        {"Blox Fruits Dealer", -12511, 337, -7448}, {"Remove Devil Fruit", -5571, 1089, -2661}, {"Horned Man", -11890, 931, -8760},
        {"Hungry Man", -10919, 624, -10268}, {"Previous Hero", -10368, 332, -10128}, {"Butler", -5125, 316, -3130},
        {"Lunoven", -5117, 316, -3093}, {"Elite Hunter", -5420, 314, -2828}, {"Player Hunter", -5559, 314, -2840},
        {"Uzoth", -9785, 852, 6667}, {"Random Devil Fruit", -12491, 337, -7449},
    },
}
local function pickDest(title, src)
    local names, map = {}, {}
    for _, e in ipairs(src[SEA] or {}) do
        names[#names + 1] = e[1]
        map[e[1]] = e
    end
    local pk = Pick(Tp, title, names)
    Tp:AddButton{Name = "Ir: " .. title .. " selecionado", Callback = function()
        local e = map[pk.get()]
        if not e then return end
        local pos = Vector3.new(e[2], e[3], e[4])
        travel({pos = pos, entrance = e[5] and pos or nil})
    end}
end
pickDest("Ilha", ISL)
pickDest("NPC", NPCS)
Tp:AddButton{Name = "Parar viagem", Callback = function() travelId = travelId + 1 end}

-- ===== FRUTAS: loja, comer, dropar, guardar =====
Fr:AddSection("LOJA E INVENTÁRIO")
local fruitPick = Pick(Fr, "Fruta (loja)", {})
Fr:AddButton{Name = "Carregar loja de frutas", Callback = function()
    task.spawn(function()
        local rm = CommF()
        local ok, res = pcall(function() return rm:InvokeServer("GetFruits") end)
        if ok and type(res) == "table" then
            local t = {}
            for _, f in ipairs(res) do t[#t + 1] = f.Name end
            fruitPick.set(t)
        else
            Log("Falha ao carregar a loja.")
        end
    end)
end}
Fr:AddButton{Name = "Comprar fruta selecionada", Callback = function()
    local n = fruitPick.get()
    if n then comm("PurchaseRawFruit", n, false) end
end}
Fr:AddToggle{Name = "Auto comprar fruta selecionada", Default = false, Callback = function(v) State.autoBuyFruit = v end}
Fr:AddButton{Name = "Abrir loja de frutas", Callback = function()
    task.spawn(function()
        local rm = CommF()
        if rm then pcall(function() rm:InvokeServer("GetFruits") end) end
        pcall(function() LP.PlayerGui.Main.FruitShop.Visible = true end)
    end)
end}
local function myFruitTool()
    for _, c in ipairs{char(), LP.Backpack} do
        for _, t in ipairs(c and c:GetChildren() or {}) do
            if t:IsA("Tool") and t.Name:find("Fruit") and t:FindFirstChild("EatRemote") then return t end
        end
    end
end
Fr:AddButton{Name = "Comer fruta do inventário", Callback = function()
    local t = myFruitTool()
    if t then
        if t.Parent ~= char() and hum() then hum():EquipTool(t) task.wait(0.2) end
        pcall(function() t.EatRemote:InvokeServer() end)
    end
end}
Fr:AddButton{Name = "Dropar fruta", Callback = function()
    local t = myFruitTool()
    if t then
        if t.Parent ~= char() and hum() then hum():EquipTool(t) task.wait(0.2) end
        pcall(function() t.EatRemote:InvokeServer("Drop") end)
    end
end}
Fr:AddToggle{Name = "Auto guardar frutas", Default = false, Callback = function(v) State.autoStore = v end}
task.spawn(function()
    while task.wait(2) do
        if State.autoBuyFruit and fruitPick.get() then comm("PurchaseRawFruit", fruitPick.get(), false) end
        if State.autoStore then
            for _, c in ipairs{LP.Backpack, char()} do
                for _, t in ipairs(c and c:GetChildren() or {}) do
                    if t:IsA("Tool") and t.Name:find("Fruit") then comm("StoreFruit", t:GetAttribute("OriginalName"), t) end
                end
            end
        end
    end
end)

-- ===== aba EVENTOS =====
local Ev = W:CreateTab("EVENTOS")
Ev:AddSection("BARCOS")
local boatPick = Pick(Ev, "Barco", {"PirateSloop", "Enforcer", "RocketBoost", "PirateBasic", "PirateBrigade"})
Ev:AddButton{Name = "Comprar barco selecionado", Callback = function() comm("BuyBoat", boatPick.get()) end}
local boatSpeed = 350
Ev:AddSlider{Name = "Velocidade do barco", Min = 100, Max = 500, Default = 350, Callback = function(v) boatSpeed = v end}
Ev:AddToggle{Name = "Aumentar velocidade dos barcos", Default = false, Callback = function(v)
    local f = WS:FindFirstChild("Boats")
    for _, s in ipairs(f and f:GetDescendants() or {}) do
        if s:IsA("VehicleSeat") then s.MaxSpeed = v and boatSpeed or 100 end
    end
end}
Ev:AddToggle{Name = "Atravessar pedras (noclip no barco)", Default = false, Callback = function(v) State.boatNoclip = v end}
task.spawn(function()
    while task.wait(0.2) do
        if State.boatNoclip and hum() and hum().Sit then
            pcall(function()
                for _, p in ipairs(WS.Boats:GetDescendants()) do
                    if p:IsA("BasePart") then p.CanCollide = false end
                end
                for _, p in ipairs(char():GetDescendants()) do
                    if p:IsA("BasePart") then p.CanCollide = false end
                end
            end)
        end
    end
end)

Ev:AddSection("ILHAS DE EVENTO")
local mirL = Ev:AddLabel("Mirage: ...")
local froL = Ev:AddLabel("Frozen Dimension: ...")
local kitL = Ev:AddLabel("Kitsune: ...")
task.spawn(function()
    while task.wait(2) do
        local loc = locations()
        mirL.Text = "Mirage Island: " .. ((loc and loc:FindFirstChild("Mirage Island")) and "✅ spawnou" or "❌ não achada")
        froL.Text = "Frozen Dimension: " .. ((loc and loc:FindFirstChild("Frozen Dimension")) and "✅ spawnou" or "❌ não achada")
        kitL.Text = "Kitsune Island: " .. ((loc and loc:FindFirstChild("Kitsune Island")) and "✅ spawnou" or "❌ não achada")
    end
end)
local function goLoc(name, up)
    local loc = locations()
    local p = posOf(loc and loc:FindFirstChild(name))
    if p then travel({pos = p + Vector3.new(0, up, 0)}) else Log(name .. " não encontrada.") end
end
Ev:AddButton{Name = "Ir à Mirage Island", Callback = function()
    local m = WS.Map:FindFirstChild("MysticIsland")
    local c = m and m:FindFirstChild("Center")
    if c then travel({pos = Vector3.new(c.Position.X, 500, c.Position.Z)}) else goLoc("Mirage Island", 500) end
end}
Ev:AddButton{Name = "Ir à Blue Gear (Mirage)", Callback = function()
    local m = WS.Map:FindFirstChild("MysticIsland")
    for _, p in ipairs(m and m:GetChildren() or {}) do
        if p:IsA("MeshPart") and p.Material == Enum.Material.Neon then travel({pos = p.Position}) return end
    end
    Log("Blue Gear não encontrada.")
end}
Ev:AddButton{Name = "Ir ao Advanced Fruit Dealer", Callback = function()
    local n = WS:FindFirstChild("NPCs")
    local p = posOf(n and n:FindFirstChild("Advanced Fruit Dealer"))
    if p then travel({pos = p}) else Log("Dealer não encontrado.") end
end}
Ev:AddButton{Name = "Ir à Frozen Dimension", Callback = function() goLoc("Frozen Dimension", 500) end}
Ev:AddButton{Name = "Ir à Kitsune Island", Callback = function() goLoc("Kitsune Island", 100) end}
Ev:AddButton{Name = "Ir ao Sea Beast", Callback = function()
    local f = WS:FindFirstChild("SeaBeasts")
    for _, m in ipairs(f and f:GetChildren() or {}) do
        local p = m:FindFirstChild("HumanoidRootPart")
        if p then travel({pos = p.Position + Vector3.new(0, 300, 0)}) return end
    end
    Log("Nenhum Sea Beast.")
end}
Ev:AddToggle{Name = "Travar câmera na lua", Default = false, Callback = function(v) State.moonCam = v end}
task.spawn(function()
    while task.wait(0.3) do
        if State.moonCam and WS.CurrentCamera then
            pcall(function()
                local cam = WS.CurrentCamera
                cam.CFrame = CFrame.lookAt(cam.CFrame.Position, cam.CFrame.Position + S"Lighting":GetMoonDirection() * 100)
            end)
        end
    end
end)

if SEA == "sea3" then
    Ev:AddSection("CRIATURAS DO MAR")
    Hunt(Ev, "Auto kill Terrorshark", "terror", {names = {"Terrorshark"}})
    Hunt(Ev, "Auto kill Shark", "shark", {names = {"Shark"}})
    Hunt(Ev, "Auto kill Piranha", "piranha", {names = {"Piranha"}})
    Hunt(Ev, "Auto kill Fish Crew Member", "fishcrew", {names = {"Fish Crew Member"}})

    Ev:AddSection("RACE V4 / TEMPLO")
    local function setCF(x, y, z) local r = root() if r then r.CFrame = CFrame.new(x, y, z) end end
    Ev:AddButton{Name = "Topo da Great Tree", Callback = function() travel({pos = V(2947.56, 2281.63, -7213.55)}) end}
    Ev:AddButton{Name = "Templo do Tempo", Callback = function() setCF(28286.36, 14895.30, 102.62) end}
    Ev:AddButton{Name = "Alavanca", Callback = function() setCF(28575.18, 14936.63, 72.32) end}
    Ev:AddButton{Name = "Ancient One", Callback = function() setCF(28981.55, 14888.43, -120.25) end}
    Ev:AddButton{Name = "Porta da minha raça", Callback = function()
        local doors = {
            Fishman = {28224.06, 14889.43, -210.59}, Human = {29237.29, 14889.43, -206.95},
            Cyborg = {28492.41, 14894.43, -422.11}, Skypiea = {28967.41, 14918.08, 234.31},
            Ghoul = {28672.72, 14889.13, 454.60}, Mink = {29020.66, 14889.43, -379.27},
        }
        local ok, race = pcall(function() return LP.Data.Race.Value end)
        local d = ok and doors[race]
        if d then setCF(d[1], d[2], d[3]) else Log("Raça não reconhecida.") end
    end}
    Ev:AddButton{Name = "Comprar Ancient One quest", Callback = function() comm("UpgradeRace", "Buy") end}
end

if SEA ~= "sea1" then
    Ev:AddSection("RAID")
    local timerL = Ev:AddLabel("Raid: ...")
    local islL = Ev:AddLabel("Ilhas: ...")
    task.spawn(function()
        while task.wait(1) do
            pcall(function()
                local tm = LP.PlayerGui.Main.Timer
                timerL.Text = "Raid: " .. (tm.Visible and tm.Text or "aguardando")
                local loc, n = locations(), 0
                for i = 1, 5 do
                    if loc and loc:FindFirstChild("Island " .. i) then n += 1 end
                end
                islL.Text = "Ilhas de raid ativas: " .. n .. "/5"
            end)
        end
    end)
    local chips = {}
    pcall(function()
        local R = require(RepS:WaitForChild("Raids", 2))
        for _, v in pairs(R.raids) do chips[#chips + 1] = v end
        for _, v in pairs(R.advancedRaids) do chips[#chips + 1] = v end
    end)
    if #chips == 0 then
        chips = {"Flame", "Ice", "Quake", "Light", "Dark", "String", "Rumble", "Magma", "Human: Buddha", "Sand", "Bird: Phoenix", "Dough"}
    end
    local chipPick = Pick(Ev, "Chip", chips)
    Ev:AddButton{Name = "Comprar chip selecionado", Callback = function() comm("RaidsNpc", "Select", chipPick.get()) end}
    Ev:AddButton{Name = "Iniciar raid", Callback = function()
        pcall(function()
            local m = WS.Map
            local btn = SEA == "sea2" and m.CircleIsland.RaidSummon2.Button.Main.ClickDetector
                or m["Boat Castle"].RaidSummon2.Button.Main.ClickDetector
            fireclickdetector(btn)
        end)
    end}
    local function raidIsland()
        local loc = locations()
        if not loc then return end
        for i = 5, 1, -1 do
            local p = loc:FindFirstChild("Island " .. i)
            if p then return posOf(p) + Vector3.new(0, 25, 0) end
        end
    end
    Hunt(Ev, "Raid: matar tudo + próxima ilha", "raid", {
        names = function()
            local t = {}
            for _, m in ipairs(enemies()) do t[#t + 1] = m.Name end
            return t
        end,
        home = raidIsland,
    })
    Ev:AddToggle{Name = "Auto despertar fruta", Default = false, Callback = function(v) State.awaken = v end}
    task.spawn(function()
        while task.wait(1) do
            if State.awaken then
                comm("Awakener", "Check")
                comm("Awakener", "Awaken")
            end
        end
    end)
    if SEA == "sea2" then
        Ev:AddSection("LAW RAID")
        Ev:AddButton{Name = "Comprar chip da Law", Callback = function() comm("BlackbeardReward", "Microchip", "2") end}
        Ev:AddButton{Name = "Iniciar Law Raid", Callback = function()
            pcall(function() fireclickdetector(WS.Map.CircleIsland.RaidSummon.Button.Main.ClickDetector) end)
        end}
        Hunt(Ev, "Auto farm Order (Law)", "order", {names = {"Order"}})
    end
end

-- ===== MISC extras =====
Mi:AddSection("EXTRAS")
Mi:AddToggle{Name = "Auto definir spawn (a cada 10s)", Default = false, Callback = function(v) State.autoSpawnPt = v end}
Mi:AddToggle{Name = "Andar na água", Default = false, Callback = function(v) State.walkWater = v end}
Mi:AddToggle{Name = "Raio-X (mapa transparente)", Default = false, Callback = function(v)
    for _, o in ipairs(WS:GetDescendants()) do
        if o:IsA("BasePart") and not o.Parent:FindFirstChild("Humanoid") and not (o.Parent.Parent and o.Parent.Parent:FindFirstChild("Humanoid")) then
            o.LocalTransparencyModifier = v and 0.7 or 0
        end
    end
end}
Mi:AddToggle{Name = "Remover texto de dano", Default = false, Callback = function(v) State.noDamage = v end}
local rejoinConn
Mi:AddToggle{Name = "Auto rejoin ao cair", Default = false, Callback = function(v)
    if rejoinConn then rejoinConn:Disconnect() rejoinConn = nil end
    if v then
        pcall(function()
            rejoinConn = S"CoreGui".RobloxPromptGui.promptOverlay.ChildAdded:Connect(function(c)
                if c.Name == "ErrorPrompt" then S"TeleportService":Teleport(game.PlaceId) end
            end)
        end)
    end
end}
task.spawn(function()
    local n = 0
    while task.wait(1) do
        n += 1
        if State.autoSpawnPt and n % 10 == 0 then comm("SetSpawnPoint") end
        pcall(function()
            WS.Map["WaterBase-Plane"].Size = Vector3.new(1000, State.walkWater and 112 or 80, 1000)
        end)
        if State.noDamage then
            pcall(function() RepS.Assets.GUI.DamageCounter.Enabled = false end)
        end
    end
end)

-- ===== loops =====
RS.Stepped:Connect(function()
    local h = hum()
    if State.walk and h then
        h.WalkSpeed = State.speed
        h.UseJumpPower = true
        h.JumpPower = State.jump
    end
    if (State.noclip or State.farm or State.farmLvl) and char() then
        for _, p in ipairs(char():GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
    end
end)

UIS.JumpRequest:Connect(function()
    local h = hum()
    if State.infJump and h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

task.spawn(function()
    while true do
        task.wait(clickDelay)
        if State.autoClick then SafeClick() end
    end
end)

task.spawn(function()
    while task.wait(1) do
        if State.autoFruit then
            local f, r = nearestFruit(), root()
            if f and r then r.CFrame = f.Handle.CFrame + Vector3.new(0, 3, 0) end
        end
    end
end)

print("[KAY BLOX] CARREGADO")
