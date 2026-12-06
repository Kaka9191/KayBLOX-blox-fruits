-- KAY BLOX FRUITS | AUTO FARM DE LEVEL (voo suave) v2.0 — Integrado kayfruits
local _tbl
_tbl = function(t)
    return setmetatable(t or {}, {
        __index = function() return _tbl() end,
        __call = function() return _tbl() end
    })
end
local _require = require
local require = function(...)
    local success, result = pcall(_require, ...)
    return success and result or _tbl()
end

local URL = "https://raw.githubusercontent.com/Kaka9191/KayUi/refs/heads/main/kayUI.lua"
local okU, KayUI = pcall(function() return loadstring(game:HttpGet(URL))() end)
if not okU or not KayUI then return warn("[KAY BF] Falha ao carregar KayUI:", KayUI) end

local function S(n) return game:GetService(n) end
local Players, WS, Rep, RS, TweenService, HS, VU, VIM =
    S"Players", S"Workspace", S"ReplicatedStorage", S"RunService", S"TweenService", S"HttpService", S"VirtualUser",
    (pcall(function() return S"VirtualInputManager" end) and S"VirtualInputManager" or nil)
local LP = Players.LocalPlayer
local env = (getgenv and getgenv()) or _G

if type(env.KayBloxAutoFarmStop) == "function" then
    pcall(env.KayBloxAutoFarmStop)
end

-- ============================================================
-- BLOCO 1: HOOK ANTI-CHEAT (__namecall) — do kayfruits
-- ============================================================
_G.AntiCheatBlock = true
local antiCheatHooked = false
local blockedRemotes = {
    ["TeleportDetect"] = true, ["CHECKER_1"] = true, ["CHECKER"] = true,
    ["GUI_CHECK"] = true, ["OneMoreTime"] = true, ["checkingSPEED"] = true,
    ["BANREMOTE"] = true, ["PERMAIDBAN"] = true, ["KICKREMOTE"] = true,
    ["BR_KICKPC"] = true, ["BR_KICKMOBILE"] = true,
}
if getrawmetatable and setreadonly and newcclosure then
    pcall(function()
        local grm = getrawmetatable(game)
        if grm and grm.__namecall then
            setreadonly(grm, false)
            local old = grm.__namecall
            grm.__namecall = newcclosure(function(self, ...)
                if _G.AntiCheatBlock then
                    local args = {...}
                    if blockedRemotes[tostring(args[1])] then return end
                end
                return old(self, ...)
            end)
            setreadonly(grm, true)
            antiCheatHooked = true
        end
    end)
end

-- ============================================================
-- BLOCO 2: CombatFramework A/B — do kayfruits
-- ============================================================
pcall(function()
    local cf = Rep:FindFirstChild("CombatFramework")
    local rigLib = cf and cf:FindFirstChild("RigLib")
    if rigLib then
        local modA = require(rigLib)
        if type(modA) == "table" and modA.wrapAttackAnimationAsync then
            env.A = modA.wrapAttackAnimationAsync
        end
    end
end)
pcall(function()
    local ps = LP:FindFirstChild("PlayerScripts") or LP:WaitForChild("PlayerScripts", 5)
    local cfClient = ps and ps:FindFirstChild("CombatFramework")
    local particle = cfClient and cfClient:FindFirstChild("Particle")
    if particle then
        local modB = require(particle)
        if type(modB) == "table" and modB.play then
            env.B = modB.play
        end
    end
end)

-- ============================================================
-- BLOCO 3: FFLAGS (Report Screenshot) — do kayfruits
-- ============================================================
_G.setfflag = true
local hasSetFFlag = type(setfflag) == "function"
local fflagRunning = true
task.spawn(function()
    while fflagRunning do
        if _G.setfflag and hasSetFFlag then
            pcall(setfflag, "AbuseReportScreenshot", "False")
            pcall(setfflag, "AbuseReportScreenshotPercentage", "0")
        end
        task.wait()
    end
end)

-- ============================================================
-- BLOCO 4: SAFE FARM — do kayfruits
-- ============================================================
_G.SafeFarm = true
local safeFarmRunning = true
local charUnsafeScripts = {
    ["General"] = true, ["Shiftlock"] = true, ["FallDamage"] = true,
    ["4444"] = true, ["CamBob"] = true, ["JumpCD"] = true,
    ["Looking"] = true, ["Run"] = true,
}
local playerScriptsUnsafe = {
    ["RobloxMotor6DBugFix"] = true, ["Clans"] = true, ["Codes"] = true,
    ["CustomForceField"] = true, ["MenuBloodSp"] = true, ["PlayerList"] = true,
}
task.spawn(function()
    while safeFarmRunning do
        if _G.SafeFarm then
            pcall(function()
                local c = LP.Character
                if c then
                    for _, v in ipairs(c:GetDescendants()) do
                        if v:IsA("LocalScript") and charUnsafeScripts[v.Name] then v:Destroy() end
                    end
                end
            end)
            pcall(function()
                local ps = LP:FindFirstChild("PlayerScripts")
                if ps then
                    for _, v in ipairs(ps:GetDescendants()) do
                        if v:IsA("LocalScript") and playerScriptsUnsafe[v.Name] then v:Destroy() end
                    end
                end
            end)
        else
            pcall(function() LP:Kick("Please don't turn off safe farm if you don't want to get banned") end)
            break
        end
        task.wait()
    end
end)

-- ============================================================
-- BLOCO 5: Detecção de mundo
-- ============================================================
local World1, World2, World3 = false, false, false
if game.PlaceId == 2753915549 then World1 = true
elseif game.PlaceId == 4442272183 then World2 = true
elseif game.PlaceId == 7449423635 then World3 = true
end

-- ============================================================
-- BLOCO 6: Variáveis de configuração
-- ============================================================
local FarmOn, QuestOn, AutoPirates, AutoClickNear = false, true, true, true
local Speed, Height, Cruise = 200, 10, 60
local AttackRange = 110
local ClickRange = 85
local Weapon = "Melee"
local Token = 0
local cur
local noclipC, idleC, autoClickC

-- ============================================================
-- BLOCO 7: Utilitários gerais
-- ============================================================
local function Log(m) print("[KAY BF]", m) pcall(function() KayUI:Notify("KAY BF", tostring(m), 2.5) end) end
local function root() local c = LP.Character return c and c:FindFirstChild"HumanoidRootPart" end
local function hum() local c = LP.Character return c and c:FindFirstChildOfClass"Humanoid" end
local function CommF(...) return Rep.Remotes.CommF_:InvokeServer(...) end
local function level() local ok, v = pcall(function() return LP.Data.Level.Value end) return ok and v or 1 end
local function isnil(thing) return (thing == nil) end
local function round(n) return math.floor(tonumber(n) + 0.5) end
local Number = math.random(1, 1000000)

idleC = LP.Idled:Connect(function()
    pcall(function() VU:CaptureController() VU:ClickButton2(Vector2.new()) end)
end)

if AutoPirates then
    pcall(function() CommF("SetTeam", "Pirates") end)
end

-- ============================================================
-- BLOCO 8: Remotes de ataque
-- ============================================================
local net = Rep:FindFirstChild("Modules") and Rep.Modules:FindFirstChild("Net")
local registerAttack = net and (net:FindFirstChild("RE/RegisterAttack") or net:FindFirstChild("RegisterAttack"))
local registerHit = net and (net:FindFirstChild("RE/RegisterHit") or net:FindFirstChild("RegisterHit"))

local styles = {
    ["combat"] = true, ["dark step"] = true, ["black leg"] = true,
    ["electric"] = true, ["water kung fu"] = true, ["dragon breath"] = true,
    ["superhuman"] = true, ["death step"] = true, ["sharkman karate"] = true,
    ["electric claw"] = true, ["dragon talon"] = true, ["godhuman"] = true,
    ["sanguine art"] = true,
}
local function isMeleeTool(tool)
    if not tool or not tool:IsA("Tool") then return false end
    if styles[tool.Name:lower()] then return true end
    local category = tostring(tool:GetAttribute("WeaponType") or tool.ToolTip or ""):lower()
    return category == "melee" or category == "fighting style" or tool.ToolTip == "Melee"
end

-- ============================================================
-- BLOCO 9: Coordenadas (JSON)
-- ============================================================
local CFILE = "KayBlox_Coordenadas.json"
local function readC()
    local r = {}
    pcall(function()
        if isfile and isfile(CFILE) then
            local d = HS:JSONDecode(readfile(CFILE))
            if type(d.Coordinates) == "table" then r = d.Coordinates end
        end
    end)
    return r
end
local function coordOf(name)
    for _, e in ipairs(readC()) do
        if e.PlaceId == game.PlaceId and e.Name == name then return Vector3.new(e.X, e.Y, e.Z) end
    end
end
local function saveCoord(name, pos, cf)
    local l = readC()
    local found
    for _, e in ipairs(l) do
        if e.PlaceId == game.PlaceId and e.Name == name then
            e.X, e.Y, e.Z, e.CFrame = pos.X, pos.Y, pos.Z, {cf:GetComponents()}
            found = true
            break
        end
    end
    if not found then
        local gn = "Blox Fruits"
        pcall(function() gn = S"MarketplaceService":GetProductInfo(game.PlaceId).Name end)
        l[#l + 1] = {
            Name = name, GameName = gn, PlaceId = game.PlaceId, GameId = game.GameId,
            X = pos.X, Y = pos.Y, Z = pos.Z, CFrame = {cf:GetComponents()},
            Source = "KayBF", Date = os.date("%Y-%m-%d %H:%M:%S")
        }
    end
    if not writefile then return false end
    return pcall(writefile, CFILE, HS:JSONEncode{Version = 1, Coordinates = l})
end

-- ============================================================
-- BLOCO 10: Movimento — noclip, tween leg, flyTo
-- ============================================================
local function noclip(on)
    if noclipC then noclipC:Disconnect() noclipC = nil end
    if not on then return end
    noclipC = RS.Stepped:Connect(function()
        local c = LP.Character if not c then return end
        for _, p in ipairs(c:GetDescendants()) do if p:IsA"BasePart" then p.CanCollide = false end end
        local r = c:FindFirstChild"HumanoidRootPart"
        if r then r.AssemblyLinearVelocity = Vector3.zero r.AssemblyAngularVelocity = Vector3.zero end
    end)
