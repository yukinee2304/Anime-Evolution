local OrionLib = loadstring(game:HttpGet(('https://raw.githubusercontent.com/jensonhirst/Orion/main/source')))()

-- Create Window
local Window = OrionLib:MakeWindow({
    Name = "Anime Evolution", 
    HidePremium = false, 
    SaveConfig = true, 
    ConfigFolder = "AnimeEvolutionConfig",
    IntroEnabled = true,
    IntroText = "Anime Evolution GUI",
    IntroIcon = "rbxassetid://7734053491",
    Icon = "rbxassetid://7734053491"
})

-- Auto Farm Tab
local AutoFarmTab = Window:MakeTab({
    Name = "Auto Farm",
    Icon = "rbxassetid://7733765399",
    PremiumOnly = false
})

-- Map Selection Dropdown
local mapOptions = {
    "Anthill",
    "City",
    "Demonic World",
    "Fiery World",
    "Frozen Forest",
    "Goblins Caves",
    "Lost Temple",
    "Mines",
    "Orc Sanctuary",
    "Sacred Forest",
    "Sands",
    "Shadow Castle",
    "Subway"
}

local selectedMap = "City" -- Default selection

-- Combat Section
AutoFarmTab:AddSection({
    Name = "Combat"
})

local AutoTargetToggle = AutoFarmTab:AddToggle({
    Name = "Auto Target Enemy",
    Default = false,
    Callback = function(Value)
        _G.AutoTarget = Value
        if Value then
            -- Store the connection so we can disconnect it later
            if _G.TargetConnection then
                _G.TargetConnection:Disconnect()
            end

            local Players = game:GetService("Players")
            local RunService = game:GetService("RunService")
            local player = Players.LocalPlayer
            
            -- Function to initialize targeting
            local function initializeTargeting()
                local character = player.Character or player.CharacterAdded:Wait()
                local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
                local currentTarget = nil

                local function getEnemyPriority(enemy)
                    local humanoid = enemy:FindFirstChildOfClass("Humanoid")
                    if not humanoid or humanoid.Health <= 0 then return math.huge end
                    
                    local healthScore = humanoid.Health
                    local maxHealthScore = humanoid.MaxHealth * 0.1
                    local distance = (humanoidRootPart.Position - enemy.HumanoidRootPart.Position).Magnitude * 0.01
                    
                    return healthScore + maxHealthScore + distance
                end

                local function updateEnemyList()
                    local validEnemies = {}
                    -- Check all possible enemy locations
                    local enemyContainers = {
                        workspace.Server.Enemies.World,
                        workspace.Client.Enemies.World -- Fallback if needed
                    }
                    
                    for _, container in pairs(enemyContainers) do
                        if container then
                            for _, enemy in ipairs(container:GetChildren()) do
                                if enemy:FindFirstChildOfClass("Humanoid") and enemy:FindFirstChild("HumanoidRootPart") then
                                    table.insert(validEnemies, enemy)
                                end
                            end
                        end
                    end
                    
                    table.sort(validEnemies, function(a, b)
                        return getEnemyPriority(a) < getEnemyPriority(b)
                    end)
                    
                    return validEnemies
                end

                _G.TargetConnection = RunService.Heartbeat:Connect(function()
                    if not _G.AutoTarget then return end
                    
                    -- Re-get character references in case of respawn
                    if not character or not character.Parent or not humanoidRootPart or not humanoidRootPart.Parent then
                        character = player.Character or player.CharacterAdded:Wait()
                        humanoidRootPart = character:WaitForChild("HumanoidRootPart")
                    end

                    local validEnemies = updateEnemyList()
                    if #validEnemies == 0 then
                        currentTarget = nil
                        return
                    end

                    local bestEnemy = validEnemies[1]
                    if bestEnemy ~= currentTarget then
                        currentTarget = bestEnemy
                    end

                    -- Safe teleport with validation
                    if bestEnemy and bestEnemy.Parent and bestEnemy.HumanoidRootPart and bestEnemy.HumanoidRootPart.Parent then
                        pcall(function()
                            humanoidRootPart.CFrame = bestEnemy.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
                        end)
                    end
                end)
            end

            -- Initialize and handle respawns
            player.CharacterAdded:Connect(function()
                if _G.AutoTarget then
                    initializeTargeting()
                end
            end)
            
            initializeTargeting()
        else
            if _G.TargetConnection then
                _G.TargetConnection:Disconnect()
                _G.TargetConnection = nil
            end
        end
    end    
})

-- Collection Section
AutoFarmTab:AddSection({
    Name = "Collection"
})

