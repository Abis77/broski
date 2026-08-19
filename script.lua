-- Lifting Monsters - Rayfield Developer UI
-- For your own Roblox game

local Players = game:GetService("Players")
local player = Players.LocalPlayer

-- Load Rayfield
local Rayfield = loadstring(game:HttpGet(
    "https://sirius.menu/rayfield"
))()

local Window = Rayfield:CreateWindow({
    Name = "Lifting Monsters",
    LoadingTitle = "Lifting Monsters",
    LoadingSubtitle = "Developer Panel",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "LiftingMonsters",
        FileName = "DevConfig"
    },
    Discord = {
        Enabled = false
    },
    KeySystem = false
})

--------------------------------------------------
-- MAIN TAB
--------------------------------------------------

local MainTab = Window:CreateTab("🏋️ Training", 4483362458)

MainTab:CreateSection("Training")

local AutoLift = false

MainTab:CreateToggle({
    Name = "Auto Lift",
    CurrentValue = false,
    Flag = "AutoLift",
    Callback = function(Value)
        AutoLift = Value

        task.spawn(function()
            while AutoLift do

                -- Replace this with your own lifting system
                local character = player.Character

                if character then
                    print("Lifting...")
                end

                task.wait(0.5)
            end
        end)
    end,
})

MainTab:CreateButton({
    Name = "💪 Add 100 Strength",
    Callback = function()

        -- Replace with your own stat system
        local leaderstats = player:FindFirstChild("leaderstats")

        if leaderstats then
            local strength = leaderstats:FindFirstChild("Strength")

            if strength then
                strength.Value += 100
            end
        end
    end,
})

MainTab:CreateButton({
    Name = "💪 Add 1,000 Strength",
    Callback = function()

        local leaderstats = player:FindFirstChild("leaderstats")

        if leaderstats then
            local strength = leaderstats:FindFirstChild("Strength")

            if strength then
                strength.Value += 1000
            end
        end
    end,
})

--------------------------------------------------
-- PETS
--------------------------------------------------

local PetsTab = Window:CreateTab("🐾 Pets", 4483362458)

PetsTab:CreateSection("Pet Testing")

PetsTab:CreateButton({
    Name = "🐶 Test Basic Pet",
    Callback = function()
        print("Basic pet test")
        
        -- Example:
        -- game.ReplicatedStorage.Remotes.HatchPet:FireServer("Basic")
    end,
})

PetsTab:CreateButton({
    Name = "🐲 Test Legendary Pet",
    Callback = function()
        print("Legendary pet test")

        -- Example:
        -- game.ReplicatedStorage.Remotes.HatchPet:FireServer("Legendary")
    end,
})

PetsTab:CreateButton({
    Name = "🌌 Test Secret Pet",
    Callback = function()
        print("Secret pet test")

        -- Example:
        -- game.ReplicatedStorage.Remotes.HatchPet:FireServer("Secret")
    end,
})

--------------------------------------------------
-- REBIRTH
--------------------------------------------------

local RebirthTab = Window:CreateTab("🔄 Rebirth", 4483362458)

RebirthTab:CreateSection("Rebirth Testing")

RebirthTab:CreateButton({
    Name = "🔄 Rebirth",
    Callback = function()

        local leaderstats = player:FindFirstChild("leaderstats")

        if leaderstats then
            local rebirths = leaderstats:FindFirstChild("Rebirths")

            if rebirths then
                rebirths.Value += 1
            end
        end
    end,
})

RebirthTab:CreateButton({
    Name = "🔄 Add 10 Rebirths",
    Callback = function()

        local leaderstats = player:FindFirstChild("leaderstats")

        if leaderstats then
            local rebirths = leaderstats:FindFirstChild("Rebirths")

            if rebirths then
                rebirths.Value += 10
            end
        end
    end,
})

--------------------------------------------------
-- PLAYER
--------------------------------------------------

local PlayerTab = Window:CreateTab("👤 Player", 4483362458)

PlayerTab:CreateSection("Movement")

PlayerTab:CreateSlider({
    Name = "WalkSpeed",
    Range = {16, 100},
    Increment = 1,
    Suffix = " Speed",
    CurrentValue = 16,
    Flag = "WalkSpeed",
    Callback = function(Value)

        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")

        if humanoid then
            humanoid.WalkSpeed = Value
        end
    end,
})

PlayerTab:CreateSlider({
    Name = "JumpPower",
    Range = {50, 150},
    Increment = 5,
    Suffix = " Jump",
    CurrentValue = 50,
    Flag = "JumpPower",
    Callback = function(Value)

        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")

        if humanoid then
            humanoid.UseJumpPower = true
            humanoid.JumpPower = Value
        end
    end,
})

PlayerTab:CreateButton({
    Name = "Reset Movement",
    Callback = function()

        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")

        if humanoid then
            humanoid.WalkSpeed = 16
            humanoid.JumpPower = 50
        end
    end,
})

--------------------------------------------------
-- STATS
--------------------------------------------------

local StatsTab = Window:CreateTab("📊 Stats", 4483362458)

StatsTab:CreateSection("Player Statistics")

StatsTab:CreateParagraph({
    Title = "Player",
    Content = player.DisplayName .. " (@" .. player.Name .. ")"
})

StatsTab:CreateParagraph({
    Title = "User ID",
    Content = tostring(player.UserId)
})

StatsTab:CreateButton({
    Name = "🔄 Refresh Stats",
    Callback = function()

        local leaderstats = player:FindFirstChild("leaderstats")

        if leaderstats then
            for _, stat in ipairs(leaderstats:GetChildren()) do
                print(stat.Name .. ": " .. tostring(stat.Value))
            end
        end

        Rayfield:Notify({
            Title = "Stats",
            Content = "Stats printed to the developer console.",
            Duration = 3
        })
    end,
})

--------------------------------------------------
-- SETTINGS
--------------------------------------------------

local SettingsTab = Window:CreateTab("⚙️ Settings", 4483362458)

SettingsTab:CreateSection("Interface")

SettingsTab:CreateToggle({
    Name = "Notifications",
    CurrentValue = true,
    Flag = "Notifications",
    Callback = function(Value)
        print("Notifications:", Value)
    end,
})

SettingsTab:CreateButton({
    Name = "🔄 Rejoin Server",
    Callback = function()
        game:GetService("TeleportService"):Teleport(
            game.PlaceId,
            player
        )
    end,
})

Rayfield:Notify({
    Title = "Lifting Monsters",
    Content = "Developer UI loaded successfully!",
    Duration = 5
})
