local CONFIG = {
    main = "A_theglitchtco6"
}

local Players          = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService   = game:GetService("TextChatService")
local StarterGui        = game:GetService("StarterGui")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui          = game:GetService("CoreGui")
local Lighting         = game:GetService("Lighting")

local lp = Players.LocalPlayer

-- ANTI-LAG OPTIMIZATION SYSTEM --
local function applyAntiLag()
    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        Lighting.Brightness = 1

        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("PostEffect") or v:IsA("Atmosphere") or v:IsA("Sky") then
                v:Destroy()
            end
        end

        local function optimizeInstance(inst)
            if inst:IsA("BasePart") then
                inst.Material = Enum.Material.SmoothPlastic
                inst.Reflectance = 0
                inst.CastShadow = false
            elseif inst:IsA("Decal") or inst:IsA("Texture") then
                inst.Transparency = 1
            elseif inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Smoke") or inst:IsA("Fire") or inst:IsA("Sparkles") then
                inst.Enabled = false
            end
        end

        for _, v in ipairs(workspace:GetDescendants()) do
            optimizeInstance(v)
        end

        workspace.DescendantsCloned:Connect(function(v)
            optimizeInstance(v)
        end)
    end)
end

task.spawn(applyAntiLag)

local function notify(title, text)
    StarterGui:SetCore("SendNotification", {Title = title, Text = tostring(text), Duration = 5})
end

local function say(msg)
    pcall(function()
        local chan = TextChatService.TextChannels and TextChatService.TextChannels.RBXGeneral
        if chan then chan:SendAsync(msg) return end
        if ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents") then
            ReplicatedStorage.DefaultChatSystemChatEvents.SayMessageRequest:FireServer(msg, "All")
        end
    end)
end

local function getTime()
    local ls = lp:FindFirstChild("leaderstats")
    if ls then
        local t = ls:FindFirstChild("Time")
        if t and (t:IsA("IntValue") or t:IsA("NumberValue")) then
            return math.max(0, math.floor(t.Value))
        end
    end
    return 0
end

local function donate(amount)
    if amount <= 0 then return notify("Donate Fail", "0 time") end
    say(';donate "' .. CONFIG.main .. '" "' .. amount .. '"')
    notify("Donated", amount .. " to " .. CONFIG.main)
end

local autoEnabled = false
local autoInterval = 60
local autoThread = nil

local function toggleAuto(enable, interval)
    if autoThread then task.cancel(autoThread) autoThread = nil end
    autoEnabled = enable
    if enable then
        autoInterval = interval or autoInterval
        autoThread = task.spawn(function()
            while autoEnabled do donate(getTime()) task.wait(autoInterval) end
        end)
        notify("Auto Donate", "ON every " .. autoInterval .. "s")
    else
        notify("Auto Donate", "OFF")
    end
end

local hideConn = nil
local function toggleHide(on)
    if hideConn then hideConn:Disconnect() hideConn = nil end
    if on then
        hideConn = RunService.Stepped:Connect(function()
            local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
            if hrp then hrp.CFrame = CFrame.new(9999, 9999, 9999) end
        end)
        notify("Hide", "ON")
    else
        notify("Hide", "OFF")
    end
end

local function summon()
    local mainPlr = Players:FindFirstChild(CONFIG.main)
    if not mainPlr or not mainPlr.Character or not mainPlr.Character:FindFirstChild("HumanoidRootPart") then
        return notify("Summon", "Main not found")
    end
    toggleHide(false)
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if hrp then
        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        hrp.CFrame = mainPlr.Character.HumanoidRootPart.CFrame + Vector3.new(3, 0, 0)
        notify("Summon", "Teleported to " .. CONFIG.main)
    end
end

local flingConn = nil
local function findPlayer(query)
    if not query or query == "" then return nil end
    local q = query:lower()
    for _, p in ipairs(Players:GetPlayers()) do if p.Name:lower() == q then return p end end
    for _, p in ipairs(Players:GetPlayers()) do if (p.DisplayName or ""):lower() == q then return p end end
    for _, p in ipairs(Players:GetPlayers()) do if p.Name:lower():find(q, 1, true) then return p end end
    for _, p in ipairs(Players:GetPlayers()) do if (p.DisplayName or ""):lower():find(q, 1, true) then return p end end
    return nil
