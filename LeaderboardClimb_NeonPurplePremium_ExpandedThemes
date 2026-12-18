local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local Event = game:GetService("ReplicatedStorage")
    :WaitForChild("ClimbRemotes")
    :WaitForChild("Action")
local eggs = {
    "beach", "top80", "top90", "meadow",
    "candy", "frost", "lava", "cosmic",
    "cloud", "desert", "mushroom", "reef", "coral"
}
local selectedEgg = "top90"
local hatchDelay = 0.1
local walkSpeed = 16
local flySpeed = 50
local running = false
local flying = false
local vertical = 0
local spinbot = false
local spinConnection
local showBoxes = false
local showChams = false
local showNames = false
local showHealth = false
local visualObjects = {}
local gui = Instance.new("ScreenGui")
gui.Name = "AutoHatch"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local purple = Color3.fromRGB(155, 45, 255)
local dark = Color3.fromRGB(19, 16, 30)
local panelColor = Color3.fromRGB(32, 26, 48)
local white = Color3.fromRGB(255,255,255)
local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
end
local function button(parent, name, size, pos)
    local b = Instance.new("TextButton")
    b.Name = name
    b.Size = size
    b.Position = pos
    b.BackgroundColor3 = panelColor
    b.TextColor3 = white
    b.TextSize = 15
    b.Font = Enum.Font.GothamBold
    b.Text = name
    b.Parent = parent
    corner(b, 9)
    return b
end
local function label(parent, name, text, size, pos)
    local l = Instance.new("TextLabel")
    l.Name = name
    l.Size = size
    l.Position = pos
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = white
    l.TextSize = 16
    l.Font = Enum.Font.GothamBold
    l.Parent = parent
    return l
end
local frame -- forward declaration used by the key submit callback
local ACCESS_KEY = "Free-3A8Vz9y32xQ"
local keyFrame = Instance.new("Frame")
keyFrame.Name = "KeyGate"
keyFrame.Size = UDim2.fromOffset(360, 235)
keyFrame.Position = UDim2.new(0.5, -180, 0.5, -117)
keyFrame.BackgroundColor3 = dark
keyFrame.BorderSizePixel = 0
keyFrame.Parent = gui
corner(keyFrame, 16)
local keyStroke = Instance.new("UIStroke")
keyStroke.Color = purple
keyStroke.Thickness = 2
keyStroke.Parent = keyFrame
local keyTitle = label(keyFrame, "KeyTitle", "👑  LEADERBOARD CLIMB",
    UDim2.new(1, -24, 0, 42), UDim2.fromOffset(12, 18))
keyTitle.TextSize = 21
local keySubtitle = label(keyFrame, "KeySubtitle", "ENTER YOUR ACCESS KEY",
    UDim2.new(1, -24, 0, 25), UDim2.fromOffset(12, 65))
keySubtitle.TextSize = 13
keySubtitle.TextColor3 = Color3.fromRGB(190, 175, 215)
local keyBox = Instance.new("TextBox")
keyBox.Name = "KeyInput"
keyBox.Size = UDim2.new(1, -40, 0, 42)
keyBox.Position = UDim2.fromOffset(20, 100)
keyBox.BackgroundColor3 = panelColor
keyBox.TextColor3 = white
keyBox.PlaceholderColor3 = Color3.fromRGB(155, 145, 170)
keyBox.PlaceholderText = "Enter key here..."
keyBox.Text = ""
keyBox.ClearTextOnFocus = false
keyBox.TextSize = 15
keyBox.Font = Enum.Font.Gotham
keyBox.Parent = keyFrame
corner(keyBox, 9)
local enterKey = button(keyFrame, "ENTER",
    UDim2.new(1, -40, 0, 40), UDim2.fromOffset(20, 153))
enterKey.BackgroundColor3 = purple
local keyStatus = label(keyFrame, "KeyStatus", "",
    UDim2.new(1, -24, 0, 22), UDim2.fromOffset(12, 195))
