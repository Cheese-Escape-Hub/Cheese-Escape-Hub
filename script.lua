
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")

local LocalPlayer = Players.LocalPlayer
local PlaceId = game.PlaceId

local Window = Rayfield:CreateWindow({
    Name = "🔥 Cheese Escape Hub",
    LoadingTitle = "🧀 Cheese Escape Hub",
    LoadingSubtitle = "by manoss1552",
    ConfigurationSaving = {Enabled = false},
    Discord = {Enabled = false},
    KeySystem = false
})

local function Notify(Title, Content)
    Rayfield:Notify({
        Title = Title,
        Content = Content,
        Duration = 4
    })
end

local function GetCharacter()
    return LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
end

local function GetHumanoid()
    return GetCharacter():FindFirstChildOfClass("Humanoid")
end

local function TeleportTo(Position)
    GetCharacter():PivotTo(CFrame.new(Position))
end

-- CHAPTER DATA

local ChapterPlaces = {
    ["Chapter 1"] = 5777099015,
    ["Chapter 2"] = 9053673709,
    ["Chapter 3"] = 16527670555
}

local function TeleportToChapter(ChapterName)
    local Destination = ChapterPlaces[ChapterName]

    if not Destination then
        Notify("Error", "Chapter not found!")
        return
    end

    if Destination == game.PlaceId then
        Notify("Chapter Teleport", "You are already in " .. ChapterName .. "!")
        return
    end

    Notify("Chapter Teleport", "Teleporting to " .. ChapterName .. "...")

    local Success, ErrorMessage = pcall(function()
        TeleportService:Teleport(Destination, LocalPlayer)
    end)

    if not Success then
        Notify("Teleport Error", tostring(ErrorMessage))
    end
end

-- AUTO FARM

local AutoFarmActive = false

local function StartAutoFarm(Amount, EndPosition, ChapterName)
    if AutoFarmActive then
        Notify("Auto Farm", "Auto Farm is already running!")
        return
    end

    AutoFarmActive = true

    task.spawn(function()
        local Success, ErrorMessage = pcall(function()
            local AddCheese = ReplicatedStorage:WaitForChild("AddCheese")

            for i = 1, Amount do
                if not AutoFarmActive then
                    break
                end

                AddCheese:FireServer()

                Notify(
                    ChapterName,
                    "Cheese progress: " .. i .. "/" .. Amount
                )

                task.wait(0.5)
            end

            if AutoFarmActive then
                TeleportTo(EndPosition)
                Notify(ChapterName, "Auto Farm completed!")
            end
        end)

        AutoFarmActive = false

        if not Success then
            Notify("Auto Farm Error", tostring(ErrorMessage))
        end
    end)
end

-- CURRENT CHAPTER TAB
-- This is created first so it appears first in the tab list.