end

local function leg(pos, tk)
    local r = root() if not r then return false end
    local d = (r.Position - pos).Magnitude if d < 1 then return true end
    local tw = TweenService:Create(r, TweenInfo.new(d / Speed, Enum.EasingStyle.Linear), {CFrame = CFrame.new(pos) * r.CFrame.Rotation})
    local done = false
    local c = tw.Completed:Connect(function() done = true end)
    tw:Play()
    while not done do
        if tk ~= Token or not r.Parent then tw:Cancel() c:Disconnect() return false end
        task.wait()
    end
    c:Disconnect()
    return true
end

local function flyTo(p)
    local tk = Token local r = root() if not r then return false end
    if (r.Position - p).Magnitude < 150 then return leg(p, tk) end
    local cr = math.max(r.Position.Y, p.Y) + Cruise
    return leg(Vector3.new(r.Position.X, cr, r.Position.Z), tk)
        and leg(Vector3.new(p.X, cr, p.Z), tk)
        and leg(p, tk)
end

-- ============================================================
-- BLOCO 11: Quests (auto-read + fallback)
-- ============================================================
local QDB = {}
pcall(function()
    local Q = require(Rep.Quests)
    for qn, tiers in pairs(Q) do
        if type(tiers) == "table" then
            for idx, info in pairs(tiers) do
                if type(info) == "table" and type(info.Task) == "table" and tonumber(info.LevelReq) then
                    for mob, cnt in pairs(info.Task) do
                        if type(cnt) == "number" and cnt > 1 then
                            QDB[#QDB + 1] = {Quest = qn, Index = idx, Level = info.LevelReq, Mob = mob, Count = cnt}
                        end
                    end
                end
            end
        end
    end
    table.sort(QDB, function(a, b)
        if a.Level ~= b.Level then return a.Level < b.Level end
        return a.Quest < b.Quest
    end)
end)

local FallbackQuests = {
    sea1 = {
        {Level = 1, Mob = "Bandit", Quest = "BanditQuest1", Index = 1, Pos = Vector3.new(1045.96, 27.00, 1560.82)},
        {Level = 10, Mob = "Monkey", Quest = "JungleQuest", Index = 1, Pos = Vector3.new(-1448.51, 67.85, 11.46)},
        {Level = 15, Mob = "Gorilla", Quest = "JungleQuest", Index = 2, Pos = Vector3.new(-1129.88, 40.46, -525.42)},
        {Level = 30, Mob = "Pirate", Quest = "BuggyQuest1", Index = 1, Pos = Vector3.new(-1103.51, 13.75, 3896.09)},
        {Level = 40, Mob = "Brute", Quest = "BuggyQuest1", Index = 2, Pos = Vector3.new(-1140.08, 14.80, 4322.92)},
        {Level = 60, Mob = "Desert Bandit", Quest = "DesertQuest", Index = 1, Pos = Vector3.new(924.79, 6.44, 4481.58)},
        {Level = 75, Mob = "Desert Officer", Quest = "DesertQuest", Index = 2, Pos = Vector3.new(1608.28, 8.61, 4371.00)},
        {Level = 90, Mob = "Snow Bandit", Quest = "SnowQuest", Index = 1, Pos = Vector3.new(1354.34, 87.27, -1393.94)},
        {Level = 100, Mob = "Snowman", Quest = "SnowQuest", Index = 2, Pos = Vector3.new(1201.64, 144.57, -1550.06)},
        {Level = 120, Mob = "Chief Petty Officer", Quest = "MarineQuest2", Index = 1, Pos = Vector3.new(-4881.23, 22.65, 4273.75)},
        {Level = 150, Mob = "Sky Bandit", Quest = "SkyQuest", Index = 1, Pos = Vector3.new(-4953.20, 295.74, -2899.22)},
        {Level = 175, Mob = "Dark Master", Quest = "SkyQuest", Index = 2, Pos = Vector3.new(-5259.84, 391.39, -2229.03)},
        {Level = 190, Mob = "Prisoner", Quest = "PrisonerQuest", Index = 1, Pos = Vector3.new(5098.97, -0.32, 474.23)},
        {Level = 210, Mob = "Dangerous Prisoner", Quest = "PrisonerQuest", Index = 2, Pos = Vector3.new(5654.56, 15.63, 866.29)},
        {Level = 250, Mob = "Toga Warrior", Quest = "ColosseumQuest", Index = 1, Pos = Vector3.new(-1820.21, 51.68, -2740.66)},
        {Level = 275, Mob = "Gladiator", Quest = "ColosseumQuest", Index = 2, Pos = Vector3.new(-1292.83, 56.38, -3339.03)},
        {Level = 300, Mob = "Military Soldier", Quest = "MagmaQuest", Index = 1, Pos = Vector3.new(-5411.16, 11.08, 8454.29)},
        {Level = 325, Mob = "Military Spy", Quest = "MagmaQuest", Index = 2, Pos = Vector3.new(-5802.86, 86.26, 8828.85)},
        {Level = 375, Mob = "Fishman Warrior", Quest = "FishmanQuest", Index = 1, Pos = Vector3.new(60878.30, 18.48, 1543.75)},
        {Level = 400, Mob = "Fishman Commando", Quest = "FishmanQuest", Index = 2, Pos = Vector3.new(61922.63, 18.48, 1493.93)},
        {Level = 450, Mob = "God's Guard", Quest = "SkyExp1Quest", Index = 1, Pos = Vector3.new(-4710.04, 845.27, -1927.30)},
        {Level = 475, Mob = "Shanda", Quest = "SkyExp1Quest", Index = 2, Pos = Vector3.new(-7678.48, 5566.40, -497.21)},
        {Level = 525, Mob = "Royal Squad", Quest = "SkyExp2Quest", Index = 1, Pos = Vector3.new(-7624.25, 5658.13, -1467.35)},
        {Level = 550, Mob = "Royal Soldier", Quest = "SkyExp2Quest", Index = 2, Pos = Vector3.new(-7836.75, 5645.66, -1790.62)},
        {Level = 625, Mob = "Galley Pirate", Quest = "FountainQuest", Index = 1, Pos = Vector3.new(5551.02, 78.90, 3930.41)},
        {Level = 650, Mob = "Galley Captain", Quest = "FountainQuest", Index = 2, Pos = Vector3.new(5441.95, 42.50, 4950.09)},
    },
    sea2 = {
        {Level = 700, Mob = "Raider", Quest = "Area1Quest", Index = 1, Pos = Vector3.new(-728.32, 52.77, 2345.77)},
        {Level = 725, Mob = "Mercenary", Quest = "Area1Quest", Index = 2, Pos = Vector3.new(-1004.32, 80.15, 1424.61)},
        {Level = 775, Mob = "Swan Pirate", Quest = "Area2Quest", Index = 1, Pos = Vector3.new(1068.66, 137.61, 1322.10)},
        {Level = 800, Mob = "Factory Staff", Quest = "Area2Quest", Index = 2, Pos = Vector3.new(73.07, 81.86, -27.47)},
        {Level = 875, Mob = "Marine Lieutenant", Quest = "MarineQuest3", Index = 1, Pos = Vector3.new(-2821.37, 75.89, -3070.08)},
        {Level = 900, Mob = "Marine Captain", Quest = "MarineQuest3", Index = 2, Pos = Vector3.new(-1861.23, 80.17, -3254.69)},
        {Level = 950, Mob = "Zombie", Quest = "ZombieQuest", Index = 1, Pos = Vector3.new(-5657.77, 78.96, -928.68)},
        {Level = 975, Mob = "Vampire", Quest = "ZombieQuest", Index = 2, Pos = Vector3.new(-6037.66, 32.18, -1340.65)},
        {Level = 1000, Mob = "Snow Trooper", Quest = "SnowMountainQuest", Index = 1, Pos = Vector3.new(549.14, 427.38, -5563.69)},
        {Level = 1050, Mob = "Winter Warrior", Quest = "SnowMountainQuest", Index = 2, Pos = Vector3.new(1142.74, 475.63, -5199.41)},
        {Level = 1100, Mob = "Lab Subordinate", Quest = "IceSideQuest", Index = 1, Pos = Vector3.new(-5707.47, 15.95, -4513.39)},
        {Level = 1125, Mob = "Horned Warrior", Quest = "IceSideQuest", Index = 2, Pos = Vector3.new(-6341.36, 15.95, -5723.16)},
        {Level = 1175, Mob = "Magma Ninja", Quest = "FireSideQuest", Index = 1, Pos = Vector3.new(-5449.67, 76.65, -5808.20)},
        {Level = 1200, Mob = "Lava Pirate", Quest = "FireSideQuest", Index = 2, Pos = Vector3.new(-5213.33, 49.73, -4701.45)},
        {Level = 1250, Mob = "Ship Deckhand", Quest = "ShipQuest1", Index = 1, Pos = Vector3.new(1206.06, 149.57, 33092.49)},
        {Level = 1275, Mob = "Ship Engineer", Quest = "ShipQuest1", Index = 2, Pos = Vector3.new(1036.78, 64.28, 33074.14)},
        {Level = 1300, Mob = "Ship Steward", Quest = "ShipQuest2", Index = 1, Pos = Vector3.new(1006.88, 149.01, 33366.95)},
        {Level = 1325, Mob = "Ship Officer", Quest = "ShipQuest2", Index = 2, Pos = Vector3.new(1182.53, 204.90, 33445.61)},
        {Level = 1350, Mob = "Arctic Warrior", Quest = "FrostQuest", Index = 1, Pos = Vector3.new(5966.24, 62.97, -6179.38)},
        {Level = 1375, Mob = "Snow Lurker", Quest = "FrostQuest", Index = 2, Pos = Vector3.new(5407.07, 69.19, -6880.88)},
        {Level = 1425, Mob = "Sea Soldier", Quest = "ForgottenQuest", Index = 1, Pos = Vector3.new(-2898.78, 27.01, -9776.41)},
        {Level = 1450, Mob = "Water Fighter", Quest = "ForgottenQuest", Index = 2, Pos = Vector3.new(-3309.07, 325.17, -10422.44)},
    },
    sea3 = {
        {Level = 1500, Mob = "Pirate Millionaire", Quest = "PiratePortQuest", Index = 1, Pos = Vector3.new(-246.00, 47.31, 5584.10)},
        {Level = 1525, Mob = "Pistol Billionaire", Quest = "PiratePortQuest", Index = 2, Pos = Vector3.new(-187.33, 86.24, 6013.51)},
        {Level = 1575, Mob = "Dragon Crew Warrior", Quest = "DragonCrewQuest", Index = 1, Pos = Vector3.new(7014.84, 196.36, -1024.29)},
        {Level = 1600, Mob = "Dragon Crew Archer", Quest = "DragonCrewQuest", Index = 2, Pos = Vector3.new(6792.60, 535.42, 454.47)},
        {Level = 1625, Mob = "Hydra Enforcer", Quest = "VenomCrewQuest", Index = 1, Pos = Vector3.new(4704.02, 1043.86, 679.61)},
        {Level = 1650, Mob = "Venomous Assailant", Quest = "VenomCrewQuest", Index = 2, Pos = Vector3.new(4731.27, 1090.17, 1078.17)},
        {Level = 1700, Mob = "Marine Commodore", Quest = "MarineTreeIsland", Index = 1, Pos = Vector3.new(2286.00, 73.13, -7159.80)},
        {Level = 1725, Mob = "Marine Rear Admiral", Quest = "MarineTreeIsland", Index = 2, Pos = Vector3.new(3656.77, 160.52, -7001.59)},
        {Level = 1775, Mob = "Fishman Raider", Quest = "DeepForestIsland3", Index = 1, Pos = Vector3.new(-10407.52, 331.76, -8368.51)},
        {Level = 1825, Mob = "Forest Pirate", Quest = "DeepForestIsland", Index = 1, Pos = Vector3.new(-13274.47, 332.37, -7769.58)},
        {Level = 1850, Mob = "Mythological Pirate", Quest = "DeepForestIsland", Index = 2, Pos = Vector3.new(-13680.60, 501.08, -6991.18)},
        {Level = 1900, Mob = "Jungle Pirate", Quest = "DeepForestIsland2", Index = 1, Pos = Vector3.new(-12256.16, 331.73, -10485.83)},
        {Level = 1925, Mob = "Musketeer Pirate", Quest = "DeepForestIsland2", Index = 2, Pos = Vector3.new(-13457.90, 391.54, -9859.17)},
        {Level = 1975, Mob = "Reborn Skeleton", Quest = "HauntedQuest1", Index = 1, Pos = Vector3.new(-8763.72, 165.72, 6159.86)},
        {Level = 2000, Mob = "Living Zombie", Quest = "HauntedQuest1", Index = 2, Pos = Vector3.new(-10144.13, 138.62, 5838.08)},
        {Level = 2025, Mob = "Demonic Soul", Quest = "HauntedQuest2", Index = 1, Pos = Vector3.new(-9505.87, 172.10, 6158.99)},
        {Level = 2050, Mob = "Posessed Mummy", Quest = "HauntedQuest2", Index = 2, Pos = Vector3.new(-9582.02, 6.25, 6205.47)},
        {Level = 2075, Mob = "Peanut Scout", Quest = "NutsIslandQuest", Index = 1, Pos = Vector3.new(-2143.24, 47.72, -10029.99)},
        {Level = 2100, Mob = "Peanut President", Quest = "NutsIslandQuest", Index = 2, Pos = Vector3.new(-1859.35, 38.10, -10422.42)},
        {Level = 2125, Mob = "Ice Cream Chef", Quest = "IceCreamIslandQuest", Index = 1, Pos = Vector3.new(-872.24, 65.81, -10919.95)},
        {Level = 2150, Mob = "Ice Cream Commander", Quest = "IceCreamIslandQuest", Index = 2, Pos = Vector3.new(-558.06, 112.04, -11290.77)},
        {Level = 2200, Mob = "Cookie Crafter", Quest = "CakeQuest1", Index = 1, Pos = Vector3.new(-2374.13, 37.79, -12125.30)},
        {Level = 2225, Mob = "Cake Guard", Quest = "CakeQuest1", Index = 2, Pos = Vector3.new(-1598.30, 43.77, -12244.58)},
        {Level = 2250, Mob = "Baking Staff", Quest = "CakeQuest2", Index = 1, Pos = Vector3.new(-1887.80, 77.61, -12998.35)},
        {Level = 2275, Mob = "Head Baker", Quest = "CakeQuest2", Index = 2, Pos = Vector3.new(-2216.18, 82.88, -12869.29)},
        {Level = 2300, Mob = "Cocoa Warrior", Quest = "ChocQuest1", Index = 1, Pos = Vector3.new(-21.55, 80.57, -12352.38)},
        {Level = 2325, Mob = "Chocolate Bar Battler", Quest = "ChocQuest1", Index = 2, Pos = Vector3.new(582.59, 77.18, -12463.16)},
        {Level = 2350, Mob = "Sweet Thief", Quest = "ChocQuest2", Index = 1, Pos = Vector3.new(165.18, 76.05, -12600.83)},
        {Level = 2375, Mob = "Candy Rebel", Quest = "ChocQuest2", Index = 2, Pos = Vector3.new(134.86, 77.24, -12876.54)},
        {Level = 2400, Mob = "Candy Pirate", Quest = "CandyQuest1", Index = 1, Pos = Vector3.new(-1310.50, 26.01, -14562.40)},
        {Level = 2450, Mob = "Isle Outlaw", Quest = "TikiQuest1", Index = 1, Pos = Vector3.new(-16303.14, 188.16, -268.92)},
        {Level = 2475, Mob = "Island Boy", Quest = "TikiQuest1", Index = 2, Pos = Vector3.new(-16303.14, 188.16, -268.92)},
        {Level = 2525, Mob = "Isle Champion", Quest = "TikiQuest2", Index = 2, Pos = Vector3.new(-16748.46, 94.38, 1129.71)},
        {Level = 2550, Mob = "Serpent Hunter", Quest = "TikiQuest3", Index = 1, Pos = Vector3.new(-16959.27, 110.61, 1669.60)},
        {Level = 2600, Mob = "Reef Bandit", Quest = "SubmergedQuest1", Index = 1, Pos = Vector3.new(11106, -2058, 9154)},
        {Level = 2625, Mob = "Coral Pirate", Quest = "SubmergedQuest1", Index = 2, Pos = Vector3.new(10655, -2018, 9254)},
        {Level = 2650, Mob = "Sea Chanter", Quest = "SubmergedQuest2", Index = 1, Pos = Vector3.new(10699, -1988, 9995)},
        {Level = 2675, Mob = "Ocean Prophet", Quest = "SubmergedQuest2", Index = 2, Pos = Vector3.new(11110, -1950, 10128)},
        {Level = 2700, Mob = "Grand Devotee", Quest = "SubmergedQuest3", Index = 2, Pos = Vector3.new(9577, -1928, 9936)},
    }
}

local function currentSeaKey()
    if World1 then return "sea1" end
    if World2 then return "sea2" end
    if World3 then return "sea3" end
    return ({
        [2753915549] = "sea1", [85211729168715] = "sea1",
        [4442272183] = "sea2", [79091703265657] = "sea2",
        [7449423635] = "sea3", [100117331123089] = "sea3",
    })[game.PlaceId]
end

local function mobMatches(modelName, mobName)
    local prefix = mobName .. " ["
    return modelName == mobName or modelName:find(mobName, 1, true) ~= nil or modelName:sub(1, #prefix) == prefix
end

local function spawnsFolder()
    local o = WS:FindFirstChild"_WorldOrigin"
    return o and o:FindFirstChild"EnemySpawns"
end

local function spawnPos(mob, from)
    local f = spawnsFolder()
    local best, bd
    if f then
        for _, p in ipairs(f:GetChildren()) do
            if p.Name:find(mob, 1, true) then
                local pos = p:IsA"BasePart" and p.Position or p:IsA"Model" and p:GetPivot().Position
                if pos then
                    local d = (pos - from).Magnitude
                    if not bd or d < bd then best, bd = pos, d end
                end
            end
        end
    end
    if best then return best end
    local sk = currentSeaKey()
    if sk and FallbackQuests[sk] then
        for _, fq in ipairs(FallbackQuests[sk]) do
            if fq.Mob == mob and fq.Pos then return fq.Pos end
        end
    end
    return nil
end

local function aliveMob(mob, from)
    local E = WS:FindFirstChild"Enemies" if not E then return nil end
    local best, bd
    for _, m in ipairs(E:GetChildren()) do
        local h, r = m:FindFirstChildOfClass"Humanoid", m:FindFirstChild"HumanoidRootPart"
        if h and r and h.Health > 0 and mobMatches(m.Name, mob) then
            local d = (r.Position - from).Magnitude
            if not bd or d < bd then best, bd = m, d end
        end
    end
    return best
end

local function hasAnyMobNear(originPos, maxDist)
    local E = WS:FindFirstChild"Enemies" if not E then return false end
    for _, m in ipairs(E:GetChildren()) do
        if m:IsA"Model" then
            local h, r = m:FindFirstChildOfClass"Humanoid", m:FindFirstChild"HumanoidRootPart"
            if h and r and h.Health > 0 and (r.Position - originPos).Magnitude <= maxDist then
                return true
            end
        end
    end
    return false
end

local memo = {}
local function available(mob, from)
    local m = memo[mob]
    if m and os.clock() - m[2] < 20 then return m[1] end
    local ok = spawnPos(mob, from) ~= nil or aliveMob(mob, from) ~= nil
    memo[mob] = {ok, os.clock()}
    return ok
end

local function pickQuest(lvl, from)
    local best
    for _, q in ipairs(QDB) do
        if q.Level <= lvl and available(q.Mob, from) then best = q end
    end
    if best then return best end
    local sk = currentSeaKey()
    if sk and FallbackQuests[sk] then
        for _, fq in ipairs(FallbackQuests[sk]) do
            if fq.Level <= lvl then best = fq end
        end
    end
    return best
end

local function questVisible()
    local ok, v = pcall(function() return LP.PlayerGui.Main.Quest.Visible end)
    return ok and v
end

local function questText()
    local ok, t = pcall(function()
        local s = ""
        for _, d in ipairs(LP.PlayerGui.Main.Quest:GetDescendants()) do
            if d:IsA"TextLabel" then s = s .. d.Text .. " " end
        end
        return s
    end)
    return ok and t or ""
end

local function hasQuest(q)
    return questVisible() and questText():lower():find(q.Mob:lower(), 1, true) ~= nil
end

local warned = {}
local function startQuest(q)
    pcall(CommF, "StartQuest", q.Quest, q.Index)
    task.wait(1)
    if hasQuest(q) then return true end
    local p = coordOf("Quest:" .. q.Quest) or q.Pos
    if p then
        flyTo(p + Vector3.new(0, 3, 0))
        task.wait(.3)
        pcall(CommF, "StartQuest", q.Quest, q.Index)
        task.wait(1)
        return hasQuest(q)
    end
    if not warned[q.Quest] then
        warned[q.Quest] = true
        Log("Sem NPC salvo p/ " .. q.Quest .. ": fique ao lado do NPC e use 'Salvar NPC da quest atual'.")
    end
    return false
end

-- ============================================================
-- BLOCO 12: Combate (equip, click, hitbox, attack)
-- ============================================================
local function equip()
    local c = LP.Character if not c then return end
    local equipped = c:FindFirstChildOfClass"Tool"
    if equipped then
        if Weapon == "Melee" and isMeleeTool(equipped) then return end
        if equipped.ToolTip == Weapon then return end
    end
    local bag = LP:FindFirstChildOfClass"Backpack"
    if not bag then return end
    local choice
    for _, t in ipairs(bag:GetChildren()) do
        if t:IsA"Tool" then
            local match = (Weapon == "Melee" and isMeleeTool(t)) or (t.ToolTip == Weapon)
            if match then
                choice = t
                if Weapon == "Melee" and t.Name:lower() == "combat" then break end
                if Weapon ~= "Melee" then break end
            end
        end
    end
    if choice then
        local h = hum()
        if h then h:EquipTool(choice) end
    end
end

local function click()
    pcall(function()
        if VIM then
            local vp = WS.CurrentCamera and WS.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
            local cx, cy = math.floor(vp.X * 0.5), math.floor(vp.Y * 0.5)
            VIM:SendMouseButtonEvent(cx, cy, 0, true, game, 1)
            task.wait(0.02)
            VIM:SendMouseButtonEvent(cx, cy, 0, false, game, 1)
            return
        end
        local cf = WS.CurrentCamera.CFrame
        VU:Button1Down(Vector2.new(1280, 672), cf)
        task.wait(0.02)
        VU:Button1Up(Vector2.new(1280, 672), cf)
    end)
end

local function hitNearbyMobs(mobName, originPos, maxRange)
    local E = WS:FindFirstChild"Enemies"
    if not E or not registerAttack or not registerHit then return false end
    local hits, primary, closest = {}, nil, math.huge
    for _, enemy in ipairs(E:GetChildren()) do
        if enemy:IsA"Model" then
            local eh = enemy:FindFirstChildOfClass"Humanoid"
            local er = enemy:FindFirstChild"HumanoidRootPart"
            if eh and er and eh.Health > 0 then
                local dist = (er.Position - originPos).Magnitude
                local sameOrClose = (mobName and mobMatches(enemy.Name, mobName) and dist <= maxRange) or (dist <= math.min(maxRange, 45))
                if sameOrClose then
                    if dist < closest then
                        closest = dist
                        primary = enemy:FindFirstChild"Head" or er
                    end
                    for _, part in ipairs(enemy:GetChildren()) do
                        if part:IsA"BasePart" then
                            hits[#hits + 1] = {enemy, part}
                        end
                    end
                end
            end
        end
    end
    if primary and #hits > 0 then
        pcall(function()
            registerAttack:FireServer(0.0001)
            registerHit:FireServer(primary, hits)
        end)
        return true
    end
    return false
end

local function effectiveHeight(mobPos, playerPos)
    local maxSafe = math.max(6, math.min(Height, AttackRange * 0.45))
    if math.abs(playerPos.Y - mobPos.Y) > AttackRange * 0.65 then
        return math.min(maxSafe, 10)
    end
    return maxSafe
end

local function attack(mob, tk)
    local h, mr = mob:FindFirstChildOfClass"Humanoid", mob:FindFirstChild"HumanoidRootPart"
    if not (h and mr) then return end
    equip()
    local r = root() if not r then return end
    local safeH = effectiveHeight(mr.Position, r.Position)
    if (r.Position - mr.Position).Magnitude > safeH + 25 then
        flyTo(mr.Position + Vector3.new(0, safeH, 0))
    end
    local t0 = os.clock()
    while FarmOn and tk == Token and mob.Parent and h.Health > 0 and mr.Parent and os.clock() - t0 < 60 do
        r = root() if not r then return end
        local ch = effectiveHeight(mr.Position, r.Position)
        local p = mr.Position + Vector3.new(0, ch, 0)
        r.CFrame = CFrame.new(p, mr.Position)
        r.AssemblyLinearVelocity = Vector3.zero
        local tool = LP.Character and LP.Character:FindFirstChildOfClass"Tool"
        local dist = (mr.Position - r.Position).Magnitude
        if Weapon == "Melee" and isMeleeTool(tool) then
            hitNearbyMobs(mob.Name, r.Position, math.max(AttackRange, dist + 25))
        end
        if dist <= math.max(ClickRange, AttackRange) then
            click()
        end
        task.wait(.06)
    end
end

-- ============================================================
-- BLOCO 13: Auto click global
-- ============================================================
local lastAutoClick = 0
autoClickC = RS.Heartbeat:Connect(function()
    if not AutoClickNear then return end
    local now = os.clock()
    if now - lastAutoClick < 0.09 then return end
    local r = root()
    local c = LP.Character
    local tool = c and c:FindFirstChildOfClass"Tool"
    if not r or not tool then return end
    local checkDist = math.max(ClickRange, AttackRange * 0.85)
    if hasAnyMobNear(r.Position, checkDist) then
        lastAutoClick = now
        if isMeleeTool(tool) then
            hitNearbyMobs(nil, r.Position, AttackRange)
        end
        click()
    end
end)

-- ============================================================
-- BLOCO 14: Loop principal de farm
-- ============================================================
local status = Tab:AddLabel"Parado."
local function st(t) status.Text = t end

local function step()
    local r = root()
    local h = hum()
    if not r or not h or h.Health <= 0 then st("Aguardando personagem...") task.wait(1) return end
    h.PlatformStand = true
    local lvl = level()
    local q = pickQuest(lvl, r.Position)
    if not q then st("Lv " .. lvl .. " | nenhuma quest compatível (use DIAGNÓSTICO)") task.wait(3) return end
    cur = q
    if QuestOn and not hasQuest(q) then
        st("Lv " .. lvl .. " | aceitando " .. q.Quest .. "...")
        if questVisible() then pcall(CommF, "AbandonQuest") task.wait(.5) end
        startQuest(q)
    end
    local mob = aliveMob(q.Mob, r.Position)
    if mob then
        st(("Lv %d | %s | atacando %s"):format(lvl, q.Quest, q.Mob))
        attack(mob, Token)
    else
        local sp = spawnPos(q.Mob, r.Position)
        if sp then
            st(("Lv %d | indo à área de %s"):format(lvl, q.Mob))
            local tk = Token
            local hoverH = math.min(Height + 5, math.max(8, AttackRange * 0.45))
            flyTo(sp + Vector3.new(0, hoverH, 0))
            local t0 = os.clock()
            while FarmOn and tk == Token and os.clock() - t0 < 4 and not aliveMob(q.Mob, sp) do
                local rr = root()
                if rr then rr.CFrame = CFrame.new(sp + Vector3.new(0, hoverH, 0)) end
                task.wait(.2)
            end
        else
            st("Sem spawn de " .. q.Mob .. " — aguardando")
            task.wait(2)
        end
    end
end

local function stop()
    FarmOn = false
    Token += 1
    noclip(false)
    local h = hum()
    if h then h.PlatformStand = false end
    st("Parado.")
end

local function start()
    if FarmOn then return end
    if AutoPirates then pcall(function() CommF("SetTeam", "Pirates") end) end
    FarmOn = true
    Token += 1
    noclip(true)
    task.spawn(function()
        while FarmOn do
            local ok, e = pcall(step)
            if not ok then Log("Erro: " .. tostring(e)) task.wait(2) end
            task.wait(.1)
        end
    end)
end

env.KayBloxAutoFarmStop = function()
    stop()
    fflagRunning = false
    safeFarmRunning = false
    if idleC then idleC:Disconnect() idleC = nil end
    if autoClickC then autoClickC:Disconnect() autoClickC = nil end
    env.KayBloxAutoFarmStop = nil
end

-- ============================================================
-- BLOCO 15: FUNÇÕES EXTRAS DO KAYFRUITS
-- ============================================================

-- InfAb (Infinitas Abilities via ParticleEmitter "Agility")
function InfAb()
    local hrp = root()
    if not hrp then return end
    if _G.InfAbility then
        if not hrp:FindFirstChild("Agility") then
            local inf = Instance.new("ParticleEmitter")
            inf.Acceleration = Vector3.new(0, 0, 0)
            inf.Archivable = true
            inf.Drag = 20
            inf.EmissionDirection = Enum.NormalId.Top
            inf.Enabled = true
            inf.Lifetime = NumberRange.new(0, 0)
            inf.LightInfluence = 0
            inf.LockedToPart = true
            inf.Name = "Agility"
            inf.Rate = 500
            inf.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 4)})
            inf.RotSpeed = NumberRange.new(9999, 99999)
            inf.Rotation = NumberRange.new(0, 0)
            inf.Speed = NumberRange.new(30, 30)
            inf.SpreadAngle = Vector2.new(0, 0, 0, 0)
            inf.Texture = ""
            inf.VelocityInheritance = 0
            inf.ZOffset = 2
            inf.Transparency = NumberSequence.new(0)
            inf.Color = ColorSequence.new(Color3.fromRGB(0, 0, 0), Color3.fromRGB(0, 0, 0))
            inf.Parent = hrp
        end
    else
        if hrp:FindFirstChild("Agility") then
            hrp:FindFirstChild("Agility"):Destroy()
        end
    end