keyStatus.TextSize = 12
keyStatus.TextColor3 = Color3.fromRGB(255, 105, 125)
local function submitKey()
    if keyBox.Text == ACCESS_KEY then
        keyStatus.TextColor3 = Color3.fromRGB(90, 220, 145)
        keyStatus.Text = "KEY ACCEPTED"
        keyFrame:Destroy()
        frame.Visible = true
    else
        keyStatus.TextColor3 = Color3.fromRGB(255, 105, 125)
        keyStatus.Text = "INVALID KEY - TRY AGAIN"
        keyBox.Text = ""
    end
end
enterKey.MouseButton1Click:Connect(submitKey)
keyBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        submitKey()
    end
end)
frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(620, 500)
frame.Position = UDim2.new(0.5,-310,0.5,-250)
frame.BackgroundColor3 = dark
frame.BorderSizePixel = 0
frame.Active = true
frame.Visible = false
frame.Parent = gui
corner(frame, 16)
local stroke = Instance.new("UIStroke")
stroke.Color = purple
stroke.Thickness = 2
stroke.Parent = frame
local title = label(frame, "Title", "👑  LEADERBOARD CLIMB  •  PREMIUM",
    UDim2.new(1,-65,0,55), UDim2.fromOffset(14,0))
title.TextSize = 24
title.TextXAlignment = Enum.TextXAlignment.Left
local close = button(frame,"X",UDim2.fromOffset(38,38),
    UDim2.new(1,-48,0,9))
close.BackgroundColor3 = Color3.fromRGB(105,30,180)
local reopen = button(gui, "OPEN MENU",
    UDim2.fromOffset(125,40), UDim2.new(0,15,0.5,-20))
reopen.BackgroundColor3 = purple
reopen.Visible = false
reopen.Active = true
close.MouseButton1Click:Connect(function()
    frame.Visible = false
    reopen.Visible = true
end)
reopen.MouseButton1Click:Connect(function()
    frame.Visible = true
    reopen.Visible = false
end)
local dragging = false
local dragStart
local startPosition
title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = frame.Position
    end
end)
UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)
UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
local sidebar = Instance.new("Frame")
sidebar.Name = "Sidebar"
sidebar.Size = UDim2.new(0,112,1,-72)
sidebar.Position = UDim2.fromOffset(12,60)
sidebar.BackgroundColor3 = panelColor
sidebar.BorderSizePixel = 0
sidebar.Parent = frame
corner(sidebar,12)
local function sideTab(name, y)
    local b = button(sidebar,name,UDim2.new(1,-12,0,39),UDim2.fromOffset(6,y))
    b.TextSize = 12
    return b
end
local hatchTab = sideTab("HATCH",8)
local moveTab = sideTab("MOVE",53)
local visualTab = sideTab("VISUAL",98)
local autoClickTab = sideTab("AUTO CLICK",143)
local configTab = sideTab("CONFIG",188)
local themeTab = sideTab("THEME",233)
local creditsTab = sideTab("CREDITS",278)
hatchTab.BackgroundColor3 = purple
local function makePage(name)
    local page = Instance.new("Frame")
    page.Name = name
    page.Size = UDim2.new(1,-148,1,-72)
    page.Position = UDim2.fromOffset(136,60)
    page.BackgroundTransparency = 1
    page.Parent = frame
    return page
end
local hatchPage = makePage("HatchPage")
local movePage = makePage("MovePage")
movePage.Visible = false
local visualPage = makePage("VisualPage")
visualPage.Visible = false
local autoClickPage = makePage("AutoClickPage")
autoClickPage.Visible = false
local configPage = makePage("ConfigPage")
configPage.Visible = false
local themePage = makePage("ThemePage")
themePage.Visible = false
local creditsPage = makePage("CreditsPage")
creditsPage.Visible = false
local pages = {
    hatch = hatchPage, move = movePage, visual = visualPage,
    autoclick = autoClickPage, config = configPage, theme = themePage, credits = creditsPage
}
local tabs = {
    hatch = hatchTab, move = moveTab, visual = visualTab,
    autoclick = autoClickTab, config = configTab, theme = themeTab, credits = creditsTab
}
local currentTab = "hatch"
local function selectTab(which)
    currentTab = which
    for key,page in pairs(pages) do page.Visible = key == which end
    for key,tab in pairs(tabs) do tab.BackgroundColor3 = key == which and purple or panelColor end
