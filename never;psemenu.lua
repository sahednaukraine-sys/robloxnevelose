-- SOLARA FIX VERSION
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

-- Ждем загрузки игрока безопасным способом
local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    LocalPlayer = Players.PlayerAdded:Wait()
end
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Удаляем старую копию, если есть
for _, old in pairs(PlayerGui:GetChildren()) do
    if old.Name == "Neverlose_Solara" then
        old:Destroy()
    end
end

-- Создаем GUI (Сразу в PlayerGui, так как Solara не поддерживает CoreGui)
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "Neverlose_Solara"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true -- Убирает отступ сверху
ScreenGui.Parent = PlayerGui

-- НАСТРОЙКИ ЦВЕТОВ
local Colors = {
    Bg = Color3.fromRGB(15, 15, 25),
    Side = Color3.fromRGB(10, 10, 20),
    Blue = Color3.fromRGB(0, 140, 255),
    White = Color3.fromRGB(255, 255, 255),
    Gray = Color3.fromRGB(150, 150, 160),
    Card = Color3.fromRGB(20, 25, 35)
}

-- ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ
local function AddCorner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
end

local function MakeDraggable(dragFrame, moveFrame)
    local dragging, dragInput, dragStart, startPos
    dragFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = moveFrame.Position
            
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    dragFrame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            -- Используем pcall чтобы избежать крашей при быстрых движениях
            pcall(function()
                moveFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end)
        end
    end)
end

-- ===========================
-- 1. ЛОАДЕР (МАЛЕНЬКОЕ ОКНО)
-- ===========================
local Loader = Instance.new("Frame")
Loader.Name = "LoaderFrame"
Loader.Size = UDim2.new(0, 400, 0, 300)
Loader.Position = UDim2.new(0.5, -200, 0.5, -150)
Loader.BackgroundColor3 = Colors.Bg
Loader.BorderSizePixel = 0
Loader.Parent = ScreenGui
AddCorner(Loader, 10)

MakeDraggable(Loader, Loader)

-- Текст в лоадере
local Title = Instance.new("TextLabel")
Title.Text = "NL"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 28
Title.TextColor3 = Colors.White
Title.BackgroundTransparency = 1
Title.Position = UDim2.new(0, 20, 0, 20)
Title.Size = UDim2.new(0, 50, 0, 30)
Title.Parent = Loader

local SubHeader = Instance.new("TextLabel")
SubHeader.Text = "Подписки"
SubHeader.Font = Enum.Font.GothamMedium
SubHeader.TextSize = 18
SubHeader.TextColor3 = Colors.White
SubHeader.BackgroundTransparency = 1
SubHeader.Position = UDim2.new(0, 100, 0, 25)
SubHeader.Size = UDim2.new(0, 100, 0, 20)
SubHeader.Parent = Loader

-- Карточка (Кнопка)
local LoadBtn = Instance.new("TextButton")
LoadBtn.BackgroundColor3 = Colors.Card
LoadBtn.Size = UDim2.new(1, -40, 0, 70)
LoadBtn.Position = UDim2.new(0, 20, 0, 80)
LoadBtn.Text = ""
LoadBtn.AutoButtonColor = false
LoadBtn.Parent = Loader
AddCorner(LoadBtn, 8)

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(40,40,50)
Stroke.Thickness = 1
Stroke.Parent = LoadBtn

local GameName = Instance.new("TextLabel")
GameName.Text = "Roblox: Universal"
GameName.TextColor3 = Colors.White
GameName.Font = Enum.Font.GothamBold
GameName.TextSize = 14
GameName.BackgroundTransparency = 1
GameName.Position = UDim2.new(0, 15, 0, 15)
GameName.Size = UDim2.new(0, 200, 0, 20)
GameName.TextXAlignment = Enum.TextXAlignment.Left
GameName.Parent = LoadBtn

local Status = Instance.new("TextLabel")
Status.Text = "Нажмите для загрузки"
Status.TextColor3 = Colors.Gray
Status.Font = Enum.Font.Gotham
Status.TextSize = 12
Status.BackgroundTransparency = 1
Status.Position = UDim2.new(0, 15, 0, 40)
Status.Size = UDim2.new(0, 200, 0, 20)
Status.TextXAlignment = Enum.TextXAlignment.Left
Status.Parent = LoadBtn

local Icon = Instance.new("ImageLabel")
Icon.BackgroundColor3 = Colors.Blue
Icon.Position = UDim2.new(1, -50, 0.5, -18)
Icon.Size = UDim2.new(0, 36, 0, 36)
Icon.Parent = LoadBtn
AddCorner(Icon, 6)

