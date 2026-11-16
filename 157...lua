--========================================================
-- KAY BLOX | DEV EDITION
-- VERSION 3.2
-- Kay Explorer (estilo Dex) + KaySpy (Remote Spy)
--========================================================

--========================================================
-- CARREGAR KAYUI
--========================================================

local KayUI_URL =
    "https://raw.githubusercontent.com/Kaka9191/KayUi/refs/heads/main/kayUI.lua"

local Success, Result = pcall(function()
    return loadstring(game:HttpGet(KayUI_URL))()
end)

if not Success or not Result then
    warn("[KAY BLOX DEV] Falha ao carregar KayUI:", Result)
    return
end

local KayUI = Result
local Theme = KayUI.Theme

--========================================================
-- SERVIÇOS
--========================================================

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LogService = game:GetService("LogService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local TeleportService = game:GetService("TeleportService")

local LocalPlayer = Players.LocalPlayer

--========================================================
-- CONFIGURAÇÕES
--========================================================

local VERSION = "3.2"

local Window = KayUI:CreateWindow({
    Name = "KAY BLOX | DEV",
    Theme = "Blue",
    Width = 540,
    Height = 430
})

local DangerColor = Color3.fromRGB(220, 70, 70)

-- A KayUI não expõe .Page no objeto da aba; pegamos da lista interna.
local function NewTab(Name)

    local Tab = Window:CreateTab(Name)

    Tab.Page = Window.Tabs[#Window.Tabs].Page

    return Tab
end

--========================================================
-- SISTEMA DE LOG
--========================================================

local Logs = {}

local function AddLog(Message)

    local Entry = os.date("%H:%M:%S")
        .. " | "
        .. tostring(Message)

    table.insert(Logs, Entry)

    if #Logs > 100 then
        table.remove(Logs, 1)
    end

    print("[KAY BLOX DEV]", Message)
end

--========================================================
-- FUNÇÕES AUXILIARES
--========================================================

local function SafeGet(Function)

    local Ok, Value = pcall(Function)

    if Ok then
        return Value
    end

    return nil
end

local function GetFullPath(Object)

    if not Object then
        return "N/A"
    end

    return SafeGet(function()
        return Object:GetFullName()
    end) or Object.Name
end

local function CopyText(Text)

    if setclipboard then

        local Ok = pcall(function()
            setclipboard(tostring(Text))
        end)

        if Ok then
            AddLog("Texto copiado.")
            return true
        end
    end

    AddLog("Clipboard indisponível.")
    return false
end

local function FormatValue(Value)

    local Type = typeof(Value)

    if Type == "nil" then
        return "nil"
    end

    if Type == "Instance" then
        return SafeGet(function()
            return Value:GetFullName()
        end) or tostring(Value)
    end

    if Type == "number" then
        return tostring(math.floor(Value * 1000 + 0.5) / 1000)
    end

    if Type == "Vector3" then
        return string.format(
            "%.3f, %.3f, %.3f",
            Value.X,
            Value.Y,
            Value.Z
        )
    end

    if Type == "Vector2" then
        return string.format(
            "%.3f, %.3f",
            Value.X,
            Value.Y
        )
    end

    if Type == "Color3" then
        return string.format(
            "%d, %d, %d",
            math.floor(Value.R * 255 + 0.5),
            math.floor(Value.G * 255 + 0.5),
            math.floor(Value.B * 255 + 0.5)
        )
    end

    if Type == "CFrame" then
        return tostring(Value.Position)
    end

    if Type == "EnumItem" then
        return Value.Name
    end

    if Type == "BrickColor" then
        return Value.Name
    end

    if Type == "table" then
        return "{table}"
    end

    return tostring(Value)
end

-- Palavras reservadas / membros (para gerar caminhos Lua corretos)

local LuaKeywords = {}

for _, Word in ipairs({
    "and", "break", "do", "else", "elseif", "end", "false", "for",
    "function", "if", "in", "local", "nil", "not", "or", "repeat",
    "return", "then", "true", "until", "while", "continue"
}) do
    LuaKeywords[Word] = true
end

local InstanceMembers = {
    Name = true, Parent = true, ClassName = true, Clone = true,
    Destroy = true, Changed = true, Archivable = true
}

local function IsIdentifier(Name)
    return string.match(Name, "^[%a_][%w_]*$") ~= nil
        and not LuaKeywords[Name]
end

local function Escape(Text)
    Text = string.gsub(Text, "\\", "\\\\")
    Text = string.gsub(Text, '"', '\\"')
    Text = string.gsub(Text, "\n", "\\n")
    return Text
end

-- Retorna um caminho Lua utilizável (ou nil se estiver fora do game)
local function GetLuaPath(Object)

    if Object == game then
        return "game"
    end

    local Chain = {}
    local Current = Object

    while Current and Current ~= game do
        table.insert(Chain, 1, Current)
        Current = Current.Parent
    end

    if Current ~= game then
        return nil
    end

    local Path = "game"

    for Index, Item in ipairs(Chain) do

        if Index == 1 then

            Path = Path .. ':GetService("' .. Escape(Item.ClassName) .. '")'

        elseif Index == 2
            and Item == LocalPlayer
            and Chain[1] == Players then

            Path = Path .. ".LocalPlayer"

        else

            local Name = Item.Name

            if IsIdentifier(Name) and not InstanceMembers[Name] then
                Path = Path .. "." .. Name
            else
                Path = Path .. '["' .. Escape(Name) .. '"]'
            end
        end
    end

    return Path
end

--========================================================
-- HELPERS DE INTERFACE
--========================================================

local function New(Class, Props, Parent)

    local Object = Instance.new(Class)

    if Object:IsA("GuiObject") then
        Object.BorderSizePixel = 0
    end

    for Key, Value in pairs(Props or {}) do
        Object[Key] = Value
    end

    Object.Parent = Parent

    return Object
end

local function Round(Object, Radius)

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, Radius or 6)
    Corner.Parent = Object
end

local function Pad(Object, Left, Right)

    local Padding = Instance.new("UIPadding")
    Padding.PaddingLeft = UDim.new(0, Left or 0)
    Padding.PaddingRight = UDim.new(0, Right or 0)
    Padding.Parent = Object
end

-- Libera a página da aba para layout manual (sem rolagem própria)
local function PrepareFreePage(Tab)

    local Page = Tab.Page

    pcall(function()
        Page.AutomaticCanvasSize = Enum.AutomaticSize.None
    end)

    Page.ScrollingEnabled = false
    Page.CanvasSize = UDim2.new(0, 0, 1, 0)

    for _, Child in ipairs(Page:GetChildren()) do

        if Child:IsA("UIListLayout")
        or Child:IsA("UIGridLayout")
        or Child:IsA("UIPadding") then

            Child:Destroy()
        end
    end

    return New("Frame", {
        Name = "KayRoot",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 4, 0, 3),
        Size = UDim2.new(1, -8, 1, -6)
    }, Page)
end

local function MakeButton(Parent, Text, Size, Callback)

    local Button = New("TextButton", {
        Size = Size,
        BackgroundColor3 = Theme.Card,
        TextColor3 = Theme.Text,
        Text = Text,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = true
    }, Parent)

    Round(Button, 6)

    if Callback then
        Button.Activated:Connect(Callback)
    end

    return Button
end

-- Barra horizontal rolável de botões
local function MakeBar(Parent, Position, Size)

    local Bar = New("ScrollingFrame", {
        Position = Position,
        Size = Size,
        BackgroundTransparency = 1,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.X,
        ScrollingDirection = Enum.ScrollingDirection.X
    }, Parent)

    local Layout = Instance.new("UIListLayout")
    Layout.FillDirection = Enum.FillDirection.Horizontal
    Layout.Padding = UDim.new(0, 4)
    Layout.SortOrder = Enum.SortOrder.LayoutOrder
    Layout.VerticalAlignment = Enum.VerticalAlignment.Center
    Layout.Parent = Bar

    return Bar
end

local function BarButton(Bar, Text, Width, Callback)
    return MakeButton(Bar, Text, UDim2.new(0, Width, 1, -2), Callback)
end

--========================================================
-- ABA GERAL
--========================================================

local GeneralTab = Window:CreateTab("GERAL")

local GameName = "Desconhecido"

pcall(function()
    GameName = MarketplaceService:GetProductInfo(
        game.PlaceId
    ).Name
end)

GeneralTab:AddSection("JOGO")

GeneralTab:AddLabel("Nome: " .. GameName)
GeneralTab:AddLabel("PlaceId: " .. tostring(game.PlaceId))
GeneralTab:AddLabel("JobId: " .. tostring(game.JobId))

GeneralTab:AddSection("JOGADOR")

GeneralTab:AddLabel("Nome: " .. LocalPlayer.Name)
GeneralTab:AddLabel("DisplayName: " .. LocalPlayer.DisplayName)
GeneralTab:AddLabel("UserId: " .. tostring(LocalPlayer.UserId))

GeneralTab:AddSection("KAY BLOX")

GeneralTab:AddLabel("Versão DEV: " .. VERSION)
GeneralTab:AddLabel("Biblioteca: KayUI " .. tostring(KayUI.Version))

GeneralTab:AddButton({
    Name = "Copiar informações do jogo",

    Callback = function()

        local Data = {
            Game = GameName,
            PlaceId = game.PlaceId,
            JobId = game.JobId,
            Player = LocalPlayer.Name,
            UserId = LocalPlayer.UserId,
            Version = VERSION
        }

        CopyText(HttpService:JSONEncode(Data))
    end
})


--========================================================
-- COORDENADAS EM JSON (nome + id do jogo)
--========================================================

local CoordFile = "KayBlox_Coordenadas.json"
local CoordList = {}
local CoordNameBox = nil
local CoordCountLabel = nil

local function LoadCoords()

    if not (isfile and readfile) then
        return
    end

    pcall(function()

        if isfile(CoordFile) then

            local Data = HttpService:JSONDecode(readfile(CoordFile))

            if type(Data) == "table" and type(Data.Coordinates) == "table" then
                CoordList = Data.Coordinates
            end
        end
    end)
end

local function WriteCoords()

    if not writefile then
        return false
    end

    return (pcall(function()
        writefile(CoordFile, HttpService:JSONEncode({
            Version = 1,
            Coordinates = CoordList
        }))
    end))
end

local function CoordsForThisGame()

    local List = {}

    for _, Entry in ipairs(CoordList) do

        if Entry.PlaceId == game.PlaceId then
            table.insert(List, Entry)
        end
    end

    return List
end

local function UpdateCoordCount()

    if CoordCountLabel then
        CoordCountLabel.Text = "Salvas neste jogo: "
            .. #CoordsForThisGame() .. " | arquivo: " .. CoordFile
    end
end

local function Round3(Number)
    return math.floor(Number * 1000 + 0.5) / 1000
end