end
for key,tab in pairs(tabs) do
    tab.MouseButton1Click:Connect(function() selectTab(key) end)
end
label(creditsPage,"CreditsTitle","CREDITS",
    UDim2.new(1,0,0,40),UDim2.fromOffset(5,35))
local creatorLabel = label(creditsPage,"CreatorName","Made by cooper2379cWD8",
    UDim2.new(1,-10,0,55),UDim2.fromOffset(5,90))
creatorLabel.TextSize = 21
creatorLabel.TextColor3 = purple
creatorLabel.TextWrapped = true
label(hatchPage,"EggLabel","EGG SELECTION",
    UDim2.new(1,0,0,30),UDim2.fromOffset(5,0))
local eggButton = button(hatchPage,"Egg: TOP90 ▼",
    UDim2.new(1,-10,0,42),UDim2.fromOffset(5,35))
local dropdown = Instance.new("ScrollingFrame")
dropdown.Size = UDim2.new(1,-10,0,0)
dropdown.Position = UDim2.fromOffset(5,80)
dropdown.BackgroundColor3 = panelColor
dropdown.BorderSizePixel = 0
dropdown.ScrollBarThickness = 5
dropdown.Visible = false
dropdown.ZIndex = 5
dropdown.Parent = hatchPage
corner(dropdown,8)
local eggLayout = Instance.new("UIListLayout")
eggLayout.Parent = dropdown
eggLayout.Padding = UDim.new(0,3)
for _,egg in ipairs(eggs) do
    local option = button(dropdown,egg:upper(),
        UDim2.new(1,-8,0,32),UDim2.new())
    option.ZIndex = 6
    option.MouseButton1Click:Connect(function()
        selectedEgg = egg
        eggButton.Text = "Egg: "..egg:upper().." ▼"
        dropdown.Visible = false
        dropdown.Size = UDim2.new(1,-10,0,0)
    end)
end
eggLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    dropdown.CanvasSize = UDim2.fromOffset(
        0,eggLayout.AbsoluteContentSize.Y
    )
end)
eggButton.MouseButton1Click:Connect(function()
    dropdown.Visible = not dropdown.Visible
    dropdown.Size = dropdown.Visible
        and UDim2.new(1,-10,0,125)
        or UDim2.new(1,-10,0,0)
end)
label(hatchPage,"SpeedLabel","HATCH DELAY: 0.10s",
    UDim2.new(1,0,0,30),UDim2.fromOffset(5,175))
local slower = button(hatchPage,"-",
    UDim2.fromOffset(65,35),UDim2.fromOffset(75,210))
local faster = button(hatchPage,"+",
    UDim2.fromOffset(65,35),UDim2.fromOffset(230,210))
local speedLabel = hatchPage.SpeedLabel
local function updateHatchSpeed()
    speedLabel.Text = "HATCH DELAY: "..string.format("%.2f",hatchDelay).."s"
end
slower.MouseButton1Click:Connect(function()
    hatchDelay = math.min(3,hatchDelay + 0.05)
    updateHatchSpeed()
end)
faster.MouseButton1Click:Connect(function()
    hatchDelay = math.max(0.05,hatchDelay - 0.05)
    updateHatchSpeed()
end)
local start = button(hatchPage,"START AUTO HATCH",
    UDim2.new(1,-10,0,45),UDim2.fromOffset(5,260))
start.BackgroundColor3 = purple
start.MouseButton1Click:Connect(function()
    running = not running
    if running then
        start.Text = "STOP AUTO HATCH"
        start.BackgroundColor3 = Color3.fromRGB(190,45,65)
        task.spawn(function()
            while running do
                local success, err = pcall(function()
                    Event:InvokeServer("hatch",selectedEgg,3)
                end)
                if not success then
                    warn("Hatch error:",err)
                    running = false
                    break
                end
                task.wait(hatchDelay)
            end
            start.Text = "START AUTO HATCH"
            start.BackgroundColor3 = purple
        end)
    else
        start.Text = "START AUTO HATCH"
        start.BackgroundColor3 = purple
    end
end)
label(movePage,"MoveTitle","MOVEMENT SETTINGS",
    UDim2.new(1,0,0,30),UDim2.fromOffset(5,0))
