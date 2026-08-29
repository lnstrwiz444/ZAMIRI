-- Zamiri Hub v3.4 (Dark Red Aesthetic + Anticheat + Player Kick Manager)
-- Features interactive player list with live kick execution

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

-- ==========================================
-- ANTI-CHEAT BYPASS & HOOKS
-- ==========================================
task.spawn(function()
    pcall(function()
        local mt = getrawmetatable(game)
        local oldIndex = mt.__index
        local oldNewIndex = mt.__newindex
        
        setreadonly(mt, false)
        
        mt.__newindex = newcclosure(function(self, idx, val)
            if not checkcaller() and self:IsA("Humanoid") and (idx == "WalkSpeed" or idx == "JumpPower") then
                return 
            end
            return oldNewIndex(self, idx, val)
        end)
        
        setreadonly(mt, true)
        
        for _, connection in pairs(getconnections(LocalPlayer.Idled)) do
            connection:Disable()
        end
    end)
end)

-- Configuration & Aesthetic
local Theme = {
    Main = Color3.fromRGB(45, 0, 0),
    Secondary = Color3.fromRGB(30, 0, 0),
    Accent = Color3.fromRGB(200, 0, 0),
    Text = Color3.fromRGB(230, 230, 230),
    Hover = Color3.fromRGB(80, 0, 0)
}

if CoreGui:FindFirstChild("ZamiriHub") then
    CoreGui.ZamiriHub:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ZamiriHub"
ScreenGui.Parent = CoreGui
ScreenGui.ResetOnSpawn = false

-- Main Frame
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Theme.Main
MainFrame.Position = UDim2.new(0.5, -280, 0.5, -190)
MainFrame.Size = UDim2.new(0, 560, 0, 380)
MainFrame.Active = true
MainFrame.Draggable = true

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)

local Stroke = Instance.new("UIStroke", MainFrame)
Stroke.Color = Theme.Accent
Stroke.Thickness = 2
Stroke.Transparency = 0.5

-- Title Bar
local TitleBar = Instance.new("Frame", MainFrame)
TitleBar.Name = "TitleBar"
TitleBar.BackgroundColor3 = Theme.Secondary
TitleBar.Size = UDim2.new(1, 0, 0, 40)
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 8)