end

-- Infinite Stamina
_G.InfiniteEnergy = false
local originalstam
local function infinitestam()
    local c = LP.Character
    if not c or not c:FindFirstChild("Energy") then return end
    originalstam = c.Energy.Value
    c.Energy.Changed:Connect(function()
        if _G.InfiniteEnergy and c and c:FindFirstChild("Energy") then
            c.Energy.Value = originalstam
        end
    end)
end
task.spawn(function()
    pcall(function()
        while task.wait(.1) do
            if _G.InfiniteEnergy then
                task.wait(0.1)
                local c = LP.Character
                if c and c:FindFirstChild("Energy") then
                    originalstam = c.Energy.Value
                    infinitestam()
                end
            end
        end
    end)
end)

-- No Dodge Cooldown
_G.nododgecool = false
function NoDodgeCool()
    if _G.nododgecool then
        for i, v in next, getgc() do
            local c = LP.Character
            if c and c:FindFirstChild("Dodge") then
                if typeof(v) == "function" and getfenv(v).script == c.Dodge then
                    for i2, v2 in next, getupvalues(v) do
                        if tostring(v2) == "0.1" then
                            repeat task.wait(.1)
                                pcall(setupvalue, v, i2, 0)
                            until not _G.nododgecool
                        end
                    end
                end
            end
        end
    end
