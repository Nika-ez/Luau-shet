
--[[
    OPPONENT ESP
    Single-file Roblox LocalScript
    Place in StarterPlayer > StarterPlayerScripts

    Features:
    - Built-in draggable UI
    - Opponent-only highlights
    - Player display names above characters
    - Automatic player and respawn detection
    - Automatic team-change updates
    - ESP master toggle
    - Name-label toggle
]]

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local GUI_NAME = "OpponentESP_UI"
local HIGHLIGHT_NAME = "OpponentESP_Highlight"
local LABEL_NAME = "OpponentESP_Name"

local espEnabled = true
local namesEnabled = true
local tracked = {}

-- TEAM DETECTION

local function isOpponent(player)
    if player == LocalPlayer then
        return false
    end

    if LocalPlayer.Team and player.Team then
        return LocalPlayer.Team ~= player.Team
    end

    if LocalPlayer.TeamColor and player.TeamColor then
        return LocalPlayer.TeamColor ~= player.TeamColor
    end

    return false
end

-- REMOVE VISUALS

local function removeVisuals(player)
    local character = player.Character
    if not character then return end

    local highlight = character:FindFirstChild(HIGHLIGHT_NAME)
    if highlight then
        highlight:Destroy()
    end

    local head = character:FindFirstChild("Head")
    if head then
        local label = head:FindFirstChild(LABEL_NAME)
        if label then
            label:Destroy()
        end
    end
end

-- NAME LABEL

local function createNameLabel(player, character)
    if not namesEnabled then return end

    local head = character:FindFirstChild("Head")
    if not head then return end

    local old = head:FindFirstChild(LABEL_NAME)
    if old then old:Destroy() end

    local billboard = Instance.new("BillboardGui")
    billboard.Name = LABEL_NAME
    billboard.Adornee = head
    billboard.Size = UDim2.fromOffset(180, 32)
    billboard.StudsOffset = Vector3.new(0, 2.5, 0)
    billboard.AlwaysOnTop = false
    billboard.Parent = head

    local label = Instance.new("TextLabel")
    label.Name = "PlayerName"
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Text = player.DisplayName
    label.TextColor3 = Color3.fromRGB(255, 95, 95)
    label.TextStrokeTransparency = 0.2
    label.Font = Enum.Font.GothamBold
    label.TextScaled = true
    label.Parent = billboard
end

-- APPLY ESP

local function applyESP(player)
    local character = player.Character

    if not character then return end

    if not espEnabled or not isOpponent(player) then
        removeVisuals(player)
        return
    end

    local highlight = character:FindFirstChild(HIGHLIGHT_NAME)

    if not highlight then
        highlight = Instance.new("Highlight")
        highlight.Name = HIGHLIGHT_NAME
        highlight.Parent = character
    end

    highlight.Adornee = character
    highlight.FillColor = Color3.fromRGB(255, 65, 65)
    highlight.OutlineColor = Color3.fromRGB(255, 220, 220)
    highlight.FillTransparency = 0.55
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.Occluded

    createNameLabel(player, character)
end

local function refreshAll()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            applyESP(player)
        end
    end
end

-- PLAYER TRACKING

local function setupPlayer(player)
    if player == LocalPlayer then return end

    if tracked[player] then
        for _, connection in ipairs(tracked[player]) do
            connection:Disconnect()
        end
    end

    tracked[player] = {}

    table.insert(tracked[player],
        player.CharacterAdded:Connect(function(character)
            task.wait(0.5)
            applyESP(player)
        end)
    )

    table.insert(tracked[player],
        player:GetPropertyChangedSignal("Team"):Connect(function()
            applyESP(player)
        end)
    )

    table.insert(tracked[player],
        player:GetPropertyChangedSignal("TeamColor"):Connect(function()
            applyESP(player)
        end)
    )

    if player.Character then
        applyESP(player)
    end
end

Players.PlayerAdded:Connect(setupPlayer)

Players.PlayerRemoving:Connect(function(player)
    removeVisuals(player)

    if tracked[player] then
        for _, connection in ipairs(tracked[player]) do
            connection:Disconnect()
        end
        tracked[player] = nil
    end
end)

LocalPlayer:GetPropertyChangedSignal("Team"):Connect(refreshAll)
LocalPlayer:GetPropertyChangedSignal("TeamColor"):Connect(refreshAll)

for _, player in ipairs(Players:GetPlayers()) do
    setupPlayer(player)
end

-- UI

local playerGui = LocalPlayer:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild(GUI_NAME)
if oldGui then oldGui:Destroy() end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = GUI_NAME
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(260, 205)
main.Position = UDim2.new(0, 25, 0.35, 0)
main.BackgroundColor3 = Color3.fromRGB(19, 23, 35)
main.BorderSizePixel = 0
main.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(65, 145, 255)
stroke.Thickness = 1.5
stroke.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 40)
title.Position = UDim2.fromOffset(12, 4)
title.BackgroundTransparency = 1
title.Text = "OPPONENT ESP"
title.TextColor3 = Color3.fromRGB(120, 185, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 17
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local function makeButton(text, y, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -24, 0, 42)
    button.Position = UDim2.fromOffset(12, y)
    button.BackgroundColor3 = Color3.fromRGB(38, 48, 68)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamSemibold
    button.TextSize = 14
    button.Text = text
    button.AutoButtonColor = true
    button.Parent = main

    local buttonCorner = Instance.new("UICorner")
    buttonCorner.CornerRadius = UDim.new(0, 8)
    buttonCorner.Parent = button

    button.MouseButton1Click:Connect(callback)

    return button
end

local espButton
local namesButton

espButton = makeButton("ESP: ON", 52, function()
    espEnabled = not espEnabled
    espButton.Text = "ESP: " .. (espEnabled and "ON" or "OFF")
    refreshAll()
end)

namesButton = makeButton("PLAYER NAMES: ON", 102, function()
    namesEnabled = not namesEnabled
    namesButton.Text = "PLAYER NAMES: " ..
        (namesEnabled and "ON" or "OFF")
    refreshAll()
end)

makeButton("CLOSE", 152, function()
    screenGui:Destroy()

    espEnabled = false
    refreshAll()
end)

-- DRAGGABLE WINDOW

local UserInputService = game:GetService("UserInputService")

local dragging = false
local dragStart
local startPosition

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart

        main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- PERIODIC REFRESH

task.spawn(function()
    while screenGui.Parent do
        refreshAll()
        task.wait(1)
    end
end)

print("[Opponent ESP] Loaded successfully.")