label(movePage,"WalkLabel","WALK SPEED: 16",
    UDim2.new(1,0,0,30),UDim2.fromOffset(5,35))
local minus = button(movePage,"-",
    UDim2.fromOffset(65,36),UDim2.fromOffset(75,68))
local plus = button(movePage,"+",
    UDim2.fromOffset(65,36),UDim2.fromOffset(230,68))
label(movePage,"FlySpeedLabel","FLY SPEED: 50",
    UDim2.new(1,0,0,30),UDim2.fromOffset(5,112))
local flySlower = button(movePage,"-",
    UDim2.fromOffset(65,34),UDim2.fromOffset(75,145))
local flyFaster = button(movePage,"+",
    UDim2.fromOffset(65,34),UDim2.fromOffset(230,145))
local function applySpeed()
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.WalkSpeed = walkSpeed
    end
    movePage.WalkLabel.Text = "WALK SPEED: "..walkSpeed
end
minus.MouseButton1Click:Connect(function()
    walkSpeed = math.max(0,walkSpeed - 2)
    applySpeed()
end)
plus.MouseButton1Click:Connect(function()
    walkSpeed = math.min(100,walkSpeed + 2)
    applySpeed()
end)
local function updateFlySpeed()
    movePage.FlySpeedLabel.Text = "FLY SPEED: "..flySpeed
end
flySlower.MouseButton1Click:Connect(function()
    flySpeed = math.max(10, flySpeed - 5)
    updateFlySpeed()
end)
flyFaster.MouseButton1Click:Connect(function()
    flySpeed = math.min(150, flySpeed + 5)
    updateFlySpeed()
end)
local flyButton = button(movePage,"FLY: OFF",
    UDim2.new(1,-10,0,42),UDim2.fromOffset(5,195))
flyButton.BackgroundColor3 = purple
local upButton = button(movePage,"FLY UP",
    UDim2.fromOffset(145,36),UDim2.fromOffset(45,250))
local downButton = button(movePage,"FLY DOWN",
    UDim2.fromOffset(145,36),UDim2.fromOffset(205,250))
upButton.Visible = false
downButton.Visible = false
local bodyVelocity
local bodyGyro
local flyConnection
local function stopFly()
    flying = false
    vertical = 0
    if flyConnection then
        flyConnection:Disconnect()
        flyConnection = nil
    end
    if bodyVelocity then
        bodyVelocity:Destroy()
        bodyVelocity = nil
    end
    if bodyGyro then
        bodyGyro:Destroy()
        bodyGyro = nil
    end
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.PlatformStand = false
        humanoid.AutoRotate = true
    end
    flyButton.Text = "FLY: OFF"
    flyButton.BackgroundColor3 = purple
    upButton.Visible = false
    downButton.Visible = false
end
local function startFly()
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root then return end
    flying = true
    humanoid.AutoRotate = false
    bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.MaxForce = Vector3.new(1e6,1e6,1e6)
    bodyVelocity.Velocity = Vector3.zero
    bodyVelocity.Parent = root
    bodyGyro = Instance.new("BodyGyro")
    bodyGyro.MaxTorque = Vector3.new(1e6,1e6,1e6)
    bodyGyro.P = 10000
    bodyGyro.Parent = root
    flyButton.Text = "FLY: ON"
    flyButton.BackgroundColor3 = Color3.fromRGB(35,175,100)
    upButton.Visible = true
    downButton.Visible = true
    flyConnection = RunService.RenderStepped:Connect(function()
        if not flying or not root.Parent then
            stopFly()
            return
        end
        local camera = workspace.CurrentCamera
        local direction = humanoid.MoveDirection
        bodyVelocity.Velocity =
            direction * flySpeed +
            Vector3.new(0,vertical * flySpeed,0)
        bodyGyro.CFrame = camera.CFrame
    end)