local SoulToggle = AutoFarmTab:AddToggle({
    Name = "Auto Collect Souls",
    Default = false,
    Callback = function(Value)
        _G.AutoCollectSouls = Value
        if Value then
            coroutine.wrap(function()
                local player = game:GetService("Players").LocalPlayer
                local character = player.Character or player.CharacterAdded:Wait()
                local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
                
                while _G.AutoCollectSouls do
                    local allDebris = workspace.Debris:GetChildren()
                    
                    for _, debris in ipairs(allDebris) do
                        if debris:IsA("BasePart") then
                            debris.CFrame = humanoidRootPart.CFrame
                            
                            local effect = Instance.new("ParticleEmitter")
                            effect.Texture = "rbxassetid://243098098"
                            effect.LightEmission = 1
                            effect.Size = NumberSequence.new(0.5)
                            effect.Parent = debris
                            game:GetService("Debris"):AddItem(effect, 0.5)
                            
                            task.delay(0.05, function()
                                debris:Destroy()
                            end)
                        end
                    end
                    task.wait(0.1)
                end
            end)()
        end
    end    
})

-- Automation Section
AutoFarmTab:AddSection({
    Name = "Automation"
})

local MapDropdown = AutoFarmTab:AddDropdown({
    Name = "Select Map for Auto Roll",
    Default = selectedMap,
    Options = mapOptions,
    Callback = function(Value)
        selectedMap = Value
    end    
})

local StarsToggle = AutoFarmTab:AddToggle({
    Name = "Auto Roll",
    Default = false,
    Callback = function(Value)
        _G.AutoStars = Value
        if Value then
            coroutine.wrap(function()
                while _G.AutoStars do
                    game:GetService("ReplicatedStorage").Bridge:FireServer("Stars","Roll",{
                        ["Map"] = selectedMap,
                        ["Type"] = "Multi"
                    })
                    task.wait(2)
                end
            end)()
        end
    end    
})

local RankUpToggle = AutoFarmTab:AddToggle({
    Name = "Auto Rank Up",
    Default = false,
    Callback = function(Value)
        _G.AutoRankUp = Value
        if Value then
            coroutine.wrap(function()
                while _G.AutoRankUp do
                    game:GetService("ReplicatedStorage").Bridge:FireServer("RankUp", "Evolve")
                    task.wait(3)
                end
            end)()
        end
    end    
})

local PetsToggle = AutoFarmTab:AddToggle({
    Name = "Auto Best Pets",
    Default = false,
    Callback = function(Value)
        _G.AutoPets = Value
        if Value then
            coroutine.wrap(function()
                while _G.AutoPets do
                    game:GetService("ReplicatedStorage").Bridge:FireServer("Pets","Best")
                    task.wait(0.1)
                end
            end)()
        end
    end    
})

local AurasToggle = AutoFarmTab:AddToggle({
    Name = "Auto Evolve Auras",
    Default = false,
    Callback = function(Value)
        _G.AutoAuras = Value
        if Value then
            coroutine.wrap(function()
                while _G.AutoAuras do
                    game:GetService("ReplicatedStorage").Bridge:FireServer("Auras","Evolve")
                    task.wait(10)
                end
            end)()
        end
    end    
})

-- Achievements Section
AutoFarmTab:AddSection({
    Name = "Achievements"
})

local AchievementsToggle = AutoFarmTab:AddToggle({
    Name = "Auto Claim Achievements",
    Default = false,
    Callback = function(Value)
        _G.AutoAchievements = Value
        if Value then
            coroutine.wrap(function()
                -- List of all achievement categories
                local categories = {"Shadow", "Evolve", "Time", "Kill", "Slayer", "Raid"}
                
                while _G.AutoAchievements do
                    for _, category in pairs(categories) do
                        -- Claim achievements I through VIII for each category
                        for i = 1, 8 do
                            local romanNumeral = ({
                                [1] = "I",
                                [2] = "II",
                                [3] = "III",
                                [4] = "IV",
                                [5] = "V",
                                [6] = "VI",
                                [7] = "VII",
                                [8] = "VIII"
                            })[i]
                            
                            game:GetService("ReplicatedStorage").Bridge:FireServer("Achievements", "Claim", category .. " " .. romanNumeral)
                            task.wait(0.1) -- Small delay to prevent potential rate limiting
                        end
                    end
                    task.wait(60) -- Wait a minute before trying again
                end
            end)()
        end
    end    
})

-- Info Section
AutoFarmTab:AddSection({
    Name = "Information"
})

AutoFarmTab:AddParagraph("Instructions","Toggle each feature on/off as needed")

-- Initialize the UI
OrionLib:Init()
