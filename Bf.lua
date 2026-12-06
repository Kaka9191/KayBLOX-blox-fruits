--========================================================
-- KAY BLOX FRUITS
-- VERSION 2.0 — Baseado no BlackTrap
-- Interface KayUI
--========================================================

local KayUI_URL = "https://raw.githubusercontent.com/Kaka9191/KayUi/refs/heads/main/kayUI.lua"
local okU, KayUI = pcall(function() return loadstring(game:HttpGet(KayUI_URL))() end)
if not okU or not KayUI then return warn("[KAY BF] Falha ao carregar KayUI:", KayUI) end
local Theme = KayUI.Theme

--========================================================
-- SERVIÇOS
--========================================================
local Players = game:GetService("Players")
local WS = game:GetService("Workspace")
local RS = game:GetService("RunService")
local Rep = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local UIS = game:GetService("UserInputService")
local VU = game:GetService("VirtualUser")
local VIM = (pcall(function() return game:GetService("VirtualInputManager") end) and game:GetService("VirtualInputManager") or nil)
local TeleportService = game:GetService("TeleportService")
local LP = Players.LocalPlayer

local VERSION = "2.0"

--========================================================
-- DETECÇÃO DE MUNDO
--========================================================
local First_Sea = game.PlaceId == 2753915549
local Second_Sea = game.PlaceId == 4442272183
local Third_Sea = game.PlaceId == 7449423635

--========================================================
-- ESTADO GLOBAL
--========================================================
local State = {
    Speed = 350,
    Height = 25,
    HitboxRange = 65,
    HitboxMultiHit = 3,
    AntiCheatBlock = true,
    SafeFarm = true,
    FFlagReport = true,
    AutoPirates = true,
    -- Farm
    LevelFarmQuest = false,
    SelectMonster_Quest = false,
    SelectMonster_NoQuest = false,
    NearestFarm = false,
    AutoFarmBoss = false,
    SelectMonster = "",
    SelectBoss = "",
    -- Combat
    FastAttack = false,
    AutoClick = false,
    -- PVP
    AutoKillPlayer = false,
    -- Teleport
    TeleportId = 0,
    -- Misc
    NoClip = false,
    InfJump = false,
    AntiAFK = true,
    WalkSpeed = 26,
    JumpPower = 50,
}

--========================================================
-- LOG
--========================================================
local Logs = {}
local function Log(m)
    local s = os.date("%H:%M:%S") .. " | " .. tostring(m)
    table.insert(Logs, s)
    if #Logs > 200 then table.remove(Logs, 1) end
    print("[KAY BF]", m)
end

--========================================================
-- HELPERS
--========================================================
local function New(Class, Props, Parent)
    local o = Instance.new(Class)
    if o:IsA("GuiObject") then o.BorderSizePixel = 0 end
    for k, v in pairs(Props or {}) do o[k] = v end
    o.Parent = Parent
    return o
end

local function Round(o, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 6)
    c.Parent = o
end

local function root()
    local c = LP.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function hum()
    local c = LP.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function enemies()
    local f = WS:FindFirstChild("Enemies")
    return f and f:GetChildren() or {}
end