end
flyButton.MouseButton1Click:Connect(function()
    if flying then
        stopFly()
    else
        startFly()
    end
end)
upButton.MouseButton1Click:Connect(function()
    vertical = vertical == 1 and 0 or 1
    upButton.BackgroundColor3 = vertical == 1 and purple or panelColor
    downButton.BackgroundColor3 = panelColor
end)
downButton.MouseButton1Click:Connect(function()
    vertical = vertical == -1 and 0 or -1
    downButton.BackgroundColor3 = vertical == -1 and purple or panelColor
    upButton.BackgroundColor3 = panelColor
end)
local spinButton = button(movePage,"SPINBOT: OFF",
    UDim2.new(1,-10,0,40),UDim2.fromOffset(5,300))
spinButton.BackgroundColor3 = purple
local function stopSpinbot()
    spinbot = false
    if spinConnection then
        spinConnection:Disconnect()
        spinConnection = nil
    end
    spinButton.Text = "SPINBOT: OFF"
    spinButton.BackgroundColor3 = purple
end
local function startSpinbot()
    if spinConnection then
        spinConnection:Disconnect()
        spinConnection = nil
    end
    spinbot = true
    spinButton.Text = "SPINBOT: ON"
    spinButton.BackgroundColor3 = Color3.fromRGB(35,175,100)
    spinConnection = RunService.RenderStepped:Connect(function(dt)
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not root then return end
        root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(900) * dt, 0)
    end)
end
spinButton.MouseButton1Click:Connect(function()
    if spinbot then
        stopSpinbot()
    else
        startSpinbot()
    end
end)
label(visualPage,"VisualTitle","PLAYER VISUALS",
    UDim2.new(1,0,0,30),UDim2.fromOffset(5,0))
local boxesButton = button(visualPage,"PLAYER BOXES: OFF",
    UDim2.new(1,-10,0,45),UDim2.fromOffset(5,50))
boxesButton.BackgroundColor3 = purple
local chamsButton = button(visualPage,"CHAMS: OFF",
    UDim2.new(1,-10,0,45),UDim2.fromOffset(5,110))
chamsButton.BackgroundColor3 = purple
local namesButton = button(visualPage,"PLAYER NAMES: OFF",
    UDim2.new(1,-10,0,42),UDim2.fromOffset(5,170))
namesButton.BackgroundColor3 = purple
local healthButton = button(visualPage,"HEALTH DISPLAY: OFF",
    UDim2.new(1,-10,0,42),UDim2.fromOffset(5,225))
healthButton.BackgroundColor3 = purple
label(visualPage,"VisualNote",
    "Local visual overlays: boxes, highlights, names and health.",
    UDim2.new(1,-10,0,45),UDim2.fromOffset(5,280))
local function clearPlayerVisuals(target)
    local entry = visualObjects[target]
    if not entry then return end
    if entry.box then entry.box:Destroy() end
    if entry.highlight then entry.highlight:Destroy() end
    if entry.tag then entry.tag:Destroy() end
    visualObjects[target] = nil
end
local function refreshPlayerVisual(target)
    if target == player then return end
    clearPlayerVisuals(target)
    local character = target.Character
    if not character then return end
    local entry = {}
    visualObjects[target] = entry
    if showBoxes then
        local root = character:FindFirstChild("HumanoidRootPart")
        if root then
            local box = Instance.new("BoxHandleAdornment")
            box.Name = "LocalPlayerBox"
            box.Adornee = root
            box.Size = Vector3.new(4, 6, 2)
            box.AlwaysOnTop = true
            box.ZIndex = 5
            box.Transparency = 0.35
            box.Color3 = Color3.fromRGB(190, 80, 255)
            box.Parent = root
            entry.box = box
        end
    end
    if showChams then
        local highlight = Instance.new("Highlight")
        highlight.Name = "LocalPlayerChams"
        highlight.Adornee = character
        highlight.FillColor = Color3.fromRGB(155, 45, 255)
        highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
        highlight.FillTransparency = 0.45
        highlight.OutlineTransparency = 0
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.Parent = character
        entry.highlight = highlight
    end
    if showNames or showHealth then
        local head = character:FindFirstChild("Head")
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if head then
            local tag = Instance.new("BillboardGui")
            tag.Name = "LocalPlayerInfoTag"
            tag.Adornee = head
            tag.Size = UDim2.fromOffset(170, 34)
            tag.StudsOffset = Vector3.new(0, 2.5, 0)
            tag.AlwaysOnTop = true
            tag.Parent = head
            local text = Instance.new("TextLabel")
            text.Size = UDim2.fromScale(1, 1)
            text.BackgroundTransparency = 1
            text.TextColor3 = Color3.fromRGB(255, 255, 255)
            text.TextStrokeTransparency = 0.25
            text.Font = Enum.Font.GothamBold
            text.TextScaled = true
            text.Parent = tag
            local parts = {}
            if showNames then table.insert(parts, target.DisplayName) end
            if showHealth and humanoid then
                table.insert(parts, "HP "..math.floor(humanoid.Health).."/"..math.floor(humanoid.MaxHealth))
            end
            text.Text = table.concat(parts, "  •  ")
            entry.tag = tag
        end
    end