end

local function toggleFling(on, targetName)
    if flingConn then flingConn:Disconnect() flingConn = nil end
    if not on then
        local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        if hrp then hrp.AssemblyLinearVelocity = Vector3.new(0,0,0) hrp.AssemblyAngularVelocity = Vector3.new(0,0,0) end
        notify("Fling", "Stopped") return
    end
    local target = findPlayer(targetName)
    if not target then notify("Fling Error", "No player: " .. tostring(targetName)) return end
    flingConn = RunService.Heartbeat:Connect(function()
        local tHrp  = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
        local myHrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        local hum   = lp.Character and lp.Character:FindFirstChild("Humanoid")
        if not (myHrp and tHrp) then return end
        myHrp.CFrame = tHrp.CFrame * CFrame.new(math.random(-2,2), math.random(0,1), math.random(-2,2))
        myHrp.AssemblyAngularVelocity = Vector3.new(math.random(-900,900), math.random(-1800,1800), math.random(-900,900))
        local dir = tHrp.Position - myHrp.Position
        local flat = Vector3.new(dir.X, 0, dir.Z)
        local pushDir = (flat.Magnitude > 0.01) and flat.Unit or Vector3.new(1, 0, 0)
        tHrp.AssemblyLinearVelocity = pushDir * 2800 + Vector3.new(math.random(-200,200), math.random(600,1000), math.random(-200,200))
        if hum and hum:GetState() ~= Enum.HumanoidStateType.Jumping then hum.Jump = true end
    end)
    notify("Fling", "Flinging " .. target.Name)
end

local function getBotInfo()
    local botList = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Name ~= CONFIG.main then
            table.insert(botList, p.Name)
        end
    end
    table.sort(botList)
    
    local myIndex = 1
    for idx, name in ipairs(botList) do
        if name == lp.Name then
            myIndex = idx
            break
        end
    end
    return myIndex, #botList
end

-- SIDE-BY-SIDE LINE UP SYSTEM (3 STUDS SPACING, 12 STUDS BEHIND MAIN) --
local lineConn = nil
local function toggleLineUp(on)
    if lineConn then lineConn:Disconnect() lineConn = nil end
    if not on then return notify("Line Up", "OFF") end

    toggleHide(false)
    local mainPlr = Players:FindFirstChild(CONFIG.main)
    if not mainPlr or not mainPlr.Character or not mainPlr.Character:FindFirstChild("HumanoidRootPart") then
        return notify("Line Up Error", "Main not found")
    end

    local distanceBehind = 12
    local sideSpacing = 3.0 -- Spaced 3 studs apart horizontally

    lineConn = RunService.RenderStepped:Connect(function()
        local mainHrp = mainPlr.Character and mainPlr.Character:FindFirstChild("HumanoidRootPart")
        local myHrp   = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        if not (mainHrp and myHrp) then return end

        local myIndex, totalBots = getBotInfo()
        local sideOffset = (myIndex - (totalBots + 1) / 2) * sideSpacing
        local baseSpot = mainHrp.CFrame.Position - (mainHrp.CFrame.LookVector * distanceBehind)
        local targetPos = baseSpot + (mainHrp.CFrame.RightVector * sideOffset)
        local targetCFrame = CFrame.new(targetPos, targetPos + mainHrp.CFrame.LookVector)

        myHrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        myHrp.CFrame = targetCFrame
    end)
    
    notify("Line Up", "Side-by-side formation active 3 studs apart behind " .. CONFIG.main)
end

