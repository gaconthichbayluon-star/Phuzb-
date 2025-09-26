if getgenv().AshuraHub_Sea3 then
    warn("❗ AshuraHub (Sea 3) đã được tải rồi!")
    return
end
getgenv().AshuraHub_Sea3 = true

-- === SERVICES ===
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

-- Wait
ReplicatedStorage:WaitForChild("Remotes", 15)
Workspace:WaitForChild("Map", 10)

-- === REMOTES ===
local Remote_Skill = ReplicatedStorage.Remotes.Skill
local Remote_UseItem = ReplicatedStorage.Remotes.UseItem

-- === CONFIG ===
local Hub = {
    AutoFarm = true,
    AutoSkill = true,
    AutoEatFruit = true,
    AntiAFK = true,
    FixLag = true,
    FarmMode = "All",
    MaxRange = 50, -- Tăng range cho boss
    Delay = 0.7,
    InSea3 = false
}

-- === DETECT SEA 3 ===
local function isPlayerInSea3()
    local map = Workspace:FindFirstChild("Map")
    if not map then return false end
    -- Third Sea có tọa độ X > 5000 hoặc Z < -5000 (tùy đảo)
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        local pos = char.HumanoidRootPart.Position
        -- Các đảo Sea 3: Ice Raid, Flame Raid, Castle on the Sea, v.v.
        return (pos.X > 4000 or pos.Z < -4000 or (pos.X < -4000 and pos.Z < -2000))
    end
    return false
end

-- === UI (GIỐNG BẢN TRƯỚC) ===
local UIShowing = false

-- Logo
local LogoGui = Instance.new("ScreenGui")
LogoGui.Name = "AshuraHub_Logo"
LogoGui.ResetOnSpawn = false
LogoGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
LogoGui.Parent = CoreGui

local LogoFrame = Instance.new("Frame")
LogoFrame.Size = UDim2.new(0, 42, 0, 42)
LogoFrame.Position = UDim2.new(1, -52, 0, 12)
LogoFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 40)
LogoFrame.BorderSizePixel = 0
LogoFrame.Parent = LogoGui

local LogoText = Instance.new("TextLabel")
LogoText.Size = UDim2.new(1, 0, 1, 0)
LogoText.BackgroundTransparency = 1
LogoText.Text = "S"
LogoText.TextColor3 = Color3.fromRGB(100, 220, 255)
LogoText.Font = Enum.Font.GothamBlack
LogoText.TextSize = 26
LogoText.Parent = LogoFrame

-- Mini Info
local MiniInfo = Instance.new("TextLabel")
MiniInfo.Size = UDim2.new(0, 220, 0, 28)
MiniInfo.Position = UDim2.new(1, -270, 0, 16)
MiniInfo.BackgroundTransparency = 1
MiniInfo.TextColor3 = Color3.fromRGB(200, 200, 255)
MiniInfo.Font = Enum.Font.Gotham
MiniInfo.TextSize = 13
MiniInfo.Parent = LogoGui

-- Main UI
local MainGui = Instance.new("ScreenGui")
MainGui.Name = "AshuraHub_MainUI"
MainGui.ResetOnSpawn = false
MainGui.Parent = CoreGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 340, 0, 360)
MainFrame.Position = UDim2.new(0, 20, 0, 20)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 32)
MainFrame.Visible = false
MainFrame.Parent = MainGui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 35)
Title.BackgroundTransparency = 1
Title.Text = "AshuraHub • Sea 3 Support"
Title.TextColor3 = Color3.fromRGB(100, 220, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16
Title.Parent = MainFrame

local InfoLabel = Instance.new("TextLabel")
InfoLabel.Size = UDim2.new(1, -10, 0, 110)
InfoLabel.Position = UDim2.new(0, 5, 0, 40)
InfoLabel.BackgroundTransparency = 1
InfoLabel.Text = "Đang tải..."
InfoLabel.TextColor3 = Color3.fromRGB(230, 230, 255)
InfoLabel.Font = Enum.Font.Gotham
InfoLabel.TextSize = 14
InfoLabel.TextYAlignment = Enum.TextYAlignment.Top
InfoLabel.Parent = MainFrame

-- Toggle UI
LogoFrame.MouseButton1Click:Connect(function()
    UIShowing = not UIShowing
    MainFrame.Visible = UIShowing
    LogoFrame.BackgroundColor3 = UIShowing and Color3.fromRGB(45, 45, 65) or Color3.fromRGB(25, 25, 40)
end)

-- Close button
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 22, 0, 22)
CloseBtn.Position = UDim2.new(1, -27, 0, 6)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
CloseBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 18
CloseBtn.Parent = MainFrame
CloseBtn.MouseButton1Click:Connect(function()
    UIShowing = false
    MainFrame.Visible = false
    LogoFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 40)