end
local function refreshAllVisuals()
    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= player then
            refreshPlayerVisual(target)
        end
    end
end
boxesButton.MouseButton1Click:Connect(function()
    showBoxes = not showBoxes
    boxesButton.Text = showBoxes and "PLAYER BOXES: ON" or "PLAYER BOXES: OFF"
    boxesButton.BackgroundColor3 = showBoxes and Color3.fromRGB(35,175,100) or purple
    refreshAllVisuals()
end)
chamsButton.MouseButton1Click:Connect(function()
    showChams = not showChams
    chamsButton.Text = showChams and "CHAMS: ON" or "CHAMS: OFF"
    chamsButton.BackgroundColor3 = showChams and Color3.fromRGB(35,175,100) or purple
    refreshAllVisuals()
end)
namesButton.MouseButton1Click:Connect(function()
    showNames = not showNames
    namesButton.Text = showNames and "PLAYER NAMES: ON" or "PLAYER NAMES: OFF"
    namesButton.BackgroundColor3 = showNames and Color3.fromRGB(35,175,100) or purple
    refreshAllVisuals()
end)
healthButton.MouseButton1Click:Connect(function()
    showHealth = not showHealth
    healthButton.Text = showHealth and "HEALTH DISPLAY: ON" or "HEALTH DISPLAY: OFF"
    healthButton.BackgroundColor3 = showHealth and Color3.fromRGB(35,175,100) or purple
    refreshAllVisuals()
end)
Players.PlayerAdded:Connect(function(target)
    target.CharacterAdded:Connect(function()
        task.wait(0.5)
        refreshPlayerVisual(target)
    end)
end)
Players.PlayerRemoving:Connect(function(target)
    clearPlayerVisuals(target)
end)
for _, target in ipairs(Players:GetPlayers()) do
    if target ~= player then
        target.CharacterAdded:Connect(function()
            task.wait(0.5)
            refreshPlayerVisual(target)
        end)
        refreshPlayerVisual(target)
    end
end
label(autoClickPage,"AutoClickTitle","CENTER SCREEN AUTO CLICK",
    UDim2.new(1,0,0,32),UDim2.fromOffset(5,5))
local clickDelay = 0.25
local clickRunning = false
local clickDelayLabel = label(autoClickPage,"ClickDelayLabel","CLICK DELAY: 0.25s",
    UDim2.new(1,0,0,28),UDim2.fromOffset(5,52))