local circleConn = nil
local function toggleCircle(on, customRadius)
    if circleConn then circleConn:Disconnect() circleConn = nil end
    if not on then return notify("Circle", "OFF") end

    toggleHide(false)
    local mainPlr = Players:FindFirstChild(CONFIG.main)
    if not mainPlr or not mainPlr.Character or not mainPlr.Character:FindFirstChild("HumanoidRootPart") then
        return notify("Circle Error", "Main not found")
    end

    circleConn = RunService.RenderStepped:Connect(function()
        local mainHrp = mainPlr.Character and mainPlr.Character:FindFirstChild("HumanoidRootPart")
        local myHrp   = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        if not (mainHrp and myHrp) then return end

        local myIndex, totalBots = getBotInfo()
        local radius = customRadius or math.max(6, totalBots * 1.5)
        local angle = ((myIndex - 1) / math.max(1, totalBots)) * (math.pi * 2)

        local offsetX = math.cos(angle) * radius
        local offsetZ = math.sin(angle) * radius

        local circlePos = mainHrp.Position + Vector3.new(offsetX, 0, offsetZ)
        local targetCFrame = CFrame.new(circlePos, Vector3.new(mainHrp.Position.X, circlePos.Y, mainHrp.Position.Z))

        myHrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        myHrp.CFrame = targetCFrame
    end)

    notify("Circle", "Circle formation active around " .. CONFIG.main)
end

-- GROUND-LEVEL ORBIT SYSTEM --
local orbitConn = nil
local function toggleOrbit(on, customSpeed, customRadius)
    if orbitConn then orbitConn:Disconnect() orbitConn = nil end
    if not on then return notify("Orbit", "OFF") end

    toggleHide(false)
    local mainPlr = Players:FindFirstChild(CONFIG.main)
    if not mainPlr or not mainPlr.Character or not mainPlr.Character:FindFirstChild("HumanoidRootPart") then
        return notify("Orbit Error", "Main not found")
    end

    local speed = customSpeed or 2.5
    local groundHoverOffset = 0.5

    orbitConn = RunService.RenderStepped:Connect(function()
        local mainHrp = mainPlr.Character and mainPlr.Character:FindFirstChild("HumanoidRootPart")
        local myHrp   = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        if not (mainHrp and myHrp) then return end

        local myIndex, totalBots = getBotInfo()
        local radius = customRadius or math.max(6, totalBots * 1.5)
        
        local currentAngle = (tick() * speed) + (((myIndex - 1) / math.max(1, totalBots)) * (math.pi * 2))

        local offsetX = math.cos(currentAngle) * radius
        local offsetZ = math.sin(currentAngle) * radius

        local orbitPos = mainHrp.Position + Vector3.new(offsetX, groundHoverOffset, offsetZ)
        local targetCFrame = CFrame.new(orbitPos, Vector3.new(mainHrp.Position.X, orbitPos.Y, mainHrp.Position.Z))

        myHrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        myHrp.CFrame = targetCFrame
    end)

    notify("Orbit", "Ground-level orbit active around " .. CONFIG.main)
end

local function stopFormations()
    toggleLineUp(false)
    toggleCircle(false)
    toggleOrbit(false)
end