end)

-- Toggles (giống bản trước)
local function CreateToggle(name, y, default, callback)
    local state = default
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 25)
    btn.Position = UDim2.new(0, 5, 0, y)
    btn.Text = name .. ": " .. (state and "BẬT" or "TẮT")
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 13
    btn.Parent = MainFrame
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.Text = name .. ": " .. (state and "BẬT" or "TẮT")
        callback(state)
    end)
    return btn
end

CreateToggle("✅ Auto Farm", 150, Hub.AutoFarm, function(v) Hub.AutoFarm = v end)
CreateToggle("🌀 Auto Skill", 178, Hub.AutoSkill, function(v) Hub.AutoSkill = v end)
CreateToggle("🍽️ Auto Eat Fruit", 206, Hub.AutoEatFruit, function(v) Hub.AutoEatFruit = v end)
CreateToggle("🛡️ Anti-AFK", 234, Hub.AntiAFK, function(v) Hub.AntiAFK = v end)
CreateToggle("⚡ Fix Lag", 262, Hub.FixLag, function(v)
    Hub.FixLag = v
    if v then
        pcall(function()
            game.Lighting.FogEnd = 1e5
            game.Lighting.GlobalShadows = false
            setfpscap(144)
        end)
    end
end)

-- Mode selector
local Modes = {"All", "Sword", "Gun", "Fruit", "Melee"}
local modeIndex = 1
local ModeBtn = Instance.new("TextButton")
ModeBtn.Size = UDim2.new(1, -10, 0, 25)
ModeBtn.Position = UDim2.new(0, 5, 0, 290)
ModeBtn.Text = "🎯 Chế độ: All"
ModeBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
ModeBtn.TextColor3 = Color3.fromRGB(200, 255, 200)
ModeBtn.Font = Enum.Font.Gotham
ModeBtn.TextSize = 13
ModeBtn.Parent = MainFrame
ModeBtn.MouseButton1Click:Connect(function()
    modeIndex = modeIndex % #Modes + 1
    Hub.FarmMode = Modes[modeIndex]
    ModeBtn.Text = "🎯 Chế độ: " .. Hub.FarmMode
end)

-- === UTILS ===
local function formatNumber(n)
    if n >= 1e9 then return string.format("%.1fB", n/1e9)
    elseif n >= 1e6 then return string.format("%.1fM", n/1e6)
    elseif n >= 1e3 then return string.format("%.1fK", n/1e3)
    else return tostring(n) end
end

local function getPlayerLevel()
    return LocalPlayer:FindFirstChild("Data") and LocalPlayer.Data:FindFirstChild("Level") and LocalPlayer.Data.Level.Value or 0
end

local function getEquippedTool()
    local char = LocalPlayer.Character
    if not char then return nil, "Melee" end
    for _, v in pairs(char:GetChildren()) do
        if v:IsA("Tool") and v:FindFirstChild("Item") then
            local name = v.Item.Value
            if name:find("Fruit") then return v, "Fruit"
            elseif name:find("Gun") then return v, "Gun"
            elseif name:find("Sword") then return v, "Sword"
            else return v, "Melee" end
        end
    end
    return nil, "Melee"
end

-- === BOSS/MOD DETECTION (SEA 3) ===
local function getPriorityTarget()
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return nil end
    local root = char.HumanoidRootPart
    local playerPos = root.Position

    local bestTarget = nil
    local bestPriority = 0 -- 3 = Boss, 2 = Elite, 1 = Normal

    for _, mob in pairs(Workspace.Enemies:GetChildren()) do
        if mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 and mob:FindFirstChild("HumanoidRootPart") then
            local dist = (playerPos - mob.HumanoidRootPart.Position).Magnitude
            if dist <= Hub.MaxRange then
                local name = mob.Name:lower()
                local priority = 1

                -- Phát hiện Boss (Raid Boss, King, Queen, v.v.)
                if name:find("boss") or name:find("king") or name:find("queen") or name:find("raid") or name:find("dough") or name:find("cyber") or name:find("soul") then
                    priority = 3
                -- Elite Pirates
                elseif name:find("elite") or name:find("captain") or name:find("admiral") then
                    priority = 2
                end

                if priority > bestPriority or (priority == bestPriority and (not bestTarget or dist < (playerPos - bestTarget.HumanoidRootPart.Position).Magnitude)) then
                    bestPriority = priority
                    bestTarget = mob
                end
            end
        end
    end
    return bestTarget, bestPriority