local slowerClick = button(autoClickPage,"SLOWER",UDim2.fromOffset(125,38),UDim2.fromOffset(5,90))
local fasterClick = button(autoClickPage,"FASTER",UDim2.fromOffset(125,38),UDim2.fromOffset(140,90))
local clickToggle = button(autoClickPage,"START AUTO CLICK",UDim2.new(1,-10,0,44),UDim2.fromOffset(5,150))
clickToggle.BackgroundColor3 = purple
local function updateClickDelay() clickDelayLabel.Text = "CLICK DELAY: "..string.format("%.2f",clickDelay).."s" end
slowerClick.MouseButton1Click:Connect(function() clickDelay = math.min(2,clickDelay + 0.05); updateClickDelay() end)
fasterClick.MouseButton1Click:Connect(function() clickDelay = math.max(0.05,clickDelay - 0.05); updateClickDelay() end)
clickToggle.MouseButton1Click:Connect(function()
    clickRunning = not clickRunning
    clickToggle.Text = clickRunning and "STOP AUTO CLICK" or "START AUTO CLICK"
    clickToggle.BackgroundColor3 = clickRunning and Color3.fromRGB(190,45,65) or purple
    if clickRunning then task.spawn(function()
        while clickRunning do
            if type(mouse1click) == "function" then mouse1click() else warn("This executor does not expose mouse1click()."); clickRunning = false; break end
            task.wait(clickDelay)
        end
        clickToggle.Text = "START AUTO CLICK"; clickToggle.BackgroundColor3 = purple
    end) end
end)
label(autoClickPage,"AutoClickNote","Uses the executor's mouse click function when available.",
    UDim2.new(1,-10,0,42),UDim2.fromOffset(5,210)).TextWrapped = true
label(configPage,"ConfigTitle","CONFIG MANAGER",UDim2.new(1,0,0,32),UDim2.fromOffset(5,5))
local configName = Instance.new("TextBox")
configName.Size = UDim2.new(1,-10,0,40); configName.Position = UDim2.fromOffset(5,48)
configName.BackgroundColor3 = panelColor; configName.TextColor3 = white
configName.PlaceholderText = "Config name"; configName.Text = "default"
configName.ClearTextOnFocus = false; configName.Font = Enum.Font.Gotham; configName.TextSize = 14
configName.Parent = configPage; corner(configName,9)
local configStatus = label(configPage,"ConfigStatus","Configs are stored locally when file APIs are available.",
    UDim2.new(1,-10,0,42),UDim2.fromOffset(5,185))
configStatus.TextWrapped = true; configStatus.TextSize = 12
local saveConfig = button(configPage,"SAVE",UDim2.new(0.32,-5,0,40),UDim2.fromOffset(5,103))
local loadConfig = button(configPage,"LOAD",UDim2.new(0.32,-5,0,40),UDim2.fromOffset(155,103))
local deleteConfig = button(configPage,"DELETE",UDim2.new(0.32,-5,0,40),UDim2.fromOffset(305,103))
local function configPath()
    local name = configName.Text:gsub("[^%w_%-]", "")
    if name == "" then name = "default" end
    return "LeaderboardClimb/"..name..".json"
end
local function setConfigStatus(msg) configStatus.Text = msg end
saveConfig.MouseButton1Click:Connect(function()
    if type(writefile) ~= "function" or type(makefolder) ~= "function" then setConfigStatus("Executor file APIs are unavailable."); return end
    pcall(makefolder,"LeaderboardClimb")
    local data = {egg=selectedEgg,hatchDelay=hatchDelay,walkSpeed=walkSpeed,clickDelay=clickDelay}
    local ok,err = pcall(function() writefile(configPath(),game:GetService("HttpService"):JSONEncode(data)) end)
    setConfigStatus(ok and "Config saved: "..configName.Text or "Save failed: "..tostring(err))
end)
loadConfig.MouseButton1Click:Connect(function()
    if type(readfile) ~= "function" or type(isfile) ~= "function" or not isfile(configPath()) then setConfigStatus("Config not found or file APIs unavailable."); return end
    local ok,data = pcall(function() return game:GetService("HttpService"):JSONDecode(readfile(configPath())) end)
    if not ok or type(data) ~= "table" then setConfigStatus("Could not read config."); return end
    if type(data.egg)=="string" then selectedEgg=data.egg; eggButton.Text="Egg: "..selectedEgg:upper().." ▼" end
    if type(data.hatchDelay)=="number" then hatchDelay=math.clamp(data.hatchDelay,0.05,3); updateHatchSpeed() end
    if type(data.walkSpeed)=="number" then walkSpeed=math.clamp(data.walkSpeed,0,100); applySpeed() end
    if type(data.clickDelay)=="number" then clickDelay=math.clamp(data.clickDelay,0.05,2); updateClickDelay() end
    setConfigStatus("Config loaded: "..configName.Text)
end)
deleteConfig.MouseButton1Click:Connect(function()
    if type(delfile) ~= "function" or type(isfile) ~= "function" or not isfile(configPath()) then setConfigStatus("Config not found or delete API unavailable."); return end
    local ok = pcall(delfile,configPath()); setConfigStatus(ok and "Config deleted." or "Delete failed.")
end)
label(themePage,"ThemeTitle","CHOOSE YOUR DESIGN",UDim2.new(1,0,0,32),UDim2.fromOffset(5,5))
local themeHint = label(themePage,"ThemeHint","Choose one of the four reference styles.",
    UDim2.new(1,-10,0,30),UDim2.fromOffset(5,35))
