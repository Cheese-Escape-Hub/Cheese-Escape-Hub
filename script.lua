
--==================================================
-- 🔥 CHEESE ESCAPE HUB
--==================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer

-- IMPORTANT: Use PlaceId, not GameId.
local PlaceId = game.PlaceId

print("Cheese Escape Hub loaded. Current PlaceId:", PlaceId)

--==================================================
-- RAYFIELD
--==================================================

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
    Name = "🔥 Cheese Escape Hub",
    LoadingTitle = "🧀 Cheese Escape Hub",
    LoadingSubtitle = "by manos",
    ConfigurationSaving = {
        Enabled = false
    },
    Discord = {
        Enabled = false
    },
    KeySystem = false
})

--==================================================
-- VARIABLES
--==================================================

local InfiniteJumpEnabled = false
local NoClipEnabled = false
local FlyEnabled = false
local FlySpeed = 50
local AutoFarmActive = false

local FlyConnection
local NoClipConnection
local FlyVelocity
local FlyGyro

--==================================================
-- HELPER FUNCTIONS
--==================================================

local function GetCharacter()
    return LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
end

local function GetHumanoid()
    return GetCharacter():FindFirstChildOfClass("Humanoid")
end

local function TeleportTo(Position)
    local Character = GetCharacter()
    Character:PivotTo(CFrame.new(Position))
end

local function Notify(Title, Content)
    Rayfield:Notify({
        Title = Title,
        Content = Content,
        Duration = 3
    })
end

--==================================================
-- AUTO FARM
--==================================================

local function StartAutoFarm(CheeseAmount, EndPosition, ChapterName)
    AutoFarmActive = true

    task.spawn(function()
        local AddCheese = ReplicatedStorage:WaitForChild("AddCheese")

        for i = 1, CheeseAmount do
            if not AutoFarmActive then
                break
            end

            AddCheese:FireServer()

            Notify(
                ChapterName,
                "Collected cheese " .. i .. "/" .. CheeseAmount
            )

            task.wait(0.5)
        end

        if AutoFarmActive then
            TeleportTo(EndPosition)
            Notify(ChapterName, "Auto Farm completed!")
        end

        AutoFarmActive = false
    end)
end

--==================================================
-- FLY
--==================================================

local function StopFly()
    FlyEnabled = false

    if FlyConnection then
        FlyConnection:Disconnect()
        FlyConnection = nil
    end

    if FlyVelocity then
        FlyVelocity:Destroy()
        FlyVelocity = nil
    end

    if FlyGyro then
        FlyGyro:Destroy()
        FlyGyro = nil
    end
end

local function StartFly()
    StopFly()

    local Character = GetCharacter()
    local RootPart = Character:WaitForChild("HumanoidRootPart")

    FlyEnabled = true

    FlyVelocity = Instance.new("BodyVelocity")
    FlyVelocity.MaxForce = Vector3.new(
        math.huge,
        math.huge,
        math.huge
    )
    FlyVelocity.Velocity = Vector3.zero
    FlyVelocity.Parent = RootPart

    FlyGyro = Instance.new("BodyGyro")
    FlyGyro.MaxTorque = Vector3.new(
        math.huge,
        math.huge,
        math.huge
    )
    FlyGyro.P = 10000
    FlyGyro.Parent = RootPart

    FlyConnection = RunService.RenderStepped:Connect(function()
        if not FlyEnabled or not RootPart.Parent then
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

        if UserInputService:IsKeyDown(Enum.KeyCode.D) then
            MoveDirection += Camera.CFrame.RightVector
        end

        if UserInputService:IsKeyDown(Enum.KeyCode.A) then
            MoveDirection -= Camera.CFrame.RightVector
        end

        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            MoveDirection += Vector3.new(0, 1, 0)
        end

        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
            MoveDirection -= Vector3.new(0, 1, 0)
        end

        if MoveDirection.Magnitude > 0 then
            FlyVelocity.Velocity = MoveDirection.Unit * FlySpeed
        else
            FlyVelocity.Velocity = Vector3.zero
        end

        FlyGyro.CFrame = Camera.CFrame
    end)