end

-- Fly (voo por BodyPosition/BodyGyro com WASD)
_G.Fly = false
local function fly()
    local mouse = LP:GetMouse()
    local torso = root()
    if not torso then return end
    local speedSET = 25
    local keys = {a = false, d = false, w = false, s = false}
    local e1, e2
    local speed = 0
    local function startFly()
        local pos = Instance.new("BodyPosition", torso)
        local gyro = Instance.new("BodyGyro", torso)
        pos.Name = "EPIXPOS"
        pos.maxForce = Vector3.new(math.huge, math.huge, math.huge)
        pos.position = torso.Position
        gyro.maxTorque = Vector3.new(9e9, 9e9, 9e9)
        gyro.CFrame = torso.CFrame
        repeat
            task.wait()
            if LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") then
                LP.Character.Humanoid.PlatformStand = true
            end
            local new = gyro.CFrame - gyro.CFrame.p + pos.position
            if not keys.w and not keys.s and not keys.a and not keys.d then speed = 1 end
            if keys.w then
                new = new + workspace.CurrentCamera.CoordinateFrame.lookVector * speed
                speed = speed + speedSET
            end
            if keys.s then
                new = new - workspace.CurrentCamera.CoordinateFrame.lookVector * speed
                speed = speed + speedSET
            end
            if keys.d then new = new * CFrame.new(speed, 0, 0) speed = speed + speedSET end
            if keys.a then new = new * CFrame.new(-speed, 0, 0) speed = speed + speedSET end
            if speed > speedSET then speed = speedSET end
            pos.position = new.p
            if keys.w then
                gyro.CFrame = workspace.CurrentCamera.CoordinateFrame * CFrame.Angles(-math.rad(speed * 15), 0, 0)
            elseif keys.s then
                gyro.CFrame = workspace.CurrentCamera.CoordinateFrame * CFrame.Angles(math.rad(speed * 15), 0, 0)
            else
                gyro.CFrame = workspace.CurrentCamera.CoordinateFrame
            end
        until not _G.Fly
        if gyro then gyro:Destroy() end
        if pos then pos:Destroy() end
        if LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") then
            LP.Character.Humanoid.PlatformStand = false
        end
        speed = 0
    end
    e1 = mouse.KeyDown:Connect(function(key)
        if not torso or not torso.Parent then
            _G.Fly = false
            e1:Disconnect() e2:Disconnect() return
        end
        if key == "w" then keys.w = true
        elseif key == "s" then keys.s = true
        elseif key == "a" then keys.a = true
        elseif key == "d" then keys.d = true
        end
    end)
    e2 = mouse.KeyUp:Connect(function(key)
        if key == "w" then keys.w = false
        elseif key == "s" then keys.s = false
        elseif key == "a" then keys.a = false
        elseif key == "d" then keys.d = false
        end
    end)
    startFly()