end

-- === AUTO FARM (SEA 3 OPTIMIZED) ===
spawn(function()
    while wait(Hub.Delay) do
        if not (Hub.AutoFarm or Hub.AutoSkill) then continue end
        local char = LocalPlayer.Character
        if not char or char.Humanoid.Health <= 0 then continue end

        Hub.InSea3 = isPlayerInSea3()
        local target, priority = getPriorityTarget()
        if not target then continue end

        local _, weaponType = getEquippedTool()
        if Hub.FarmMode ~= "All" and Hub.FarmMode ~= weaponType then continue end

        local root = char:FindFirstChild("HumanoidRootPart")
        if root then
            -- Đứng cách boss 10-15 studs để tránh bị đẩy
            local offset = (root.Position - target.HumanoidRootPart.Position).Unit * (priority >= 3 and 15 or 8)
            local safePos = target.HumanoidRootPart.Position + Vector3.new(offset.X, 0, offset.Z)
            root.CFrame = CFrame.lookAt(safePos, target.HumanoidRootPart.Position + Vector3.new(0, 3, 0))
        end

        if Hub.AutoSkill then
            pcall(function()
                Remote_Skill:FireServer("Basic", target.HumanoidRootPart.Position)
            end)
        end
    end
end)

-- === INFO LOOP (WITH SEA 3 DETECTION) ===
spawn(function()
    while wait(1) do
        local level = getPlayerLevel()
        local _, weapon = getEquippedTool()
        Hub.InSea3 = isPlayerInSea3()
        local seaText = Hub.InSea3 and "🌊 Sea 3" or "🏝️ Sea 1/2"
        MiniInfo.Text = string.format("AshuraHub • %s • Lv%d • %s", seaText, level, weapon)

        if UIShowing then
            local bounty = LocalPlayer:FindFirstChild("Data") and LocalPlayer.Data:FindFirstChild("Bounty") and LocalPlayer.Data.Bounty.Value or 0
            local target, priority = getPriorityTarget()
            local targetInfo = "❌ Không có mục tiêu"
            if target then
                local hp = math.floor(target.Humanoid.Health)
                local maxHp = target.Humanoid.MaxHealth
                local name = target.Name
                local typeText = priority == 3 and "👑 BOSS" or (priority == 2 and "⭐ ELITE" or "👤 Thường")
                targetInfo = string.format("%s\n%s\nHP: %s / %s", name, typeText, formatNumber(hp), formatNumber(maxHp))
            end

            InfoLabel.Text = string.format(
                "👤 %s\n📊 Level: %d\n💰 Bounty: %s\n⚔️ Vũ khí: %s\n📍 %s\n🎯 Mục tiêu:\n%s",
                LocalPlayer.Name, level, "$" .. formatNumber(bounty), weapon, seaText, targetInfo
            )
        end
    end
end)

-- === AUTO EAT & ANTI-AFK (GIỐNG BẢN TRƯỚC) ===
spawn(function()
    while wait(3) do
        if not Hub.AutoEatFruit then continue end
        local char = LocalPlayer.Character
        if not char then continue end
        for _, child in pairs(char:GetChildren()) do
            if child:IsA("Tool") and child:FindFirstChild("Item") and child.Item.Value:find("Fruit") then
                if not child:FindFirstChild("IsActivated") or not child.IsActivated.Value then
                    pcall(function()
                        Remote_UseItem:FireServer(child.Item.Value)
                    end)
                    wait(1)
                end
            end
        end
    end
end)

spawn(function()
    while wait(60) do
        if not Hub.AntiAFK then continue end
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            local root = char.HumanoidRootPart
            root.Velocity = Vector3.new(0, 0, 0)
            root.CFrame = root.CFrame * CFrame.new(0.1, 0, 0)
            wait(0.1)
            root.CFrame = root.CFrame * CFrame.new(-0.1, 0, 0)
        end
    end
end)

-- === FINAL ===
if Hub.FixLag then
    pcall(function()
        game.Lighting.FogEnd = 1e5
        game.Lighting.GlobalShadows = false
        setfpscap(144)
    end)
end

warn("✅ AshuraHub V27 – ĐÃ HỖ TRỢ SEA 3!")
warn("🌊 Tự động phát hiện boss/mod và ưu tiên farm ở Third Sea.")