if PlaceId == 5777099015 then

    local ChapterTab = Window:CreateTab("🧀 Chapter 1")

    local CheeseLocations = {
        Vector3.new(-128, 7, -163),
        Vector3.new(-146, 6, -239),
        Vector3.new(-281, 6, -54),
        Vector3.new(-277, 52, -225),
        Vector3.new(-276, 7, -139),
        Vector3.new(-280, 6, -16),
        Vector3.new(-254, 50, -171),
        Vector3.new(46, 28, -23),
        Vector3.new(75, 6, -453)
    }

    local SelectedCheese = "Cheese 1"
    local CurrentCheese = 1
    local CheeseOptions = {}

    for i = 1, #CheeseLocations do
        table.insert(CheeseOptions, "Cheese " .. i)
    end

    ChapterTab:CreateSection("🧀 Cheese Locations")

    ChapterTab:CreateDropdown({
        Name = "Select Cheese",
        Options = CheeseOptions,
        CurrentOption = "Cheese 1",
        MultipleOptions = false,
        Flag = "Chapter1Cheese",
        Callback = function(Option)
            SelectedCheese = typeof(Option) == "table" and Option[1] or Option
        end
    })

    ChapterTab:CreateButton({
        Name = "📍 Teleport to Selected Cheese",
        Callback = function()
            local Number = tonumber(SelectedCheese:match("%d+"))
            if Number and CheeseLocations[Number] then
                TeleportTo(CheeseLocations[Number])
            end
        end
    })

    ChapterTab:CreateToggle({
        Name = "⚡ Auto Farm",
        CurrentValue = false,
        Flag = "Chapter1AutoFarm",
        Callback = function(Value)
            if Value then
                StartAutoFarm(9, Vector3.new(-274, 6, -127), "Chapter 1")
            else
                AutoFarmActive = false
            end
        end
    })

    ChapterTab:CreateButton({
        Name = "➡️ Next Cheese",
        Callback = function()
            CurrentCheese = CurrentCheese + 1

            if CurrentCheese > #CheeseLocations then
                CurrentCheese = 1
            end

            TeleportTo(CheeseLocations[CurrentCheese])
            Notify("Chapter 1", "Teleported to Cheese " .. CurrentCheese)
        end
    })

    ChapterTab:CreateButton({
        Name = "🔄 Reset Progress",
        Callback = function()
            CurrentCheese = 1
            AutoFarmActive = false
            Notify("Chapter 1", "Progress reset!")
        end
    })

    ChapterTab:CreateSection("🚪 Door Locations")

    local Doors = {
        ["Yellow Door"] = Vector3.new(-74, 6, -126),
        ["Gray Door"] = Vector3.new(-277, 48, -149),
        ["Blue Door"] = Vector3.new(-262, 48, -178),
        ["Green Door"] = Vector3.new(-201, 5, -186),
        ["Red Door"] = Vector3.new(-199, 6, -150)
    }

    ChapterTab:CreateDropdown({
        Name = "Select Door",
        Options = {
            "Yellow Door",
            "Gray Door",
            "Blue Door",
            "Green Door",
            "Red Door"
        },
        CurrentOption = "Yellow Door",
        MultipleOptions = false,
        Flag = "Chapter1Door",
        Callback = function(Option)
            local DoorName = typeof(Option) == "table" and Option[1] or Option

            if Doors[DoorName] then
                TeleportTo(Doors[DoorName])
            end
        end
    })

    ChapterTab:CreateButton({
        Name = "🏁 TP to End",
        Callback = function()
            TeleportTo(Vector3.new(-274, 6, -127))
        end
    })

elseif PlaceId == 9053673709 then

    local ChapterTab = Window:CreateTab("🧀 Chapter 2")

    local CheeseLocations = {
        Vector3.new(54, 7, -39),
        Vector3.new(-285, 4, 30),
        Vector3.new(-24, 7, -84),
        Vector3.new(-130, 4, -118),
        Vector3.new(-88, 7, 109),
        Vector3.new(-103, 7, 49),
        Vector3.new(-282, 8, 723),
        Vector3.new(-239, 4, -67),
        Vector3.new(-212, 4, 1),
        Vector3.new(-203, 5, 111),
        Vector3.new(-210, 7, 37),
        Vector3.new(474, 120, 135)
    }

    local SelectedCheese = "Cheese 1"
    local CurrentCheese = 1
    local CheeseOptions = {}

    for i = 1, #CheeseLocations do
        table.insert(CheeseOptions, "Cheese " .. i)
    end

    ChapterTab:CreateSection("🧀 Cheese Locations")

    ChapterTab:CreateDropdown({
        Name = "Select Cheese",
        Options = CheeseOptions,
        CurrentOption = "Cheese 1",
        MultipleOptions = false,
        Flag = "Chapter2Cheese",
        Callback = function(Option)
            SelectedCheese = typeof(Option) == "table" and Option[1] or Option
        end
    })

    ChapterTab:CreateButton({
        Name = "📍 Teleport to Selected Cheese",
        Callback = function()
            local Number = tonumber(SelectedCheese:match("%d+"))
            if Number and CheeseLocations[Number] then
                TeleportTo(CheeseLocations[Number])
            end
        end
    })

    ChapterTab:CreateToggle({
        Name = "⚡ Auto Farm",
        CurrentValue = false,
        Flag = "Chapter2AutoFarm",
        Callback = function(Value)
            if Value then
                StartAutoFarm(12, Vector3.new(-166, 4, -147), "Chapter 2")
            else
                AutoFarmActive = false
            end
        end
    })

    ChapterTab:CreateButton({
        Name = "➡️ Next Cheese",
        Callback = function()
            CurrentCheese = CurrentCheese + 1

            if CurrentCheese > #CheeseLocations then
                CurrentCheese = 1
            end

            TeleportTo(CheeseLocations[CurrentCheese])
            Notify("Chapter 2", "Teleported to Cheese " .. CurrentCheese)
        end
    })

    ChapterTab:CreateButton({
        Name = "🔄 Reset Progress",
        Callback = function()
            CurrentCheese = 1
            AutoFarmActive = false
            Notify("Chapter 2", "Progress reset!")
        end
    })

    ChapterTab:CreateButton({
        Name = "🏁 TP to End",
        Callback = function()
            TeleportTo(Vector3.new(-166, 4, -147))
        end
    })