end

-- Click simples (usado por AutoHaki e outros)
function Click()
    game:GetService'VirtualUser':CaptureController()
    game:GetService'VirtualUser':Button1Down(Vector2.new(1280, 672))
end

-- AutoHaki
function AutoHaki()
    local c = LP.Character
    if not c then return end
    if not c:FindFirstChild("HasBuso") then
        pcall(function() Rep.Remotes.CommF_:InvokeServer("Buso") end)
    end
end

-- UnEquipWeapon / EquipWeapon
function UnEquipWeapon(WeaponName)
    local c = LP.Character
    if c and c:FindFirstChild(WeaponName) then
        _G.NotAutoEquip = true
        task.wait(.5)
        c:FindFirstChild(WeaponName).Parent = LP.Backpack
        task.wait(.1)
        _G.NotAutoEquip = false
    end
end

function EquipWeapon(ToolSe)
    if not _G.NotAutoEquip then
        if LP.Backpack:FindFirstChild(ToolSe) then
            local Tool = LP.Backpack:FindFirstChild(ToolSe)
            task.wait(.1)
            local h = hum()
            if h then h:EquipTool(Tool) end
        end
    end
end

-- GetDistance
function GetDistance(target)
    local r = root()
    if not r then return 0 end
    return math.floor((target.Position - r.Position).Magnitude)
end

-- BTP (Teleporte se distância > 1500)
function BTP(p)
    pcall(function()
        local r = root()
        local h = hum()
        if not r or not h then return end
        if (p.Position - r.Position).Magnitude >= 1500 and not _G.Auto_Raid and h.Health > 0 then
            repeat task.wait()
                r.CFrame = p
                task.wait(.05)
                local head = LP.Character and LP.Character:FindFirstChild("Head")
                if head then head:Destroy() end
                r.CFrame = p
            until (p.Position - r.Position).Magnitude < 1500 and h.Health > 0
        end
    end)
end

-- TelePPlayer / TP1 / TP / topos / TPB / TPP
function TelePPlayer(P)
    local r = root()
    if r then r.CFrame = P end
end

function TP1(Pos)
    local r = root()
    if not r then return end
    local Distance = (Pos.Position - r.Position).Magnitude
    local h = hum()
    if h and h.Sit == true then h.Sit = false end
    local tween
    pcall(function()
        tween = TweenService:Create(r, TweenInfo.new(Distance / 210, Enum.EasingStyle.Linear), {CFrame = Pos})
    end)
    if tween then tween:Play() end
    if Distance <= 250 then
        if tween then tween:Cancel() end
        r.CFrame = Pos
    end
    if _G.StopTween == true then
        if tween then tween:Cancel() end
        _G.Clip = false
    end
end

function TP(Pos)
    local r = root()
    if not r then return end
    local Distance = (Pos.Position - r.Position).Magnitude
    local SpeedT
    if Distance < 10 then SpeedT = 20000
    elseif Distance < 25 then SpeedT = 10000
    elseif Distance < 50 then SpeedT = 5000
    elseif Distance < 150 then SpeedT = 2500
    elseif Distance < 250 then SpeedT = 1250
    elseif Distance < 500 then SpeedT = 625
    elseif Distance < 750 then SpeedT = 450
    elseif Distance >= 1000 then SpeedT = 370
    end
    TweenService:Create(r, TweenInfo.new(Distance / SpeedT, Enum.EasingStyle.Linear), {CFrame = Pos}):Play()
    _G.Clip = true
    task.wait(Distance / SpeedT)
    _G.Clip = false
end

function topos(Pos)
    local r = root()
    if not r then return end
    local Distance = (Pos.Position - r.Position).Magnitude
    local h = hum()
    if h and h.Sit == true then h.Sit = false end
    local tween
    pcall(function()
        tween = TweenService:Create(r, TweenInfo.new(Distance / 210, Enum.EasingStyle.Linear), {CFrame = Pos})
    end)
    if tween then tween:Play() end
    if Distance <= 250 then
        if tween then tween:Cancel() end
        r.CFrame = Pos
    end
    if _G.StopTween == true then
        if tween then tween:Cancel() end
        _G.Clip = false
    end
end

function TPB(CFgo)
    local boat = WS:FindFirstChild("Boats")
    local pb = boat and boat:FindFirstChild("PirateBrigade")
    local seat = pb and pb:FindFirstChild("VehicleSeat")
    if not seat then return end
    local info = TweenInfo.new((seat.CFrame.Position - CFgo.Position).Magnitude / 300, Enum.EasingStyle.Linear)
    local tween = TweenService:Create(seat, info, {CFrame = CFgo})
    tween:Play()
    return {Stop = function() tween:Cancel() end}
end

function TPP(CFgo)
    local c = LP.Character
    local r = root()
    if not c or not r then return end
    local h = c:WaitForChild("Humanoid")
    if h.Health <= 0 then
        repeat task.wait() until LP.Character and LP.Character:FindFirstChild("Humanoid") and LP.Character.Humanoid.Health > 0
        task.wait(7)
        return
    end
    local info = TweenInfo.new((r.Position - CFgo.Position).Magnitude / 325, Enum.EasingStyle.Linear)
    local tween = TweenService:Create(r, info, {CFrame = CFgo})
    tween:Play()
    return {Stop = function() tween:Cancel() end}
end