-- Кнопка закрытия лоадера
local CloseL = Instance.new("TextButton")
CloseL.Text = "×"
CloseL.TextColor3 = Colors.White
CloseL.BackgroundTransparency = 1
CloseL.TextSize = 25
CloseL.Size = UDim2.new(0,30,0,30)
CloseL.Position = UDim2.new(1, -35, 0, 10)
CloseL.Parent = Loader
CloseL.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)

-- ===========================
-- 2. ГЛАВНОЕ МЕНЮ (БОЛЬШОЕ ОКНО)
-- ===========================
local Main = Instance.new("Frame")
Main.Name = "MainMenu"
Main.Size = UDim2.new(0, 750, 0, 500)
Main.Position = UDim2.new(0.5, -375, 0.5, -250)
Main.BackgroundColor3 = Colors.Bg
Main.Visible = false -- Скрыто по умолчанию
Main.Parent = ScreenGui
AddCorner(Main, 8)

MakeDraggable(Main, Main)

local Sidebar = Instance.new("Frame")
Sidebar.BackgroundColor3 = Colors.Side
Sidebar.Size = UDim2.new(0, 180, 1, 0)
Sidebar.Parent = Main
AddCorner(Sidebar, 8)

-- Заплатка чтобы sidebar был квадратным справа
local Patch = Instance.new("Frame")
Patch.BackgroundColor3 = Colors.Side
Patch.BorderSizePixel = 0
Patch.Size = UDim2.new(0, 10, 1, 0)
Patch.Position = UDim2.new(1, -10, 0, 0)
Patch.Parent = Sidebar

-- Логотип в меню
local MLogo = Instance.new("TextLabel")
MLogo.Text = "NL"
MLogo.Font = Enum.Font.GothamBlack
MLogo.TextColor3 = Colors.Blue
MLogo.TextSize = 24
MLogo.BackgroundTransparency = 1
MLogo.Position = UDim2.new(0, 20, 0, 20)
MLogo.Size = UDim2.new(0, 40, 0, 30)
MLogo.Parent = Sidebar

local MSub = Instance.new("TextLabel")
MSub.Text = "Neverlose"
MSub.Font = Enum.Font.GothamBold
MSub.TextColor3 = Colors.White
MSub.TextSize = 16
MSub.BackgroundTransparency = 1
MSub.Position = UDim2.new(0, 55, 0, 20)
MSub.Size = UDim2.new(0, 100, 0, 30)
MSub.TextXAlignment = Enum.TextXAlignment.Left
MSub.Parent = Sidebar

-- Контейнер для вкладок
local TabsBox = Instance.new("Frame")
TabsBox.BackgroundTransparency = 1
TabsBox.Position = UDim2.new(0, 0, 0, 80)
TabsBox.Size = UDim2.new(1, 0, 0.8, 0)
TabsBox.Parent = Sidebar

local TabList = Instance.new("UIListLayout")
TabList.Padding = UDim.new(0, 5)
TabList.Parent = TabsBox

-- Функция создания вкладки
local function CreateTab(name, active)
    local btn = Instance.new("TextButton")
    btn.Parent = TabsBox
    btn.Size = UDim2.new(1, -20, 0, 40)
    btn.Position = UDim2.new(0, 10, 0, 0)
    btn.BackgroundTransparency = active and 0 or 1
    btn.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    btn.Text = "      " .. name
    btn.TextColor3 = active and Colors.White or Colors.Gray
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 14
    btn.TextXAlignment = Enum.TextXAlignment.Left
    AddCorner(btn, 6)
    
    if active then
        local line = Instance.new("Frame")
        line.BackgroundColor3 = Colors.Blue
        line.Size = UDim2.new(0, 3, 0, 20)
        line.Position = UDim2.new(0, 0, 0.5, -10)
        line.BorderSizePixel = 0
        line.Parent = btn
    end
end

-- Создаем вкладки
CreateTab("Rage", false)
CreateTab("Legit", false)
CreateTab("Visuals", false)
CreateTab("Players", false)
CreateTab("World", true)
CreateTab("Inventory", false)
CreateTab("Miscellaneous", false)

-- Правая часть (Контент)
local Content = Instance.new("Frame")
Content.BackgroundColor3 = Colors.Bg
Content.Size = UDim2.new(1, -180, 1, 0)
Content.Position = UDim2.new(0, 180, 0, 0)
Content.Parent = Main
AddCorner(Content, 8)

-- Заплатка слева
local Patch2 = Instance.new("Frame")
Patch2.BackgroundColor3 = Colors.Bg
Patch2.BorderSizePixel = 0
Patch2.Size = UDim2.new(0, 10, 1, 0)
Patch2.Position = UDim2.new(0, 0, 0, 0)
Patch2.Parent = Content

-- Скролл с настройками
local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -40, 1, -40)
Scroll.Position = UDim2.new(0, 20, 0, 20)
Scroll.BackgroundTransparency = 1
Scroll.BorderSizePixel = 0
Scroll.ScrollBarThickness = 2
Scroll.Parent = Content