themeHint.TextSize = 12
local themePresets = {
    {name="NEON PURPLE (PREMIUM)", accent=Color3.fromRGB(175,55,255), panel=Color3.fromRGB(38,27,58), base=Color3.fromRGB(17,12,29), text=Color3.fromRGB(255,255,255), radius=10, stroke=2},
    {name="MODERN DARK (CLEAN)", accent=Color3.fromRGB(35,132,255), panel=Color3.fromRGB(29,47,68), base=Color3.fromRGB(12,24,40), text=Color3.fromRGB(242,247,255), radius=7, stroke=1},
    {name="LIGHT MINIMAL (FRESH)", accent=Color3.fromRGB(119,66,235), panel=Color3.fromRGB(225,220,245), base=Color3.fromRGB(246,243,253), text=Color3.fromRGB(35,25,68), radius=12, stroke=1},
    {name="FUTURISTIC TEAL (BOLD)", accent=Color3.fromRGB(0,235,220), panel=Color3.fromRGB(10,48,56), base=Color3.fromRGB(4,19,27), text=Color3.fromRGB(225,255,253), radius=6, stroke=3}
}
local themeButtons = {}
local function applyTheme(preset)
    purple = preset.accent
    panelColor = preset.panel
    dark = preset.base
    white = preset.text
    frame.BackgroundColor3 = dark
    stroke.Color = purple
    stroke.Thickness = preset.stroke
    sidebar.BackgroundColor3 = panelColor
    for _,obj in ipairs(gui:GetDescendants()) do
        if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
            obj.TextColor3 = white
        end
        if obj:IsA("Frame") and obj ~= frame and obj ~= keyFrame then
            if obj == sidebar or obj:IsDescendantOf(sidebar) then
                if obj:IsA("Frame") then obj.BackgroundColor3 = panelColor end
            end
        end
        if obj:IsA("TextButton") and obj ~= close and obj ~= reopen then
            if obj.BackgroundColor3 ~= Color3.fromRGB(35,175,100)
            and obj.BackgroundColor3 ~= Color3.fromRGB(190,45,65) then
                obj.BackgroundColor3 = panelColor
            end
        end
        if obj:IsA("UICorner") then
            obj.CornerRadius = UDim.new(0, preset.radius)
        end
    end
    keyFrame.BackgroundColor3 = dark
    keyStroke.Color = purple
    keyBox.BackgroundColor3 = panelColor
    close.BackgroundColor3 = panelColor
    reopen.BackgroundColor3 = purple
    for key,tab in pairs(tabs) do
        tab.BackgroundColor3 = key == currentTab and purple or panelColor
    end
    for _,entry in pairs(visualObjects) do
        if entry.highlight then
            entry.highlight.FillColor = purple
        end
        if entry.box then
            entry.box.Color3 = purple
        end
    end
    for _,themeButton in ipairs(themeButtons) do
        themeButton.BackgroundColor3 = panelColor
    end
end
for index,preset in ipairs(themePresets) do
    local themeButton = button(themePage,preset.name,
        UDim2.new(1,-10,0,48),UDim2.fromOffset(5,72+(index-1)*58))
    themeButton.TextSize = 13
    themeButton.BackgroundColor3 = preset.panel
    themeButtons[index] = themeButton
    themeButton.MouseButton1Click:Connect(function()
        applyTheme(preset)
    end)
end
player.CharacterAdded:Connect(function()
    stopFly()
    task.wait(0.5)
    applySpeed()
end)
applySpeed()
