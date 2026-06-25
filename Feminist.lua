-- TSUM Beta Phantom Menu v3 (English UI)
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera

local ESP_ENABLED = false
local SHOW_NAMES = true
local SHOW_RARITY = true
local MAX_DISTANCE = 10000

local ESP_COLORS = {
    Common = Color3.fromRGB(255, 255, 255),
    Rare = Color3.fromRGB(0, 255, 0),
    Epic = Color3.fromRGB(0, 0, 255),
    Legendary = Color3.fromRGB(255, 0, 255)
}

local espDrawings = {}

local function getRarityAndName(item)
    local name = item.Name or "Unknown"
    local lower = string.lower(name)
    if lower:find("legendary") or lower:find("leg") then
        return "Legendary", name
    elseif lower:find("epic") then
        return "Epic", name
    elseif lower:find("rare") then
        return "Rare", name
    else
        return "Common", name
    end
end

local function createESP(item)
    if espDrawings[item] then return end
    local text = Drawing.new("Text")
    text.Size = 16
    text.Center = true
    text.Outline = true
    text.OutlineColor = Color3.new(0,0,0)
    text.Visible = false
    espDrawings[item] = text
end

local function updateESP()
    if not ESP_ENABLED then
        for _, v in pairs(espDrawings) do v.Visible = false end
        return
    end

    for _, item in ipairs(Workspace:GetDescendants()) do
        if (item:IsA("Model") or item:IsA("Part")) and not item:FindFirstChild("Humanoid") then
            local root = item:FindFirstChildWhichIsA("BasePart") or item.PrimaryPart
            if root and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                local dist = (root.Position - player.Character.HumanoidRootPart.Position).Magnitude
                if dist < MAX_DISTANCE then
                    createESP(item)
                    local draw = espDrawings[item]
                    local rarity, itemName = getRarityAndName(item)
                    local color = ESP_COLORS[rarity] or Color3.new(1,1,1)

                    local screenPos, onScreen = camera:WorldToViewportPoint(root.Position + Vector3.new(0, 2, 0))
                    if onScreen then
                        draw.Position = Vector2.new(screenPos.X, screenPos.Y)
                        draw.Text = (SHOW_RARITY and rarity .. " | " or "") .. itemName
                        draw.Color = color
                        draw.Visible = SHOW_NAMES
                    else
                        draw.Visible = false
                    end
                end
            end
        end
    end
end

-- Menu
local menuGui = nil
local function createMenu()
    if menuGui then menuGui:Destroy() end
    
    menuGui = Instance.new("ScreenGui")
    menuGui.Name = "TSUMPhantomMenu"
    menuGui.ResetOnSpawn = false
    menuGui.IgnoreGuiInset = true
    menuGui.DisplayOrder = 9999
    
    pcall(function() menuGui.Parent = player:WaitForChild("PlayerGui") end)
    pcall(function() if not menuGui.Parent then menuGui.Parent = CoreGui end end)
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 280, 0, 320)
    frame.Position = UDim2.new(0.5, -140, 0.5, -160)
    frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    frame.BorderSizePixel = 0
    frame.Parent = menuGui

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 50)
    title.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    title.Text = "TSUM Beta Phantom Menu"
    title.TextColor3 = Color3.new(1,1,1)
    title.TextScaled = true
    title.Parent = frame

    local function addBtn(text, posY, callback)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0.9, 0, 0, 45)
        btn.Position = UDim2.new(0.05, 0, 0, posY)
        btn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        btn.Text = text
        btn.TextColor3 = Color3.new(1,1,1)
        btn.TextScaled = true
        btn.Parent = frame
        btn.MouseButton1Click:Connect(callback)
    end

    addBtn("ESP: OFF", 60, function(self)
        ESP_ENABLED = not ESP_ENABLED
        self.Text = "ESP: " .. (ESP_ENABLED and "ON" or "OFF")
        print("ESP:", ESP_ENABLED)
    end)

    addBtn("Show Names: ON", 115, function(self)
        SHOW_NAMES = not SHOW_NAMES
        self.Text = "Show Names: " .. (SHOW_NAMES and "ON" or "OFF")
    end)

    addBtn("Show Rarity: ON", 170, function(self)
        SHOW_RARITY = not SHOW_RARITY
        self.Text = "Show Rarity: " .. (SHOW_RARITY and "ON" or "OFF")
    end)

    print("Menu created! Press INSERT or F")
end

-- Hotkeys
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.Insert or input.KeyCode == Enum.KeyCode.F then
        if menuGui then
            menuGui.Enabled = not (menuGui.Enabled == true)
            print("Menu:", menuGui.Enabled and "OPEN" or "CLOSED")
        end
    end
end)

-- Start
createMenu()
print("TSUM Beta Phantom Menu v3 loaded!")
print("Press INSERT or F to open menu")

RunService.RenderStepped:Connect(updateESP)