-- CLEAN COMMAND MENU GUI --
local function createCommandGui()
    if CoreGui:FindFirstChild("BotCmdGui") then
        CoreGui.BotCmdGui:Destroy()
    end

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "BotCmdGui"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = CoreGui

    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, 360, 0, 420)
    mainFrame.Position = UDim2.new(0.5, -180, 0.5, -210)
    mainFrame.BackgroundColor3 = Color3.fromRGB(24, 26, 32)
    mainFrame.BorderSizePixel = 0
    mainFrame.ClipsDescendants = true
    mainFrame.Parent = screenGui

    local uiCorner = Instance.new("UICorner")
    uiCorner.CornerRadius = UDim.new(0, 10)
    uiCorner.Parent = mainFrame

    local uiStroke = Instance.new("UIStroke")
    uiStroke.Color = Color3.fromRGB(60, 65, 80)
    uiStroke.Thickness = 1.5
    uiStroke.Parent = mainFrame

    -- Header Bar
    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 40)
    header.BackgroundColor3 = Color3.fromRGB(32, 35, 45)
    header.BorderSizePixel = 0
    header.Parent = mainFrame

    local headerCorner = Instance.new("UICorner")
    headerCorner.CornerRadius = UDim.new(0, 10)
    headerCorner.Parent = header

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -50, 1, 0)
    titleLabel.Position = UDim2.new(0, 12, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = "⚡ Bot Command Panel"
    titleLabel.TextColor3 = Color3.fromRGB(240, 240, 245)
    titleLabel.TextSize = 15
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = header

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 30, 0, 30)
    closeBtn.Position = UDim2.new(1, -35, 0, 5)
    closeBtn.BackgroundColor3 = Color3.fromRGB(220, 60, 60)
    closeBtn.Text = "✕"
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.TextSize = 14
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.Parent = header

    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0, 6)
    closeCorner.Parent = closeBtn

    closeBtn.MouseButton1Click:Connect(function()
        screenGui:Destroy()
    end)

    -- Make Frame Draggable
    local dragging, dragInput, dragStart, startPos
    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = mainFrame.Position
        end
    end)

    header.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    -- Commands List Container
    local scrollList = Instance.new("ScrollingFrame")
    scrollList.Size = UDim2.new(1, -20, 1, -55)
    scrollList.Position = UDim2.new(0, 10, 0, 48)
    scrollList.BackgroundTransparency = 1
    scrollList.BorderSizePixel = 0
    scrollList.ScrollBarThickness = 4
    scrollList.ScrollBarImageColor3 = Color3.fromRGB(80, 85, 105)
    scrollList.Parent = mainFrame

    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 6)
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Parent = scrollList

    local commandsData = {
        {cat = "DONATION", cmds = {
            {c = ".dall / .donateall", d = "Donates all current leaderstat time to main"},
            {c = ".adall [sec]", d = "Auto donates continuously at interval (e.g. .adall 30)"},
            {c = ".stopauto", d = "Stops auto donation loop"}
        }},
        {cat = "FORMATIONS & POSITIONS", cmds = {
            {c = ".lineup / .line", d = "Lines bots up side-by-side 3 studs apart behind main"},
            {c = ".unlineup", d = "Stops line-up formation"},
            {c = ".circle / .ring [rad]", d = "Surrounds main in static circle formation"},
            {c = ".uncircle", d = "Stops circle formation"},
            {c = ".orbit [spd] [rad]", d = "Orbits around main continuously at ground level"},
            {c = ".unorbit", d = "Stops ground-level orbit"}
        }},
        {cat = "MOVEMENT & UTILITY", cmds = {
            {c = ".hide", d = "Teleports bots far away out of sight"},
            {c = ".unhide / .show", d = "Stops hiding bots"},
            {c = ".summon", d = "Teleports bots directly next to main"},
            {c = ".fling [player]", d = "Continuously flings target player"},
            {c = ".stopfling", d = "Stops flinging target"},
            {c = ".say [msg] [amount]", d = "Repeats message given amount of times (e.g. .say hi 5)"}
        }}
    }

    for idx, category in ipairs(commandsData) do
        local catLabel = Instance.new("TextLabel")
        catLabel.Size = UDim2.new(1, 0, 0, 22)
        catLabel.BackgroundTransparency = 1
        catLabel.Text = "  " .. category.cat
        catLabel.TextColor3 = Color3.fromRGB(110, 180, 255)
        catLabel.TextSize = 11
        catLabel.Font = Enum.Font.GothamBold
        catLabel.TextXAlignment = Enum.TextXAlignment.Left
        catLabel.Parent = scrollList

        for _, item in ipairs(category.cmds) do
            local card = Instance.new("Frame")
            card.Size = UDim2.new(1, 0, 0, 42)
            card.BackgroundColor3 = Color3.fromRGB(34, 38, 48)
            card.BorderSizePixel = 0
            card.Parent = scrollList

            local cardCorner = Instance.new("UICorner")
            cardCorner.CornerRadius = UDim.new(0, 6)
            cardCorner.Parent = card

            local cmdText = Instance.new("TextLabel")
            cmdText.Size = UDim2.new(1, -10, 0, 20)
            cmdText.Position = UDim2.new(0, 8, 0, 4)
            cmdText.BackgroundTransparency = 1
            cmdText.Text = item.c
            cmdText.TextColor3 = Color3.fromRGB(255, 255, 255)
            cmdText.TextSize = 13
            cmdText.Font = Enum.Font.Code
            cmdText.TextXAlignment = Enum.TextXAlignment.Left
            cmdText.Parent = card

            local descText = Instance.new("TextLabel")
            descText.Size = UDim2.new(1, -10, 0, 14)
            descText.Position = UDim2.new(0, 8, 0, 22)
            descText.BackgroundTransparency = 1
            descText.Text = item.d
            descText.TextColor3 = Color3.fromRGB(150, 155, 170)
            descText.TextSize = 10
            descText.Font = Enum.Font.Gotham
            descText.TextXAlignment = Enum.TextXAlignment.Left
            descText.Parent = card
        end
    end

    scrollList.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 15)