-- Salva a coordenada no JSON com nome do jogo e id do jogo
local function SaveCoordinate(Position, CF, Source, ForcedName)

    CF = CF or CFrame.new(Position)

    local Typed = CoordNameBox and CoordNameBox.Text or ""
    Typed = string.match(Typed, "^%s*(.-)%s*$")

    local Wanted = ForcedName or (Typed ~= "" and Typed or nil)

    -- mesma posição já salva: só renomeia (se o nome mudou)
    for _, Entry in ipairs(CoordsForThisGame()) do

        if (Vector3.new(Entry.X, Entry.Y, Entry.Z) - Position).Magnitude < 0.05 then

            if Wanted and Wanted ~= Entry.Name then
                Entry.Name = Wanted
                WriteCoords()
                AddLog("Coordenada renomeada: " .. Wanted)
            else
                AddLog("Coordenada já salva: " .. tostring(Entry.Name))
            end

            return Entry
        end
    end

    local Components = {}

    for _, Number in ipairs({CF:GetComponents()}) do
        table.insert(Components, Round3(Number))
    end

    local Entry = {
        Name = Wanted or ("Coord " .. (#CoordsForThisGame() + 1)),
        GameName = GameName,
        PlaceId = game.PlaceId,
        GameId = game.GameId,
        X = Round3(Position.X),
        Y = Round3(Position.Y),
        Z = Round3(Position.Z),
        CFrame = Components,
        Source = Source or "manual",
        Date = os.date("%Y-%m-%d %H:%M:%S")
    }

    table.insert(CoordList, Entry)

    if CoordNameBox then
        CoordNameBox.Text = ""
    end

    local Saved = WriteCoords()

    UpdateCoordCount()

    AddLog(Saved
        and ("Coordenada salva no JSON: " .. Entry.Name)
        or "Coordenada só na memória (writefile indisponível).")

    return Entry
end

LoadCoords()

--========================================================
-- ABA DEV
--========================================================

local DevTab = NewTab("DEV")

DevTab:AddSection("SISTEMA")

DevTab:AddLabel("KAY BLOX DEV Edition")
DevTab:AddLabel("KayUI: " .. tostring(KayUI.Version))
DevTab:AddLabel("Modo: Ferramentas de desenvolvimento")

DevTab:AddButton({
    Name = "Copiar PlaceId",
    Callback = function()
        CopyText(game.PlaceId)
    end
})

DevTab:AddButton({
    Name = "Copiar JobId",
    Callback = function()
        CopyText(game.JobId)
    end
})

DevTab:AddButton({
    Name = "Copiar caminho do personagem",

    Callback = function()

        local Character = LocalPlayer.Character

        if Character then
            CopyText(GetLuaPath(Character) or GetFullPath(Character))
        else
            AddLog("Personagem não encontrado.")
        end
    end
})

DevTab:AddSection("COORDENADAS")

local CoordLabel = DevTab:AddLabel("Posição: aguardando personagem...")

CoordNameBox = New("TextBox", {
    Size = UDim2.new(1, -5, 0, 38),
    BackgroundColor3 = Theme.Card,
    TextColor3 = Theme.Text,
    PlaceholderColor3 = Theme.Muted,
    PlaceholderText = "Nome da coordenada (opcional)...",
    Text = "",
    TextSize = 12,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false,
    TextXAlignment = Enum.TextXAlignment.Left
}, DevTab.Page)

Round(CoordNameBox, 8)
Pad(CoordNameBox, 10, 10)

CoordCountLabel = DevTab:AddLabel("")
UpdateCoordCount()

local function GetPlayerRoot()

    local Character = LocalPlayer.Character

    return Character and Character:FindFirstChild("HumanoidRootPart")
end

task.spawn(function()

    while true do

        task.wait(0.3)

        local Root = GetPlayerRoot()

        if Root and CoordLabel and CoordLabel.Parent then
            CoordLabel.Text = "Posição: " .. string.format(
                "%.2f, %.2f, %.2f",
                Root.Position.X, Root.Position.Y, Root.Position.Z
            )
        end
    end
end)

DevTab:AddButton({
    Name = "Copiar coordenadas (X, Y, Z)",

    Callback = function()

        local Root = GetPlayerRoot()

        if not Root then
            AddLog("HumanoidRootPart não encontrado.")
            return
        end

        local P = Root.Position

        CopyText(string.format("%.3f, %.3f, %.3f", P.X, P.Y, P.Z))
        SaveCoordinate(P, Root.CFrame, "DEV: X, Y, Z")
    end
})

DevTab:AddButton({
    Name = "Copiar como Vector3.new(...)",

    Callback = function()

        local Root = GetPlayerRoot()

        if not Root then
            AddLog("HumanoidRootPart não encontrado.")
            return
        end

        local P = Root.Position

        CopyText(string.format(
            "Vector3.new(%.3f, %.3f, %.3f)", P.X, P.Y, P.Z
        ))
        SaveCoordinate(P, Root.CFrame, "DEV: Vector3")
    end
})

DevTab:AddButton({
    Name = "Copiar como CFrame.new(...) completo",

    Callback = function()

        local Root = GetPlayerRoot()

        if not Root then
            AddLog("HumanoidRootPart não encontrado.")
            return
        end

        local Parts = {}

        for _, Number in ipairs({Root.CFrame:GetComponents()}) do
            Parts[#Parts + 1] = string.format("%.4f", Number)
        end

        CopyText("CFrame.new(" .. table.concat(Parts, ", ") .. ")")
        SaveCoordinate(Root.Position, Root.CFrame, "DEV: CFrame")
    end
})

DevTab:AddButton({
    Name = "Copiar código de teleporte",

    Callback = function()

        local Root = GetPlayerRoot()

        if not Root then
            AddLog("HumanoidRootPart não encontrado.")
            return
        end

        local P = Root.Position

        CopyText(string.format(
            'game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(%.3f, %.3f, %.3f)',
            P.X, P.Y, P.Z
        ))
        SaveCoordinate(P, Root.CFrame, "DEV: teleporte")
    end
})

DevTab:AddSection("COORDENADAS SALVAS (JSON)")

DevTab:AddButton({
    Name = "Salvar coordenada atual (sem copiar)",

    Callback = function()

        local Root = GetPlayerRoot()

        if not Root then
            AddLog("HumanoidRootPart não encontrado.")
            return
        end

        SaveCoordinate(Root.Position, Root.CFrame, "DEV: salvar")
    end
})

DevTab:AddButton({
    Name = "Listar coordenadas deste jogo (no LOG)",

    Callback = function()

        local List = CoordsForThisGame()

        AddLog("--- " .. GameName .. " (" .. game.PlaceId .. ") ---")

        for _, Entry in ipairs(List) do
            AddLog(string.format(
                "%s: %.1f, %.1f, %.1f",
                tostring(Entry.Name), Entry.X, Entry.Y, Entry.Z
            ))
        end

        if #List == 0 then
            AddLog("Nenhuma coordenada salva neste jogo.")
        end
    end
})

DevTab:AddButton({
    Name = "Copiar JSON deste jogo",

    Callback = function()

        local Ok, Encoded = pcall(function()
            return HttpService:JSONEncode({
                GameName = GameName,
                PlaceId = game.PlaceId,
                GameId = game.GameId,
                Coordinates = CoordsForThisGame()
            })
        end)

        if Ok then
            CopyText(Encoded)
        else
            AddLog("Falha ao gerar JSON.")
        end
    end
})

DevTab:AddButton({
    Name = "Apagar a última coordenada deste jogo",

    Callback = function()

        for Index = #CoordList, 1, -1 do

            if CoordList[Index].PlaceId == game.PlaceId then

                local Removed = table.remove(CoordList, Index)

                WriteCoords()
                UpdateCoordCount()
                AddLog("Apagada: " .. tostring(Removed.Name))

                return
            end
        end

        AddLog("Nenhuma coordenada para apagar.")
    end
})

DevTab:AddButton({
    Name = "Apagar TODAS as coordenadas deste jogo",

    Callback = function()

        for Index = #CoordList, 1, -1 do

            if CoordList[Index].PlaceId == game.PlaceId then
                table.remove(CoordList, Index)
            end
        end

        WriteCoords()
        UpdateCoordCount()
        AddLog("Coordenadas deste jogo apagadas.")
    end
})

DevTab:AddSection("PERSONAGEM")

DevTab:AddButton({
    Name = "Atualizar personagem",

    Callback = function()

        local Character = LocalPlayer.Character

        if Character then
            AddLog("Personagem: " .. Character.Name)
        else
            AddLog("Personagem não carregado.")
        end
    end
})

--========================================================
-- ABA LOG
--========================================================

local LogTab = NewTab("LOG")

LogTab:AddSection("REGISTROS DO KAY BLOX")

LogTab:AddLabel(
    "Registros das ações executadas pelo KAY BLOX DEV."
)

local LogOutput = Instance.new("TextLabel")

LogOutput.Name = "KayDevLogOutput"
LogOutput.Size = UDim2.new(1, -10, 0, 300)
LogOutput.BackgroundColor3 = Theme.Card
LogOutput.TextColor3 = Theme.Text
LogOutput.TextSize = 11
LogOutput.Font = Enum.Font.Code
LogOutput.TextXAlignment = Enum.TextXAlignment.Left
LogOutput.TextYAlignment = Enum.TextYAlignment.Top
LogOutput.TextWrapped = true
LogOutput.Text = "Nenhum registro ainda."
LogOutput.Parent = LogTab.Page

local LogPadding = Instance.new("UIPadding")
LogPadding.PaddingTop = UDim.new(0, 8)
LogPadding.PaddingLeft = UDim.new(0, 8)
LogPadding.PaddingRight = UDim.new(0, 8)
LogPadding.Parent = LogOutput

local function UpdateLogs()

    local Text = ""

    for Index = math.max(1, #Logs - 25), #Logs do
        Text = Text .. Logs[Index] .. "\n"
    end

    if Text == "" then
        Text = "Nenhum registro ainda."
    end

    LogOutput.Text = Text
end

LogTab:AddButton({
    Name = "Atualizar registros",
    Callback = UpdateLogs
})

LogTab:AddButton({
    Name = "Copiar registros",
    Callback = function()
        CopyText(table.concat(Logs, "\n"))
    end
})

--========================================================
--========================================================
-- ABA KAY EXPLORER (ESTILO DEX)
--========================================================
--========================================================

local ExplorerTab = NewTab("KAY EXPLORER")
local ExplorerRoot = PrepareFreePage(ExplorerTab)

local ROW = 28
local MAX_NODES = 6000

--========================================================
-- ESTADO
--========================================================

local Expanded = {}      -- [Instance] = true
local Flat = {}          -- lista plana de nós visíveis
local Selected = nil
local Searching = false
local SearchToken = 0
local NilMode = false
local PropsOpen = false

local Rebuild, Render, Select, Reveal, OpenProps, CloseProps, BuildProps

--========================================================
-- INTERFACE PRINCIPAL
--========================================================

local SearchBox = New("TextBox", {
    Size = UDim2.new(1, 0, 0, 30),
    BackgroundColor3 = Theme.Card,
    TextColor3 = Theme.Text,
    PlaceholderColor3 = Theme.Muted,
    PlaceholderText = "Pesquisar nome ou classe...",
    Text = "",
    TextSize = 12,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false,
    TextXAlignment = Enum.TextXAlignment.Left
}, ExplorerRoot)

Round(SearchBox, 7)
Pad(SearchBox, 10, 10)

local Toolbar = New("Frame", {
    Position = UDim2.new(0, 0, 0, 34),
    Size = UDim2.new(1, 0, 0, 26),
    BackgroundTransparency = 1
}, ExplorerRoot)

do
    local Layout = Instance.new("UIListLayout")
    Layout.FillDirection = Enum.FillDirection.Horizontal
    Layout.Padding = UDim.new(0, 4)
    Layout.Parent = Toolbar
end

local function ToolButton(Text, Callback)
    return MakeButton(Toolbar, Text, UDim2.new(0.25, -3, 1, 0), Callback)
end

local InfoLabel = New("TextLabel", {
    Position = UDim2.new(0, 0, 0, 62),
    Size = UDim2.new(1, 0, 0, 16),
    BackgroundTransparency = 1,
    TextColor3 = Theme.Muted,
    TextSize = 10,
    Font = Enum.Font.Code,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    Text = ""
}, ExplorerRoot)

local Tree = New("ScrollingFrame", {
    Position = UDim2.new(0, 0, 0, 80),
    Size = UDim2.new(1, 0, 1, -114),
    BackgroundColor3 = Theme.Sidebar,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new(),
    ScrollingDirection = Enum.ScrollingDirection.Y
}, ExplorerRoot)

Round(Tree, 8)

local ActionBar = MakeBar(
    ExplorerRoot,
    UDim2.new(0, 0, 1, -30),
    UDim2.new(1, 0, 0, 30)
)

--========================================================
-- ÍCONES
--========================================================

local function GetIcon(Object)

    local Ok, Icon = pcall(function()

        if Object.Parent == game then return "⚙" end
        if Object:IsA("Folder") then return "▤" end
        if Object:IsA("Model") then return "◈" end
        if Object:IsA("Humanoid") then return "☺" end
        if Object:IsA("BasePart") then return "▣" end
        if Object:IsA("LuaSourceContainer") then return "ƒ" end
        if Object:IsA("BaseRemoteEvent")
            or Object:IsA("RemoteFunction") then return "⚡" end
        if Object:IsA("ValueBase") then return "●" end
        if Object:IsA("GuiObject") or Object:IsA("LayerCollector") then
            return "▦"
        end
        if Object:IsA("Sound") then return "♪" end
        if Object:IsA("Camera") then return "◎" end
        if Object:IsA("Light") then return "✦" end
        if Object:IsA("ProximityPrompt")
            or Object:IsA("ClickDetector") then return "☝" end

        return "◆"
    end)

    return Ok and Icon or "◆"
end

--========================================================
-- CONSTRUIR A LISTA PLANA
--========================================================

local function SortedChildren(Object)

    local Ok, Children = pcall(function()
        return Object:GetChildren()
    end)

    if not Ok then
        return {}
    end

    if #Children <= 2500 then
        table.sort(Children, function(A, B)
            return string.lower(A.Name) < string.lower(B.Name)
        end)
    end

    return Children
end

local function Walk(Object, Depth)

    for _, Child in ipairs(SortedChildren(Object)) do

        if #Flat >= MAX_NODES then
            return
        end

        Flat[#Flat + 1] = {Obj = Child, Depth = Depth}

        if Expanded[Child] then
            Walk(Child, Depth + 1)
        end
    end
end

local function BuildFlat()

    table.clear(Flat)

    local Roots

    if NilMode and getnilinstances then

        local Ok, List = pcall(getnilinstances)
        Roots = {}

        if Ok and type(List) == "table" then
            for _, Item in ipairs(List) do
                if typeof(Item) == "Instance" and Item.Parent == nil then
                    table.insert(Roots, Item)
                end
            end
        end
    else
        Roots = SortedChildren(game)
    end

    for _, Root in ipairs(Roots) do

        if #Flat >= MAX_NODES then
            break
        end

        Flat[#Flat + 1] = {Obj = Root, Depth = 0}

        if Expanded[Root] then
            Walk(Root, 1)
        end
    end
end

--========================================================
-- RENDERIZAÇÃO VIRTUAL (SÓ AS LINHAS VISÍVEIS EXISTEM)
--========================================================

local Pool = {}

local function UpdateInfo()

    local Left

    if Searching then
        Left = "RESULTADOS: " .. #Flat
    else
        Left = (NilMode and "NIL | " or "") .. "ITENS: " .. #Flat
    end

    if Selected then
        Left = Left .. " | " .. GetFullPath(Selected)
    end

    InfoLabel.Text = Left
end

local function ToggleNode(Object)

    Expanded[Object] = not Expanded[Object] or nil
    Rebuild()
end

local function MakeRow()

    local Frame = New("Frame", {
        Size = UDim2.new(1, 0, 0, ROW),
        BackgroundColor3 = Theme.Accent,
        BackgroundTransparency = 1
    }, Tree)

    local Arrow = New("TextButton", {
        Size = UDim2.new(0, 24, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = Theme.Muted,
        TextSize = 13,
        Font = Enum.Font.GothamBold
    }, Frame)

    local Label = New("TextButton", {
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = Theme.Text,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd
    }, Frame)

    local Row = {Frame = Frame, Arrow = Arrow, Label = Label}

    Arrow.Activated:Connect(function()
        if Row.Node then
            ToggleNode(Row.Node.Obj)
        end
    end)

    Label.Activated:Connect(function()
        if Row.Node then
            Select(Row.Node.Obj)
        end
    end)

    return Row
end

Render = function()

    local ViewHeight = Tree.AbsoluteSize.Y

    if ViewHeight < 50 then
        ViewHeight = 300
    end

    local Needed = math.min(math.ceil(ViewHeight / ROW) + 2, 45)
    local First = math.floor(Tree.CanvasPosition.Y / ROW) + 1

    for Index = 1, Needed do

        local Row = Pool[Index]

        if not Row then
            Row = MakeRow()
            Pool[Index] = Row
        end

        local Node = Flat[First + Index - 1]
        Row.Node = Node

        if Node and Node.Obj then

            local Object = Node.Obj
            local Indent = Node.Depth * 14

            Row.Frame.Visible = true
            Row.Frame.Position = UDim2.new(
                0, 0, 0, (First + Index - 2) * ROW
            )

            Row.Frame.BackgroundTransparency =
                (Object == Selected) and 0.65 or 1

            local HasKids = SafeGet(function()
                return #Object:GetChildren() > 0
            end)

            Row.Arrow.Position = UDim2.new(0, Indent, 0, 0)
            Row.Arrow.Text = HasKids
                and (Expanded[Object] and "▾" or "▸") or ""
            Row.Arrow.Visible = not Node.Search

            Row.Label.Position = UDim2.new(0, Indent + 24, 0, 0)
            Row.Label.Size = UDim2.new(1, -(Indent + 24), 1, 0)

            local Text = GetIcon(Object) .. "  " .. Object.Name
                .. "  [" .. Object.ClassName .. "]"

            if Node.Search then
                Text = Text .. "   " .. GetFullPath(Object)
            end

            Row.Label.Text = Text
        else
            Row.Frame.Visible = false
        end
    end

    for Index = Needed + 1, #Pool do
        Pool[Index].Frame.Visible = false
    end
end

Tree:GetPropertyChangedSignal("CanvasPosition"):Connect(Render)
Tree:GetPropertyChangedSignal("AbsoluteSize"):Connect(Render)

Rebuild = function()

    if not Searching then
        BuildFlat()
    end

    Tree.CanvasSize = UDim2.new(0, 0, 0, #Flat * ROW + 6)

    UpdateInfo()
    Render()
end

--========================================================
-- PESQUISA
--========================================================

local function RunSearch(Query, Token)

    Query = string.lower(Query)

    if Query == "" then
        Searching = false
        Rebuild()
        return
    end

    Searching = true
    table.clear(Flat)

    local ClassOnly = nil

    if string.sub(Query, 1, 6) == "class:" then
        ClassOnly = string.sub(Query, 7)
    end

    local Descendants = SafeGet(function()
        return game:GetDescendants()
    end) or {}

    for Index, Object in ipairs(Descendants) do

        if Token ~= SearchToken then
            return
        end

        local Match

        if ClassOnly then
            Match = string.lower(Object.ClassName) == ClassOnly
        else
            Match = string.find(string.lower(Object.Name), Query, 1, true)
                or string.find(string.lower(Object.ClassName), Query, 1, true)
        end

        if Match then

            Flat[#Flat + 1] = {Obj = Object, Depth = 0, Search = true}

            if #Flat >= 400 then
                break
            end
        end

        if Index % 5000 == 0 then
            task.wait()
        end
    end

    if Token ~= SearchToken then
        return
    end

    Tree.CanvasPosition = Vector2.new(0, 0)
    Rebuild()
    AddLog("Pesquisa: " .. Query .. " | " .. #Flat .. " resultados")
end

SearchBox:GetPropertyChangedSignal("Text"):Connect(function()

    SearchToken += 1
    local Token = SearchToken

    task.delay(0.35, function()
        if Token == SearchToken then
            RunSearch(SearchBox.Text, Token)
        end
    end)
end)

--========================================================
-- SELEÇÃO / REVELAR
--========================================================

Select = function(Object)

    Selected = Object
    UpdateInfo()
    Render()

    if PropsOpen then
        BuildProps(Object)
    end
end

Reveal = function(Object)

    if not Object or not Object.Parent then
        AddLog("Objeto indisponível para revelar.")
        return
    end

    SearchToken += 1
    Searching = false

    if SearchBox.Text ~= "" then
        SearchBox.Text = ""
    end

    local Parent = Object.Parent

    while Parent and Parent ~= game do
        Expanded[Parent] = true
        Parent = Parent.Parent
    end

    CloseProps()
    Rebuild()

    for Index, Node in ipairs(Flat) do

        if Node.Obj == Object then
            Tree.CanvasPosition = Vector2.new(
                0, math.max(0, (Index - 3) * ROW)
            )
            break
        end
    end

    Select(Object)
end

--========================================================
-- PROPRIEDADES
--========================================================

local PropsPanel = New("Frame", {
    Position = UDim2.new(0, 0, 0, 34),
    Size = UDim2.new(1, 0, 1, -68),
    BackgroundColor3 = Theme.Sidebar,
    Visible = false
}, ExplorerRoot)

Round(PropsPanel, 8)

local PropsTitle = New("TextLabel", {
    Position = UDim2.new(0, 8, 0, 3),
    Size = UDim2.new(1, -100, 0, 24),
    BackgroundTransparency = 1,
    TextColor3 = Theme.Accent,
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    Text = "PROPRIEDADES"
}, PropsPanel)

MakeButton(
    PropsPanel, "FECHAR",
    UDim2.new(0, 80, 0, 22),
    function() CloseProps() end
).Position = UDim2.new(1, -86, 0, 4)

local PropsScroll = New("ScrollingFrame", {
    Position = UDim2.new(0, 0, 0, 30),
    Size = UDim2.new(1, 0, 1, -30),
    BackgroundTransparency = 1,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y
}, PropsPanel)

do
    local Layout = Instance.new("UIListLayout")
    Layout.Padding = UDim.new(0, 3)
    Layout.SortOrder = Enum.SortOrder.LayoutOrder
    Layout.Parent = PropsScroll

    local Padding = Instance.new("UIPadding")
    Padding.PaddingLeft = UDim.new(0, 6)
    Padding.PaddingRight = UDim.new(0, 8)
    Padding.PaddingBottom = UDim.new(0, 6)
    Padding.Parent = PropsScroll
end

local PropRows = {}

local function ClearProps()

    for _, Row in ipairs(PropRows) do
        Row:Destroy()
    end

    table.clear(PropRows)
end

-- Grupos de propriedades por classe (executores não têm dump de API)
local PropertyGroups = {
    {"Instance", {"Name", "ClassName", "Parent", "Archivable"}},
    {"BasePart", {
        "Position", "Orientation", "Size", "Anchored", "CanCollide",
        "CanTouch", "CanQuery", "Massless", "Transparency", "Reflectance",
        "Material", "Color", "CastShadow", "Locked", "CollisionGroup",
        "AssemblyMass"
    }},
    {"Part", {"Shape"}},
    {"MeshPart", {"MeshId", "TextureID"}},
    {"Model", {"PrimaryPart", "WorldPivot"}},
    {"Humanoid", {
        "Health", "MaxHealth", "WalkSpeed", "UseJumpPower", "JumpPower",
        "JumpHeight", "HipHeight", "RigType", "DisplayName", "Sit",
        "PlatformStand", "AutoRotate", "MoveDirection"
    }},
    {"ValueBase", {"Value"}},
    {"Tool", {"ToolTip", "Enabled", "RequiresHandle", "CanBeDropped"}},
    {"ProximityPrompt", {
        "ActionText", "ObjectText", "Enabled", "HoldDuration",
        "MaxActivationDistance", "RequiresLineOfSight", "KeyboardKeyCode"
    }},
    {"ClickDetector", {"MaxActivationDistance"}},
    {"Sound", {
        "SoundId", "Volume", "Playing", "Looped", "PlaybackSpeed",
        "TimePosition", "TimeLength"
    }},
    {"Light", {"Brightness", "Color", "Range", "Enabled", "Shadows"}},
    {"GuiObject", {
        "Visible", "Position", "Size", "AnchorPoint", "AbsolutePosition",
        "AbsoluteSize", "BackgroundColor3", "BackgroundTransparency",
        "ZIndex", "LayoutOrder", "Active"
    }},
    {"TextLabel", {"Text", "TextColor3", "TextSize", "Font"}},
    {"TextButton", {"Text", "TextColor3", "TextSize", "Font"}},
    {"TextBox", {"Text", "TextColor3", "TextSize", "Font", "PlaceholderText"}},
    {"ImageLabel", {"Image", "ImageColor3", "ImageTransparency"}},
    {"ImageButton", {"Image", "ImageColor3", "ImageTransparency"}},
    {"ScreenGui", {"Enabled", "ResetOnSpawn", "DisplayOrder"}},
    {"Script", {"Disabled", "RunContext"}},
    {"LocalScript", {"Disabled"}},
    {"Camera", {"CameraType", "FieldOfView", "CameraSubject"}},
    {"Decal", {"Texture", "Transparency", "Face"}},
    {"WeldConstraint", {"Part0", "Part1", "Enabled"}},
    {"Animation", {"AnimationId"}},
    {"Lighting", {
        "ClockTime", "Brightness", "Ambient", "FogEnd", "GlobalShadows"
    }},
    {"Workspace", {"Gravity", "CurrentCamera", "FallenPartsDestroyHeight"}},
    {"Player", {"DisplayName", "UserId", "Team", "Character", "AccountAge"}}
}

local ReadOnly = {
    ClassName = true, Parent = true, AbsolutePosition = true,
    AbsoluteSize = true, AssemblyMass = true, MoveDirection = true,
    TimeLength = true, AccountAge = true, UserId = true,
    WorldPivot = true, RunContext = true
}

local function Numbers(Text)

    local List = {}

    for Part in string.gmatch(Text, "[^,%s]+") do

        local Number = tonumber(Part)

        if not Number then
            return nil
        end

        List[#List + 1] = Number
    end

    return List
end

local function ParseValue(Current, Text)

    local Type = typeof(Current)

    if Type == "string" then
        return true, Text
    end

    if Type == "number" then

        local Number = tonumber(Text)

        if Number then
            return true, Number
        end

        return false
    end

    if Type == "boolean" then

        local Lower = string.lower(Text)

        if Lower == "true" then return true, true end
        if Lower == "false" then return true, false end

        return false
    end

    if Type == "Vector3" then

        local List = Numbers(Text)

        if List and #List == 3 then
            return true, Vector3.new(List[1], List[2], List[3])
        end

        return false
    end

    if Type == "Vector2" then

        local List = Numbers(Text)

        if List and #List == 2 then
            return true, Vector2.new(List[1], List[2])
        end

        return false
    end

    if Type == "Color3" then

        local List = Numbers(Text)

        if List and #List == 3 then

            if List[1] > 1 or List[2] > 1 or List[3] > 1 then
                return true, Color3.fromRGB(List[1], List[2], List[3])
            end

            return true, Color3.new(List[1], List[2], List[3])
        end

        return false
    end

    if Type == "BrickColor" then

        local Ok, Value = pcall(BrickColor.new, Text)

        if Ok then
            return true, Value
        end

        return false
    end

    if Type == "EnumItem" then

        local EnumType = Current.EnumType

        local Ok, Value = pcall(function()
            return EnumType[Text]
        end)

        if Ok and Value then
            return true, Value
        end

        local Number = tonumber(Text)

        if Number then

            local Ok2, Value2 = pcall(function()
                return EnumType:FromValue(Number)
            end)

            if Ok2 and Value2 then
                return true, Value2
            end
        end

        return false
    end

    return false
end

local EditableTypes = {
    string = true, number = true, boolean = true, Vector3 = true,
    Vector2 = true, Color3 = true, EnumItem = true, BrickColor = true
}

local function AddHeader(Text)

    local Label = New("TextLabel", {
        Size = UDim2.new(1, 0, 0, 20),
        BackgroundTransparency = 1,
        TextColor3 = Theme.Accent,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = Text
    }, PropsScroll)

    table.insert(PropRows, Label)
end

local function AddPropRow(Name, Getter, Setter, ForceReadOnly)

    local Ok, Value = pcall(Getter)

    if not Ok then
        return
    end

    local Type = typeof(Value)

    local Editable = Setter ~= nil
        and not ForceReadOnly
        and not ReadOnly[Name]
        and EditableTypes[Type]

    local Row = New("Frame", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundColor3 = Theme.Card
    }, PropsScroll)

    Round(Row, 5)

    New("TextLabel", {
        Size = UDim2.new(0.38, 0, 1, 0),
        BackgroundTransparency = 1,
        TextColor3 = Theme.Muted,
        TextSize = 10,
        Font = Enum.Font.Code,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = Name
    }, Row)

    Pad(Row, 6, 4)

    local Control

    if Type == "Instance" then

        Control = New("TextButton", {
            Position = UDim2.new(0.38, 0, 0, 3),
            Size = UDim2.new(0.62, 0, 1, -6),
            BackgroundColor3 = Theme.Sidebar,
            TextColor3 = Theme.Accent,
            TextSize = 10,
            Font = Enum.Font.Code,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = FormatValue(Value)
        }, Row)

        Round(Control, 4)

        Control.Activated:Connect(function()

            local Ok2, Current = pcall(Getter)

            if Ok2 and typeof(Current) == "Instance" then
                Reveal(Current)
            end
        end)

    elseif Type == "boolean" and Editable then

        Control = New("TextButton", {
            Position = UDim2.new(0.38, 0, 0, 3),
            Size = UDim2.new(0.62, 0, 1, -6),
            BackgroundColor3 = Theme.Sidebar,
            TextColor3 = Theme.Text,
            TextSize = 10,
            Font = Enum.Font.GothamBold,
            Text = tostring(Value)
        }, Row)

        Round(Control, 4)

        Control.Activated:Connect(function()

            local Ok2, Current = pcall(Getter)

            if Ok2 then

                local Ok3, Err = pcall(Setter, not Current)

                if not Ok3 then
                    AddLog("Falha ao editar " .. Name .. ": " .. tostring(Err))
                end
            end

            local Ok4, Updated = pcall(Getter)

            if Ok4 then
                Control.Text = tostring(Updated)
            end
        end)

    else

        Control = New("TextBox", {
            Position = UDim2.new(0.38, 0, 0, 3),
            Size = UDim2.new(0.62, 0, 1, -6),
            BackgroundColor3 = Theme.Sidebar,
            TextColor3 = Editable and Theme.Text or Theme.Muted,
            TextSize = 10,
            Font = Enum.Font.Code,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ClearTextOnFocus = false,
            TextEditable = Editable and true or false,
            Text = FormatValue(Value)
        }, Row)

        Round(Control, 4)
        Pad(Control, 5, 5)

        if Editable then

            Control.FocusLost:Connect(function()

                local Ok2, Current = pcall(Getter)

                if Ok2 then

                    local Parsed, NewValue = ParseValue(Current, Control.Text)

                    if Parsed then

                        local Ok3, Err = pcall(Setter, NewValue)

                        if Ok3 then
                            AddLog("Editado: " .. Name)
                        else
                            AddLog("Falha ao editar " .. Name .. ": " .. tostring(Err))
                        end
                    else
                        AddLog("Valor inválido para " .. Name)
                    end
                end

                local Ok4, Updated = pcall(Getter)

                if Ok4 then
                    Control.Text = FormatValue(Updated)
                end
            end)
        end
    end

    table.insert(PropRows, Row)
end

BuildProps = function(Object)

    ClearProps()

    if not Object then
        PropsTitle.Text = "PROPRIEDADES"
        return
    end

    PropsTitle.Text = Object.Name .. " [" .. Object.ClassName .. "]"

    AddHeader("INFORMAÇÕES")

    AddPropRow("Caminho", function()
        return GetLuaPath(Object) or GetFullPath(Object)
    end, nil, true)

    AddPropRow("Filhos", function()
        return #Object:GetChildren()
    end, nil, true)

    local Used = {}

    for _, Group in ipairs(PropertyGroups) do

        local Class, Names = Group[1], Group[2]

        local IsClass = SafeGet(function()
            return Object:IsA(Class)
        end)

        if IsClass then

            AddHeader(string.upper(Class))

            for _, Name in ipairs(Names) do

                if not Used[Name] then

                    Used[Name] = true

                    AddPropRow(
                        Name,
                        function() return Object[Name] end,
                        function(Value) Object[Name] = Value end
                    )
                end
            end
        end
    end

    local Attributes = SafeGet(function()
        return Object:GetAttributes()
    end) or {}

    local HasAttributes = false

    for Name in pairs(Attributes) do

        if not HasAttributes then
            HasAttributes = true
            AddHeader("ATRIBUTOS")
        end

        AddPropRow(
            "@" .. Name,
            function() return Object:GetAttribute(Name) end,
            function(Value) Object:SetAttribute(Name, Value) end
        )
    end
end

OpenProps = function()

    if not Selected then
        AddLog("Nenhum objeto selecionado.")
        return
    end

    PropsOpen = true
    Tree.Visible = false
    PropsPanel.Visible = true

    BuildProps(Selected)
end

CloseProps = function()

    PropsOpen = false
    PropsPanel.Visible = false
    Tree.Visible = true

    Render()
end

--========================================================
-- BARRA DE AÇÕES
--========================================================

local function Need()

    if Selected then
        return Selected
    end

    AddLog("Nenhum objeto selecionado.")
    return nil
end

BarButton(ActionBar, "PROPS", 60, function()

    if PropsOpen then
        CloseProps()
    else
        OpenProps()
    end
end)

BarButton(ActionBar, "REVELAR", 70, function()

    local Object = Need()

    if Object then
        Reveal(Object)
    end
end)

BarButton(ActionBar, "COPIAR CAMINHO", 110, function()

    local Object = Need()

    if Object then
        CopyText(GetLuaPath(Object) or GetFullPath(Object))
    end
end)

BarButton(ActionBar, "COPIAR NOME", 90, function()

    local Object = Need()

    if Object then
        CopyText(Object.Name)
    end
end)

BarButton(ActionBar, "CLONAR", 62, function()

    local Object = Need()

    if not Object then return end

    local Ok, Result2 = pcall(function()
        local Clone = Object:Clone()
        Clone.Parent = Object.Parent
        return Clone
    end)

    if Ok and Result2 then
        AddLog("Clonado: " .. Object.Name)
        Rebuild()
    else
        AddLog("Falha ao clonar: " .. tostring(Result2))
    end
end)

local DeleteArmed = false

local DeleteButton
DeleteButton = BarButton(ActionBar, "DELETAR", 70, function()

    local Object = Need()

    if not Object then return end

    if not DeleteArmed then

        DeleteArmed = true
        DeleteButton.Text = "CONFIRMAR?"
        DeleteButton.TextColor3 = DangerColor

        task.delay(3, function()
            DeleteArmed = false
            DeleteButton.Text = "DELETAR"
            DeleteButton.TextColor3 = Theme.Text
        end)

        return
    end

    DeleteArmed = false
    DeleteButton.Text = "DELETAR"
    DeleteButton.TextColor3 = Theme.Text

    local Ok, Err = pcall(function()
        Object:Destroy()
    end)

    if not Ok then
        pcall(function()
            Object.Parent = nil
        end)
    end

    AddLog("Deletado: " .. Object.Name .. (Ok and "" or " (via Parent=nil)"))

    Selected = nil
    CloseProps()
    Rebuild()
end)

BarButton(ActionBar, "TELEPORTAR", 86, function()

    local Object = Need()

    if not Object then return end

    local Character = LocalPlayer.Character
    local Root = Character and Character:FindFirstChild("HumanoidRootPart")

    if not Root then
        AddLog("HumanoidRootPart não encontrado.")
        return
    end

    local Target

    if Object:IsA("BasePart") then
        Target = Object.CFrame
    elseif Object:IsA("Model") then
        Target = Object:GetPivot()
    end

    if Target then
        Root.CFrame = Target + Vector3.new(0, 5, 0)
        AddLog("Teleportado para " .. Object.Name)
    else
        AddLog("Objeto sem posição (use Part ou Model).")
    end
end)

BarButton(ActionBar, "SCRIPT", 60, function()

    local Object = Need()

    if not Object then return end

    if not decompile then
        AddLog("decompile indisponível no executor.")
        return
    end

    if not Object:IsA("LuaSourceContainer") then
        AddLog("Selecione um Script/LocalScript/ModuleScript.")
        return
    end

    local Ok, Source = pcall(decompile, Object)

    if Ok and Source then
        CopyText(Source)
    else
        AddLog("Falha ao decompilar: " .. tostring(Source))
    end
end)

BarButton(ActionBar, "ATIVAR", 62, function()

    local Object = Need()

    if not Object then return end

    if Object:IsA("ProximityPrompt") and fireproximityprompt then
        fireproximityprompt(Object)
        AddLog("Prompt ativado.")
    elseif Object:IsA("ClickDetector") and fireclickdetector then
        fireclickdetector(Object)
        AddLog("ClickDetector ativado.")
    else
        AddLog("ATIVAR: só ProximityPrompt / ClickDetector.")
    end
end)

--========================================================
-- BARRA SUPERIOR
--========================================================

ToolButton("INÍCIO", function()

    SearchToken += 1
    Searching = false
    SearchBox.Text = ""

    table.clear(Expanded)
    CloseProps()

    Tree.CanvasPosition = Vector2.new(0, 0)
    Rebuild()
end)

ToolButton("ATUALIZAR", function()

    if Searching then
        SearchToken += 1
        RunSearch(SearchBox.Text, SearchToken)
    else
        Rebuild()
    end

    if PropsOpen then
        BuildProps(Selected)
    end

    AddLog("Explorer atualizado.")
end)

ToolButton("RECOLHER", function()

    table.clear(Expanded)
    Tree.CanvasPosition = Vector2.new(0, 0)
    Rebuild()
end)

ToolButton("NIL", function()

    if not getnilinstances then
        AddLog("getnilinstances indisponível no executor.")
        return
    end

    NilMode = not NilMode
    Tree.CanvasPosition = Vector2.new(0, 0)
    Rebuild()
end)

--========================================================
-- ATUALIZAÇÃO AO VIVO
--========================================================

local RebuildQueued = false

local function QueueRebuild()

    if RebuildQueued or Searching then
        return
    end

    RebuildQueued = true

    task.delay(0.3, function()
        RebuildQueued = false
        Rebuild()
    end)
end

game.DescendantAdded:Connect(function(Object)

    local Parent = Object.Parent

    if Parent == game or (Parent and Expanded[Parent]) then
        QueueRebuild()
    end
end)

game.DescendantRemoving:Connect(function(Object)

    local Parent = Object.Parent

    Expanded[Object] = nil

    if Parent == game or (Parent and Expanded[Parent]) then
        QueueRebuild()
    end
end)

Rebuild()

AddLog("KAY EXPLORER carregado.")

--========================================================
--========================================================
-- ABA KAY SPY (REMOTE SPY)
--========================================================
--========================================================

local SpyTab = NewTab("KAY SPY")
local SpyRoot = PrepareFreePage(SpyTab)

--========================================================
-- ESTADO DO SPY
--========================================================

local SpyEnabled = true
local SpyHooked = false
local SpyQueue = {}
local Remotes = {}          -- [Remote] = dados
local RemoteCount = 0
local Ignored = {}          -- [Remote] = true
local Blocked = {}          -- [Remote] = true
local SpySelected = nil
local CallIndex = 0
local OldNamecall

--========================================================
-- SERIALIZAÇÃO (gera código Lua dos argumentos)
--========================================================

local function Serialize(Value, Indent, Seen)

    Indent = Indent or 0
    Seen = Seen or {}

    local Type = typeof(Value)

    if Type == "string" then
        return string.format("%q", Value)
    end

    if Type == "number" then

        if Value ~= Value then return "0/0" end
        if Value == math.huge then return "math.huge" end
        if Value == -math.huge then return "-math.huge" end

        return tostring(Value)
    end

    if Type == "boolean" or Type == "nil" then
        return tostring(Value)
    end

    if Type == "Instance" then

        local Path = GetLuaPath(Value)

        if Path then
            return Path
        end

        return "nil --[[ " .. Value.ClassName .. " '" .. Value.Name
            .. "' (sem parent) ]]"
    end

    if Type == "Vector3" then
        return string.format("Vector3.new(%s, %s, %s)",
            tostring(Value.X), tostring(Value.Y), tostring(Value.Z))
    end

    if Type == "Vector2" then
        return string.format("Vector2.new(%s, %s)",
            tostring(Value.X), tostring(Value.Y))
    end

    if Type == "Color3" then
        return string.format("Color3.new(%s, %s, %s)",
            tostring(Value.R), tostring(Value.G), tostring(Value.B))
    end

    if Type == "CFrame" then

        local Parts = {}

        for _, Number in ipairs({Value:GetComponents()}) do
            Parts[#Parts + 1] = tostring(Number)
        end

        return "CFrame.new(" .. table.concat(Parts, ", ") .. ")"
    end

    if Type == "UDim2" then
        return string.format("UDim2.new(%s, %s, %s, %s)",
            tostring(Value.X.Scale), tostring(Value.X.Offset),
            tostring(Value.Y.Scale), tostring(Value.Y.Offset))
    end

    if Type == "UDim" then
        return string.format("UDim.new(%s, %s)",
            tostring(Value.Scale), tostring(Value.Offset))
    end

    if Type == "EnumItem" then
        return tostring(Value)
    end

    if Type == "BrickColor" then
        return string.format("BrickColor.new(%q)", Value.Name)
    end

    if Type == "function" then
        return "function() end --[[ função ]]"
    end

    if Type == "table" then

        if Seen[Value] then
            return "nil --[[ referência circular ]]"
        end

        if Indent > 8 then
            return "{} --[[ muito profundo ]]"
        end

        Seen[Value] = true

        local Pad2 = string.rep("    ", Indent + 1)
        local Parts = {}
        local Length = #Value

        for Index = 1, Length do
            Parts[#Parts + 1] = Pad2
                .. Serialize(Value[Index], Indent + 1, Seen)
        end

        for Key, Item in pairs(Value) do

            local IsArrayKey = type(Key) == "number"
                and Key >= 1 and Key <= Length and Key % 1 == 0

            if not IsArrayKey then

                local KeyText

                if type(Key) == "string" and IsIdentifier(Key) then
                    KeyText = Key
                else
                    KeyText = "[" .. Serialize(Key, Indent + 1, Seen) .. "]"
                end

                Parts[#Parts + 1] = Pad2 .. KeyText .. " = "
                    .. Serialize(Item, Indent + 1, Seen)
            end
        end

        Seen[Value] = nil

        if #Parts == 0 then
            return "{}"
        end

        return "{\n" .. table.concat(Parts, ",\n") .. ",\n"
            .. string.rep("    ", Indent) .. "}"
    end

    return "nil --[[ não suportado: " .. Type .. " ]]"
end

-- Copia tabelas para que mudanças futuras do jogo não alterem o log
local function DeepClone(Value, Depth, Seen)

    if type(Value) ~= "table" then
        return Value
    end

    Depth = Depth or 0
    Seen = Seen or {}

    if Depth > 8 then
        return {}
    end

    if Seen[Value] then
        return Seen[Value]
    end

    local Copy = {}
    Seen[Value] = Copy

    for Key, Item in pairs(Value) do
        Copy[Key] = DeepClone(Item, Depth + 1, Seen)
    end

    return Copy
end

local function GenerateCode(Data, Call)

    local Lines = {}
    local Count = Call.Args.n or #Call.Args

    if Count == 0 then
        Lines[1] = "local args = {}"
    else

        Lines[1] = "local args = {"

        for Index = 1, Count do
            Lines[#Lines + 1] = "    [" .. Index .. "] = "
                .. Serialize(Call.Args[Index], 1) .. ","
        end

        Lines[#Lines + 1] = "}"
    end

    local Path = Data.Path
        or ("nil --[[ " .. Data.Remote.Name .. " (sem parent) ]]")

    local Invocation = Path .. ":" .. Call.Method
        .. "(table.unpack(args, 1, " .. Count .. "))"

    if Call.Method == "InvokeServer" then
        Invocation = "local result = " .. Invocation
    end

    Lines[#Lines + 1] = ""
    Lines[#Lines + 1] = Invocation

    return table.concat(Lines, "\n")
end

--========================================================
-- INTERFACE DO SPY
--========================================================

local SpyTop = MakeBar(
    SpyRoot,
    UDim2.new(0, 0, 0, 0),
    UDim2.new(1, 0, 0, 28)
)

local SpyStatus = New("TextLabel", {
    Position = UDim2.new(0, 0, 0, 30),
    Size = UDim2.new(1, 0, 0, 16),
    BackgroundTransparency = 1,
    TextColor3 = Theme.Muted,
    TextSize = 10,
    Font = Enum.Font.Code,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    Text = ""
}, SpyRoot)

local RemoteList = New("ScrollingFrame", {
    Position = UDim2.new(0, 0, 0, 48),
    Size = UDim2.new(1, 0, 0.36, 0),
    BackgroundColor3 = Theme.Sidebar,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y
}, SpyRoot)

Round(RemoteList, 8)

do
    local Layout = Instance.new("UIListLayout")
    Layout.Padding = UDim.new(0, 2)
    Layout.SortOrder = Enum.SortOrder.LayoutOrder
    Layout.Parent = RemoteList

    local Padding = Instance.new("UIPadding")
    Padding.PaddingTop = UDim.new(0, 3)
    Padding.PaddingBottom = UDim.new(0, 3)
    Padding.PaddingLeft = UDim.new(0, 3)
    Padding.PaddingRight = UDim.new(0, 6)
    Padding.Parent = RemoteList
end

local SpyDetail = New("Frame", {
    Position = UDim2.new(0, 0, 0.36, 52),
    Size = UDim2.new(1, 0, 0.64, -52),
    BackgroundColor3 = Theme.Sidebar
}, SpyRoot)

Round(SpyDetail, 8)

local SpyInfo = New("TextLabel", {
    Position = UDim2.new(0, 8, 0, 2),
    Size = UDim2.new(1, -16, 0, 30),
    BackgroundTransparency = 1,
    TextColor3 = Theme.Accent,
    TextSize = 10,
    Font = Enum.Font.Code,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    TextTruncate = Enum.TextTruncate.AtEnd,
    Text = "Selecione um remote na lista."
}, SpyDetail)

local CodeScroll = New("ScrollingFrame", {
    Position = UDim2.new(0, 4, 0, 34),
    Size = UDim2.new(1, -8, 1, -68),
    BackgroundColor3 = Theme.Card,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.XY,
    ScrollingDirection = Enum.ScrollingDirection.XY
}, SpyDetail)

Round(CodeScroll, 6)

local CodeLabel = New("TextLabel", {
    Size = UDim2.new(0, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.XY,
    BackgroundTransparency = 1,
    TextColor3 = Theme.Text,
    TextSize = 10,
    Font = Enum.Font.Code,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = false,
    Text = ""
}, CodeScroll)

do
    local Padding = Instance.new("UIPadding")
    Padding.PaddingTop = UDim.new(0, 5)
    Padding.PaddingLeft = UDim.new(0, 6)
    Padding.PaddingRight = UDim.new(0, 6)
    Padding.PaddingBottom = UDim.new(0, 5)
    Padding.Parent = CodeLabel
end

local SpyActions = MakeBar(
    SpyDetail,
    UDim2.new(0, 4, 1, -32),
    UDim2.new(1, -8, 0, 30)
)

--========================================================
-- LISTA DE REMOTES
--========================================================

local function CurrentCall()

    if SpySelected then
        return SpySelected.Calls[CallIndex]
    end

    return nil
end

local function ShowCall()

    local Data = SpySelected

    if not Data then
        SpyInfo.Text = "Selecione um remote na lista."
        CodeLabel.Text = ""
        return
    end

    local Call = Data.Calls[CallIndex]

    if not Call then
        return
    end

    SpyInfo.Text = string.format(
        "%s  (%s)\nchamada %d/%d | %s | total: %d%s",
        Data.Remote.Name,
        Call.Method,
        CallIndex,
        #Data.Calls,
        Call.Time,
        Data.Total,
        Blocked[Data.Remote] and " | BLOQUEADO" or ""
    )

    local Code = GenerateCode(Data, Call)

    if #Code > 6000 then
        Code = string.sub(Code, 1, 6000) .. "\n-- ... (cortado na tela, copie para ver tudo)"
    end

    CodeLabel.Text = Code
end

local function RefreshRow(Data)

    local Prefix = Data.IsFunction and "↔" or "⚡"
    local Flags = ""

    if Blocked[Data.Remote] then
        Flags = Flags .. " ⛔"
    end

    Data.Row.Label.Text = Prefix .. "  " .. Data.Remote.Name
        .. "  x" .. Data.Total .. Flags

    Data.Row.Frame.BackgroundTransparency =
        (SpySelected == Data) and 0.6 or 0
end

local function SelectRemote(Data)

    SpySelected = Data
    CallIndex = #Data.Calls

    for _, Item in pairs(Remotes) do
        RefreshRow(Item)
    end

    ShowCall()
end

local function CreateRemoteRow(Data)

    local Frame = New("Frame", {
        Size = UDim2.new(1, 0, 0, 26),
        BackgroundColor3 = Theme.Card,
        LayoutOrder = Data.Order
    }, RemoteList)

    Round(Frame, 5)

    local Label = New("TextButton", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        TextColor3 = Theme.Text,
        TextSize = 10,
        Font = Enum.Font.Code,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = ""
    }, Frame)

    Pad(Label, 8, 6)

    Label.Activated:Connect(function()
        SelectRemote(Data)
    end)

    Data.Row = {Frame = Frame, Label = Label}
end

local function UpdateSpyStatus()

    local State = SpyHooked and "hook ativo" or "hook INDISPONÍVEL"

    SpyStatus.Text = string.format(
        "%s | captura: %s | remotes: %d | ignorados: %d",
        State,
        SpyEnabled and "ligada" or "pausada",
        RemoteCount,
        (function()
            local N = 0
            for _ in pairs(Ignored) do N += 1 end
            return N
        end)()
    )
end

--========================================================
-- PROCESSAR CHAMADAS CAPTURADAS
--========================================================

local function ProcessCall(Item)

    local Remote = Item.Remote

    if Ignored[Remote] then
        return
    end

    local Data = Remotes[Remote]

    if not Data then

        if RemoteCount >= 300 then
            return
        end

        RemoteCount += 1

        Data = {
            Remote = Remote,
            Calls = {},
            Total = 0,
            Order = RemoteCount,
            Path = GetLuaPath(Remote),
            IsFunction = Remote.ClassName == "RemoteFunction"
        }

        Remotes[Remote] = Data
        CreateRemoteRow(Data)
    end

    Data.Total += 1

    local FollowLatest = (SpySelected == Data and CallIndex == #Data.Calls)

    table.insert(Data.Calls, {
        Method = Item.Method,
        Args = Item.Args,
        Time = Item.Time,
        Script = Item.Script
    })

    if #Data.Calls > 30 then
        table.remove(Data.Calls, 1)

        if SpySelected == Data and not FollowLatest then
            CallIndex = math.max(1, CallIndex - 1)
        end
    end

    if FollowLatest then
        CallIndex = #Data.Calls
    end

    RefreshRow(Data)

    if SpySelected == Data then
        ShowCall()
    end
end

task.spawn(function()

    while true do

        task.wait(0.25)

        if #SpyQueue > 0 then

            local Batch = SpyQueue
            SpyQueue = {}

            for _, Item in ipairs(Batch) do
                pcall(ProcessCall, Item)
            end

            UpdateSpyStatus()
        end
    end
end)

--========================================================
-- HOOK DO __namecall
--========================================================

local function SpyHandler(self, ...)

    -- getnamecallmethod precisa ser a PRIMEIRA coisa executada
    local Method = getnamecallmethod()

    if Method == "FireServer" or Method == "InvokeServer" then

        if SpyEnabled then

            local Args = table.pack(...)

            pcall(function()

                local Class = self.ClassName

                if (Class == "RemoteEvent"
                    or Class == "RemoteFunction"
                    or Class == "UnreliableRemoteEvent")
                    and not Ignored[self]
                    and not (checkcaller and checkcaller()) then

                    if #SpyQueue < 500 then

                        SpyQueue[#SpyQueue + 1] = {
                            Remote = self,
                            Method = Method,
                            Args = DeepClone(Args),
                            Script = getcallingscript and getcallingscript() or nil,
                            Time = os.date("%H:%M:%S")
                        }
                    end
                end
            end)
        end

        if Blocked[self] then
            return nil
        end
    end

    if setnamecallmethod then
        setnamecallmethod(Method)
    end

    return OldNamecall(self, ...)
end

local function InstallHook()

    if SpyHooked then
        return true
    end

    if not (hookmetamethod and getnamecallmethod) then
        return false, "hookmetamethod/getnamecallmethod indisponíveis"
    end

    local Handler = newcclosure and newcclosure(SpyHandler) or SpyHandler

    local Ok, Err = pcall(function()
        OldNamecall = hookmetamethod(game, "__namecall", Handler)
    end)

    if Ok and OldNamecall then
        SpyHooked = true
        return true
    end

    return false, tostring(Err)
end

local HookOk, HookErr = InstallHook()

if HookOk then
    AddLog("KAY SPY: hook instalado.")
else
    AddLog("KAY SPY: hook falhou: " .. tostring(HookErr))
end

UpdateSpyStatus()

--========================================================
-- BOTÕES DO SPY
--========================================================

local ToggleButton
ToggleButton = BarButton(SpyTop, "PAUSAR", 70, function()

    SpyEnabled = not SpyEnabled
    ToggleButton.Text = SpyEnabled and "PAUSAR" or "RETOMAR"

    UpdateSpyStatus()
end)

BarButton(SpyTop, "LIMPAR", 64, function()

    for _, Data in pairs(Remotes) do
        if Data.Row and Data.Row.Frame then
            Data.Row.Frame:Destroy()
        end
    end

    Remotes = {}
    RemoteCount = 0
    SpySelected = nil
    CallIndex = 0
    SpyQueue = {}

    ShowCall()
    UpdateSpyStatus()
end)

BarButton(SpyTop, "RESET IGNORADOS", 120, function()

    Ignored = {}
    UpdateSpyStatus()
    AddLog("Lista de ignorados limpa.")
end)

BarButton(SpyTop, "REINSTALAR HOOK", 120, function()

    local Ok, Err = InstallHook()

    AddLog(Ok and "Hook ativo." or ("Hook falhou: " .. tostring(Err)))
    UpdateSpyStatus()
end)

BarButton(SpyActions, "◀", 36, function()

    if SpySelected and CallIndex > 1 then
        CallIndex -= 1
        ShowCall()
    end
end)

BarButton(SpyActions, "▶", 36, function()

    if SpySelected and CallIndex < #SpySelected.Calls then
        CallIndex += 1
        ShowCall()
    end
end)

BarButton(SpyActions, "COPIAR CÓDIGO", 100, function()

    local Call = CurrentCall()

    if Call then
        CopyText(GenerateCode(SpySelected, Call))
    else
        AddLog("Nenhuma chamada selecionada.")
    end
end)

BarButton(SpyActions, "EXECUTAR", 70, function()

    local Call = CurrentCall()

    if not Call then
        AddLog("Nenhuma chamada selecionada.")
        return
    end

    local Remote = SpySelected.Remote
    local Args = Call.Args

    task.spawn(function()

        local Ok, Err = pcall(function()
            return Remote[Call.Method](
                Remote,
                table.unpack(Args, 1, Args.n or #Args)
            )
        end)

        AddLog(Ok and ("Reenviado: " .. Remote.Name)
            or ("Falha ao reenviar: " .. tostring(Err)))
    end)
end)

local BlockButton
BlockButton = BarButton(SpyActions, "BLOQUEAR", 78, function()

    if not SpySelected then return end

    local Remote = SpySelected.Remote

    Blocked[Remote] = not Blocked[Remote] or nil

    RefreshRow(SpySelected)
    ShowCall()

    AddLog((Blocked[Remote] and "Bloqueado: " or "Desbloqueado: ")
        .. Remote.Name)
end)

BarButton(SpyActions, "IGNORAR", 70, function()

    if not SpySelected then return end

    local Data = SpySelected
    Ignored[Data.Remote] = true

    if Data.Row and Data.Row.Frame then
        Data.Row.Frame:Destroy()
    end

    Remotes[Data.Remote] = nil
    SpySelected = nil
    CallIndex = 0

    ShowCall()
    UpdateSpyStatus()

    AddLog("Ignorando: " .. Data.Remote.Name)
end)

BarButton(SpyActions, "CAMINHO", 70, function()

    if SpySelected then
        CopyText(SpySelected.Path or GetFullPath(SpySelected.Remote))
    end
end)

BarButton(SpyActions, "REVELAR", 70, function()

    if SpySelected and SpySelected.Remote.Parent then
        Reveal(SpySelected.Remote)
        AddLog("Remote revelado na aba KAY EXPLORER.")
    end
end)


--========================================================
--========================================================
-- FERRAMENTAS EXTRAS DE DEV
--========================================================
--========================================================

--========================================================
-- DESTAQUE DO OBJETO SELECIONADO NO EXPLORER
--========================================================

local SelectionHighlight = nil
local HighlightEnabled = true

local function GetHighlightParent()

    local Parent

    pcall(function()
        if gethui then
            Parent = gethui()
        end
    end)

    if not Parent then
        pcall(function()
            Parent = game:GetService("CoreGui")
        end)
    end

    return Parent or LocalPlayer:FindFirstChildOfClass("PlayerGui")
end

local function UpdateHighlight(Object)

    if not HighlightEnabled or not Object or not Object.Parent then

        if SelectionHighlight then
            SelectionHighlight.Adornee = nil
        end

        return
    end

    if not SelectionHighlight then

        local Ok, Created = pcall(function()

            local Highlight = Instance.new("Highlight")

            Highlight.Name = "KayDevHighlight"
            Highlight.FillColor = Theme.Accent
            Highlight.FillTransparency = 0.6
            Highlight.OutlineColor = Color3.new(1, 1, 1)
            Highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            Highlight.Parent = GetHighlightParent()

            return Highlight
        end)

        if not Ok then
            return
        end

        SelectionHighlight = Created
    end

    pcall(function()

        if Object:IsA("PVInstance") then
            SelectionHighlight.Adornee = Object
        else
            SelectionHighlight.Adornee = nil
        end
    end)
end

do
    local BaseSelect = Select

    Select = function(Object)
        BaseSelect(Object)
        UpdateHighlight(Object)
    end
end

--========================================================
-- ABA DEV: INSPEÇÃO, AMBIENTE E SERVIDOR
--========================================================

do
DevTab:AddSection("INSPEÇÃO")

DevTab:AddToggle({
    Name = "Destacar objeto selecionado",
    Default = true,

    Callback = function(Value)
        HighlightEnabled = Value
        UpdateHighlight(Selected)
    end
})

local InspectOn = false

DevTab:AddToggle({
    Name = "Selecionar objeto tocando no mundo",

    Callback = function(Value)

        InspectOn = Value

        AddLog(Value
            and "Toque no mundo para selecionar (revela no KAY EXPLORER)."
            or "Seleção por toque desativada.")
    end
})

local function InsideWindow(Position)

    local Main = Window.Main

    if not Main or not Main.Visible then
        return false
    end

    local Pos = Main.AbsolutePosition
    local Size = Main.AbsoluteSize

    return Position.X >= Pos.X and Position.X <= Pos.X + Size.X
        and Position.Y >= Pos.Y and Position.Y <= Pos.Y + Size.Y
end

UserInputService.InputBegan:Connect(function(Input, Processed)

    if not InspectOn or Processed then
        return
    end

    if Input.UserInputType ~= Enum.UserInputType.Touch
    and Input.UserInputType ~= Enum.UserInputType.MouseButton1 then
        return
    end

    local Position = Vector2.new(Input.Position.X, Input.Position.Y)

    if InsideWindow(Position) then
        return
    end

    local Camera = Workspace.CurrentCamera

    if not Camera then
        return
    end

    local Ray = Camera:ScreenPointToRay(Position.X, Position.Y)

    local Params = RaycastParams.new()

    if LocalPlayer.Character then
        Params.FilterType = Enum.RaycastFilterType.Exclude
        Params.FilterDescendantsInstances = {LocalPlayer.Character}
    end

    local Hit = Workspace:Raycast(Ray.Origin, Ray.Direction * 2000, Params)

    if Hit and Hit.Instance then
        Reveal(Hit.Instance)
        AddLog("Selecionado: " .. GetFullPath(Hit.Instance))
    else
        AddLog("Nada atingido.")
    end
end)

DevTab:AddSection("AMBIENTE (SÓ NO SEU CLIENTE)")

local Defaults = {
    FOV = Workspace.CurrentCamera and Workspace.CurrentCamera.FieldOfView or 70,
    Gravity = Workspace.Gravity,
    Clock = Lighting.ClockTime
}

local SlidersReady = false

DevTab:AddSlider({
    Name = "FOV",
    Min = 30,
    Max = 120,
    Default = math.floor(Defaults.FOV),

    Callback = function(Value)
        if SlidersReady and Workspace.CurrentCamera then
            Workspace.CurrentCamera.FieldOfView = Value
        end
    end
})

DevTab:AddSlider({
    Name = "Gravidade",
    Min = 0,
    Max = 400,
    Default = math.floor(Defaults.Gravity),

    Callback = function(Value)
        if SlidersReady then
            Workspace.Gravity = Value
        end
    end
})

DevTab:AddSlider({
    Name = "Hora do dia (ClockTime)",
    Min = 0,
    Max = 24,
    Default = math.floor(Defaults.Clock),

    Callback = function(Value)
        if SlidersReady then
            Lighting.ClockTime = Value
        end
    end
})

SlidersReady = true

DevTab:AddButton({
    Name = "Restaurar FOV / gravidade / hora",

    Callback = function()

        if Workspace.CurrentCamera then
            Workspace.CurrentCamera.FieldOfView = Defaults.FOV
        end

        Workspace.Gravity = Defaults.Gravity
        Lighting.ClockTime = Defaults.Clock

        AddLog("Valores restaurados.")
    end
})

DevTab:AddSection("SERVIDOR")

DevTab:AddButton({
    Name = "Reentrar neste servidor",

    Callback = function()

        AddLog("Reentrando no servidor...")

        pcall(function()
            TeleportService:TeleportToPlaceInstance(
                game.PlaceId, game.JobId, LocalPlayer
            )
        end)
    end
})

DevTab:AddButton({
    Name = "Entrar em outro servidor (mesmo jogo)",

    Callback = function()

        AddLog("Indo para outro servidor...")

        pcall(function()
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end)
    end
})
end

--========================================================
-- ABA CONSOLE (OUTPUT + EXECUTOR LUA)
--========================================================

do
local ConsoleTab = NewTab("CONSOLE")
local ConsoleRoot = PrepareFreePage(ConsoleTab)

local ConsoleLines = {}
local ConsoleFilter = "ALL"
local ConsoleDirty = true
local AutoScroll = true

local function TypeInfo(MessageType)

    if MessageType == Enum.MessageType.MessageError then
        return "#ff6b6b", 3
    end

    if MessageType == Enum.MessageType.MessageWarning then
        return "#ffb84d", 2
    end

    if MessageType == Enum.MessageType.MessageInfo then
        return "#6fa8ff", 1
    end

    return "#e6e6e6", 0
end

local function EscapeRich(Text)

    Text = string.gsub(Text, "&", "&amp;")
    Text = string.gsub(Text, "<", "&lt;")
    Text = string.gsub(Text, ">", "&gt;")

    return Text
end

local function PushConsole(Message, MessageType)

    local Color, Level = TypeInfo(MessageType)

    table.insert(ConsoleLines, {
        Text = string.sub(tostring(Message), 1, 400),
        Color = Color,
        Level = Level,
        Time = os.date("%H:%M:%S")
    })

    if #ConsoleLines > 500 then
        table.remove(ConsoleLines, 1)
    end

    ConsoleDirty = true
end

pcall(function()

    local History = LogService:GetLogHistory()

    for Index = math.max(1, #History - 100), #History do
        PushConsole(History[Index].message, History[Index].messageType)
    end
end)

LogService.MessageOut:Connect(PushConsole)

local function PassesFilter(Line)

    if ConsoleFilter == "WARN" then
        return Line.Level >= 2
    end

    if ConsoleFilter == "ERROR" then
        return Line.Level >= 3
    end

    return true
end

local ConsoleBar = MakeBar(
    ConsoleRoot,
    UDim2.new(0, 0, 0, 0),
    UDim2.new(1, 0, 0, 28)
)

local ConsoleScroll = New("ScrollingFrame", {
    Position = UDim2.new(0, 0, 0, 32),
    Size = UDim2.new(1, 0, 1, -94),
    BackgroundColor3 = Theme.Sidebar,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y
}, ConsoleRoot)

Round(ConsoleScroll, 8)

local ConsoleOut = New("TextLabel", {
    Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
    TextColor3 = Theme.Text,
    TextSize = 10,
    Font = Enum.Font.Code,
    TextWrapped = true,
    RichText = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    Text = ""
}, ConsoleScroll)

do
    local Padding = Instance.new("UIPadding")
    Padding.PaddingTop = UDim.new(0, 5)
    Padding.PaddingLeft = UDim.new(0, 6)
    Padding.PaddingRight = UDim.new(0, 8)
    Padding.PaddingBottom = UDim.new(0, 5)
    Padding.Parent = ConsoleOut
end

local function RenderConsole()

    ConsoleDirty = false

    local Parts = {}
    local Total = 0

    for Index = #ConsoleLines, 1, -1 do

        local Line = ConsoleLines[Index]

        if PassesFilter(Line) then

            local Text = '<font color="#7f8794">' .. Line.Time .. "</font> "
                .. '<font color="' .. Line.Color .. '">'
                .. EscapeRich(Line.Text) .. "</font>"

            Total += #Text

            if Total > 14000 or #Parts >= 150 then
                break
            end

            table.insert(Parts, 1, Text)
        end
    end

    ConsoleOut.Text = table.concat(Parts, "\n")

    if AutoScroll then
        task.delay(0.05, function()
            ConsoleScroll.CanvasPosition = Vector2.new(0, 100000)
        end)
    end
end

task.spawn(function()

    while true do

        task.wait(0.3)

        if ConsoleDirty then
            pcall(RenderConsole)
        end
    end
end)

local function ConsolePlainText()

    local Lines = {}

    for _, Line in ipairs(ConsoleLines) do

        if PassesFilter(Line) then
            table.insert(Lines, Line.Time .. " " .. Line.Text)
        end
    end

    return table.concat(Lines, "\n")
end

local function SetFilter(Mode)
    ConsoleFilter = Mode
    ConsoleDirty = true
end

BarButton(ConsoleBar, "TUDO", 50, function() SetFilter("ALL") end)
BarButton(ConsoleBar, "AVISOS", 62, function() SetFilter("WARN") end)
BarButton(ConsoleBar, "ERROS", 56, function() SetFilter("ERROR") end)

BarButton(ConsoleBar, "LIMPAR", 60, function()
    table.clear(ConsoleLines)
    ConsoleDirty = true
end)

BarButton(ConsoleBar, "COPIAR", 58, function()
    CopyText(ConsolePlainText())
end)

BarButton(ConsoleBar, "SALVAR", 58, function()

    if not writefile then
        AddLog("writefile indisponível no executor.")
        return
    end

    local Name = "KayBloxDev_console_" .. os.time() .. ".txt"

    local Ok, Err = pcall(writefile, Name, ConsolePlainText())

    AddLog(Ok and ("Console salvo em " .. Name)
        or ("Falha ao salvar: " .. tostring(Err)))
end)

local AutoButton
AutoButton = BarButton(ConsoleBar, "AUTO ↓: SIM", 84, function()

    AutoScroll = not AutoScroll
    AutoButton.Text = AutoScroll and "AUTO ↓: SIM" or "AUTO ↓: NÃO"
end)

local CodeBox = New("TextBox", {
    Position = UDim2.new(0, 0, 1, -58),
    Size = UDim2.new(1, -76, 0, 56),
    BackgroundColor3 = Theme.Card,
    TextColor3 = Theme.Text,
    PlaceholderColor3 = Theme.Muted,
    PlaceholderText = "Código Lua...",
    Text = "",
    TextSize = 11,
    Font = Enum.Font.Code,
    MultiLine = true,
    ClearTextOnFocus = false,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top
}, ConsoleRoot)

Round(CodeBox, 7)
Pad(CodeBox, 8, 8)

local RunButton = MakeButton(
    ConsoleRoot, "EXECUTAR",
    UDim2.new(0, 72, 0, 56),
    function()

        local Code = CodeBox.Text

        if Code == "" then
            return
        end

        task.spawn(function()

            local Chunk, CompileError = loadstring(Code)

            if not Chunk then
                warn("[KayConsole] " .. tostring(CompileError))
                return
            end

            local Ok, RunError = pcall(Chunk)

            if Ok then
                print("[KayConsole] executado.")
            else
                warn("[KayConsole] " .. tostring(RunError))
            end
        end)
    end
)

RunButton.Position = UDim2.new(1, -72, 1, -58)
end

--========================================================
-- ABA JOGADORES
--========================================================

do
local PlayersTab = NewTab("JOGADORES")
local PlayersRoot = PrepareFreePage(PlayersTab)

local SelectedPlayer = nil

local PlayerList = New("ScrollingFrame", {
    Position = UDim2.new(0, 0, 0, 0),
    Size = UDim2.new(1, 0, 0.4, 0),
    BackgroundColor3 = Theme.Sidebar,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y
}, PlayersRoot)

Round(PlayerList, 8)

do
    local Layout = Instance.new("UIListLayout")
    Layout.Padding = UDim.new(0, 2)
    Layout.SortOrder = Enum.SortOrder.LayoutOrder
    Layout.Parent = PlayerList

    local Padding = Instance.new("UIPadding")
    Padding.PaddingTop = UDim.new(0, 3)
    Padding.PaddingLeft = UDim.new(0, 3)
    Padding.PaddingRight = UDim.new(0, 6)
    Padding.PaddingBottom = UDim.new(0, 3)
    Padding.Parent = PlayerList
end

local PlayerDetail = New("TextLabel", {
    Position = UDim2.new(0, 0, 0.4, 4),
    Size = UDim2.new(1, 0, 0.6, -38),
    BackgroundColor3 = Theme.Sidebar,
    TextColor3 = Theme.Text,
    TextSize = 10,
    Font = Enum.Font.Code,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    Text = "Selecione um jogador."
}, PlayersRoot)

Round(PlayerDetail, 8)
Pad(PlayerDetail, 8, 8)

local PlayerActions = MakeBar(
    PlayersRoot,
    UDim2.new(0, 0, 1, -30),
    UDim2.new(1, 0, 0, 30)
)

local PlayerRows = {}
local UpdatePlayerDetail

local function RefreshPlayerList()

    for _, Row in ipairs(PlayerRows) do
        Row:Destroy()
    end

    table.clear(PlayerRows)

    for Index, Item in ipairs(Players:GetPlayers()) do

        local IsSelected = Item == SelectedPlayer

        local Row = New("TextButton", {
            Size = UDim2.new(1, 0, 0, 26),
            BackgroundColor3 = IsSelected and Theme.Accent or Theme.Card,
            BackgroundTransparency = IsSelected and 0.5 or 0,
            TextColor3 = Theme.Text,
            TextSize = 11,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            LayoutOrder = Index,
            Text = Item.DisplayName .. " (@" .. Item.Name .. ")"
                .. (Item == LocalPlayer and "  ★" or "")
        }, PlayerList)

        Round(Row, 5)
        Pad(Row, 8, 6)

        Row.Activated:Connect(function()
            SelectedPlayer = Item
            RefreshPlayerList()
            UpdatePlayerDetail()
        end)

        table.insert(PlayerRows, Row)
    end
end

UpdatePlayerDetail = function()

    local Item = SelectedPlayer

    if not Item or not Item.Parent then
        PlayerDetail.Text = "Selecione um jogador."
        return
    end

    local Lines = {
        "Nome: " .. Item.Name,
        "DisplayName: " .. Item.DisplayName,
        "UserId: " .. Item.UserId,
        "Idade da conta: " .. Item.AccountAge .. " dias",
        "Time: " .. (Item.Team and Item.Team.Name or "nenhum")
    }

    local Character = Item.Character
    local Root = Character and Character:FindFirstChild("HumanoidRootPart")
    local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")

    if Humanoid then
        table.insert(Lines, string.format(
            "Vida: %d / %d | Velocidade: %d",
            Humanoid.Health, Humanoid.MaxHealth, Humanoid.WalkSpeed
        ))
    end

    if Root then

        table.insert(Lines, "Posição: " .. FormatValue(Root.Position))

        local MyChar = LocalPlayer.Character
        local MyRoot = MyChar and MyChar:FindFirstChild("HumanoidRootPart")

        if MyRoot then
            table.insert(Lines, string.format(
                "Distância: %.1f studs",
                (MyRoot.Position - Root.Position).Magnitude
            ))
        end
    else
        table.insert(Lines, "Personagem não carregado.")
    end

    local Stats2 = Item:FindFirstChild("leaderstats")

    if Stats2 then

        table.insert(Lines, "--- leaderstats ---")

        for _, Value in ipairs(Stats2:GetChildren()) do

            if Value:IsA("ValueBase") then
                table.insert(Lines, Value.Name .. ": " .. tostring(Value.Value))
            end
        end
    end

    PlayerDetail.Text = table.concat(Lines, "\n")
end

Players.PlayerAdded:Connect(function()
    task.delay(0.1, RefreshPlayerList)
end)

Players.PlayerRemoving:Connect(function(Removed)

    if Removed == SelectedPlayer then
        SelectedPlayer = nil
    end

    task.delay(0.2, RefreshPlayerList)
end)

task.spawn(function()

    while true do
        task.wait(0.5)
        pcall(UpdatePlayerDetail)
    end
end)

local function NeedPlayer()

    if SelectedPlayer and SelectedPlayer.Parent then
        return SelectedPlayer
    end

    AddLog("Selecione um jogador.")
    return nil
end

BarButton(PlayerActions, "TELEPORTAR", 86, function()

    local Item = NeedPlayer()

    if not Item then return end

    local Target = Item.Character
        and Item.Character:FindFirstChild("HumanoidRootPart")

    local MyRoot = GetPlayerRoot()

    if Target and MyRoot then
        MyRoot.CFrame = Target.CFrame * CFrame.new(0, 0, 4)
        AddLog("Teleportado até " .. Item.Name)
    else
        AddLog("Personagem indisponível.")
    end
end)

BarButton(PlayerActions, "COPIAR NOME", 90, function()

    local Item = NeedPlayer()

    if Item then
        CopyText(Item.Name)
    end
end)

BarButton(PlayerActions, "COPIAR USERID", 100, function()

    local Item = NeedPlayer()

    if Item then
        CopyText(Item.UserId)
    end
end)

BarButton(PlayerActions, "COPIAR POS", 80, function()

    local Item = NeedPlayer()

    if not Item then return end

    local Root = Item.Character
        and Item.Character:FindFirstChild("HumanoidRootPart")

    if Root then
        local P = Root.Position
        CopyText(string.format("%.3f, %.3f, %.3f", P.X, P.Y, P.Z))
        SaveCoordinate(P, Root.CFrame, "Jogador", "Jogador " .. Item.Name)
    end
end)

BarButton(PlayerActions, "REVELAR", 70, function()

    local Item = NeedPlayer()

    if Item then
        Reveal(Item.Character or Item)
        AddLog("Revelado no KAY EXPLORER.")
    end
end)

BarButton(PlayerActions, "ESPECTAR", 74, function()

    local Item = NeedPlayer()

    if not Item then return end

    local Humanoid = Item.Character
        and Item.Character:FindFirstChildOfClass("Humanoid")

    if Humanoid and Workspace.CurrentCamera then
        Workspace.CurrentCamera.CameraSubject = Humanoid
        AddLog("Espectando " .. Item.Name)
    end
end)

BarButton(PlayerActions, "VOLTAR CÂMERA", 108, function()

    local Character = LocalPlayer.Character
    local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")

    if Humanoid and Workspace.CurrentCamera then
        Workspace.CurrentCamera.CameraSubject = Humanoid
        AddLog("Câmera restaurada.")
    end
end)

RefreshPlayerList()
end

--========================================================
-- ABA WAYPOINTS
--========================================================

do
local WaypointsTab = NewTab("WAYPOINTS")
local WaypointsRoot = PrepareFreePage(WaypointsTab)

local Waypoints = {}
local WaypointSelected = nil
local WaypointFile = "KayBloxDev_Waypoints_" .. tostring(game.PlaceId) .. ".json"

local function SaveWaypoints()

    if writefile then
        pcall(function()
            writefile(WaypointFile, HttpService:JSONEncode(Waypoints))
        end)
    end
end

local function LoadWaypoints()

    if isfile and readfile then

        pcall(function()

            if isfile(WaypointFile) then

                local Data = HttpService:JSONDecode(readfile(WaypointFile))

                if type(Data) == "table" then
                    Waypoints = Data
                end
            end
        end)
    end
end

LoadWaypoints()

local WaypointName = New("TextBox", {
    Size = UDim2.new(1, -82, 0, 30),
    BackgroundColor3 = Theme.Card,
    TextColor3 = Theme.Text,
    PlaceholderColor3 = Theme.Muted,
    PlaceholderText = "Nome do ponto...",
    Text = "",
    TextSize = 12,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false,
    TextXAlignment = Enum.TextXAlignment.Left
}, WaypointsRoot)

Round(WaypointName, 7)
Pad(WaypointName, 10, 10)

local WaypointList = New("ScrollingFrame", {
    Position = UDim2.new(0, 0, 0, 34),
    Size = UDim2.new(1, 0, 1, -68),
    BackgroundColor3 = Theme.Sidebar,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y
}, WaypointsRoot)

Round(WaypointList, 8)

do
    local Layout = Instance.new("UIListLayout")
    Layout.Padding = UDim.new(0, 2)
    Layout.SortOrder = Enum.SortOrder.LayoutOrder
    Layout.Parent = WaypointList

    local Padding = Instance.new("UIPadding")
    Padding.PaddingTop = UDim.new(0, 3)
    Padding.PaddingLeft = UDim.new(0, 3)
    Padding.PaddingRight = UDim.new(0, 6)
    Padding.PaddingBottom = UDim.new(0, 3)
    Padding.Parent = WaypointList
end

local WaypointActions = MakeBar(
    WaypointsRoot,
    UDim2.new(0, 0, 1, -30),
    UDim2.new(1, 0, 0, 30)
)

local WaypointRows = {}
local RefreshWaypoints

RefreshWaypoints = function()

    for _, Row in ipairs(WaypointRows) do
        Row:Destroy()
    end

    table.clear(WaypointRows)

    for Index, Point in ipairs(Waypoints) do

        local IsSelected = Index == WaypointSelected

        local Row = New("TextButton", {
            Size = UDim2.new(1, 0, 0, 28),
            BackgroundColor3 = IsSelected and Theme.Accent or Theme.Card,
            BackgroundTransparency = IsSelected and 0.5 or 0,
            TextColor3 = Theme.Text,
            TextSize = 10,
            Font = Enum.Font.Code,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            LayoutOrder = Index,
            Text = string.format(
                "%s  (%.1f, %.1f, %.1f)",
                Point.Name, Point.CF[1], Point.CF[2], Point.CF[3]
            )
        }, WaypointList)

        Round(Row, 5)
        Pad(Row, 8, 6)

        Row.Activated:Connect(function()
            WaypointSelected = Index
            RefreshWaypoints()
        end)

        table.insert(WaypointRows, Row)
    end
end

MakeButton(
    WaypointsRoot, "SALVAR",
    UDim2.new(0, 78, 0, 30),
    function()

        local Root = GetPlayerRoot()

        if not Root then
            AddLog("HumanoidRootPart não encontrado.")
            return
        end

        local Name = WaypointName.Text

        if Name == "" then
            Name = "Ponto " .. (#Waypoints + 1)
        end

        table.insert(Waypoints, {
            Name = Name,
            CF = {Root.CFrame:GetComponents()}
        })

        WaypointName.Text = ""
        SaveWaypoints()
        RefreshWaypoints()

        AddLog("Waypoint salvo: " .. Name)
        SaveCoordinate(Root.Position, Root.CFrame, "Waypoint", Name)
    end
).Position = UDim2.new(1, -78, 0, 0)

local function NeedWaypoint()

    if WaypointSelected and Waypoints[WaypointSelected] then
        return Waypoints[WaypointSelected]
    end

    AddLog("Selecione um waypoint.")
    return nil
end

BarButton(WaypointActions, "TELEPORTAR", 86, function()

    local Point = NeedWaypoint()

    if not Point then return end

    local Root = GetPlayerRoot()

    if Root then
        Root.CFrame = CFrame.new(table.unpack(Point.CF))
        AddLog("Teleportado para " .. Point.Name)
    else
        AddLog("HumanoidRootPart não encontrado.")
    end
end)

BarButton(WaypointActions, "COPIAR POS", 80, function()

    local Point = NeedWaypoint()

    if Point then
        CopyText(string.format(
            "%.3f, %.3f, %.3f", Point.CF[1], Point.CF[2], Point.CF[3]
        ))
        SaveCoordinate(
            Vector3.new(Point.CF[1], Point.CF[2], Point.CF[3]),
            CFrame.new(table.unpack(Point.CF)), "Waypoint", Point.Name
        )
    end
end)

BarButton(WaypointActions, "COPIAR CFRAME", 104, function()

    local Point = NeedWaypoint()

    if not Point then return end

    local Parts = {}

    for _, Number in ipairs(Point.CF) do
        Parts[#Parts + 1] = string.format("%.4f", Number)
    end

    CopyText("CFrame.new(" .. table.concat(Parts, ", ") .. ")")
    SaveCoordinate(
        Vector3.new(Point.CF[1], Point.CF[2], Point.CF[3]),
        CFrame.new(table.unpack(Point.CF)), "Waypoint", Point.Name
    )
end)

BarButton(WaypointActions, "DELETAR", 70, function()

    if not WaypointSelected or not Waypoints[WaypointSelected] then
        AddLog("Selecione um waypoint.")
        return
    end

    local Removed = table.remove(Waypoints, WaypointSelected)

    WaypointSelected = nil
    SaveWaypoints()
    RefreshWaypoints()

    AddLog("Waypoint removido: " .. Removed.Name)
end)

RefreshWaypoints()
end

--========================================================
-- ABA DIAGNÓSTICO
--========================================================

local DiagnosticTab = Window:CreateTab("DIAGNÓSTICO")

DiagnosticTab:AddSection("CLIENTE")

local ExecutorName = "Desconhecido"

pcall(function()
    if identifyexecutor then
        ExecutorName = identifyexecutor()
    end
end)

DiagnosticTab:AddLabel("Executor: " .. tostring(ExecutorName))

DiagnosticTab:AddLabel(
    "Plataforma: " ..
    (UserInputService.TouchEnabled
        and "Touch / Mobile"
        or "Mouse / PC")
)

DiagnosticTab:AddButton({
    Name = "Verificar funções do executor",

    Callback = function()

        local Needed = {
            "hookmetamethod", "getnamecallmethod", "setnamecallmethod",
            "newcclosure", "checkcaller", "getcallingscript",
            "decompile", "setclipboard", "getnilinstances",
            "fireproximityprompt", "fireclickdetector"
        }

        for _, Name in ipairs(Needed) do

            local Available = getfenv()[Name] ~= nil
                or (getgenv and getgenv()[Name] ~= nil)

            AddLog(Name .. ": " .. (Available and "OK" or "indisponível"))
        end
    end
})

DiagnosticTab:AddButton({
    Name = "Verificar personagem",

    Callback = function()

        local Character = LocalPlayer.Character

        if not Character then
            AddLog("Personagem não encontrado.")
            return
        end

        local Humanoid = Character:FindFirstChildOfClass("Humanoid")
        local Root = Character:FindFirstChild("HumanoidRootPart")

        AddLog("Personagem encontrado.")

        if Humanoid then
            AddLog("Humanoid encontrado.")
        end

        if Root then
            AddLog("HumanoidRootPart encontrado.")
        end
    end
})

DiagnosticTab:AddButton({
    Name = "Contar objetos do Workspace",

    Callback = function()
        AddLog("Workspace contém " .. #Workspace:GetDescendants() .. " descendentes.")
    end
})


do
DiagnosticTab:AddSection("DESEMPENHO (AO VIVO)")

local FpsLabel = DiagnosticTab:AddLabel("FPS: ...")
local PingLabel = DiagnosticTab:AddLabel("Ping: ...")
local MemoryLabel = DiagnosticTab:AddLabel("Memória: ...")
local ServerLabel = DiagnosticTab:AddLabel("Servidor: ...")

local FrameCount = 0

RunService.RenderStepped:Connect(function()
    FrameCount += 1
end)

task.spawn(function()

    local Last = os.clock()

    while true do

        task.wait(0.5)

        local Now = os.clock()
        local Fps = FrameCount / math.max(Now - Last, 0.001)

        FrameCount = 0
        Last = Now

        local Ping = SafeGet(function()
            return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
        end) or SafeGet(function()
            return LocalPlayer:GetNetworkPing() * 1000
        end)

        local Memory = SafeGet(function()
            return Stats:GetTotalMemoryUsageMb()
        end)

        pcall(function()

            FpsLabel.Text = string.format("FPS: %.0f", Fps)

            PingLabel.Text = Ping
                and string.format("Ping: %.0f ms", Ping)
                or "Ping: indisponível"

            MemoryLabel.Text = Memory
                and string.format("Memória: %.0f MB", Memory)
                or "Memória: indisponível"

            ServerLabel.Text = string.format(
                "Jogadores: %d/%d | Tempo do servidor: %ds",
                #Players:GetPlayers(),
                Players.MaxPlayers,
                math.floor(Workspace.DistributedGameTime)
            )
        end)
    end
end)

DiagnosticTab:AddSection("FERRAMENTAS")

DiagnosticTab:AddButton({
    Name = "Contar instâncias por classe (top 12)",

    Callback = function()

        local Counts = {}

        for Index, Object in ipairs(game:GetDescendants()) do

            Counts[Object.ClassName] = (Counts[Object.ClassName] or 0) + 1

            if Index % 8000 == 0 then
                task.wait()
            end
        end

        local List = {}

        for Class, Count in pairs(Counts) do
            table.insert(List, {Class = Class, Count = Count})
        end

        table.sort(List, function(A, B)
            return A.Count > B.Count
        end)

        AddLog("--- Top classes ---")

        for Index = 1, math.min(12, #List) do
            AddLog(List[Index].Class .. ": " .. List[Index].Count)
        end
    end
})

DiagnosticTab:AddButton({
    Name = "Copiar lista de scripts do jogo",

    Callback = function()

        local Lines = {}

        for Index, Object in ipairs(game:GetDescendants()) do

            if Object:IsA("LuaSourceContainer") then
                table.insert(Lines, Object.ClassName .. " | " .. GetFullPath(Object))
            end

            if Index % 8000 == 0 then
                task.wait()
            end
        end

        AddLog(#Lines .. " scripts encontrados.")
        CopyText(table.concat(Lines, "\n"))
    end
})

DiagnosticTab:AddButton({
    Name = "Copiar informações do ambiente (JSON)",

    Callback = function()

        local Camera = Workspace.CurrentCamera

        local Ok, Encoded = pcall(function()

            return HttpService:JSONEncode({
                PlaceId = game.PlaceId,
                JobId = game.JobId,
                PlaceVersion = game.PlaceVersion,
                Players = #Players:GetPlayers(),
                MaxPlayers = Players.MaxPlayers,
                Gravity = Workspace.Gravity,
                StreamingEnabled = Workspace.StreamingEnabled,
                FOV = Camera and Camera.FieldOfView or nil,
                Executor = tostring(ExecutorName),
                Platform = UserInputService.TouchEnabled and "mobile" or "pc"
            })
        end)

        if Ok then
            CopyText(Encoded)
        else
            AddLog("Falha ao gerar JSON: " .. tostring(Encoded))
        end
    end
})

DiagnosticTab:AddButton({
    Name = "Salvar registros do KAY BLOX em arquivo",

    Callback = function()

        if not writefile then
            AddLog("writefile indisponível no executor.")
            return
        end

        local Name = "KayBloxDev_logs_" .. os.time() .. ".txt"

        local Ok, Err = pcall(writefile, Name, table.concat(Logs, "\n"))

        AddLog(Ok and ("Registros salvos em " .. Name)
            or ("Falha ao salvar: " .. tostring(Err)))
    end
})
end

-- Abas mais compactas para caber todas na barra lateral
do
    local Layout = Window.Sidebar
        and Window.Sidebar:FindFirstChildOfClass("UIListLayout")

    if Layout then
        Layout.Padding = UDim.new(0, 4)
    end

    for _, Entry in ipairs(Window.Tabs) do
        Entry.Button.Size = UDim2.new(1, 0, 0, 28)
        Entry.Button.TextSize = 11
    end
end

--========================================================
-- FINALIZAÇÃO
--========================================================

print("================================")
print("[KAY BLOX DEV] CARREGADO")
print("Versão:", VERSION)
print("Jogador:", LocalPlayer.Name)
print("Jogo:", GameName)
print("KayUI:", KayUI.Version)
print("================================")
