local CoreGui = game:GetService("CoreGui")
local RS = game:GetService("ReplicatedStorage")
local LP = game:GetService("Players").LocalPlayer

local TARGET_ID = 111702679250189
print("[ETS] Script iniciado | PlaceId atual: " .. tostring(game.PlaceId))

if game.PlaceId ~= TARGET_ID then
    warn("[ETS] Jogo errado! PlaceId atual: " .. tostring(game.PlaceId) .. " | Esperado: " .. tostring(TARGET_ID))
    return
end

for _, v in ipairs(CoreGui:GetChildren()) do
    if v.Name == "ETS_Stats_Panel" then v:Destroy() end
end

local remotes = {}
for _, v in ipairs(RS:GetDescendants()) do
    if v:IsA("RemoteEvent") or v:IsA("RemoteFunction") then
        table.insert(remotes, v)
    end
end

local gui = Instance.new("ScreenGui")
gui.Name = "ETS_Stats_Panel"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = CoreGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 360, 0, 520)
frame.Position = UDim2.new(0, 20, 0, 20)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
frame.BorderSizePixel = 0
frame.Parent = gui

local drag = Instance.new("TextLabel")
drag.Size = UDim2.new(1, 0, 0, 34)
drag.BackgroundColor3 = Color3.fromRGB(75, 45, 160)
drag.Text = "ESTATÍSTICAS — ETS"
drag.TextColor3 = Color3.fromRGB(255, 255, 255)
drag.Font = Enum.Font.GothamBold
drag.TextSize = 16
drag.Parent = frame

local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -10, 1, -44)
list.Position = UDim2.new(0, 5, 0, 39)
list.BackgroundTransparency = 1
list.ScrollBarThickness = 4
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.Parent = frame

local function fire(match, ...)
    for _, r in ipairs(remotes) do
        if r.Name:lower():find(match:lower(), 1, true) then
            if r:IsA("RemoteEvent") then
                pcall(function() r:FireServer(...) end)
            elseif r:IsA("RemoteFunction") then
                pcall(function() r:InvokeServer(...) end)
            end
        end
    end
end

local function addRow(label, cb)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 56)
    row.BackgroundColor3 = Color3.fromRGB(38, 38, 48)
    row.BorderSizePixel = 0
    row.Parent = list

    local name = Instance.new("TextLabel")
    name.Size = UDim2.new(0.5, 0, 1, 0)
    name.BackgroundTransparency = 1
    name.Text = label
    name.TextColor3 = Color3.fromRGB(255, 255, 255)
    name.Font = Enum.Font.GothamBold
    name.TextSize = 15
    name.TextXAlignment = Enum.TextXAlignment.Left
    name.Parent = row

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 100, 0, 32)
    btn.Position = UDim2.new(0.55, 0, 0, 12)
    btn.BackgroundColor3 = Color3.fromRGB(60, 200, 60)
    btn.Text = "100 Mana"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.Parent = row
    btn.MouseButton1Click:Connect(cb)
end

addRow("Fogo", function() fire("fogo", 100); fire("fire", 100); fire("train", "Fogo") end)
addRow("Água", function() fire("agua", 100); fire("water", 100); fire("train", "Agua") end)
addRow("Terra", function() fire("terra", 100); fire("earth", 100); fire("train", "Terra") end)

local extras = {
    {"Recursos +1M", function() fire("resource", 1000000); fire("coin", 1000000); fire("gem", 1000000) end},
    {"Level Max", function() fire("level", 9999); fire("xp", 999999999) end},
    {"Gamepasses", function() fire("gamepass", true); fire("pass", true) end},
    {"Admin", function() fire("admin", true); fire("command", "admin") end},
    {"Listar Remotes", function()
        local out = {}
        for _, r in ipairs(remotes) do table.insert(out, r.ClassName .. " | " .. r:GetFullName()) end
        print("=== REMOTES ===\n" .. table.concat(out, "\n"))
    end},
}

for _, e in ipairs(extras) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 38)
    b.BackgroundColor3 = Color3.fromRGB(55, 55, 70)
    b.Text = e[1]
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 14
    b.Parent = list
    b.MouseButton1Click:Connect(e[2])
end

local dragging, dragInput, dragStart, startPos
drag.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
drag.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then dragInput = input end
end)
game:GetService("UserInputService").InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

print("[ETS] Painel carregado com " .. #remotes .. " remotes")