end

task.defer(createCommandGui)

local function isMine(botArg)
    if not botArg or botArg == "" then return true end
    local req = botArg:lower()
    local myName = lp.Name:lower()
    local myDisplay = (lp.DisplayName or ""):lower()
    return myName:find(req, 1, true) ~= nil or myDisplay:find(req, 1, true) ~= nil
end

local function processCmd(msg, speakerName)
    if speakerName ~= CONFIG.main then return end
    local firstChar = msg:sub(1, 1)
    if firstChar ~= "." and firstChar ~= ";" then return end

    local words = {}
    for w in msg:gmatch("%S+") do table.insert(words, w) end
    if #words == 0 then return end

    local cmd = words[1]:sub(2):lower()
    local arg1 = words[2]
    local arg2 = words[3]

    if cmd ~= "say" then
        if not isMine(arg2) and not isMine(arg1) then return end
    end

    if cmd == "dall" or cmd == "donateall" then
        donate(getTime())

    elseif cmd == "adall" then
        local n = tonumber(arg1)
        if n and n > 0 then toggleAuto(true, n) else toggleAuto(false) end

    elseif cmd == "stopauto" then
        toggleAuto(false)

    elseif cmd == "hide" then
        stopFormations()
        toggleHide(true)

    elseif cmd == "unhide" or cmd == "show" then
        toggleHide(false)

    elseif cmd == "summon" then
        stopFormations()
        summon()

    elseif cmd == "fling" then
        if not arg1 then notify("Fling", "Usage: .fling [player]") return end
        toggleFling(true, arg1)

    elseif cmd == "stopfling" or cmd == "unfling" then
        toggleFling(false)

    elseif cmd == "lineup" or cmd == "line" then
        stopFormations()
        toggleLineUp(true)

    elseif cmd == "unlineup" or cmd == "unline" then
        toggleLineUp(false)

    elseif cmd == "circle" or cmd == "ring" then
        stopFormations()
        local rad = tonumber(arg1)
        toggleCircle(true, rad)

    elseif cmd == "uncircle" or cmd == "unring" then
        toggleCircle(false)

    elseif cmd == "orbit" then
        stopFormations()
        local spd = tonumber(arg1)
        local rad = tonumber(arg2)
        toggleOrbit(true, spd, rad)

    elseif cmd == "unorbit" or cmd == "stoporbit" then
        toggleOrbit(false)

    elseif cmd == "say" then
        local fullText = msg:sub(#words[1] + 2)
        if fullText and fullText ~= "" then
            local count = 1
            local textToSay = fullText

            local lastWord = words[#words]
            local num = tonumber(lastWord)

            if num and #words > 2 then
                count = math.clamp(num, 1, 50)
                textToSay = fullText:sub(1, #fullText - #lastWord):match("^%s*(.-)%s*$")
            end

            task.spawn(function()
                for i = 1, count do
                    say(textToSay)
                    if count > 1 then task.wait(0.2) end
                end
            end)
        end
    end
end

TextChatService.OnIncomingMessage = function(message)
    if not message.TextSource then return end
    local speaker = Players:GetPlayerByUserId(message.TextSource.UserId)
    if not speaker then return end
    processCmd(message.Text, speaker.Name)
end

Players.PlayerChatted:Connect(function(_, player, msg)
    if player then processCmd(msg, player.Name) end
end)

lp.Chatted:Connect(function(msg)
    processCmd(msg, lp.Name)
end)

notify("Script Loaded", "Commands panel UI & Anti-Lag initialized!")