end

LocalPlayer.CharacterAdded:Connect(function()
    StopFly()
end)

--==================================================
-- HOME TAB
--==================================================

local HomeTab = Window:CreateTab("🏠 Home", nil)

HomeTab:CreateSection("🏃 Movement")

HomeTab:CreateSlider({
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

HomeTab:CreateInput({
    Name = "Custom WalkSpeed",
    PlaceholderText = "Enter WalkSpeed",
    RemoveTextAfterFocusLost = false,
    Callback = function(Text)
        local Value = tonumber(Text)

        if Value then
            local Humanoid = GetHumanoid()

            if Humanoid then
                Humanoid.WalkSpeed = Value
            end
        end
    end
})

HomeTab:CreateSlider({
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

HomeTab:CreateToggle({
    Name = "Infinite Jump",
    CurrentValue = false,
    Flag = "InfiniteJump",
    Callback = function(Value)
        InfiniteJumpEnabled = Value
    end
})

UserInputService.JumpRequest:Connect(function()
    if InfiniteJumpEnabled then
        local Humanoid = GetHumanoid()

        if Humanoid then
            Humanoid:ChangeState(
                Enum.HumanoidStateType.Jumping
            )
        end
    end
end)

HomeTab:CreateToggle({
    Name = "NoClip",
    CurrentValue = false,
    Flag = "NoClip",
    Callback = function(Value)
        NoClipEnabled = Value

        if NoClipConnection then
            NoClipConnection:Disconnect()
            NoClipConnection = nil
        end

        if Value then
            NoClipConnection = RunService.Stepped:Connect(function()
                if not NoClipEnabled then
                    return
                end

                local Character = LocalPlayer.Character

                if Character then
                    for _, Part in ipairs(Character:GetDescendants()) do
                        if Part:IsA("BasePart") then
                            Part.CanCollide = false
                        end
                    end
                end
            end)
        end
    end
})

HomeTab:CreateToggle({
    Name = "Fly",
    CurrentValue = false,
    Flag = "Fly",
    Callback = function(Value)
        if Value then
            StartFly()
        else
            StopFly()
        end
    end
})

HomeTab:CreateSlider({
    Name = "Fly Speed",
    Range = {10, 200},
    Increment = 5,
    Suffix = "Speed",
    CurrentValue = 50,
    Flag = "FlySpeed",
    Callback = function(Value)
        FlySpeed = Value
    end
})

--==================================================
-- CHAPTER 1
-- PlaceId: 5777099015
--==================================================

if PlaceId == 5777099015 then

    local Chapter1Tab = Window:CreateTab("🧀 Chapter 1", nil)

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

    local CurrentCheese = 1

    Chapter1Tab:CreateSection("🧀 Cheese Teleports")

    local CheeseOptions = {}

    for i = 1, 9 do
        table.insert(CheeseOptions, "Cheese " .. i)
    end

    local SelectedCheese = "Cheese 1"

    Chapter1Tab:CreateDropdown({
        Name = "Select Cheese",
        Options = CheeseOptions,
        CurrentOption = "Cheese 1",
        MultipleOptions = false,
        Flag = "Chapter1Cheese",
        Callback = function(Option)
            if typeof(Option) == "table" then
                SelectedCheese = Option[1]
            else
                SelectedCheese = Option
            end
        end
    })

    Chapter1Tab:CreateButton({
        Name = "📍 Teleport to Selected Cheese",
        Callback = function()
            local Number = tonumber(SelectedCheese:match("%d+"))

            if Number and CheeseLocations[Number] then
                CurrentCheese = Number
                TeleportTo(CheeseLocations[Number])
                Notify("Chapter 1", "Teleported to Cheese " .. Number)
            end
        end
    })

    Chapter1Tab:CreateToggle({
        Name = "Auto Farm",
        CurrentValue = false,
        Flag = "Chapter1AutoFarm",
        Callback = function(Value)
            if Value then
                StartAutoFarm(
                    9,
                    Vector3.new(-274, 6, -127),
                    "🧀 Chapter 1"
                )
            else
                AutoFarmActive = false
            end
        end
    })

    Chapter1Tab:CreateButton({
        Name = "➡️ Next Cheese",
        Callback = function()
            if CurrentCheese < 9 then
                CurrentCheese += 1
                TeleportTo(CheeseLocations[CurrentCheese])
                Notify("Chapter 1", "Teleported to Cheese " .. CurrentCheese)
            else
                Notify("Chapter 1", "You reached the last cheese!")
            end
        end
    })

    Chapter1Tab:CreateButton({
        Name = "🔄 Reset Cheese Progress",
        Callback = function()
            CurrentCheese = 1
            TeleportTo(CheeseLocations[1])
            Notify("Chapter 1", "Progress reset!")
        end
    })

    Chapter1Tab:CreateSection("🚪 Doors")

    local DoorLocations = {
        ["Yellow Door"] = Vector3.new(-74, 6, -126),
        ["Gray Door"] = Vector3.new(-277, 48, -149),
        ["Blue Door"] = Vector3.new(-262, 48, -178),
        ["Green Door"] = Vector3.new(-201, 5, -186),
        ["Red Door"] = Vector3.new(-199, 6, -150)
    }

    for DoorName, Position in pairs(DoorLocations) do
        Chapter1Tab:CreateButton({
            Name = "🚪 " .. DoorName,
            Callback = function()
                TeleportTo(Position)
                Notify("Chapter 1", "Teleported to " .. DoorName)
            end
        })
    end

    Chapter1Tab:CreateButton({
        Name = "🏁 TP to End",
        Callback = function()
            TeleportTo(Vector3.new(-274, 6, -127))
            Notify("Chapter 1", "Teleported to the end!")
        end
    })

--==================================================
-- CHAPTER 2
-- PlaceId: 9053673709
--==================================================

elseif PlaceId == 9053673709 then

    local Chapter2Tab = Window:CreateTab("🧀 Chapter 2", nil)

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

    local CurrentCheese = 1

    Chapter2Tab:CreateSection("🧀 Cheese Teleports")

    local CheeseOptions = {}

    for i = 1, 12 do
        table.insert(CheeseOptions, "Cheese " .. i)
    end

    local SelectedCheese = "Cheese 1"

    Chapter2Tab:CreateDropdown({
        Name = "Select Cheese",
        Options = CheeseOptions,
        CurrentOption = "Cheese 1",
        MultipleOptions = false,
        Flag = "Chapter2Cheese",
        Callback = function(Option)
            if typeof(Option) == "table" then
                SelectedCheese = Option[1]
            else
                SelectedCheese = Option
            end
        end
    })

    Chapter2Tab:CreateButton({
        Name = "📍 Teleport to Selected Cheese",
        Callback = function()
            local Number = tonumber(SelectedCheese:match("%d+"))

            if Number and CheeseLocations[Number] then
                CurrentCheese = Number
                TeleportTo(CheeseLocations[Number])
                Notify("Chapter 2", "Teleported to Cheese " .. Number)
            end
        end
    })

    Chapter2Tab:CreateToggle({
        Name = "Auto Farm",
        CurrentValue = false,
        Flag = "Chapter2AutoFarm",
        Callback = function(Value)
            if Value then
                StartAutoFarm(
                    12,
                    Vector3.new(-166, 4, -147),
                    "🧀 Chapter 2"
                )
            else
                AutoFarmActive = false
            end
        end
    })

    Chapter2Tab:CreateButton({
        Name = "➡️ Next Cheese",
        Callback = function()
            if CurrentCheese < 12 then
                CurrentCheese += 1
                TeleportTo(CheeseLocations[CurrentCheese])
                Notify("Chapter 2", "Teleported to Cheese " .. CurrentCheese)
            else
                Notify("Chapter 2", "You reached the last cheese!")
            end
        end
    })

    Chapter2Tab:CreateButton({
        Name = "🔄 Reset Cheese Progress",
        Callback = function()
            CurrentCheese = 1
            TeleportTo(CheeseLocations[1])
            Notify("Chapter 2", "Progress reset!")
        end
    })

    Chapter2Tab:CreateButton({
        Name = "🏁 TP to End",
        Callback = function()
            TeleportTo(Vector3.new(-166, 4, -147))
            Notify("Chapter 2", "Teleported to the end!")
        end
    })

--==================================================
-- CHAPTER 3
-- PlaceId: 16527670555
--==================================================

elseif PlaceId == 16527670555 then

    local Chapter3Tab = Window:CreateTab("🧀 Chapter 3", nil)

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

    local CurrentCheese = 1
    local SelectedCheese = "Cheese 1"

    local function GoToChapter3Cheese(Number)
        local Position = CheeseLocations[Number]


        CurrentCheese = Number
        TeleportTo(Position)

        Notify(
            "Chapter 3",
            "Teleported to Cheese " .. Number
        )
    end

    Chapter3Tab:CreateSection("🧀 Cheese Teleports")

    local CheeseOptions = {}

    for i = 1, 15 do
        table.insert(CheeseOptions, "Cheese " .. i)
    end

    Chapter3Tab:CreateDropdown({
        Name = "🧀 Select Cheese",
        Options = CheeseOptions,
        CurrentOption = "Cheese 1",
        MultipleOptions = false,
        Flag = "Chapter3Cheese",
        Callback = function(Option)
            if typeof(Option) == "table" then
                SelectedCheese = Option[1]
            else
                SelectedCheese = Option
            end
        end
    })

    Chapter3Tab:CreateButton({
        Name = "📍 Teleport to Selected Cheese",
        Callback = function()
            local Number = tonumber(SelectedCheese:match("%d+"))

            if Number then
                GoToChapter3Cheese(Number)
            end
        end
    })

    Chapter3Tab:CreateToggle({
        Name = "Auto Farm",
        CurrentValue = false,
        Flag = "Chapter3AutoFarm",
        Callback = function(Value)
            if Value then
                StartAutoFarm(
                    15,
                    Vector3.new(50, 3, -56),
                    "🧀 Chapter 3"
                )
            else
                AutoFarmActive = false
            end
        end
    })


    Chapter3Tab:CreateSection("🏁 Progress")

    Chapter3Tab:CreateButton({
        Name = "➡️ Next Cheese",
        Callback = function()
            if CurrentCheese < 15 then
                GoToChapter3Cheese(CurrentCheese + 1)
            else
                Notify("Chapter 3", "You reached the last cheese!")
            end
        end
    })

    Chapter3Tab:CreateButton({
        Name = "🔄 Reset Cheese Progress",
        Callback = function()
            GoToChapter3Cheese(1)
            Notify("Chapter 3", "Progress reset!")
        end
    })

    Chapter3Tab:CreateSection("🏁 Finish")

    Chapter3Tab:CreateButton({
        Name = "🏁 Teleport to Finish",
        Callback = function()
            TeleportTo(Vector3.new(50, 3, -56))
            Notify("Chapter 3", "Teleported to the finish!")
        end
    })

--==================================================
-- UNKNOWN PLACE ID
--==================================================

else

    Notify(
        "🔥 Cheese Escape Hub",
        "Unknown PlaceId: " .. tostring(PlaceId)
    )

    warn(
        "Cheese Escape Hub: Unsupported PlaceId:",
        PlaceId
    )

end

--==================================================
-- GAME INFORMATION
--==================================================

HomeTab:CreateSection("ℹ️ Game Information")

HomeTab:CreateParagraph({
    Title = "Current Game Information",
    Content = "Current PlaceId: " .. tostring(PlaceId)
})

HomeTab:CreateButton({
    Name = "📋 Copy Place ID",
    Callback = function()
        if setclipboard then
            setclipboard(tostring(PlaceId))
            Notify("Copied!", "PlaceId copied to clipboard.")
        else
            Notify("PlaceId", tostring(PlaceId))
        end
    end
})

--==================================================
-- LOAD CONFIGURATION
--==================================================

Rayfield:LoadConfiguration()