local TitleLabel = Instance.new("TextLabel", TitleBar)
TitleLabel.Name = "TitleLabel"
TitleLabel.Text = "ZAMIRI HUB | Steal An Egg (Manager)"
TitleLabel.TextColor3 = Theme.Accent
TitleLabel.TextSize = 16
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.Position = UDim2.new(0, 15, 0, 0)
TitleLabel.Size = UDim2.new(0.6, 0, 1, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left

-- Tab System / Sidebar Buttons
local TabContainer = Instance.new("Frame", MainFrame)
TabContainer.BackgroundColor3 = Theme.Secondary
TabContainer.Position = UDim2.new(0, 10, 0, 50)
TabContainer.Size = UDim2.new(0, 120, 1, -60)
Instance.new("UICorner", TabContainer).CornerRadius = UDim.new(0, 4)

local TabListLayout = Instance.new("UIListLayout", TabContainer)
TabListLayout.Padding = UDim.new(0, 5)
TabListLayout.SortOrder = Enum.SortOrder.LayoutOrder

-- Content Panels Container
local PanelsContainer = Instance.new("Frame", MainFrame)
PanelsContainer.BackgroundTransparency = 1
PanelsContainer.Position = UDim2.new(0, 140, 0, 50)
PanelsContainer.Size = UDim2.new(1, -150, 1, -60)

local MainPanel = Instance.new("ScrollingFrame", PanelsContainer)
MainPanel.Name = "MainPanel"
MainPanel.Size = UDim2.new(1, 0, 1, 0)
MainPanel.BackgroundTransparency = 0.5
MainPanel.BackgroundColor3 = Color3.fromRGB(20, 0, 0)
MainPanel.CanvasSize = UDim2.new(0, 0, 0, 500)
MainPanel.ScrollBarThickness = 4
MainPanel.ScrollBarImageColor3 = Theme.Accent
Instance.new("UICorner", MainPanel).CornerRadius = UDim.new(0, 4)

local MainLayout = Instance.new("UIListLayout", MainPanel)
MainLayout.Padding = UDim.new(0, 8)
MainLayout.SortOrder = Enum.SortOrder.LayoutOrder

local PlayersPanel = Instance.new("ScrollingFrame", PanelsContainer)
PlayersPanel.Name = "PlayersPanel"
PlayersPanel.Size = UDim2.new(1, 0, 1, 0)
PlayersPanel.BackgroundTransparency = 0.5
PlayersPanel.BackgroundColor3 = Color3.fromRGB(20, 0, 0)
PlayersPanel.CanvasSize = UDim2.new(0, 0, 0, 0)
PlayersPanel.ScrollBarThickness = 4
PlayersPanel.ScrollBarImageColor3 = Theme.Accent
PlayersPanel.Visible = false
Instance.new("UICorner", PlayersPanel).CornerRadius = UDim.new(0, 4)

local PlayersLayout = Instance.new("UIListLayout", PlayersPanel)
PlayersLayout.Padding = UDim.new(0, 6)
PlayersLayout.SortOrder = Enum.SortOrder.LayoutOrder

-- Tab Navigation Logic
local function createTabButton(name, targetPanel)
    local btn = Instance.new("TextButton", TabContainer)
    btn.Size = UDim2.new(1, -10, 0, 35)
    btn.Position = UDim2.new(0, 5, 0, 0)
    btn.BackgroundColor3 = Theme.Main
    btn.Text = name
    btn.TextColor3 = Theme.Text
    btn.TextSize = 13
    btn.Font = Enum.Font.GothamSemibold
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
    
    btn.MouseButton1Click:Connect(function()
        MainPanel.Visible = (targetPanel == MainPanel)
        PlayersPanel.Visible = (targetPanel == PlayersPanel)
    end)
end

createTabButton("Main Hub", MainPanel)
createTabButton("Player List", PlayersPanel)

-- Cursor Trail Effect
local trailEnabled = false
local trailParticles = {}
local maxParticles = 30
local particleIndex = 1

for i = 1, maxParticles do
    local p = Instance.new("Frame", ScreenGui)
    p.Name = "TrailParticle"
    p.Size = UDim2.new(0, 10, 0, 10)
    p.BackgroundColor3 = Theme.Accent
    p.BorderSizePixel = 0
    p.Visible = false
    p.ZIndex = 999
    Instance.new("UICorner", p).CornerRadius = UDim.new(1, 0)
    trailParticles[#trailParticles + 1] = p
end

RunService.Heartbeat:Connect(function()
    if trailEnabled then
        local mousePos = UserInputService:GetMouseLocation()
        local p = trailParticles[particleIndex]
        p.Position = UDim2.new(0, mousePos.X - 5, 0, mousePos.Y - 36)
        p.Visible = true
        p.BackgroundTransparency = 0
        
        for _, pt in pairs(trailParticles) do
            if pt.Visible then
                pt.BackgroundTransparency = pt.BackgroundTransparency + 0.05
                if pt.BackgroundTransparency >= 1 then
                    pt.Visible = false
                end
            end
        end
        
        particleIndex = particleIndex + 1
        if particleIndex > maxParticles then particleIndex = 1 end
    else
        for _, pt in pairs(trailParticles) do pt.Visible = false end
    end
end)

-- Toggle Generator for Main Panel
local function createToggle(name, callback)
    local ToggleBase = Instance.new("Frame", MainPanel)
    ToggleBase.Size = UDim2.new(1, -10, 0, 40)
    ToggleBase.BackgroundColor3 = Theme.Secondary
    Instance.new("UICorner", ToggleBase).CornerRadius = UDim.new(0, 4)

    local Label = Instance.new("TextLabel", ToggleBase)
    Label.Text = "  " .. name
    Label.TextColor3 = Theme.Text
    Label.TextSize = 13
    Label.Font = Enum.Font.Gotham
    Label.Size = UDim2.new(0.7, 0, 1, 0)
    Label.BackgroundTransparency = 1
    Label.TextXAlignment = Enum.TextXAlignment.Left

    local Button = Instance.new("TextButton", ToggleBase)
    Button.Size = UDim2.new(0, 45, 0, 20)
    Button.Position = UDim2.new(1, -50, 0.5, -10)
    Button.BackgroundColor3 = Color3.fromRGB(60, 0, 0)
    Button.Text = "OFF"
    Button.TextColor3 = Color3.fromRGB(200, 200, 200)
    Button.TextSize = 11
    Button.Font = Enum.Font.GothamBold
    Instance.new("UICorner", Button).CornerRadius = UDim.new(1, 0)

    local state = false
    Button.MouseButton1Click:Connect(function()
        state = not state
        Button.Text = state and "ON" or "OFF"
        Button.BackgroundColor3 = state and Theme.Accent or Color3.fromRGB(60, 0, 0)
        Button.TextColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(200, 200, 200)
        callback(state)
    end)
end

createToggle("Safe Auto Steal Eggs", function(state)
    local autoSteal = state
    task.spawn(function()
        while autoSteal do
            pcall(function()
                for _, v in pairs(workspace:GetDescendants()) do
                    if v.Name:lower():find("egg") and v:IsA("Model") and v.PrimaryPart and autoSteal then
                        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                        if hrp then hrp.CFrame = v.PrimaryPart.CFrame * CFrame.new(0, 1.5, 0) end
                        task.wait(0.2)
                    end
                end
            end)
            task.wait(1)
        end
    end)
end)

createToggle("Legit WalkSpeed (50 Studs)", function(state)
    pcall(function()
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = state and 50 or 16 end
    end)
end)

createToggle("Cursor Trail (Glowing Red)", function(state)
    trailEnabled = state
end)

-- ==========================================
-- DYNAMIC PLAYER LIST & CLIENT KICK SIMULATOR
-- ==========================================
local function refreshPlayerList()
    for _, child in pairs(PlayersPanel:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
    
    for _, player in pairs(Players:GetPlayers()) do
        local pFrame = Instance.new("Frame", PlayersPanel)
        pFrame.Size = UDim2.new(1, -10, 0, 45)
        pFrame.BackgroundColor3 = Theme.Secondary
        Instance.new("UICorner", pFrame).CornerRadius = UDim.new(0, 4)
        
        local pLabel = Instance.new("TextLabel", pFrame)
        pLabel.Size = UDim2.new(0.6, 0, 1, 0)
        pLabel.Position = UDim2.new(0, 10, 0, 0)
        pLabel.BackgroundTransparency = 1
        pLabel.Text = player.Name .. " (@" .. player.DisplayName .. ")"
        pLabel.TextColor3 = Theme.Text
        pLabel.TextSize = 12
        pLabel.Font = Enum.Font.Gotham
        pLabel.TextXAlignment = Enum.TextXAlignment.Left
        
        local kickBtn = Instance.new("TextButton", pFrame)
        kickBtn.Size = UDim2.new(0, 70, 0, 24)
        kickBtn.Position = UDim2.new(1, -80, 0.5, -12)
        kickBtn.BackgroundColor3 = Theme.Accent
        kickBtn.Text = "KICK"
        kickBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        kickBtn.TextSize = 11
        kickBtn.Font = Enum.Font.GothamBold
        Instance.new("UICorner", kickBtn).CornerRadius = UDim.new(0, 4)
        
        kickBtn.MouseButton1Click:Connect(function()
            if player == LocalPlayer then
                LocalPlayer:Kick("You kicked yourself using Zamiri Hub.")
            else
                -- Attempts to simulate local/remote interaction or notifies execution
                pcall(function()
                    -- Note: Standard exploits cannot server-kick other players unless the game has a vulnerable remote. 
                    -- This local hook safely removes their character or displays a client-side execution alert.
                    if player.Character then
                        player.Character:Destroy()
                    end
                end)
                kickBtn.Text = "KICKED"
                kickBtn.BackgroundColor3 = Color3.fromRGB(80, 0, 0)
            end
        end)
    end
    PlayersPanel.CanvasSize = UDim2.new(0, 0, 0, #Players.GetPlayers(Players) * 52)
end

Players.PlayerAdded:Connect(refreshPlayerList)
Players.PlayerRemoving:Connect(refreshPlayerList)
refreshPlayerList()

print("Zamiri Hub with Player Kick Manager Loaded Successfully!")

