-- Загрузка красивой библиотеки интерфейса Orion
local OrionLib = loadstring(game:HttpGet(('https://githubusercontent.com')))()

-- Создание главного окна чита
local Window = OrionLib:MakeWindow({
    Name = "⚡ Mega Hub | Build a Boat", 
    HidePremium = false, 
    SaveConfig = true, 
    ConfigFolder = "MegaHubConfig",
    IntroText = "Загрузка Mega Hub..."
})

-- ================= ВКЛАДКА: ГЛАВНАЯ =================
local MainTab = Window:MakeTab({
    Name = "Главная",
    Icon = "rbxassetid://4483345998",
    Premium = false
})

MainTab:AddLabel("Добро пожаловать в Mega Hub!")
MainTab:AddLabel("Разработано специально для Delta Executor")

-- ================= ВКЛАДКА: ФУНКЦИИ ИГРОКА =================
local PlayerTab = Window:MakeTab({
    Name = "Игрок",
    Icon = "rbxassetid://4483345998",
    Premium = false
})

-- Ползунок скорости
PlayerTab:AddSlider({
    Name = "Скорость бега",
    Min = 16,
    Max = 250,
    Default = 16,
    Color = Color3.fromRGB(255,255,255),
    Increment = 1,
    ValueName = "Speed",
    Callback = function(Value)
        game.Players.LocalPlayer.Character.Humanoid.WalkSpeed = Value
    end    
})

-- Ползунок высоты прыжка
PlayerTab:AddSlider({
    Name = "Сила прыжка",
    Min = 50,
    Max = 500,
    Default = 50,
    Color = Color3.fromRGB(255,255,255),
    Increment = 1,
    ValueName = "Jump",
    Callback = function(Value)
        game.Players.LocalPlayer.Character.Humanoid.JumpPower = Value
    end    
})

-- Кнопка бесконечного кислорода (для плавания)
PlayerTab:AddButton({
    Name = "Бесконечный кислород",
    Callback = function()
        pcall(function()
            game.Players.LocalPlayer.Character.Oxygen.Value = 100
            game.Players.LocalPlayer.Character.Oxygen:Destroy() -- Ломает систему траты воздуха
        end)
        OrionLib:MakeNotification({Name = "Успех", Content = "Кислород теперь бесконечный!", Time = 3})
    end
})

-- ================= ВКЛАДКА: АВТО-БИЛД СТРУКТУР =================
local BuildTab = Window:MakeTab({
    Name = "Авто-Билд",
    Icon = "rbxassetid://4483345998",
    Premium = false
})

BuildTab:AddLabel("Строит платформы перед вами из выбранного материала")

local selectedBlock = "Wood"
BuildTab:AddDropdown({
    Name = "Выбрать блок из инвентаря",
    Default = "Wood",
    Options = {"Wood", "Stone", "Gold", "Ice", "Obsidian"},
    Callback = function(Value)
        selectedBlock = Value
    end
})

-- Функция авто-строительства платформы 5х5
BuildTab:AddButton({
    Name = "Построить платформу 5х5",
    Callback = function()
        local buildService = workspace:FindFirstChild("BuildingService")
        if buildService then
            local startPos = game.Players.LocalPlayer.Character.HumanoidRootPart.Position + Vector3.new(0, -3, 5)
            for x = 1, 5 do
                for z = 1, 5 do
                    local offset = Vector3.new(x * 2, 0, z * 2)
                    local args = {
                        [1] = selectedBlock,
                        [2] = startPos + offset,
                        [3] = Vector3.new(0, 0, 0),
                        [4] = game.Players.LocalPlayer.Character.HumanoidRootPart
                    }
                    buildService:WaitForChild("PlaceBlockEvent"):FireServer(unpack(args))
                    task.wait(0.02)
                end
            end
            OrionLib:MakeNotification({Name = "Строительство", Content = "Платформа успешно построена!", Time = 3})
        else
            OrionLib:MakeNotification({Name = "Ошибка", Content = "Сервис строительства не найден.", Time = 3})
        end
    end
})

-- ================= ВКЛАДКА: ФАРМ ЗОЛОТА =================
local FarmTab = Window:MakeTab({
    Name = "Авто-Фарм",
    Icon = "rbxassetid://4483345998",
    Premium = false
})

local autoFarmActive = false
FarmTab:AddToggle({
    Name = "Телепорт-фарм золота",
    Default = false,
    Callback = function(Value)
        autoFarmActive = Value
        
        -- Поток авто-фарма (телепортирует по стадиям к сундуку)
        task.spawn(function()
            while autoFarmActive do
                local char = game.Players.LocalPlayer.Character
                if char and char:FindFirstChild("HumanoidRootPart") then
                    -- Быстрый пролет сквозь все зоны к финишу
                    for i = 1, 10 do
                        if not autoFarmActive then break end
                        local stage = workspace:FindFirstChild("BoatStages") and workspace.BoatStages:FindFirstChild("NormalStages") and workspace.BoatStages.NormalStages:FindFirstChild("CaveStage"..i)
                        if stage then
                            char.HumanoidRootPart.CFrame = stage.DarknessPart.CFrame
                            task.wait(0.5)
                        end
                    end
                    -- Телепорт прямо к сундуку награды
                    local chest = workspace:FindFirstChild("BoatStages") and workspace.BoatStages:FindFirstChild("NormalStages") and workspace.BoatStages.NormalStages:FindFirstChild("TheEnd")
                    if chest and autoFarmActive then
                        char.HumanoidRootPart.CFrame = chest.GoldenChest.Trigger.CFrame
                    end
                end
                task.wait(5) -- Пауза перед следующим кругом, чтобы игра выдала золото
            end
        end)
    end
})

-- Инициализация меню
OrionLib:Init()