local Grid = Instance.new("UIGridLayout")
Grid.CellSize = UDim2.new(0.48, 0, 0, 220)
Grid.CellPadding = UDim2.new(0, 15, 0, 15)
Grid.Parent = Scroll

-- Функция для создания Группы настроек
local function CreateGroup(title)
    local frame = Instance.new("Frame")
    frame.BackgroundTransparency = 1
    frame.Parent = Scroll
    
    local txt = Instance.new("TextLabel")
    txt.Text = title
    txt.Font = Enum.Font.GothamBold
    txt.TextColor3 = Colors.Gray
    txt.TextSize = 11
    txt.Size = UDim2.new(1,0,0,20)
    txt.BackgroundTransparency = 1
    txt.TextXAlignment = Enum.TextXAlignment.Left
    txt.Parent = frame
    
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 5)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = frame
    
    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 25)
    pad.Parent = frame
    
    return frame
end

-- Функция для создания элемента (кнопки или тогл)
local function CreateItem(parent, name, isToggle)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 30)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = parent
    
    local lab = Instance.new("TextLabel")
    lab.Text = name
    lab.TextColor3 = Colors.Gray
    lab.Font = Enum.Font.GothamMedium
    lab.TextSize = 13
    lab.BackgroundTransparency = 1
    lab.Size = UDim2.new(0, 150, 1, 0)
    lab.TextXAlignment = Enum.TextXAlignment.Left
    lab.Parent = btn
    
    if isToggle then
        local toggleBg = Instance.new("Frame")
        toggleBg.Size = UDim2.new(0, 30, 0, 16)
        toggleBg.Position = UDim2.new(1, -30, 0.5, -8)
        toggleBg.BackgroundColor3 = Color3.fromRGB(40,40,50)
        toggleBg.Parent = btn
        AddCorner(toggleBg, 8)
        
        local dot = Instance.new("Frame")
        dot.Size = UDim2.new(0, 12, 0, 12)
        dot.Position = UDim2.new(0, 2, 0.5, -6)
        dot.BackgroundColor3 = Color3.fromRGB(150,150,150)
        dot.Parent = toggleBg
        AddCorner(dot, 10)
        
        local on = false
        btn.MouseButton1Click:Connect(function()
            on = not on
            if on then
                TweenService:Create(toggleBg, TweenInfo.new(0.2), {BackgroundColor3 = Colors.Blue}):Play()
                TweenService:Create(dot, TweenInfo.new(0.2), {Position = UDim2.new(1, -14, 0.5, -6), BackgroundColor3 = Colors.White}):Play()
                lab.TextColor3 = Colors.White
            else
                TweenService:Create(toggleBg, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(40,40,50)}):Play()
                TweenService:Create(dot, TweenInfo.new(0.2), {Position = UDim2.new(0, 2, 0.5, -6), BackgroundColor3 = Color3.fromRGB(150,150,150)}):Play()
                lab.TextColor3 = Colors.Gray
            end
        end)
    else
        local arrow = Instance.new("TextLabel")
        arrow.Text = ">"
        arrow.TextColor3 = Colors.Gray
        arrow.BackgroundTransparency = 1
        arrow.Position = UDim2.new(1, -20, 0, 0)
        arrow.Size = UDim2.new(0, 20, 1, 0)
        arrow.Parent = btn
    end
end

-- ЗАПОЛНЯЕМ МЕНЮ (как на фото)
local G_View = CreateGroup("VIEW")
CreateItem(G_View, "View Options", false)
CreateItem(G_View, "Scope Options", false)

local G_Hud = CreateGroup("HUD")
CreateItem(G_Hud, "Radar", true)
CreateItem(G_Hud, "Preserve Killfeed", true)
CreateItem(G_Hud, "Scoreboard", false)

local G_Esp = CreateGroup("WORLD ESP")
CreateItem(G_Esp, "Bomb", false)
CreateItem(G_Esp, "Weapons", false)

local G_Misc = CreateGroup("MISCELLANEOUS")
CreateItem(G_Misc, "Nightmode", true)
CreateItem(G_Misc, "Hitsound", true)

-- ===========================
-- ЛОГИКА ЗАПУСКА
-- ===========================
LoadBtn.MouseButton1Click:Connect(function()
    -- Анимация перехода
    TweenService:Create(LoadBtn, TweenInfo.new(0.1), {BackgroundColor3 = Colors.Blue}):Play()
    wait(0.2)
    Loader.Visible = false
    Main.Visible = true
    
    -- Анимация появления меню
    Main.BackgroundTransparency = 1
    TweenService:Create(Main, TweenInfo.new(0.5), {BackgroundTransparency = 0}):Play()
end)

-- Кнопка Insert для скрытия
UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.Insert then
        Main.Visible = not Main.Visible
    end
end)