-- ToTargets (tween via parte "Root" oculta)
env.ToTargets = function(p)
    task.spawn(function()
        pcall(function()
            local r = root()
            if not r then return end
            if LP:DistanceFromCharacter(p.Position) <= 250 then
                r.CFrame = p
                return
            end
            if not LP.Character:FindFirstChild("Root") then
                local K = Instance.new("Part", LP.Character)
                K.Size = Vector3.new(1, 0.5, 1)
                K.Name = "Root"
                K.Anchored = true
                K.Transparency = 1
                K.CanCollide = false
                K.CFrame = r.CFrame * CFrame.new(0, 20, 0)
            end
            local U = (r.Position - p.Position).Magnitude
            local B = TweenInfo.new((p.Position - LP.Character.Root.Position).Magnitude / 300, Enum.EasingStyle.Linear)
            local ok, err = pcall(function()
                local q = TweenService:Create(LP.Character.Root, B, {CFrame = p})
                q:Play()
            end)
            if not ok then return err end
            LP.Character.Root.CFrame = r.CFrame
            if ok and LP.Character:FindFirstChild("Root") then
                pcall(function()
                    if (r.Position - p.Position).Magnitude >= 20 then
                        task.spawn(function()
                            pcall(function()
                                if (LP.Character.Root.Position - r.Position).Magnitude > 150 then
                                    LP.Character.Root.CFrame = r.CFrame
                                else
                                    r.CFrame = LP.Character.Root.CFrame
                                end
                            end)
                        end)
                    elseif (r.Position - p.Position).Magnitude >= 10 then
                        r.CFrame = p
                    else
                        r.CFrame = p
                    end
                end)
            end
        end)
    end)
end

-- Hop (server hop)
function Hop()
    local PlaceID = game.PlaceId
    local AllIDs = {}
    local foundAnything = ""
    local actualHour = os.date("!*t").hour
    local function TPReturner()
        local Site
        if foundAnything == "" then
            Site = HS:JSONDecode(game:HttpGet('https://games.roblox.com/v1/games/' .. PlaceID .. '/servers/Public?sortOrder=Asc&limit=100'))
        else
            Site = HS:JSONDecode(game:HttpGet('https://games.roblox.com/v1/games/' .. PlaceID .. '/servers/Public?sortOrder=Asc&limit=100&cursor=' .. foundAnything))
        end
        local ID = ""
        if Site.nextPageCursor and Site.nextPageCursor ~= "null" and Site.nextPageCursor ~= nil then
            foundAnything = Site.nextPageCursor
        end
        local num = 0
        for i, v in pairs(Site.data) do
            local Possible = true
            ID = tostring(v.id)
            if tonumber(v.maxPlayers) > tonumber(v.playing) then
                for _, Existing in pairs(AllIDs) do
                    if num ~= 0 then
                        if ID == tostring(Existing) then Possible = false end
                    else
                        if tonumber(actualHour) ~= tonumber(Existing) then
                            pcall(function()
                                AllIDs = {}
                                table.insert(AllIDs, actualHour)
                            end)
                        end
                    end
                    num = num + 1
                end
                if Possible == true then
                    table.insert(AllIDs, ID)
                    task.wait()
                    pcall(function()
                        task.wait()
                        game:GetService("TeleportService"):TeleportToPlaceInstance(PlaceID, ID, LP)
                    end)
                    task.wait(4)
                end
            end
        end
    end
    task.spawn(function()
        while task.wait() do
            pcall(function()
                TPReturner()
                if foundAnything ~= "" then TPReturner() end
            end)
        end
    end)
end

-- ESP: Island
_G.IslandESP = false
local function UpdateIslandESP()
    for i, v in pairs(WS:FindFirstChild("_WorldOrigin") and WS._WorldOrigin:FindFirstChild("Locations") and WS._WorldOrigin.Locations:GetChildren() or {}) do
        pcall(function()
            if _G.IslandESP then
                if v.Name ~= "Sea" then
                    if not v:FindFirstChild('NameEsp') then
                        local bill = Instance.new('BillboardGui', v)
                        bill.Name = 'NameEsp'
                        bill.ExtentsOffset = Vector3.new(0, 1, 0)
                        bill.Size = UDim2.new(1, 200, 1, 30)
                        bill.Adornee = v
                        bill.AlwaysOnTop = true
                        local name = Instance.new('TextLabel', bill)
                        name.Font = "GothamBold"
                        name.FontSize = "Size14"
                        name.TextWrapped = true
                        name.Size = UDim2.new(1, 0, 1, 0)
                        name.TextYAlignment = 'Top'
                        name.BackgroundTransparency = 1
                        name.TextStrokeTransparency = 0.5
                        name.TextColor3 = Color3.fromRGB(7, 236, 240)
                    else
                        local head = LP.Character and LP.Character:FindFirstChild("Head")
                        if head then
                            v['NameEsp'].TextLabel.Text = (v.Name .. '   \n' .. round((head.Position - v.Position).Magnitude / 3) .. ' Distance')
                        end
                    end
                end
            else
                if v:FindFirstChild('NameEsp') then v:FindFirstChild('NameEsp'):Destroy() end
            end
        end)
    end
end

-- ESP: Player
_G.ESPPlayer = false
local function UpdatePlayerChams()
    for i, v in pairs(Players:GetChildren()) do
        pcall(function()
            if not isnil(v.Character) then
                if _G.ESPPlayer then
                    if not isnil(v.Character.Head) and not v.Character.Head:FindFirstChild('NameEsp' .. Number) then
                        local bill = Instance.new('BillboardGui', v.Character.Head)
                        bill.Name = 'NameEsp' .. Number
                        bill.ExtentsOffset = Vector3.new(0, 1, 0)
                        bill.Size = UDim2.new(1, 200, 1, 30)
                        bill.Adornee = v.Character.Head
                        bill.AlwaysOnTop = true
                        local name = Instance.new('TextLabel', bill)
                        name.Font = Enum.Font.GothamSemibold
                        name.FontSize = "Size14"
                        name.TextWrapped = true
                        local head = LP.Character and LP.Character:FindFirstChild("Head")
                        if head then
                            name.Text = (v.Name .. ' \n' .. round((head.Position - v.Character.Head.Position).Magnitude / 3) .. ' Distance')
                        end
                        name.Size = UDim2.new(1, 0, 1, 0)
                        name.TextYAlignment = 'Top'
                        name.BackgroundTransparency = 1
                        name.TextStrokeTransparency = 0.5
                        if v.Team == LP.Team then
                            name.TextColor3 = Color3.new(0, 255, 0)
                        else
                            name.TextColor3 = Color3.new(255, 0, 0)
                        end
                    else
                        local head = LP.Character and LP.Character:FindFirstChild("Head")
                        if head and v.Character.Head:FindFirstChild('NameEsp' .. Number) then
                            v.Character.Head['NameEsp' .. Number].TextLabel.Text = (v.Name .. ' | ' .. round((head.Position - v.Character.Head.Position).Magnitude / 3) .. ' Distance\nHealth : ' .. round(v.Character.Humanoid.Health * 100 / v.Character.Humanoid.MaxHealth) .. '%')
                        end
                    end
                else
                    if v.Character.Head:FindFirstChild('NameEsp' .. Number) then
                        v.Character.Head:FindFirstChild('NameEsp' .. Number):Destroy()
                    end
                end
            end
        end)
    end
end

-- ESP: Chest
_G.ChestESP = false
local function UpdateChestChams()
    for i, v in pairs(WS:GetChildren()) do
        pcall(function()
            if string.find(v.Name, "Chest") then
                if _G.ChestESP then
                    if not v:FindFirstChild('NameEsp' .. Number) then
                        local bill = Instance.new('BillboardGui', v)
                        bill.Name = 'NameEsp' .. Number
                        bill.ExtentsOffset = Vector3.new(0, 1, 0)
                        bill.Size = UDim2.new(1, 200, 1, 30)
                        bill.Adornee = v
                        bill.AlwaysOnTop = true
                        local name = Instance.new('TextLabel', bill)
                        name.Font = Enum.Font.GothamSemibold
                        name.FontSize = "Size14"
                        name.TextWrapped = true
                        name.Size = UDim2.new(1, 0, 1, 0)
                        name.TextYAlignment = 'Top'
                        name.BackgroundTransparency = 1
                        name.TextStrokeTransparency = 0.5
                        local head = LP.Character and LP.Character:FindFirstChild("Head")
                        if v.Name == "Chest1" then
                            name.TextColor3 = Color3.fromRGB(109, 109, 109)
                            if head then name.Text = ("Chest 1" .. ' \n' .. round((head.Position - v.Position).Magnitude / 3) .. ' Distance') end
                        end
                        if v.Name == "Chest2" then
                            name.TextColor3 = Color3.fromRGB(173, 158, 21)
                            if head then name.Text = ("Chest 2" .. ' \n' .. round((head.Position - v.Position).Magnitude / 3) .. ' Distance') end
                        end
                        if v.Name == "Chest3" then
                            name.TextColor3 = Color3.fromRGB(85, 255, 255)
                            if head then name.Text = ("Chest 3" .. ' \n' .. round((head.Position - v.Position).Magnitude / 3) .. ' Distance') end
                        end
                    else
                        local head = LP.Character and LP.Character:FindFirstChild("Head")
                        if head then
                            v['NameEsp' .. Number].TextLabel.Text = (v.Name .. '   \n' .. round((head.Position - v.Position).Magnitude / 3) .. ' Distance')
                        end
                    end
                else
                    if v:FindFirstChild('NameEsp' .. Number) then
                        v:FindFirstChild('NameEsp' .. Number):Destroy()
                    end
                end
            end
        end)
    end
end