elseif PlaceId == 16527670555 then

    local ChapterTab = Window:CreateTab("🧀 Chapter 3")

    local CheeseLocations = {
        [1] = Vector3.new(-55, 6, -71),
        [2] = Vector3.new(-89, 5, 33),
        [3] = Vector3.new(-75, 3, -14),
        [4] = Vector3.new(19, 4, 17),
        [5] = Vector3.new(70, 3, -8),
        [6] = Vector3.new(-142, 5, -76),
        [7] = Vector3.new(238, 3, 42),
        [8] = Vector3.new(-65, 19, -67),
        [9] = Vector3.new(127, 3, -142),
        [10] = Vector3.new(145, 7, -17),
        [11] = Vector3.new(146, 3, -77),
        [12] = Vector3.new(-149, 4, 124),
        [13] = Vector3.new(159, 4, -9),
        [14] = Vector3.new(177, 4, -19),
        [15] = Vector3.new(146, 4, 55)
    }

    local SelectedCheese = "Cheese 1"
    local CurrentCheese = 1
    local CheeseOptions = {}

    for i = 1, #CheeseLocations do
        table.insert(CheeseOptions, "Cheese " .. i)
    end

    ChapterTab:CreateSection("🧀 Cheese Locations")

    ChapterTab:CreateDropdown({
        Name = "Select Cheese",
        Options = CheeseOptions,
        CurrentOption = "Cheese 1",
        MultipleOptions = false,
        Flag = "Chapter3Cheese",
        Callback = function(Option)
            SelectedCheese = typeof(Option) == "table" and Option[1] or Option
        end
    })

    ChapterTab:CreateButton({
        Name = "📍 Teleport to Selected Cheese",
        Callback = function()
            local Number = tonumber(SelectedCheese:match("%d+"))
            if Number and CheeseLocations[Number] then
                TeleportTo(CheeseLocations[Number])
            end
        end
    })

    ChapterTab:CreateButton({
        Name = "➡️ Next Cheese",
        Callback = function()
            CurrentCheese = CurrentCheese + 1

            if CurrentCheese > #CheeseLocations then
                CurrentCheese = 1
            end

            TeleportTo(CheeseLocations[CurrentCheese])
            Notify("Chapter 3", "Teleported to Cheese " .. CurrentCheese)
        end
    })

    ChapterTab:CreateButton({
        Name = "🔄 Reset Progress",
        Callback = function()
            CurrentCheese = 1
            Notify("Chapter 3", "Progress reset!")
        end
    })

    ChapterTab:CreateSection("📍 Individual Cheese Teleports")

    for i = 1, #CheeseLocations do
        local CheeseNumber = i

        ChapterTab:CreateButton({
            Name = "🧀 Teleport to Cheese " .. CheeseNumber,
            Callback = function()
                TeleportTo(CheeseLocations[CheeseNumber])
                CurrentCheese = CheeseNumber
            end
        })
    end

    ChapterTab:CreateButton({
        Name = "🏁 TP to End",
        Callback = function()
            TeleportTo(Vector3.new(50, 3, -56))
        end
    })