local function enemiesByName(name, prefix)
    local t = {}
    for _, m in ipairs(enemies()) do
        if m.Name == name or (prefix and m.Name:sub(1, #prefix) == prefix) then
            local h = m:FindFirstChildOfClass("Humanoid")
            local p = m:FindFirstChild("HumanoidRootPart")
            if h and p and h.Health > 0 then
                t[#t + 1] = m
            end
        end
    end
    return t
end

--========================================================
-- ANTI-CHEAT HOOK
--========================================================
local BF_BlockedRemotes = {
    ["TeleportDetect"] = true, ["CHECKER_1"] = true, ["CHECKER"] = true,
    ["GUI_CHECK"] = true, ["OneMoreTime"] = true, ["checkingSPEED"] = true,
    ["BANREMOTE"] = true, ["PERMAIDBAN"] = true, ["KICKREMOTE"] = true,
    ["BR_KICKPC"] = true, ["BR_KICKMOBILE"] = true,
}
local AntiCheatHooked = false
if getrawmetatable and setreadonly and newcclosure then
    pcall(function()
        local grm = getrawmetatable(game)
        if grm and grm.__namecall then
            setreadonly(grm, false)
            local old = grm.__namecall
            grm.__namecall = newcclosure(function(self, ...)
                if State.AntiCheatBlock then
                    local args = {...}
                    if BF_BlockedRemotes[tostring(args[1])] then return end
                end
                return old(self, ...)
            end)
            setreadonly(grm, true)
            AntiCheatHooked = true
        end
    end)
end

--========================================================
-- FFLAG + SAFE FARM
--========================================================
local hasSetFFlag = type(setfflag) == "function"
task.spawn(function()
    while task.wait(1) do
        if State.FFlagReport and hasSetFFlag then
            pcall(setfflag, "AbuseReportScreenshot", "False")
            pcall(setfflag, "AbuseReportScreenshotPercentage", "0")
        end
    end
end)

local charUnsafe = {
    ["General"] = true, ["Shiftlock"] = true, ["FallDamage"] = true,
    ["4444"] = true, ["CamBob"] = true, ["JumpCD"] = true,
    ["Looking"] = true, ["Run"] = true,
}
local psUnsafe = {
    ["RobloxMotor6DBugFix"] = true, ["Clans"] = true, ["Codes"] = true,
    ["CustomForceField"] = true, ["MenuBloodSp"] = true, ["PlayerList"] = true,
}
task.spawn(function()
    while task.wait(1) do
        if State.SafeFarm then
            pcall(function()
                local c = LP.Character
                if c then
                    for _, v in ipairs(c:GetDescendants()) do
                        if v:IsA("LocalScript") and charUnsafe[v.Name] then v:Destroy() end
                    end
                end
            end)
            pcall(function()
                local ps = LP:FindFirstChild("PlayerScripts")
                if ps then
                    for _, v in ipairs(ps:GetDescendants()) do
                        if v:IsA("LocalScript") and psUnsafe[v.Name] then v:Destroy() end
                    end
                end
            end)
        end
    end
end)

--========================================================
-- REMOTES DE ATAQUE (HITBOX DO BLACKTRAP)
--========================================================
local NetFolder = Rep:FindFirstChild("Modules") and Rep.Modules:FindFirstChild("Net")
local RegisterAttack = NetFolder and (NetFolder:FindFirstChild("RE/RegisterAttack") or NetFolder:FindFirstChild("RegisterAttack"))
local RegisterHit = NetFolder and (NetFolder:FindFirstChild("RE/RegisterHit") or NetFolder:FindFirstChild("RegisterHit"))

--========================================================
-- FUNÇÕES DO BLACKTRAP
--========================================================

-- Tween (do BlackTrap)
function Tween(P1)
    local r = root()
    if not r then return end
    local Distance = (P1.Position - r.Position).Magnitude
    if Distance > 1 then State.Speed = 350 end
    local tw = TweenService:Create(r, TweenInfo.new(Distance / State.Speed, Enum.EasingStyle.Linear), {CFrame = P1})
    tw:Play()
    if _G.StopTween then
        task.wait(0.1)
        tw:Cancel()
    end
end

-- BTP (bypass teleport do BlackTrap)
function BTP(Tarpos)
    local r = root()
    if not r then return end
    if (Tarpos.Position - r.Position).Magnitude > 2000 then
        local c = LP.Character
        local h = c and c:FindFirstChild("Head")
        if h then h:Destroy() end
        r.CFrame = Tarpos
        pcall(function() Rep.Remotes.CommF_:InvokeServer("SetSpawnPoint") end)
        task.wait(1)
        r.CFrame = Tarpos
        pcall(function() Rep.Remotes.CommF_:InvokeServer("SetSpawnPoint") end)
        task.wait(7)
    else
        Tween(Tarpos)
    end
end

-- EquipTool (do BlackTrap)
function EquipTool(Tool)
    pcall(function()
        LP.Character.Humanoid:EquipTool(LP.Backpack[Tool])
    end)
end

--========================================================
-- QUESTS (do BlackTrap - CheckLevel + CheckBossQuest)
--========================================================
function CheckLevel()
    local Lv = LP.Data.Level.Value
    if First_Sea then
        if Lv >= 1 and Lv <= 9 then
            Ms = "Bandit"; NameQuest = "BanditQuest1"; QuestLv = 1
            CFrameMon = CFrame.new(1038.55, 41.30, 1576.51)
        elseif Lv >= 10 and Lv <= 14 then
            Ms = "Monkey"; NameQuest = "JungleQuest"; QuestLv = 1
            CFrameMon = CFrame.new(-1448.14, 50.85, 63.61)
        elseif Lv >= 15 and Lv <= 29 then
            Ms = "Gorilla"; NameQuest = "JungleQuest"; QuestLv = 2
            CFrameMon = CFrame.new(-1142.65, 40.46, -515.39)
        elseif Lv >= 30 and Lv <= 39 then
            Ms = "Pirate"; NameQuest = "BuggyQuest1"; QuestLv = 1
            CFrameMon = CFrame.new(-1201.09, 40.63, 3857.60)
        elseif Lv >= 40 and Lv <= 59 then
            Ms = "Brute"; NameQuest = "BuggyQuest1"; QuestLv = 2
            CFrameMon = CFrame.new(-1387.53, 24.59, 4100.96)
        elseif Lv >= 60 and Lv <= 74 then
            Ms = "Desert Bandit"; NameQuest = "DesertQuest"; QuestLv = 1
            CFrameMon = CFrame.new(984.99, 16.10, 4417.91)
        elseif Lv >= 75 and Lv <= 89 then
            Ms = "Desert Officer"; NameQuest = "DesertQuest"; QuestLv = 2
            CFrameMon = CFrame.new(1547.15, 14.45, 4381.80)
        elseif Lv >= 90 and Lv <= 99 then
            Ms = "Snow Bandit"; NameQuest = "SnowQuest"; QuestLv = 1
            CFrameMon = CFrame.new(1356.30, 105.77, -1328.24)
        elseif Lv >= 100 and Lv <= 119 then
            Ms = "Snowman"; NameQuest = "SnowQuest"; QuestLv = 2
            CFrameMon = CFrame.new(1218.79, 138.01, -1488.03)
        elseif Lv >= 120 and Lv <= 149 then
            Ms = "Chief Petty Officer"; NameQuest = "MarineQuest2"; QuestLv = 1
            CFrameMon = CFrame.new(-4931.15, 65.79, 4121.84)
        elseif Lv >= 150 and Lv <= 174 then
            Ms = "Sky Bandit"; NameQuest = "SkyQuest"; QuestLv = 1
            CFrameMon = CFrame.new(-4955.64, 365.46, -2908.19)
        elseif Lv >= 175 and Lv <= 189 then
            Ms = "Dark Master"; NameQuest = "SkyQuest"; QuestLv = 2
            CFrameMon = CFrame.new(-5148.16, 439.04, -2332.96)
        elseif Lv >= 190 and Lv <= 209 then
            Ms = "Prisoner"; NameQuest = "PrisonerQuest"; QuestLv = 1
            CFrameMon = CFrame.new(4937.32, 0.33, 649.57)
        elseif Lv >= 210 and Lv <= 249 then
            Ms = "Dangerous Prisoner"; NameQuest = "PrisonerQuest"; QuestLv = 2
            CFrameMon = CFrame.new(5099.66, 0.35, 1055.76)
        elseif Lv >= 250 and Lv <= 274 then
            Ms = "Toga Warrior"; NameQuest = "ColosseumQuest"; QuestLv = 1
            CFrameMon = CFrame.new(-1872.52, 49.08, -2913.81)
        elseif Lv >= 275 and Lv <= 299 then
            Ms = "Gladiator"; NameQuest = "ColosseumQuest"; QuestLv = 2
            CFrameMon = CFrame.new(-1521.37, 81.20, -3066.31)
        elseif Lv >= 300 and Lv <= 324 then
            Ms = "Military Soldier"; NameQuest = "MagmaQuest"; QuestLv = 1
            CFrameMon = CFrame.new(-5369.00, 61.24, 8556.49)
        elseif Lv >= 325 and Lv <= 374 then
            Ms = "Military Spy"; NameQuest = "MagmaQuest"; QuestLv = 2
            CFrameMon = CFrame.new(-5787.00, 75.83, 8651.70)
        elseif Lv >= 375 and Lv <= 399 then
            Ms = "Fishman Warrior"; NameQuest = "FishmanQuest"; QuestLv = 1
            CFrameMon = CFrame.new(60844.11, 98.46, 1298.40)
        elseif Lv >= 400 and Lv <= 449 then
            Ms = "Fishman Commando"; NameQuest = "FishmanQuest"; QuestLv = 2
            CFrameMon = CFrame.new(61738.40, 64.21, 1433.84)
        elseif Lv >= 450 and Lv <= 474 then
            Ms = "God's Guard"; NameQuest = "SkyExp1Quest"; QuestLv = 1
            CFrameMon = CFrame.new(-4628.05, 866.93, -1931.24)
        elseif Lv >= 475 and Lv <= 524 then
            Ms = "Shanda"; NameQuest = "SkyExp1Quest"; QuestLv = 2
            CFrameMon = CFrame.new(-7685.15, 5601.08, -441.39)
        elseif Lv >= 525 and Lv <= 549 then
            Ms = "Royal Squad"; NameQuest = "SkyExp2Quest"; QuestLv = 1
            CFrameMon = CFrame.new(-7654.25, 5637.11, -1407.76)
        elseif Lv >= 550 and Lv <= 624 then
            Ms = "Royal Soldier"; NameQuest = "SkyExp2Quest"; QuestLv = 2
            CFrameMon = CFrame.new(-7760.41, 5679.91, -1884.81)
        elseif Lv >= 625 and Lv <= 649 then
            Ms = "Galley Pirate"; NameQuest = "FountainQuest"; QuestLv = 1
            CFrameMon = CFrame.new(5557.17, 152.33, 3998.78)
        elseif Lv >= 650 then
            Ms = "Galley Captain"; NameQuest = "FountainQuest"; QuestLv = 2
            CFrameMon = CFrame.new(5677.68, 92.79, 4966.63)
        end
    elseif Second_Sea then
        if Lv >= 700 and Lv <= 724 then
            Ms = "Raider"; NameQuest = "Area1Quest"; QuestLv = 1
            CFrameMon = CFrame.new(68.87, 93.64, 2429.68)
        elseif Lv >= 725 and Lv <= 774 then
            Ms = "Mercenary"; NameQuest = "Area1Quest"; QuestLv = 2
            CFrameMon = CFrame.new(-864.85, 122.47, 1453.15)
        elseif Lv >= 775 and Lv <= 799 then
            Ms = "Swan Pirate"; NameQuest = "Area2Quest"; QuestLv = 1
            CFrameMon = CFrame.new(1065.37, 137.64, 1324.38)
        elseif Lv >= 800 and Lv <= 874 then
            Ms = "Factory Staff"; NameQuest = "Area2Quest"; QuestLv = 2
            CFrameMon = CFrame.new(533.22, 128.47, 355.63)
        elseif Lv >= 875 and Lv <= 899 then
            Ms = "Marine Lieutenant"; NameQuest = "MarineQuest3"; QuestLv = 1
            CFrameMon = CFrame.new(-2489.26, 84.61, -3151.88)
        elseif Lv >= 900 and Lv <= 949 then
            Ms = "Marine Captain"; NameQuest = "MarineQuest3"; QuestLv = 2
            CFrameMon = CFrame.new(-2335.20, 79.79, -3245.87)
        elseif Lv >= 950 and Lv <= 974 then
            Ms = "Zombie"; NameQuest = "ZombieQuest"; QuestLv = 1
            CFrameMon = CFrame.new(-5536.50, 101.09, -835.59)
        elseif Lv >= 975 and Lv <= 999 then
            Ms = "Vampire"; NameQuest = "ZombieQuest"; QuestLv = 2
            CFrameMon = CFrame.new(-5806.11, 16.72, -1164.44)
        elseif Lv >= 1000 and Lv <= 1049 then
            Ms = "Snow Trooper"; NameQuest = "SnowMountainQuest"; QuestLv = 1
            CFrameMon = CFrame.new(535.21, 432.74, -5484.92)
        elseif Lv >= 1050 and Lv <= 1099 then
            Ms = "Winter Warrior"; NameQuest = "SnowMountainQuest"; QuestLv = 2
            CFrameMon = CFrame.new(1234.44, 456.95, -5174.13)
        elseif Lv >= 1100 and Lv <= 1124 then
            Ms = "Lab Subordinate"; NameQuest = "IceSideQuest"; QuestLv = 1
            CFrameMon = CFrame.new(-5720.56, 63.31, -4784.61)
        elseif Lv >= 1125 and Lv <= 1174 then
            Ms = "Horned Warrior"; NameQuest = "IceSideQuest"; QuestLv = 2
            CFrameMon = CFrame.new(-6292.75, 91.18, -5502.65)
        elseif Lv >= 1175 and Lv <= 1199 then
            Ms = "Magma Ninja"; NameQuest = "FireSideQuest"; QuestLv = 1
            CFrameMon = CFrame.new(-5461.84, 130.36, -5836.47)
        elseif Lv >= 1200 and Lv <= 1249 then
            Ms = "Lava Pirate"; NameQuest = "FireSideQuest"; QuestLv = 2
            CFrameMon = CFrame.new(-5251.19, 55.16, -4774.41)
        elseif Lv >= 1250 and Lv <= 1274 then
            Ms = "Ship Deckhand"; NameQuest = "ShipQuest1"; QuestLv = 1
            CFrameMon = CFrame.new(921.12, 125.98, 33088.33)
        elseif Lv >= 1275 and Lv <= 1299 then
            Ms = "Ship Engineer"; NameQuest = "ShipQuest1"; QuestLv = 2
            CFrameMon = CFrame.new(886.28, 40.48, 32800.83)
        elseif Lv >= 1300 and Lv <= 1324 then
            Ms = "Ship Steward"; NameQuest = "ShipQuest2"; QuestLv = 1
            CFrameMon = CFrame.new(943.86, 129.58, 33444.37)
        elseif Lv >= 1325 and Lv <= 1349 then
            Ms = "Ship Officer"; NameQuest = "ShipQuest2"; QuestLv = 2
            CFrameMon = CFrame.new(955.38, 181.08, 33331.89)
        elseif Lv >= 1350 and Lv <= 1374 then
            Ms = "Arctic Warrior"; NameQuest = "FrostQuest"; QuestLv = 1
            CFrameMon = CFrame.new(5935.45, 77.26, -6472.76)
        elseif Lv >= 1375 and Lv <= 1424 then
            Ms = "Snow Lurker"; NameQuest = "FrostQuest"; QuestLv = 2
            CFrameMon = CFrame.new(5628.48, 57.57, -6618.35)
        elseif Lv >= 1425 and Lv <= 1449 then
            Ms = "Sea Soldier"; NameQuest = "ForgottenQuest"; QuestLv = 1
            CFrameMon = CFrame.new(-3185.02, 58.79, -9663.61)
        elseif Lv >= 1450 then
            Ms = "Water Fighter"; NameQuest = "ForgottenQuest"; QuestLv = 2
            CFrameMon = CFrame.new(-3262.93, 298.69, -10552.53)
        end
    elseif Third_Sea then
        if Lv >= 1500 and Lv <= 1524 then
            Ms = "Pirate Millionaire"; NameQuest = "PiratePortQuest"; QuestLv = 1
            CFrameMon = CFrame.new(-435.68, 189.70, 5551.08)
        elseif Lv >= 1525 and Lv <= 1574 then
            Ms = "Pistol Billionaire"; NameQuest = "PiratePortQuest"; QuestLv = 2
            CFrameMon = CFrame.new(-236.54, 217.47, 6006.09)
        elseif Lv >= 1575 and Lv <= 1599 then
            Ms = "Dragon Crew Warrior"; NameQuest = "DragonCrewQuest"; QuestLv = 1
            CFrameMon = CFrame.new(6302.00, 104.77, -1082.61)
        elseif Lv >= 1600 and Lv <= 1624 then
            Ms = "Dragon Crew Archer"; NameQuest = "DragonCrewQuest"; QuestLv = 2
            CFrameMon = CFrame.new(6831.12, 441.77, 446.59)
        elseif Lv >= 1625 and Lv <= 1649 then
            Ms = "Hydra Enforcer"; NameQuest = "VenomCrewQuest"; QuestLv = 1
            CFrameMon = CFrame.new(5195.61, 1089.24, 617.97)
        elseif Lv >= 1650 and Lv <= 1699 then
            Ms = "Venomous Assailant"; NameQuest = "VenomCrewQuest"; QuestLv = 2
            CFrameMon = CFrame.new(5195.61, 1089.24, 617.97)
        elseif Lv >= 1700 and Lv <= 1724 then
            Ms = "Marine Commodore"; NameQuest = "MarineTreeIsland"; QuestLv = 1
            CFrameMon = CFrame.new(2198.01, 128.71, -7109.50)
        elseif Lv >= 1725 and Lv <= 1774 then
            Ms = "Marine Rear Admiral"; NameQuest = "MarineTreeIsland"; QuestLv = 2
            CFrameMon = CFrame.new(3294.31, 385.41, -7048.63)
        elseif Lv >= 1775 and Lv <= 1799 then
            Ms = "Fishman Raider"; NameQuest = "DeepForestIsland3"; QuestLv = 1
            CFrameMon = CFrame.new(-10553.27, 521.38, -8176.95)
        elseif Lv >= 1800 and Lv <= 1824 then
            Ms = "Fishman Captain"; NameQuest = "DeepForestIsland3"; QuestLv = 2
            CFrameMon = CFrame.new(-10789.40, 427.19, -9131.44)
        elseif Lv >= 1825 and Lv <= 1849 then
            Ms = "Forest Pirate"; NameQuest = "DeepForestIsland"; QuestLv = 1
            CFrameMon = CFrame.new(-13489.40, 400.30, -7770.25)
        elseif Lv >= 1850 and Lv <= 1899 then
            Ms = "Mythological Pirate"; NameQuest = "DeepForestIsland"; QuestLv = 2
            CFrameMon = CFrame.new(-13508.62, 582.46, -6985.30)
        elseif Lv >= 1900 and Lv <= 1924 then
            Ms = "Jungle Pirate"; NameQuest = "DeepForestIsland2"; QuestLv = 1
            CFrameMon = CFrame.new(-12267.10, 459.75, -10277.20)
        elseif Lv >= 1925 and Lv <= 1974 then
            Ms = "Musketeer Pirate"; NameQuest = "DeepForestIsland2"; QuestLv = 2
            CFrameMon = CFrame.new(-13291.51, 520.47, -9904.64)
        elseif Lv >= 1975 and Lv <= 1999 then
            Ms = "Reborn Skeleton"; NameQuest = "HauntedQuest1"; QuestLv = 1
            CFrameMon = CFrame.new(-8761.77, 183.43, 6168.33)
        elseif Lv >= 2000 and Lv <= 2024 then
            Ms = "Living Zombie"; NameQuest = "HauntedQuest1"; QuestLv = 2
            CFrameMon = CFrame.new(-10103.75, 238.57, 6179.76)
        elseif Lv >= 2025 and Lv <= 2049 then
            Ms = "Demonic Soul"; NameQuest = "HauntedQuest2"; QuestLv = 1
            CFrameMon = CFrame.new(-9712.03, 204.70, 6193.32)
        elseif Lv >= 2050 and Lv <= 2074 then
            Ms = "Posessed Mummy"; NameQuest = "HauntedQuest2"; QuestLv = 2
            CFrameMon = CFrame.new(-9545.78, 69.62, 6339.56)
        elseif Lv >= 2075 and Lv <= 2099 then
            Ms = "Peanut Scout"; NameQuest = "NutsIslandQuest"; QuestLv = 1
            CFrameMon = CFrame.new(-2150.59, 122.50, -10358.99)
        elseif Lv >= 2100 and Lv <= 2124 then
            Ms = "Peanut President"; NameQuest = "NutsIslandQuest"; QuestLv = 2
            CFrameMon = CFrame.new(-2150.59, 122.50, -10358.99)
        elseif Lv >= 2125 and Lv <= 2149 then
            Ms = "Ice Cream Chef"; NameQuest = "IceCreamIslandQuest"; QuestLv = 1
            CFrameMon = CFrame.new(-789.94, 209.38, -11009.98)
        elseif Lv >= 2150 and Lv <= 2199 then
            Ms = "Ice Cream Commander"; NameQuest = "IceCreamIslandQuest"; QuestLv = 2
            CFrameMon = CFrame.new(-789.94, 209.38, -11009.98)
        elseif Lv >= 2200 and Lv <= 2224 then
            Ms = "Cookie Crafter"; NameQuest = "CakeQuest1"; QuestLv = 1
            CFrameMon = CFrame.new(-2321.71, 36.70, -12216.79)
        elseif Lv >= 2225 and Lv <= 2249 then
            Ms = "Cake Guard"; NameQuest = "CakeQuest1"; QuestLv = 2
            CFrameMon = CFrame.new(-1418.11, 36.67, -12255.73)
        elseif Lv >= 2250 and Lv <= 2274 then
            Ms = "Baking Staff"; NameQuest = "CakeQuest2"; QuestLv = 1
            CFrameMon = CFrame.new(-1980.44, 36.67, -12983.84)
        elseif Lv >= 2275 and Lv <= 2299 then
            Ms = "Head Baker"; NameQuest = "CakeQuest2"; QuestLv = 2
            CFrameMon = CFrame.new(-2251.58, 52.27, -13033.40)
        elseif Lv >= 2300 and Lv <= 2324 then
            Ms = "Cocoa Warrior"; NameQuest = "ChocQuest1"; QuestLv = 1
            CFrameMon = CFrame.new(167.98, 26.23, -12238.87)
        elseif Lv >= 2325 and Lv <= 2349 then
            Ms = "Chocolate Bar Battler"; NameQuest = "ChocQuest1"; QuestLv = 2
            CFrameMon = CFrame.new(701.31, 25.58, -12708.21)
        elseif Lv >= 2350 and Lv <= 2374 then
            Ms = "Sweet Thief"; NameQuest = "ChocQuest2"; QuestLv = 1
            CFrameMon = CFrame.new(-140.26, 25.58, -12652.31)
        elseif Lv >= 2375 and Lv <= 2399 then
            Ms = "Candy Rebel"; NameQuest = "ChocQuest2"; QuestLv = 2
            CFrameMon = CFrame.new(47.92, 25.58, -13029.24)
        elseif Lv >= 2400 and Lv <= 2424 then
            Ms = "Candy Pirate"; NameQuest = "CandyQuest1"; QuestLv = 1
            CFrameMon = CFrame.new(-1437.56, 17.15, -14385.69)
        elseif Lv >= 2425 and Lv <= 2449 then
            Ms = "Snow Demon"; NameQuest = "CandyQuest1"; QuestLv = 2
            CFrameMon = CFrame.new(-916.22, 17.15, -14638.81)
        elseif Lv >= 2450 and Lv <= 2474 then
            Ms = "Isle Outlaw"; NameQuest = "TikiQuest1"; QuestLv = 1
            CFrameMon = CFrame.new(-16122.41, 10.63, -257.35)
        elseif Lv >= 2475 and Lv <= 2499 then
            Ms = "Island Boy"; NameQuest = "TikiQuest1"; QuestLv = 2
            CFrameMon = CFrame.new(-16736.23, 20.53, -131.72)
        elseif Lv >= 2500 and Lv <= 2524 then
            Ms = "Sun-kissed Warrior"; NameQuest = "TikiQuest2"; QuestLv = 1
            CFrameMon = CFrame.new(-16413.51, 54.64, 1054.44)
        elseif Lv >= 2525 and Lv <= 2549 then
            Ms = "Isle Champion"; NameQuest = "TikiQuest2"; QuestLv = 2
            CFrameMon = CFrame.new(-16787.32, 20.64, 992.13)
        elseif Lv >= 2550 and Lv <= 2574 then
            Ms = "Serpent Hunter"; NameQuest = "TikiQuest3"; QuestLv = 1
            CFrameMon = CFrame.new(-16654.78, 105.29, 1579.67)
        elseif Lv >= 2575 then
            Ms = "Skull Slayer"; NameQuest = "TikiQuest3"; QuestLv = 2
            CFrameMon = CFrame.new(-16654.78, 105.29, 1579.67)
        end
    end
end

--========================================================
-- FUNÇÃO DE ATAQUE (HITBOX DO BLACKTRAP)
--========================================================
function AttackMob(mob)
    local r = root()
    if not r or not mob then return end
    local mr = mob:FindFirstChild("HumanoidRootPart")
    local h = mob:FindFirstChildOfClass("Humanoid")
    if not mr or not h or h.Health <= 0 then return end

    -- Altura sobre o mob
    local p = mr.Position + Vector3.new(0, State.Height, 0)
    r.CFrame = CFrame.new(p, mr.Position)
    r.AssemblyLinearVelocity = Vector3.zero

    -- Hitbox do BlackTrap
    if RegisterAttack and RegisterHit then
        local hits, primary = {}, nil
        local closest = math.huge
        for _, enemy in ipairs(enemies()) do
            if enemy:IsA("Model") then
                local eh = enemy:FindFirstChildOfClass("Humanoid")
                local er = enemy:FindFirstChild("HumanoidRootPart")
                if eh and er and eh.Health > 0 then
                    local d = (er.Position - r.Position).Magnitude
                    if d <= State.HitboxRange then
                        if d < closest then
                            closest = d
                            primary = enemy:FindFirstChild("Head") or er
                        end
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
            for _ = 1, State.HitboxMultiHit do
                pcall(function()
                    RegisterAttack:FireServer(0.0001)
                    RegisterHit:FireServer(primary, hits)
                end)
            end
            return
        end
    end

    -- Fallback: clique
    pcall(function()
        VU:CaptureController()
        VU:Button1Down(Vector2.new(0, 0), WS.CurrentCamera.CFrame)
        task.wait(0.03)
        VU:Button1Up(Vector2.new(0, 0), WS.CurrentCamera.CFrame)
    end)
end

--========================================================
-- FARM LEVEL
--========================================================
local function nearestMob(name, prefix)
    local r = root()
    if not r then return end
    local list = enemiesByName(name, prefix)
    local best, bd = nil, math.huge
    for _, m in ipairs(list) do
        local mr = m:FindFirstChild("HumanoidRootPart")
        if mr then
            local d = (mr.Position - r.Position).Magnitude
            if d < bd then best, bd = m, d end
        end
    end
    return best
end

task.spawn(function()
    while task.wait(0.1) do
        if State.LevelFarmQuest then
            pcall(function()
                CheckLevel()
                if not Ms or not CFrameMon then return end

                -- Auto quest
                local pg = LP.PlayerGui.Main
                if pg and pg.Quest and not pg.Quest.Visible then
                    pcall(function()
                        Rep.Remotes.CommF_:InvokeServer("StartQuest", NameQuest, QuestLv)
                    end)
                end

                -- Vai até o mob
                local mob = nearestMob(Ms, Ms .. " [")
                if mob then
                    local mr = mob:FindFirstChild("HumanoidRootPart")
                    if mr then
                        local d = (mr.Position - root().Position).Magnitude
                        if d > 60 then
                            Tween(CFrame.new(mr.Position + Vector3.new(0, State.Height, 0)))
                        end
                        AttackMob(mob)
                    end
                else
                    -- Vai para o spawn
                    if CFrameMon and root() then
                        local d = (CFrameMon.Position - root().Position).Magnitude
                        if d > 100 then
                            BTP(CFrameMon + Vector3.new(0, State.Height, 0))
                        end
                    end
                end
            end)
        end
    end
end)

--========================================================
-- AUTO CLICK GLOBAL
--========================================================
task.spawn(function()
    while task.wait(0.1) do
        if State.AutoClick then
            pcall(function()
                VU:CaptureController()
                VU:Button1Down(Vector2.new(0, 0), WS.CurrentCamera.CFrame)
                task.wait(0.03)
                VU:Button1Up(Vector2.new(0, 0), WS.CurrentCamera.CFrame)
            end)
        end
    end
end)

--========================================================
-- NOCLIP + INF JUMP
--========================================================
RS.Stepped:Connect(function()
    if State.NoClip then
        pcall(function()
            for _, p in ipairs(LP.Character:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
        end)
    end
end)

UIS.JumpRequest:Connect(function()
    if State.InfJump then
        local h = hum()
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

--========================================================
-- ANTI AFK
--========================================================
LP.Idled:Connect(function()
    if State.AntiAFK then
        VU:CaptureController()
        VU:Button2Down(Vector2.new(0, 0), WS.CurrentCamera.CFrame)
        task.wait(1)
        VU:Button2Up(Vector2.new(0, 0), WS.CurrentCamera.CFrame)
    end
end)

--========================================================
-- SERVER HOP
--========================================================
local function ServerHop()
    local PlaceID = game.PlaceId
    local ok, res = pcall(function()
        return HttpService:JSONDecode(game:HttpGet(
            "https://games.roblox.com/v1/games/" .. PlaceID .. "/servers/Public?sortOrder=Asc&limit=100"))
    end)
    if not ok or not res or not res.data then return Log("Falha ao listar servidores.") end
    for _, v in ipairs(res.data) do
        if v.playing < v.maxPlayers and v.id ~= game.JobId then
            pcall(function()
                TeleportService:TeleportToPlaceInstance(PlaceID, v.id, LP)
            end)
            return
        end
    end
    Log("Nenhum servidor livre.")
end

--========================================================
-- JANELA KAYUI
--========================================================
local Window = KayUI:CreateWindow({
    Name = "KAY BLOX FRUITS",
    Theme = "Blue",
    Width = 560,
    Height = 440
})

local DangerColor = Color3.fromRGB(220, 70, 70)

local function NewTab(Name)
    local Tab = Window:CreateTab(Name)
    Tab.Page = Window.Tabs[#Window.Tabs].Page
    return Tab
end

--========================================================
-- ABA: HOME
--========================================================
local HomeTab = NewTab("HOME")

HomeTab:AddSection("STATUS")
local StatusLabel = HomeTab:AddLabel("Level: ...")
local MoneyLabel = HomeTab:AddLabel("Beli: ...")
local SeaLabel = HomeTab:AddLabel("Sea: " .. (First_Sea and "1" or Second_Sea and "2" or Third_Sea and "3" or "?"))

task.spawn(function()
    while task.wait(1) do
        pcall(function()
            local lvl = LP.Data.Level.Value
            local beli = LP.Data.Beli.Value
            StatusLabel.Text = "Level: " .. lvl
            MoneyLabel.Text = "Beli: " .. beli
        end)
    end
end)

HomeTab:AddSection("MOVIMENTO")
HomeTab:AddSlider({
    Name = "WalkSpeed",
    Min = 16, Max = 200, Default = 26,
    Callback = function(v)
        State.WalkSpeed = v
        local h = hum()
        if h then h.WalkSpeed = v end
    end
})
HomeTab:AddSlider({
    Name = "JumpPower",
    Min = 50, Max = 250, Default = 50,
    Callback = function(v)
        State.JumpPower = v
        local h = hum()
        if h then
            h.UseJumpPower = true
            h.JumpPower = v
        end
    end
})
HomeTab:AddToggle({
    Name = "Infinite Jump",
    Default = false,
    Callback = function(v) State.InfJump = v end
})
HomeTab:AddToggle({
    Name = "NoClip",
    Default = false,
    Callback = function(v) State.NoClip = v end
})

HomeTab:AddSection("ANTI-BAN")
HomeTab:AddToggle({
    Name = "Anti AFK",
    Default = true,
    Callback = function(v) State.AntiAFK = v end
})
HomeTab:AddToggle({
    Name = "Safe Farm (anti-ban)",
    Default = true,
    Callback = function(v) State.SafeFarm = v end
})
HomeTab:AddToggle({
    Name = "Bloqueio Anti-Cheat",
    Default = true,
    Callback = function(v) State.AntiCheatBlock = v end
})
HomeTab:AddToggle({
    Name = "FFlag Report OFF",
    Default = true,
    Callback = function(v) State.FFlagReport = v end
})

HomeTab:AddSection("PERFORMANCE")
HomeTab:AddButton({
    Name = "FPS Boost",
    Callback = function()
        pcall(function()
            local l = game:GetService("Lighting")
            l.GlobalShadows = false
            l.FogEnd = 9e9
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
            for _, v in ipairs(WS:GetDescendants()) do
                if v:IsA("Decal") or v:IsA("Texture") then v.Transparency = 1
                elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then v.Enabled = false end
            end
        end)
        Log("FPS Boost aplicado.")
    end
})
HomeTab:AddButton({
    Name = "Remover névoa",
    Callback = function() game:GetService("Lighting").FogEnd = 9e9 end
})
HomeTab:AddButton({
    Name = "Desbloquear FPS",
    Callback = function() if setfpscap then setfpscap(999) end end
})

HomeTab:AddSection("SERVIDOR")
HomeTab:AddButton({
    Name = "Rejoin",
    Callback = function() TeleportService:Teleport(game.PlaceId, LP) end
})
HomeTab:AddButton({
    Name = "Server Hop",
    Callback = ServerHop
})
HomeTab:AddButton({
    Name = "Entrar nos Pirates",
    Callback = function()
        pcall(function() Rep.Remotes.CommF_:InvokeServer("SetTeam", "Pirates") end)
    end
})
HomeTab:AddButton({
    Name = "Entrar nos Marines",
    Callback = function()
        pcall(function() Rep.Remotes.CommF_:InvokeServer("SetTeam", "Marines") end)
    end
})
HomeTab:AddButton({
    Name = "Destroy GUI",
    Callback = function()
        pcall(function() Window:Destroy() end)
    end
})

--========================================================
-- ABA: MAIN FARM
--========================================================
local FarmTab = NewTab("MAIN FARM")

FarmTab:AddSection("AUTO FARM LEVEL")
FarmTab:AddLabel("Escolhe a quest baseado no seu nível automaticamente.")

local FarmStatus = FarmTab:AddLabel("Status: parado")

FarmTab:AddToggle({
    Name = "Auto Farm Level (Quest automática)",
    Default = false,
    Callback = function(v)
        State.LevelFarmQuest = v
        FarmStatus.Text = v and "Status: farmando..." or "Status: parado"
    end
})

FarmTab:AddToggle({
    Name = "Auto Pirates",
    Default = true,
    Callback = function(v) State.AutoPirates = v end
})

FarmTab:AddSection("AJUSTES DE FARM")
FarmTab:AddSlider({
    Name = "Altura sobre o mob",
    Min = 3, Max = 40, Default = 25,
    Callback = function(v) State.Height = v end
})
FarmTab:AddSlider({
    Name = "Velocidade de viagem",
    Min = 50, Max = 500, Default = 350,
    Callback = function(v) State.Speed = v end
})
FarmTab:AddSlider({
    Name = "Hitbox / Raio de ataque",
    Min = 20, Max = 200, Default = 65,
    Callback = function(v) State.HitboxRange = v end
})
FarmTab:AddSlider({
    Name = "Multi-hit",
    Min = 1, Max = 8, Default = 3,
    Callback = function(v) State.HitboxMultiHit = v end
})

FarmTab:AddSection("AÇÕES")
FarmTab:AddButton({
    Name = "PARAR TUDO",
    Callback = function()
        State.LevelFarmQuest = false
        State.AutoClick = false
        FarmStatus.Text = "Status: parado"
        Log("Farm parado.")
    end
})
FarmTab:AddButton({
    Name = "Diagnóstico",
    Callback = function()
        Log("=== DIAGNÓSTICO ===")
        Log("PlaceId: " .. game.PlaceId)
        Log("Mundo: " .. (First_Sea and "Sea 1" or Second_Sea and "Sea 2" or Third_Sea and "Sea 3" or "?"))
        Log("Anti-cheat hook: " .. tostring(AntiCheatHooked))
        Log("RegisterAttack: " .. tostring(RegisterAttack ~= nil))
        Log("RegisterHit: " .. tostring(RegisterHit ~= nil))
        Log("Enemies: " .. tostring(WS:FindFirstChild("Enemies") ~= nil))
        Log("Level: " .. tostring(LP.Data.Level.Value))
    end
})

--========================================================
-- ABA: TELEPORT
--========================================================
local TeleTab = NewTab("TELEPORT")

local ISLANDS = {
    {First_Sea, "WindMill", Vector3.new(979.80, 16.52, 1429.05)},
    {First_Sea, "Marine", Vector3.new(-2566.43, 6.86, 2045.26)},
    {First_Sea, "Jungle", Vector3.new(-1612.80, 36.85, 149.13)},
    {First_Sea, "Pirate Village", Vector3.new(-1181.31, 4.75, 3803.55)},
    {First_Sea, "Desert", Vector3.new(944.16, 20.92, 4373.30)},
    {First_Sea, "Snow Island", Vector3.new(1347.81, 104.67, -1319.74)},
    {First_Sea, "MarineFord", Vector3.new(-4914.82, 50.96, 4281.03)},
    {First_Sea, "Colosseum", Vector3.new(-1427.62, 7.29, -2792.77)},
    {First_Sea, "Prison", Vector3.new(4875.33, 5.65, 734.85)},
    {First_Sea, "Magma Village", Vector3.new(-5247.72, 12.88, 8504.97)},
    {First_Sea, "Fountain City", Vector3.new(5127.13, 59.50, 4105.45)},
    {Second_Sea, "The Cafe", Vector3.new(-380.48, 77.22, 255.83)},
    {Second_Sea, "Factory", Vector3.new(424.13, 211.16, -427.54)},
    {Second_Sea, "Colosseum", Vector3.new(-1503.62, 219.80, 1369.31)},
    {Second_Sea, "Zombie Island", Vector3.new(-5622.03, 492.20, -781.79)},
    {Second_Sea, "Snow Mountain", Vector3.new(753.14, 408.24, -5274.61)},
    {Second_Sea, "Cursed Ship", Vector3.new(923.40, 125.06, 32885.88)},
    {Second_Sea, "Forgotten Island", Vector3.new(-3032.76, 317.90, -10075.37)},
    {Third_Sea, "Port Town", Vector3.new(-290.74, 6.73, 5343.55)},
    {Third_Sea, "Great Tree", Vector3.new(2681.27, 1682.81, -7190.99)},
    {Third_Sea, "Castle On The Sea", Vector3.new(-5074.46, 314.52, -2991.05)},
    {Third_Sea, "Hydra Island", Vector3.new(5228.88, 604.23, 345.04)},
    {Third_Sea, "Floating Turtle", Vector3.new(-13274.53, 531.82, -7579.22)},
    {Third_Sea, "Haunted Castle", Vector3.new(-9515.37, 164.01, 5786.06)},
    {Third_Sea, "Ice Cream Island", Vector3.new(-902.57, 79.93, -10988.85)},
    {Third_Sea, "Cake Island", Vector3.new(-1884.77, 19.33, -11666.90)},
    {Third_Sea, "Tiki Outpost", Vector3.new(-1149.33, 13.58, -14445.61)},
}

TeleTab:AddSection("ILHAS")
local islandNames = {}
for _, isl in ipairs(ISLANDS) do
    if isl[1] then islandNames[#islandNames + 1] = isl[2] end
end

local islandIndex = 1
local islandLabel = TeleTab:AddLabel("Ilha: " .. (islandNames[1] or "-"))

local function updateIslandLabel()
    islandLabel.Text = "Ilha: " .. (islandNames[islandIndex] or "-") .. " (" .. islandIndex .. "/" .. #islandNames .. ")"
end

TeleTab:AddButton({
    Name = "◀ Ilha anterior",
    Callback = function()
        islandIndex = islandIndex - 1
        if islandIndex < 1 then islandIndex = #islandNames end
        updateIslandLabel()
    end
})
TeleTab:AddButton({
    Name = "Próxima ilha ▶",
    Callback = function()
        islandIndex = islandIndex % #islandNames + 1
        updateIslandLabel()
    end
})
TeleTab:AddButton({
    Name = "Ir para ilha selecionada (BTP)",
    Callback = function()
        local name = islandNames[islandIndex]
        for _, isl in ipairs(ISLANDS) do
            if isl[2] == name and isl[1] then
                BTP(CFrame.new(isl[3]))
                Log("Indo para " .. name)
                return
            end
        end
        Log("Ilha não pertence a este mar.")
    end
})

TeleTab:AddSection("NPCs")
local NPCS = {
    {First_Sea, "Fruit Dealer", Vector3.new(-923.26, 7.68, 1608.61)},
    {First_Sea, "Ability Teacher", Vector3.new(-1057.68, 9.65, 1799.49)},
    {First_Sea, "Remove Fruit", Vector3.new(5664.80, 64.68, 867.86)},
    {Second_Sea, "Blox Fruits Dealer", Vector3.new(-450.73, 73.05, 355.64)},
    {Second_Sea, "Awakening Expert", Vector3.new(-408.10, 16.05, 247.43)},
    {Third_Sea, "Blox Fruits Dealer", Vector3.new(-12511, 337, -7448)},
    {Third_Sea, "Elite Hunter", Vector3.new(-5420, 314, -2828)},
    {Third_Sea, "Player Hunter", Vector3.new(-5559, 314, -2840)},
    {Third_Sea, "Random Devil Fruit", Vector3.new(-12491, 337, -7449)},
}
local npcNames = {}
for _, n in ipairs(NPCS) do
    if n[1] then npcNames[#npcNames + 1] = n[2] end
end
local npcIndex = 1
local npcLabel = TeleTab:AddLabel("NPC: " .. (npcNames[1] or "-"))
local function updateNpcLabel()
    npcLabel.Text = "NPC: " .. (npcNames[npcIndex] or "-") .. " (" .. npcIndex .. "/" .. #npcNames .. ")"
end
TeleTab:AddButton({
    Name = "◀ NPC anterior",
    Callback = function()
        npcIndex = npcIndex - 1
        if npcIndex < 1 then npcIndex = #npcNames end
        updateNpcLabel()
    end
})
TeleTab:AddButton({
    Name = "Próximo NPC ▶",
    Callback = function()
        npcIndex = npcIndex % #npcNames + 1
        updateNpcLabel()
    end
})
TeleTab:AddButton({
    Name = "Ir para NPC selecionado",
    Callback = function()
        local name = npcNames[npcIndex]
        for _, n in ipairs(NPCS) do
            if n[2] == name and n[1] then
                BTP(CFrame.new(n[3]))
                Log("Indo para " .. name)
                return
            end
        end
        Log("NPC não pertence a este mar.")
    end
})
TeleTab:AddButton({
    Name = "Parar teleporte",
    Callback = function()
        _G.StopTween = true
        task.wait(0.2)
        _G.StopTween = false
    end
})

--========================================================
-- ABA: COMBATE
--========================================================
local CombatTab = NewTab("COMBATE")

CombatTab:AddSection("AUTO CLICK")
CombatTab:AddToggle({
    Name = "Auto Click",
    Default = false,
    Callback = function(v) State.AutoClick = v end
})
CombatTab:AddButton({
    Name = "Auto Haki (Buso)",
    Callback = function()
        pcall(function()
            local c = LP.Character
            if c and not c:FindFirstChild("HasBuso") then
                Rep.Remotes.CommF_:InvokeServer("Buso")
            end
        end)
    end
})

CombatTab:AddSection("HITBOX")
CombatTab:AddLabel("O hitbox já é aplicado automaticamente durante o auto farm level.")
CombatTab:AddSlider({
    Name = "Raio do hitbox",
    Min = 20, Max = 200, Default = 65,
    Callback = function(v) State.HitboxRange = v end
})
CombatTab:AddSlider({
    Name = "Multi-hit por frame",
    Min = 1, Max = 8, Default = 3,
    Callback = function(v) State.HitboxMultiHit = v end
})

--========================================================
-- ABA: SHOP
--========================================================
local ShopTab = NewTab("SHOP")

ShopTab:AddSection("HABILIDADES")
ShopTab:AddButton({
    Name = "Comprar Buso",
    Callback = function()
        pcall(function() Rep.Remotes.CommF_:InvokeServer("BuyHaki", "Buso") end)
    end
})
ShopTab:AddButton({
    Name = "Comprar Geppo",
    Callback = function()
        pcall(function() Rep.Remotes.CommF_:InvokeServer("BuyHaki", "Geppo") end)
    end
})
ShopTab:AddButton({
    Name = "Comprar Soru",
    Callback = function()
        pcall(function() Rep.Remotes.CommF_:InvokeServer("BuyHaki", "Soru") end)
    end
})
ShopTab:AddButton({
    Name = "Comprar Observation Haki",
    Callback = function()
        pcall(function() Rep.Remotes.CommF_:InvokeServer("KenTalk", "Buy") end)
    end
})

ShopTab:AddSection("FRUTAS")
ShopTab:AddButton({
    Name = "Guardar todas as frutas",
    Callback = function()
        pcall(function()
            local function store(container)
                for _, t in ipairs(container:GetChildren()) do
                    if t:IsA("Tool") and t.Name:find("Fruit") then
                        Rep.Remotes.CommF_:InvokeServer("StoreFruit", t:GetAttribute("OriginalName"), t)
                    end
                end
            end
            store(LP.Backpack)
            if LP.Character then store(LP.Character) end
        end)
        Log("Frutas guardadas.")
    end
})

--========================================================
-- ABA: MISC
--========================================================
local MiscTab = NewTab("MISC")

MiscTab:AddSection("MUNDOS")
MiscTab:AddButton({
    Name = "Ir para o 1º Mar",
    Callback = function() pcall(function() Rep.Remotes.CommF_:InvokeServer("TravelMain") end) end
})
MiscTab:AddButton({
    Name = "Ir para o 2º Mar",
    Callback = function() pcall(function() Rep.Remotes.CommF_:InvokeServer("TravelDressrosa") end) end
})
MiscTab:AddButton({
    Name = "Ir para o 3º Mar",
    Callback = function() pcall(function() Rep.Remotes.CommF_:InvokeServer("TravelZou") end) end
})

MiscTab:AddSection("CONTA")
MiscTab:AddButton({
    Name = "Definir spawn aqui",
    Callback = function() pcall(function() Rep.Remotes.CommF_:InvokeServer("SetSpawnPoint") end) end
})

--========================================================
-- ABA: LOG
--========================================================
local LogTab = NewTab("LOG")

LogTab:AddSection("REGISTROS")
LogTab:AddLabel("Últimas ações do KAY BLOX.")

LogTab:AddButton({
    Name = "Mostrar últimos registros",
    Callback = function()
        local start = math.max(1, #Logs - 20)
        for i = start, #Logs do
            print(Logs[i])
        end
    end
})

--========================================================
-- FINAL
--========================================================
print("================================")
print("[KAY BF] CARREGADO")
print("Versão:", VERSION)
print("Mundo:", First_Sea and "Sea 1" or Second_Sea and "Sea 2" or Third_Sea and "Sea 3" or "?")
print("Jogador:", LP.Name)
print("Anti-cheat:", AntiCheatHooked and "ATIVO" or "INDISPONÍVEL")
print("================================")