-- ESP: Devil Fruit (no chão)
_G.DevilFruitESP = false
local function UpdateDevilChams()
    for i, v in pairs(WS:GetChildren()) do
        pcall(function()
            if _G.DevilFruitESP then
                if string.find(v.Name, "Fruit") and v:FindFirstChild("Handle") then
                    if not v.Handle:FindFirstChild('NameEsp' .. Number) then
                        local bill = Instance.new('BillboardGui', v.Handle)
                        bill.Name = 'NameEsp' .. Number
                        bill.ExtentsOffset = Vector3.new(0, 1, 0)
                        bill.Size = UDim2.new(1, 200, 1, 30)
                        bill.Adornee = v.Handle
                        bill.AlwaysOnTop = true
                        local name = Instance.new('TextLabel', bill)
                        name.Font = Enum.Font.GothamSemibold
                        name.FontSize = "Size14"
                        name.TextWrapped = true
                        name.Size = UDim2.new(1, 0, 1, 0)
                        name.TextYAlignment = 'Top'
                        name.BackgroundTransparency = 1
                        name.TextStrokeTransparency = 0.5
                        name.TextColor3 = Color3.fromRGB(255, 255, 255)
                        local head = LP.Character and LP.Character:FindFirstChild("Head")
                        if head then name.Text = (v.Name .. ' \n' .. round((head.Position - v.Handle.Position).Magnitude / 3) .. ' Distance') end
                    else
                        local head = LP.Character and LP.Character:FindFirstChild("Head")
                        if head then
                            v.Handle['NameEsp' .. Number].TextLabel.Text = (v.Name .. '   \n' .. round((head.Position - v.Handle.Position).Magnitude / 3) .. ' Distance')
                        end
                    end
                end
            else
                if v:FindFirstChild("Handle") and v.Handle:FindFirstChild('NameEsp' .. Number) then
                    v.Handle:FindFirstChild('NameEsp' .. Number):Destroy()
                end
            end
        end)
    end
end

-- ESP: Flower
_G.FlowerESP = false
local function UpdateFlowerChams()
    for i, v in pairs(WS:GetChildren()) do
        pcall(function()
            if v.Name == "Flower2" or v.Name == "Flower1" then
                if _G.FlowerESP then
                    if not v:FindFirstChild('NameEsp' .. Number) then
                        local bill = Instance.new('BillboardGui', v)
                        bill.Name = 'NameEsp' .. Number
                        bill.ExtentsOffset = Vector3.new(0, 1, 0)
                        bill.Size = UDim2.new(1, 200, 1, 30)
                        bill.Adornee = v
                        bill.AlwaysOnTop = true
                        local name = Instance.new('TextLabel', bill)
                        name.Font = Enum.Font.GothamSemibold
                        name.FontSize = "Size14"
                        name.TextWrapped = true
                        name.Size = UDim2.new(1, 0, 1, 0)
                        name.TextYAlignment = 'Top'
                        name.BackgroundTransparency = 1
                        name.TextStrokeTransparency = 0.5
                        local head = LP.Character and LP.Character:FindFirstChild("Head")
                        if v.Name == "Flower1" then
                            name.Text = "Blue Flower"
                            name.TextColor3 = Color3.fromRGB(0, 0, 255)
                        end
                        if v.Name == "Flower2" then
                            name.Text = "Red Flower"
                            name.TextColor3 = Color3.fromRGB(255, 0, 0)
                        end
                        if head then name.Text = name.Text .. ' \n' .. round((head.Position - v.Position).Magnitude / 3) .. ' Distance' end
                    end
                else
                    if v:FindFirstChild('NameEsp' .. Number) then v:FindFirstChild('NameEsp' .. Number):Destroy() end
                end
            end
        end)
    end
end

-- ESP: Real Fruit (spawners)
_G.RealFruitESP = false
local function UpdateRealFruitChams()
    for _, spawnerName in ipairs({"AppleSpawner", "PineappleSpawner", "BananaSpawner"}) do
        local sp = WS:FindFirstChild(spawnerName)
        if sp then
            for _, v in ipairs(sp:GetChildren()) do
                if v:IsA("Tool") and v:FindFirstChild("Handle") then
                    if _G.RealFruitESP then
                        if not v.Handle:FindFirstChild('NameEsp' .. Number) then
                            local bill = Instance.new('BillboardGui', v.Handle)
                            bill.Name = 'NameEsp' .. Number
                            bill.ExtentsOffset = Vector3.new(0, 1, 0)
                            bill.Size = UDim2.new(1, 200, 1, 30)
                            bill.Adornee = v.Handle
                            bill.AlwaysOnTop = true
                            local name = Instance.new('TextLabel', bill)
                            name.Font = Enum.Font.GothamSemibold
                            name.FontSize = "Size14"
                            name.TextWrapped = true
                            name.Size = UDim2.new(1, 0, 1, 0)
                            name.TextYAlignment = 'Top'
                            name.BackgroundTransparency = 1
                            name.TextStrokeTransparency = 0.5
                            if spawnerName == "AppleSpawner" then name.TextColor3 = Color3.fromRGB(255, 0, 0)
                            elseif spawnerName == "PineappleSpawner" then name.TextColor3 = Color3.fromRGB(255, 174, 0)
                            else name.TextColor3 = Color3.fromRGB(251, 255, 0) end
                        end
                    else
                        if v.Handle:FindFirstChild('NameEsp' .. Number) then v.Handle:FindFirstChild('NameEsp' .. Number):Destroy() end
                    end
                end
            end
        end
    end
end

-- ESP: Mob / Sea Beast / NPC
_G.MobESP = false
_G.SeaESP = false
_G.NpcESP = false
task.spawn(function()
    while task.wait() do
        pcall(function()
            -- Mob
            if _G.MobESP then
                local E = WS:FindFirstChild("Enemies")
                if E then
                    for _, v in ipairs(E:GetChildren()) do
                        if v:FindFirstChild('HumanoidRootPart') then
                            if not v:FindFirstChild("MobEap") then
                                local BillboardGui = Instance.new("BillboardGui")
                                local TextLabel = Instance.new("TextLabel")
                                BillboardGui.Parent = v
                                BillboardGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
                                BillboardGui.Active = true
                                BillboardGui.Name = "MobEap"
                                BillboardGui.AlwaysOnTop = true
                                BillboardGui.LightInfluence = 1.000
                                BillboardGui.Size = UDim2.new(0, 200, 0, 50)
                                BillboardGui.StudsOffset = Vector3.new(0, 2.5, 0)
                                TextLabel.Parent = BillboardGui
                                TextLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                                TextLabel.BackgroundTransparency = 1.000
                                TextLabel.Size = UDim2.new(0, 200, 0, 50)
                                TextLabel.Font = Enum.Font.GothamBold
                                TextLabel.TextColor3 = Color3.fromRGB(7, 236, 240)
                                TextLabel.TextSize = 35
                            end
                            local r = root()
                            if r then
                                local Dis = math.floor((r.Position - v.HumanoidRootPart.Position).Magnitude)
                                v.MobEap.TextLabel.Text = v.Name .. " - " .. Dis .. " Distance"
                            end
                        end
                    end
                end
            else
                local E = WS:FindFirstChild("Enemies")
                if E then
                    for _, v in ipairs(E:GetChildren()) do
                        if v:FindFirstChild("MobEap") then v.MobEap:Destroy() end
                    end
                end
            end
            -- Sea Beast
            if _G.SeaESP then
                local SB = WS:FindFirstChild("SeaBeasts")
                if SB then
                    for _, v in ipairs(SB:GetChildren()) do
                        if v:FindFirstChild('HumanoidRootPart') then
                            if not v:FindFirstChild("Seaesps") then
                                local BillboardGui = Instance.new("BillboardGui")
                                local TextLabel = Instance.new("TextLabel")
                                BillboardGui.Parent = v
                                BillboardGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
                                BillboardGui.Active = true
                                BillboardGui.Name = "Seaesps"
                                BillboardGui.AlwaysOnTop = true
                                BillboardGui.LightInfluence = 1.000
                                BillboardGui.Size = UDim2.new(0, 200, 0, 50)
                                BillboardGui.StudsOffset = Vector3.new(0, 2.5, 0)
                                TextLabel.Parent = BillboardGui
                                TextLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                                TextLabel.BackgroundTransparency = 1.000
                                TextLabel.Size = UDim2.new(0, 200, 0, 50)
                                TextLabel.Font = Enum.Font.GothamBold
                                TextLabel.TextColor3 = Color3.fromRGB(7, 236, 240)
                                TextLabel.TextSize = 35
                            end
                            local r = root()
                            if r then
                                local Dis = math.floor((r.Position - v.HumanoidRootPart.Position).Magnitude)
                                v.Seaesps.TextLabel.Text = v.Name .. " - " .. Dis .. " Distance"
                            end
                        end
                    end
                end
            else
                local SB = WS:FindFirstChild("SeaBeasts")
                if SB then
                    for _, v in ipairs(SB:GetChildren()) do
                        if v:FindFirstChild("Seaesps") then v.Seaesps:Destroy() end
                    end
                end
            end
            -- NPC
            if _G.NpcESP then
                local NPCs = WS:FindFirstChild("NPCs")
                if NPCs then
                    for _, v in ipairs(NPCs:GetChildren()) do
                        if v:FindFirstChild('HumanoidRootPart') then
                            if not v:FindFirstChild("NpcEspes") then
                                local BillboardGui = Instance.new("BillboardGui")
                                local TextLabel = Instance.new("TextLabel")
                                BillboardGui.Parent = v
                                BillboardGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
                                BillboardGui.Active = true
                                BillboardGui.Name = "NpcEspes"
                                BillboardGui.AlwaysOnTop = true
                                BillboardGui.LightInfluence = 1.000
                                BillboardGui.Size = UDim2.new(0, 200, 0, 50)
                                BillboardGui.StudsOffset = Vector3.new(0, 2.5, 0)
                                TextLabel.Parent = BillboardGui
                                TextLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                                TextLabel.BackgroundTransparency = 1.000
                                TextLabel.Size = UDim2.new(0, 200, 0, 50)
                                TextLabel.Font = Enum.Font.GothamBold
                                TextLabel.TextColor3 = Color3.fromRGB(7, 236, 240)
                                TextLabel.TextSize = 35
                            end
                            local r = root()
                            if r then
                                local Dis = math.floor((r.Position - v.HumanoidRootPart.Position).Magnitude)
                                v.NpcEspes.TextLabel.Text = v.Name .. " - " .. Dis .. " Distance"
                            end
                        end
                    end
                end
            else
                local NPCs = WS:FindFirstChild("NPCs")
                if NPCs then
                    for _, v in ipairs(NPCs:GetChildren()) do
                        if v:FindFirstChild("NpcEspes") then v.NpcEspes:Destroy() end
                    end
                end
            end
        end)
    end
end)