end

-- PLAYER TAB

local PlayerTab = Window:CreateTab("👤 Player")

PlayerTab:CreateSection("🏃 Movement")

PlayerTab:CreateSlider({
    Name = "WalkSpeed",
    Range = {16, 200},
    Increment = 1,
    Suffix = "Speed",
    CurrentValue = 16,
    Flag = "WalkSpeed",
    Callback = function(Value)
        local Humanoid = GetHumanoid()
        if Humanoid then
            Humanoid.WalkSpeed = Value
        end
    end
})

PlayerTab:CreateInput({
    Name = "Custom WalkSpeed",
    PlaceholderText = "Enter WalkSpeed",
    RemoveTextAfterFocusLost = false,
    Callback = function(Text)
        local Value = tonumber(Text)

        if Value then
            local Humanoid = GetHumanoid()
            if Humanoid then
                Humanoid.WalkSpeed = Value
                Notify("WalkSpeed", "WalkSpeed set to " .. Value)
            end
        else
            Notify("Error", "Enter a valid number!")
        end
    end
})

PlayerTab:CreateSlider({
    Name = "JumpPower",
    Range = {50, 200},
    Increment = 1,
    Suffix = "Power",
    CurrentValue = 50,
    Flag = "JumpPower",
    Callback = function(Value)
        local Humanoid = GetHumanoid()
        if Humanoid then
            Humanoid.UseJumpPower = true
            Humanoid.JumpPower = Value
        end
    end
})

PlayerTab:CreateSection("⚙️ Player Options")

local InfiniteJumpEnabled = false

PlayerTab:CreateToggle({
    Name = "Infinite Jump",
    CurrentValue = false,
    Flag = "InfiniteJump",
    Callback = function(Value)
        InfiniteJumpEnabled = Value
        Notify("Infinite Jump", Value and "Enabled!" or "Disabled!")
    end
})

