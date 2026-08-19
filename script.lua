--[[
  HackerAI - Lifting Monster (Muscle Legends 2) Pentest Suite
  Target: https://www.roblox.com/games/80180392022466/Lifting-Monster
  Framework: Rayfield Interface Suite
  Authorized Security Assessment Only
]]

-- Secure Mode to reduce detection
getgenv().SecureMode = true

-- Load Rayfield UI
local Rayfield = loadstring(game:HttpGet('https://raw.githubusercontent.com/shlexware/Rayfield/main/source'))()

-- Create main window
local Window = Rayfield:CreateWindow({
    Name = "🏋️ Lifting Monster Pentest",
    LoadingTitle = "HackerAI Security Suite",
    LoadingSubtitle = "by HackerAI",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "HackerAI_Pentest",
        FileName = "LiftingMonster_Config"
    },
    Discord = {
        Enabled = false
    },
    KeySystem = false
})

--===================--
--  UTILITY HELPERS  --
--===================--

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local TweenService = game:GetService("TweenService")

-- Anti-AFK loop
local antiAfkConnection = nil
local function toggleAntiAFK(state)
    if antiAfkConnection then
        antiAfkConnection:Disconnect()
        antiAfkConnection = nil
    end
    if state then
        antiAfkConnection = LocalPlayer.Idled:Connect(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end

-- WalkSpeed / JumpPower modifier
local function setWalkspeed(val)
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = val
    end
end

local function setJumpPower(val)
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.JumpPower = val
    end
end

-- Find remote events / functions by name pattern
local function findRemote(regexPattern)
    local results = {}
    local function scan(container)
        for _, obj in pairs(container:GetChildren()) do
            if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") or obj:IsA("UnNotservice") then
                if obj.Name:match(regexPattern) then
                    table.insert(results, obj)
                end
            end
            if #obj:GetChildren() > 0 then
                pcall(scan, obj)
            end
        end
    end
    pcall(scan, game)
    return results
end

--===================--
--  CHARACTER / VALUES SCANNING  --
--===================--

local function findPlayerValues()
    local vals = {}
    local function scanForValues(container, depth)
        if depth > 6 then return end
        for _, child in pairs(container:GetChildren()) do
            if child:IsA("NumberValue") or child:IsA("IntValue") or child:IsA("StringValue") or child:IsA("BoolValue") then
                vals[child.Name] = child
            end
            if #child:GetChildren() > 0 then
                scanForValues(child, depth + 1)
            end
        end
    end
    -- Check common locations
    local locations = {
        LocalPlayer,
        LocalPlayer.PlayerScripts,
        LocalPlayer.PlayerGui,
        LocalPlayer.Backpack,
        LocalPlayer.Character
    }
    for _, loc in pairs(locations) do
        if loc then
            pcall(scanForValues, loc, 0)
        end
    end
    -- Check workspace game mechanics
    pcall(scanForValues, workspace, 0)
    return vals
end

--===================--
--  AUTO FARM / TRAIN CORES  --
--===================--

local autoTraining = false
local trainConnection = nil

local function startAutoTrain()
    autoTraining = true
    
    -- Method 1: Click detection on training objects
    local function clickTrain()
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("Part") or obj:IsA("MeshPart") or obj:IsA("Model") then
                local name = obj.Name:lower()
                if name:match("weight") or name:match("dumbbell") or name:match("barbell")
                    or name:match("lift") or name:match("train") or name:match("machine")
                    or name:match("bench") or name:match("press") or name:match("cable")
                    or name:match("curl") or name:match("rack") then
                    local clickDetector = obj:FindFirstChildWhichIsA("ClickDetector")
                    if clickDetector then
                        fireclickdetector(clickDetector)
                        return
                    end
                end
            end
        end
    end

    -- Method 2: GUI button auto-press
    local function clickGUI()
        for _, screenGui in pairs(LocalPlayer:FindFirstChild("PlayerGui"):GetChildren()) do
            if screenGui:IsA("ScreenGui") then
                for _, button in pairs(screenGui:GetDescendants()) do
                    if button:IsA("ImageButton") or button:IsA("TextButton") then
                        local txt = button.Name:lower() .. (button.Text or ""):lower()
                        if txt:match("train") or txt:match("lift") or txt:match("workout")
                            or txt:match("start") or txt:match("go") or txt:match("exercise")
                            or txt:match("rep") or txt:match("muscle") then
                            firefunction(button)
                            return
                        end
                    end
                end
            end
        end
    end

    -- Method 3: Remote event firing
    local remotes = findRemote("Train|Lift|Workout|Exercise|Muscle|Rep|Click|Gain|Strength")
    
    trainConnection = RunService.Heartbeat:Connect(function()
        if not autoTraining then return end
        -- Try all methods
        pcall(clickTrain)
        pcall(clickGUI)
        for _, remote in pairs(remotes) do
            pcall(function()
                if remote:IsA("RemoteEvent") then
                    remote:FireServer()
                elseif remote:IsA("RemoteFunction") then
                    remote:InvokeServer()
                end
            end)
        end
    end)
end

local function stopAutoTrain()
    autoTraining = false
    if trainConnection then
        trainConnection:Disconnect()
        trainConnection = nil
    end
end

--===================--
--  AUTO REBIRTH  --
--===================--

local autoRebirthLoop = nil

local function startAutoRebirth()
    local rebirthRemotes = findRemote("Rebirth|Prestige|Reset|Ascend|Evolve|Transform")
    local rebirthButtons = {}
    
    -- Scan for GUI buttons
    local function scanRebirthGUI()
        rebirthButtons = {}
        for _, screenGui in pairs(LocalPlayer:FindFirstChild("PlayerGui"):GetChildren()) do
            if screenGui:IsA("ScreenGui") then
                for _, btn in pairs(screenGui:GetDescendants()) do
                    if (btn:IsA("ImageButton") or btn:IsA("TextButton")) then
                        local txt = btn.Name:lower() .. (btn.Text or ""):lower()
                        if txt:match("rebirth") or txt:match("prestige") or txt:match("reset") 
                            or txt:match("ascend") or txt:match("evolve") or txt:match("transform")
                            or txt:match("reborn") then
                            table.insert(rebirthButtons, btn)
                        end
                    end
                end
            end
        end
    end

    autoRebirthLoop = game:GetService("RunService").Heartbeat:Connect(function()
        pcall(scanRebirthGUI)
        -- Try firing remotes
        for _, remote in pairs(rebirthRemotes) do
            pcall(function()
                if remote:IsA("RemoteEvent") then
                    remote:FireServer()
                elseif remote:IsA("RemoteFunction") then
                    remote:InvokeServer()
                end
            end)
        end
        -- Try clicking buttons
        for _, btn in pairs(rebirthButtons) do
            pcall(firefunction, btn)
        end
    end)
end

local function stopAutoRebirth()
    if autoRebirthLoop then
        autoRebirthLoop:Disconnect()
        autoRebirthLoop = nil
    end
end

--===================--
--  AUTO COLLECT / SELL  --
--===================--

local autoCollectLoop = nil

local function startAutoCollect()
    local collectRemotes = findRemote("Collect|Claim|Gather|Sell|Cash|Coin|Reward|Chest")
    
    autoCollectLoop = RunService.Heartbeat:Connect(function()
        -- Collect workspace pickups
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("Part") or obj:IsA("Model") then
                local name = obj.Name:lower()
                if name:match("coin") or name:match("gem") or name:match("orb") 
                    or name:match("cash") or name:match("chest") or name:match("loot")
                    or name:match("drop") or name:match("reward") then
                    local clickDetector = obj:FindFirstChildWhichIsA("ClickDetector")
                    if clickDetector then
                        pcall(fireclickdetector, clickDetector)
                    end
                    -- Touch collection
                    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                        local dist = (LocalPlayer.Character.HumanoidRootPart.Position - obj.Position).Magnitude
                        if dist < 30 then
                            local touchPart = obj:IsA("Model") and obj.PrimaryPart or obj
                            if touchPart then
                                firetouchinterest(LocalPlayer.Character.HumanoidRootPart, touchPart, 0)
                                firetouchinterest(LocalPlayer.Character.HumanoidRootPart, touchPart, 1)
                            end
                        end
                    end
                end
            end
        end
        -- Fire remotes
        for _, remote in pairs(collectRemotes) do
            pcall(function()
                if remote:IsA("RemoteEvent") then
                    remote:FireServer()
                elseif remote:IsA("RemoteFunction") then
                    remote:InvokeServer()
                end
            end)
        end
    end)
end

local function stopAutoCollect()
    if autoCollectLoop then
        autoCollectLoop:Disconnect()
        autoCollectLoop = nil
    end
end

--===================--
--  TELEPORT UTILITY  --
--===================--

local function teleportTo(position)
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(position)
    end
end

local function scanTeleportLocations()
    local locations = {}
    
    -- Scan workspace for interesting positions
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Part") or obj:IsA("BasePart") then
            local name = obj.Name:lower()
            if name:match("gym") or name:match("arena") or name:match("spawn")
                or name:match("shop") or name:match("portal") or name:match("zone")
                or name:match("area") or name:match("room") or name:match("stage")
                or name:match("world") or name:match("island") or name:match("boss")
                or name:match("dungeon") or name:match("ring") or name:match("platform") then
                if obj:IsA("BasePart") and obj.Size.Magnitude < 100 then
                    table.insert(locations, {
                        Name = obj.Name,
                        Position = obj.Position,
                        Part = obj
                    })
                end
            end
        end
    end
    return locations
end

--===================--
--  VALUE MONITOR  --
--===================--

local function getPlayerStats()
    local vals = findPlayerValues()
    local stats = {}
    
    -- Common stat names in simulator games
    statNames = {
        "Strength", "Power", "Level", "Rebirth", "Money", "Coins", "Cash",
        "Gems", "Prestige", "Weight", "Muscle", "Exp", "XP", "Training",
        "Multiplier", "Damage", "Defense", "Speed", "Stamina", "Energy"
    }
    
    for _, name in pairs(statNames) do
        for key, valObj in pairs(vals) do
            if key:lower():match(name:lower()) then
                stats[key] = valObj
                break
            end
        end
    end
    return stats
end

--===================--
--  UI CONSTRUCTION  --
--===================--

-- Main Tabs
local MainTab = Window:CreateTab("⚡ Auto Farm", 4483362458)
local TeleportTab = Window:CreateTab("📍 Teleports", 4483362458)
local PlayerTab = Window:CreateTab("👤 Player", 4483362458)
local MiscTab = Window:CreateTab("🔧 Misc", 4483362458)
local InfoTab = Window:CreateTab("📊 Info", 4483362458)

--===========--
--  MAIN TAB  --
--===========--

local Section1 = MainTab:CreateSection("Auto Training")

MainTab:CreateToggle({
    Name = "Auto Train / Lift",
    CurrentValue = false,
    Flag = "AutoTrain",
    Callback = function(state)
        if state then
            startAutoTrain()
            Rayfield:Notify({
                Title = "Auto Train",
                Content = "Auto training loop started",
                Duration = 3
            })
        else
            stopAutoTrain()
        end
    end
})

MainTab:CreateToggle({
    Name = "Auto Rebirth / Prestige",
    CurrentValue = false,
    Flag = "AutoRebirth",
    Callback = function(state)
        if state then
            startAutoRebirth()
            Rayfield:Notify({
                Title = "Auto Rebirth",
                Content = "Auto rebirth loop started",
                Duration = 3
            })
        else
            stopAutoRebirth()
        end
    end
})

MainTab:CreateToggle({
    Name = "Auto Collect / Sell",
    CurrentValue = false,
    Flag = "AutoCollect",
    Callback = function(state)
        if state then
            startAutoCollect()
            Rayfield:Notify({
                Title = "Auto Collect",
                Content = "Auto collection loop started",
                Duration = 3
            })
        else
            stopAutoCollect()
        end
    end
})

--===============--
--  TELEPORT TAB  --
--===============--

local Section2 = TeleportTab:CreateSection("Teleport Locations")

-- Spawn teleport
TeleportTab:CreateButton({
    Name = "Teleport to Spawn",
    Callback = function()
        local spawns = workspace:FindFirstChild("SpawnLocation") or workspace:FindFirstChild("Spawn")
        if spawns then
            local pos = spawns.Position
            teleportTo(pos)
        else
            teleportTo(Vector3.new(0, 10, 0))
        end
        Rayfield:Notify({
            Title = "Teleport",
            Content = "Teleported to spawn",
            Duration = 2
        })
    end
})

-- Scan and list teleport locations
TeleportTab:CreateButton({
    Name = "Scan Areas & Gyms",
    Callback = function()
        local locs = scanTeleportLocations()
        -- Teleport to first 10 found
        local count = 0
        for _, loc in pairs(locs) do
            if count >= 10 then break end
            teleportTo(loc.Position)
            task.wait(0.3)
            count = count + 1
        end
        Rayfield:Notify({
            Title = "Scan Complete",
            Content = "Found " .. #locs .. " locations, visited first " .. count,
            Duration = 3
        })
    end
})

--==============--
--  PLAYER TAB  --
--==============--

local Section3 = PlayerTab:CreateSection("Movement Modifiers")

PlayerTab:CreateSlider({
    Name = "WalkSpeed",
    Range = {16, 250},
    Increment = 1,
    Suffix = "studs/s",
    CurrentValue = 16,
    Flag = "Walkspeed",
    Callback = function(value)
        pcall(function()
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
                LocalPlayer.Character.Humanoid.WalkSpeed = value
            end
        end)
    end
})

PlayerTab:CreateSlider({
    Name = "JumpPower",
    Range = {50, 500},
    Increment = 5,
    Suffix = "power",
    CurrentValue = 50,
    Flag = "JumpPower",
    Callback = function(value)
        pcall(function()
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
                LocalPlayer.Character.Humanoid.JumpPower = value
            end
        end)
    end
})

local Section4 = PlayerTab:CreateSection("Character Modifiers")

PlayerTab:CreateSlider({
    Name = "Gravity Multiplier",
    Range = {1, 200},
    Increment = 1,
    Suffix = "x",
    CurrentValue = 1,
    Flag = "Gravity",
    Callback = function(value)
        -- Note: workspace.Gravity is server-authoritative, client-side only
        pcall(function()
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
                LocalPlayer.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
            end
        end)
    end
})

PlayerTab:CreateButton({
    Name = "Reset Character",
    Callback = function()
        LocalPlayer.Character:BreakJoints()
        Rayfield:Notify({
            Title = "Character Reset",
            Content = "Character respawned",
            Duration = 2
        })
    end
})

--============--
--  MISC TAB  --
--============--

local Section5 = MiscTab:CreateSection("Anti-Kick / Anti-AFK")

MiscTab:CreateToggle({
    Name = "Anti-AFK",
    CurrentValue = false,
    Flag = "AntiAFK",
    Callback = function(state)
        toggleAntiAFK(state)
        Rayfield:Notify({
            Title = "Anti-AFK",
            Content = state and "Enabled" or "Disabled",
            Duration = 2
        })
    end
})

local Section6 = MiscTab:CreateSection("Remote Event Explorer")

MiscTab:CreateButton({
    Name = "List Train/Lift Remotes",
    Callback = function()
        local remotes = findRemote("Train|Lift|Workout|Muscle|Strength|Rebirth|Gain|Stat|Level|Coin|Cash|Collect")
        local msg = "Found " .. #remotes .. " remotes:\n"
        for i, r in pairs(remotes) do
            msg = msg .. tostring(i) .. ". " .. r.Name .. " (" .. r.ClassName .. ")\n"
            if i >= 15 then
                msg = msg .. "...and " .. (#remotes - 15) .. " more"
                break
            end
        end
        Rayfield:Notify({
            Title = "Remote Explorer",
            Content = msg,
            Duration = 8
        })
    end
})

MiscTab:CreateButton({
    Name = "Fire All Train Remotes (Burst)",
    Callback = function()
        local remotes = findRemote("Train|Lift|Workout|Muscle|Strength|Click|Rep")
        local count = 0
        for _, remote in pairs(remotes) do
            pcall(function()
                if remote:IsA("RemoteEvent") then
                    remote:FireServer()
                elseif remote:IsA("RemoteFunction") then
                    remote:InvokeServer()
                end
                count = count + 1
            end)
        end
        Rayfield:Notify({
            Title = "Burst Fired",
            Content = "Fired " .. count .. " remote(s)",
            Duration = 3
        })
    end
})

--===========--
--  INFO TAB  --
--===========--

local Section7 = InfoTab:CreateSection("Player Stats")

InfoTab:CreateButton({
    Name = "Refresh Stats",
    Callback = function()
        local stats = getPlayerStats()
        local msg = "Detected Stats:\n"
        local count = 0
        for name, obj in pairs(stats) do
            msg = msg .. string.format("%s: %s\n", name, tostring(obj.Value))
            count = count + 1
        end
        if count == 0 then
            msg = "No standard stat values found.\nLook for GUI elements instead."
        end
        Rayfield:Notify({
            Title = "Player Stats",
            Content = msg,
            Duration = 8
        })
    end
})

local Section8 = InfoTab:CreateSection("Session Info")

InfoTab:CreateParagraph({
    Title = "About This Script",
    Content = "HackerAI Lifting Monster Pentest Suite\n" ..
              "Game: Muscle Legends 2 (ID: 80180392022466)\n" ..
              "Framework: Rayfield Interface Suite\n" ..
              "Purpose: Authorized security assessment\n\n" ..
              "Features:\n" ..
              "- Auto Train / Auto Lift\n" ..
              "- Auto Rebirth / Prestige\n" ..
              "- Auto Collect / Sell\n" ..
              "- Teleport to areas\n" ..
              "- WalkSpeed / JumpPower modifiers\n" ..
              "- Anti-AFK protection\n" ..
              "- Remote event exploration\n" ..
              "- Player stat monitoring"
})

-- Load saved config
Rayfield:LoadConfiguration()

-- Welcome notification
Rayfield:Notify({
    Title = "HackerAI Suite Loaded",
    Content = "Lifting Monster pentest tools ready",
    Duration = 4
})