-- Loop de atualização dos ESPs (Billboard)
task.spawn(function()
    while task.wait() do
        pcall(function()
            UpdateIslandESP()
            UpdatePlayerChams()
            UpdateChestChams()
            UpdateDevilChams()
            UpdateFlowerChams()
            UpdateRealFruitChams()
        end)
    end
end)

-- ============================================================
-- BLOCO 16: DIAGNÓSTICO
-- ============================================================
local function diag()
    local worldLabel = World1 and "World 1 (Sea 1)" or (World2 and "World 2 (Sea 2)" or (World3 and "World 3 (Sea 3)" or "Desconhecido"))
    local r = {"KAY BF diagnóstico | PlaceId " .. game.PlaceId .. " | " .. worldLabel .. " | Lv " .. level()}
    local function chk(n, f) local ok, v = pcall(f) r[#r + 1] = (ok and v and "OK    " or "FALTA ") .. n end
    chk("Detecção de Mundo (" .. worldLabel .. ")", function() return World1 or World2 or World3 or currentSeaKey() ~= nil end)
    chk("SafeFarm loop", function() return safeFarmRunning and _G.SafeFarm end)
    chk("AntiCheat __namecall hook", function() return antiCheatHooked end)
    chk("Report FFlags (setfflag)", function() return hasSetFFlag end)
    chk("CombatFramework A (wrapAttackAnimationAsync)", function() return type(env.A) == "function" end)
    chk("CombatFramework B (Particle.play)", function() return type(env.B) == "function" end)
    chk("ReplicatedStorage.Remotes.CommF_", function() return Rep.Remotes.CommF_ end)
    chk("Modules.Net RegisterAttack/Hit", function() return registerAttack and registerHit end)
    chk("ReplicatedStorage.Quests (require)", function() return type(require(Rep.Quests)) == "table" end)
    chk("Quests lidas: " .. #QDB, function() return #QDB > 0 end)
    chk("LocalPlayer.Data.Level", function() return LP.Data.Level end)
    chk("Workspace.Enemies", function() return WS.Enemies end)
    chk("Workspace._WorldOrigin.EnemySpawns", function() return spawnsFolder() end)
    chk("PlayerGui.Main.Quest", function() return LP.PlayerGui.Main.Quest end)
    local rr = root()
    if rr then
        local q = pickQuest(level(), rr.Position)
        r[#r + 1] = "Quest escolhida: " .. (q and (q.Quest .. " #" .. q.Index .. " | " .. q.Mob .. " | Lv " .. q.Level) or "nenhuma")
        if q then r[#r + 1] = "NPC salvo no JSON (Quest:" .. q.Quest .. "): " .. (coordOf("Quest:" .. q.Quest) and "sim" or "não") end
    end
    local s = table.concat(r, "\n")
    print(s)
    if setclipboard then pcall(setclipboard, s) Log("Diagnóstico copiado.") else Log("Veja o console (F9).") end
end

-- ============================================================
-- BLOCO 17: INTERFACE (UI)
-- ============================================================
local W = KayUI:CreateWindow{Name = "KAY BLOX FRUITS", Theme = "Blue", Width = 540, Height = 430}
local Tab = W:CreateTab"AUTO FARM"
local ExtraTab = W:CreateTab"EXTRAS"
local EspTab = W:CreateTab"ESP"

-- Rebind do status label (precisa existir antes das funções que o usam)
status = Tab:AddLabel"Parado."
function st(t) status.Text = t end

Tab:AddSection"FARM"
Tab:AddToggle{Name = "AUTO FARM DE LEVEL", Callback = function(v) if v then start() else stop() end end}
Tab:AddToggle{Name = "Aceitar quest automaticamente", Default = true, Callback = function(v) QuestOn = v end}
Tab:AddToggle{Name = "Auto click com mob próximo", Default = true, Callback = function(v) AutoClickNear = v end}
Tab:AddToggle{Name = "Entrar nos Pirates automaticamente", Default = true, Callback = function(v) AutoPirates = v end}
Tab:AddToggle{Name = "Safe Farm (Proteção Anti-Ban)", Default = _G.SafeFarm, Callback = function(v)
    _G.SafeFarm = v
    if not v then pcall(function() LP:Kick("Please don't turn off safe farm if you don't want to get banned") end) end
end}
Tab:AddToggle{Name = "Bloqueio Anti-Cheat (__namecall)", Default = _G.AntiCheatBlock, Callback = function(v)
    _G.AntiCheatBlock = v
    Log("Bloqueio Anti-Cheat: " .. (v and "ON" or "OFF"))
end}
Tab:AddToggle{Name = "Desativar Print de Report (FFlag)", Default = _G.setfflag, Callback = function(v)
    _G.setfflag = v
    Log("FFlag Report: " .. (v and "ON" or "OFF"))
end}
Tab:AddButton{Name = "Trocar arma (Melee > Sword > Gun > Blox Fruit)", Callback = function()
    local o = {"Melee", "Sword", "Gun", "Blox Fruit"}
    for i, w in ipairs(o) do if w == Weapon then Weapon = o[i % #o + 1] break end end
    Log("Arma: " .. Weapon)
end}
Tab:AddSection"VOO & HITBOX"
Tab:AddSlider{Name = "Velocidade (studs/s)", Min = 50, Max = 400, Default = Speed, Callback = function(v) Speed = v end}
Tab:AddSlider{Name = "Altura sobre o mob", Min = 3, Max = 30, Default = Height, Callback = function(v) Height = v end}
Tab:AddSlider{Name = "Altura de cruzeiro", Min = 0, Max = 200, Default = Cruise, Callback = function(v) Cruise = v end}
Tab:AddSlider{Name = "Hitbox / Alcance de ataque", Min = 20, Max = 220, Default = AttackRange, Callback = function(v) AttackRange = v end}
Tab:AddSlider{Name = "Distância do auto click", Min = 15, Max = 180, Default = ClickRange, Callback = function(v) ClickRange = v end}
Tab:AddSection"NPC DA QUEST"
Tab:AddButton{Name = "Salvar NPC da quest atual (fique ao lado do NPC)", Callback = function()
    local r = root()
    if not cur then return Log("Ligue o farm uma vez para escolher a quest.") end
    if not r then return Log("Sem personagem.") end
    Log(saveCoord("Quest:" .. cur.Quest, r.Position, r.CFrame) and "NPC salvo: Quest:" .. cur.Quest or "Salvo só se writefile existir.")
end}
Tab:AddSection"AJUDA"
Tab:AddButton{Name = "DIAGNÓSTICO (copia o resultado)", Callback = diag}
Tab:AddButton{Name = "PARAR TUDO", Callback = stop}

-- ===== EXTRAS =====
ExtraTab:AddSection"COMBATE"
ExtraTab:AddToggle{Name = "Auto Haki (Buso)", Default = false, Callback = function(v) _G.AutoHaki = v end}
task.spawn(function()
    while task.wait(1) do
        if _G.AutoHaki then pcall(AutoHaki) end
    end
end)

ExtraTab:AddSection"MOVIMENTO"
ExtraTab:AddToggle{Name = "Fly (WASD no teclado)", Default = false, Callback = function(v)
    _G.Fly = v
    if v then fly() else
        local r = root()
        if r then
            local ep = r:FindFirstChild("EPIXPOS")
            if ep then ep:Destroy() end
            for _, c in ipairs(r:GetChildren()) do
                if c:IsA("BodyGyro") then c:Destroy() end
            end
        end
    end
end}
ExtraTab:AddToggle{Name = "Infinite Energy (Stamina)", Default = false, Callback = function(v) _G.InfiniteEnergy = v end}
ExtraTab:AddToggle{Name = "Infinitas Abilities (Agility)", Default = false, Callback = function(v)
    _G.InfAbility = v
    InfAb()
end}
ExtraTab:AddToggle{Name = "No Dodge Cooldown", Default = false, Callback = function(v)
    _G.nododgecool = v
    if v then task.spawn(NoDodgeCool) end
end}
ExtraTab:AddButton{Name = "Server Hop", Callback = Hop}

ExtraTab:AddSection"TELEPORTES"
ExtraTab:AddButton{Name = "Auto Haki agora", Callback = AutoHaki}
ExtraTab:AddButton{Name = "TP para Mouse", Callback = function()
    local m = LP:GetMouse()
    if m.Hit then
        local r = root()
        if r then r.CFrame = CFrame.new(m.Hit.Position + Vector3.new(0, 5, 0)) end
    end
end}

-- ===== ESP =====
EspTab:AddSection"ESP"
EspTab:AddToggle{Name = "ESP Jogadores", Default = false, Callback = function(v) _G.ESPPlayer = v end}
EspTab:AddToggle{Name = "ESP Baús", Default = false, Callback = function(v) _G.ChestESP = v end}
EspTab:AddToggle{Name = "ESP Frutas (chão)", Default = false, Callback = function(v) _G.DevilFruitESP = v end}
EspTab:AddToggle{Name = "ESP Flores", Default = false, Callback = function(v) _G.FlowerESP = v end}
EspTab:AddToggle{Name = "ESP Frutas (spawners)", Default = false, Callback = function(v) _G.RealFruitESP = v end}
EspTab:AddToggle{Name = "ESP Ilhas", Default = false, Callback = function(v) _G.IslandESP = v end}
EspTab:AddToggle{Name = "ESP Mobs", Default = false, Callback = function(v) _G.MobESP = v end}
EspTab:AddToggle{Name = "ESP Sea Beasts", Default = false, Callback = function(v) _G.SeaESP = v end}
EspTab:AddToggle{Name = "ESP NPCs", Default = false, Callback = function(v) _G.NpcESP = v end}

print("[KAY BF] CARREGADO | quests lidas:", #QDB)