UserInputService.JumpRequest:Connect(function()
    if InfiniteJumpEnabled then
        local Humanoid = GetHumanoid()
        if Humanoid then
            Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

local NoClipEnabled = false

PlayerTab:CreateToggle({
    Name = "NoClip",
    CurrentValue = false,
    Flag = "NoClip",
    Callback = function(Value)
        NoClipEnabled = Value
        Notify("NoClip", Value and "Enabled!" or "Disabled!")
    end
})

RunService.Stepped:Connect(function()
    if NoClipEnabled then
        local Character = LocalPlayer.Character

        if Character then
            for _, Part in ipairs(Character:GetDescendants()) do
                if Part:IsA("BasePart") then
                    Part.CanCollide = false
                end
            end
        end
    end
end)

-- FLY

local FlyEnabled = false
local FlySpeed = 50
local FlyConnection
local BodyVelocity
local BodyGyro

local function StopFly()
    FlyEnabled = false

    if FlyConnection then
        FlyConnection:Disconnect()
        FlyConnection = nil
    end

    if BodyVelocity then
        BodyVelocity:Destroy()
        BodyVelocity = nil
    end

    if BodyGyro then
        BodyGyro:Destroy()
        BodyGyro = nil
    end
end

local function StartFly()
    if FlyEnabled then
        return
    end

    local Character = GetCharacter()
    local Root = Character:WaitForChild("HumanoidRootPart")
    local Humanoid = GetHumanoid()

    if not Humanoid then
        return
    end

    FlyEnabled = true

    BodyVelocity = Instance.new("BodyVelocity")
    BodyVelocity.MaxForce = Vector3.new(1e9, 1e9, 1e9)
    BodyVelocity.Velocity = Vector3.zero
    BodyVelocity.Parent = Root

    BodyGyro = Instance.new("BodyGyro")
    BodyGyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
    BodyGyro.P = 10000
    BodyGyro.Parent = Root

    Humanoid.PlatformStand = true

    FlyConnection = RunService.RenderStepped:Connect(function()
        if not FlyEnabled or not Root.Parent then
            StopFly()
            return
        end

        local Camera = workspace.CurrentCamera
        local MoveDirection = Vector3.zero

        if UserInputService:IsKeyDown(Enum.KeyCode.W) then
            MoveDirection += Camera.CFrame.LookVector
        end

        if UserInputService:IsKeyDown(Enum.KeyCode.S) then
            MoveDirection -= Camera.CFrame.LookVector
        end

        if UserInputService:IsKeyDown(Enum.KeyCode.A) then
            MoveDirection -= Camera.CFrame.RightVector
        end

        if UserInputService:IsKeyDown(Enum.KeyCode.D) then
            MoveDirection += Camera.CFrame.RightVector
        end

        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            MoveDirection += Vector3.new(0, 1, 0)
        end

        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
            MoveDirection -= Vector3.new(0, 1, 0)
        end

        if MoveDirection.Magnitude > 0 then
            MoveDirection = MoveDirection.Unit
        end

        BodyVelocity.Velocity = MoveDirection * FlySpeed
        BodyGyro.CFrame = Camera.CFrame
    end)
end

PlayerTab:CreateToggle({
    Name = "Fly",
    CurrentValue = false,
    Flag = "Fly",
    Callback = function(Value)
        if Value then
            StartFly()
            Notify("Fly", "Fly enabled!")
        else
            StopFly()

            local Humanoid = GetHumanoid()
            if Humanoid then
                Humanoid.PlatformStand = false
            end

            Notify("Fly", "Fly disabled!")
        end
    end
})

PlayerTab:CreateSlider({
    Name = "Fly Speed",
    Range = {10, 200},
    Increment = 1,
    Suffix = "Speed",
    CurrentValue = 50,
    Flag = "FlySpeed",
    Callback = function(Value)
        FlySpeed = Value
    end
})

LocalPlayer.CharacterAdded:Connect(function()
    StopFly()

    task.wait(0.5)

    local Humanoid = GetHumanoid()
    if Humanoid then
        Humanoid.PlatformStand = false
    end
end)

-- TELEPORT TAB

local TeleportTab = Window:CreateTab("🌎 Teleport")

TeleportTab:CreateSection("🌎 Chapter Selection")

TeleportTab:CreateParagraph({
    Title = "Chapter Teleport",
    Content = "Choose a chapter below to teleport to its game."
})

TeleportTab:CreateButton({
    Name = "🧀 Teleport to Chapter 1",
    Callback = function()
        TeleportToChapter("Chapter 1")
    end
})

TeleportTab:CreateButton({
    Name = "🧀 Teleport to Chapter 2",
    Callback = function()
        TeleportToChapter("Chapter 2")
    end
})

TeleportTab:CreateButton({
    Name = "🧀 Teleport to Chapter 3",
    Callback = function()
        TeleportToChapter("Chapter 3")
    end
})

-- INFO TAB

local InfoTab = Window:CreateTab("ℹ️ Info")

InfoTab:CreateSection("📌 Script Information")

InfoTab:CreateParagraph({
    Title = "🔥 Cheese Escape Hub",
    Content = "Welcome to Cheese Escape Hub!"
})

InfoTab:CreateParagraph({
    Title = "🚧 Development Status",
    Content = "THIS SCRIPT IS WORK IN PROGRESS (WIP). More features, improvements and fixes are coming soon!"
})

InfoTab:CreateParagraph({
    Title = "🎮 Game Information",
    Content = "Current PlaceId: " .. tostring(PlaceId)
})

InfoTab:CreateButton({
    Name = "📋 Copy PlaceId",
    Callback = function()
        if setclipboard then
            setclipboard(tostring(PlaceId))
            Notify("PlaceId", "PlaceId copied!")
        else
            Notify("PlaceId", tostring(PlaceId))
        end
    end
})

Notify("Cheese Escape Hub", "Script loaded successfully!")
