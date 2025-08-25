-- Mai Hub - Server Hop Inteligente (GUI + Tecla + Notificação)
-- by Ghost Calego

-- Configuração dos brainrots secretos
local secretos = {
    "Garamara",
    "MA dun Dun Dun",
    "Tralalero tralalero",
    "Los tralarelitos",
    "Las tralarelitas",
    "Matteo la grande",
    "Conbinasiom de inustre animale",
    "Orcalero Orcala",
    "Tigrilini Watermelini",
    "Torrtuginni Dragonfrutini",
    "Gattatino neonino",
    "Zibra Zubra Zibralini",
    "Statutino Libertino",
    "Pot Hotspot",
    "Spioniro Golubiro"
}

-- Services
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local LocalPlayer = Players.LocalPlayer
local gameId = game.PlaceId

-- Variáveis
local AutoHop = false
local cursor = ""
local tried = {}

-- Função de Notificação
local function Notify(titulo, texto, duracao)
    StarterGui:SetCore("SendNotification", {
        Title = titulo;
        Text = texto;
        Duration = duracao or 5;
    })
end

-- GUI Simples
local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
local Frame = Instance.new("Frame", ScreenGui)
local Toggle = Instance.new("TextButton", Frame)
local Status = Instance.new("TextLabel", Frame)

ScreenGui.Name = "MaiHub_ServerHop"
Frame.Size = UDim2.new(0, 200, 0, 100)
Frame.Position = UDim2.new(0.05, 0, 0.2, 0)
Frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Frame.Active = true
Frame.Draggable = true

Toggle.Size = UDim2.new(0, 180, 0, 40)
Toggle.Position = UDim2.new(0, 10, 0, 10)
Toggle.Text = "Ativar Auto Server Hop"
Toggle.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
Toggle.TextColor3 = Color3.fromRGB(255, 255, 255)

Status.Size = UDim2.new(0, 180, 0, 30)
Status.Position = UDim2.new(0, 10, 0, 60)
Status.Text = "Status: Desativado"
Status.BackgroundTransparency = 1
Status.TextColor3 = Color3.fromRGB(255, 255, 255)

-- Função para checar se há brainrot secreto
local function temSecreto()
    for _,v in pairs(workspace:GetDescendants()) do
        if v:IsA("Model") or v:IsA("Folder") then
            for _, nome in pairs(secretos) do
                if string.find(v.Name, nome) then
                    return true
                end
            end
        end
    end
    return false
end

-- Função Server Hop
local function hop()
    local url = "https://games.roblox.com/v1/games/"..gameId.."/servers/Public?sortOrder=Asc&limit=100".. (cursor ~= "" and "&cursor="..cursor or "")
    local data = HttpService:JSONDecode(game:HttpGet(url))
    
    if data and data.data then
        for _,server in pairs(data.data) do
            if server.playing < server.maxPlayers and not tried[server.id] then
                tried[server.id] = true
                Notify("Mai Hub", "🌍 Indo para servidor com "..server.playing.." players", 4)
                TeleportService:TeleportToPlaceInstance(gameId, server.id, LocalPlayer)
                task.wait(3)
            end
        end
        if data.nextPageCursor then
            cursor = data.nextPageCursor
            hop()
        end
    end
end

-- Loop Auto Hop
task.spawn(function()
    while task.wait(10) do
        if AutoHop then
            if not temSecreto() then
                Status.Text = "Status: Procurando..."
                hop()
            else
                Status.Text = "Status: ✅ Secreto encontrado!"
                Notify("Mai Hub", "🔑 Servidor SECRETO encontrado!", 6)
                AutoHop = false
                Toggle.Text = "Ativar Auto Server Hop"
            end
        end
    end
end)

-- Botão Toggle
Toggle.MouseButton1Click:Connect(function()
    AutoHop = not AutoHop
    if AutoHop then
        Toggle.Text = "Desativar Auto Server Hop"
        Status.Text = "Status: Ativado"
        Notify("Mai Hub", "⚡ Auto Hop Ativado", 4)
    else
        Toggle.Text = "Ativar Auto Server Hop"
        Status.Text = "Status: Desativado"
        Notify("Mai Hub", "⛔ Auto Hop Desativado", 4)
    end
end)

-- Atalho de Teclado (tecla "L")
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.L then
        AutoHop = not AutoHop
        if AutoHop then
            Toggle.Text = "Desativar Auto Server Hop"
            Status.Text = "Status: Ativado (Tecla L)"
            Notify("Mai Hub", "⚡ Auto Hop Ativado (Tecla L)", 4)
        else
            Toggle.Text = "Ativar Auto Server Hop"
            Status.Text = "Status: Desativado"
            Notify("Mai Hub", "⛔ Auto Hop Desativado (Tecla L)", 4)
        end
    end
end)
