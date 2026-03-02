-- ULTRA CHAOS V13.2 - OLD DRAG MECHANIC RESTORED FOR DELTA 😈💀
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer

local char, hum, hrp
local function respawnWait()
    char = player.Character or player.CharacterAdded:Wait()
    hum = char:WaitForChild("Humanoid")
    hrp = char:WaitForChild("HumanoidRootPart")
end
respawnWait()
player.CharacterAdded:Connect(respawnWait)

-- VARS
local chaosRunning = false
local rainbowOn = false
local speedMult = 3.5
local flyEnabled = false
local noclipEnabled = false
local invisible = false
local killAura = false
local flingMode = false

local BASE_WALKSPEED = 16
local BASE_JUMP = 50

local annoyingSounds = {"rbxassetid://1847668471","rbxassetid://1839246711","rbxassetid://9119707217"}

local soundFolder = Instance.new("Folder")
soundFolder.Name = "ChaosNoises"

local connections = {}

local function playEarRape()
    local snd = Instance.new("Sound")
    snd.SoundId = annoyingSounds[math.random(1, #annoyingSounds)]
    snd.Volume = 10
    snd.Parent = soundFolder
    snd:Play()
    Debris:AddItem(snd, 8)
end

local function cleanup()
    for _, c in pairs(connections) do
        if c then c:Disconnect() end
    end
    connections = {}
end

local flyBody, flyGyro
local function startFly()
    flyBody = Instance.new("BodyVelocity")
    flyBody.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    flyBody.Parent = hrp
    
    flyGyro = Instance.new("BodyGyro")
    flyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    flyGyro.CFrame = hrp.CFrame
    flyGyro.Parent = hrp
end

local function stopFly()
    if flyBody then flyBody:Destroy() flyBody = nil end
    if flyGyro then flyGyro:Destroy() flyGyro = nil end
end

local function toggleNoclip(state)
    if state then
        connections.noclip = RS.Stepped:Connect(function()
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end)
    else
        if connections.noclip then
            connections.noclip:Disconnect()
            connections.noclip = nil
        end
    end
end

local function toggleInvisible(state)
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") or part:IsA("MeshPart") then
            part.Transparency = state and 0.97 or 0
        end
    end
end

local function toggleKillAura(state)
    if state then
        connections.killaura = RS.Heartbeat:Connect(function()
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= player and plr.Character then
                    local target = plr.Character:FindFirstChild("HumanoidRootPart")
                    if target and (target.Position - hrp.Position).Magnitude < 15 then
                        firetouchinterest(hrp, target, 0)
                        task.wait()
                        firetouchinterest(hrp, target, 1)
                    end
                end
            end
        end)
    else
        if connections.killaura then
            connections.killaura:Disconnect()
            connections.killaura = nil
        end
    end
end

-- GUI SETUP
local sg = Instance.new("ScreenGui")
sg.Name = "ChaosV13_2"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.Parent = player:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 380, 0, 460)
mainFrame.Position = UDim2.new(0.5, -190, 0.5, -230)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
mainFrame.Parent = sg

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 12)
uiCorner.Parent = mainFrame

local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 45)
titleBar.BackgroundColor3 = Color3.fromRGB(200, 0, 50)
titleBar.Parent = mainFrame

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -60, 1, 0)
titleLabel.Position = UDim2.new(0, 15, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "ULTRA CHAOS V13.2 😈"
titleLabel.TextColor3 = Color3.new(1,1,1)
titleLabel.Font = Enum.Font.GothamBlack
titleLabel.TextSize = 20
titleLabel.Parent = titleBar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 35, 0, 35)
closeBtn.Position = UDim2.new(1, -40, 0, 5)
closeBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.new(1,1,1)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 20
closeBtn.Parent = titleBar
closeBtn.MouseButton1Click:Connect(function()
    cleanup()
    sg:Destroy()
end)

-- TABS BAR
local tabsBar = Instance.new("Frame")
tabsBar.Size = UDim2.new(1, -20, 0, 40)
tabsBar.Position = UDim2.new(0, 10, 0, 50)
tabsBar.BackgroundTransparency = 1
tabsBar.Parent = mainFrame

local tabListLayout = Instance.new("UIListLayout")
tabListLayout.FillDirection = Enum.FillDirection.Horizontal
tabListLayout.Padding = UDim.new(0, 8)
tabListLayout.Parent = tabsBar

-- CONTENT SCROLL
local contentScroll = Instance.new("ScrollingFrame")
contentScroll.Size = UDim2.new(1, -20, 1, -100)
contentScroll.Position = UDim2.new(0, 10, 0, 100)
contentScroll.BackgroundTransparency = 1
contentScroll.ScrollBarThickness = 6
contentScroll.Parent = mainFrame

local contentLayout = Instance.new("UIListLayout")
contentLayout.Padding = UDim.new(0, 10)
contentLayout.Parent = contentScroll

local currentTabName = nil

local function addToggleBtn(parent, name, callback, defaultOn)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -20, 0, 45)
    btn.BackgroundColor3 = defaultOn and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(180, 40, 40)
    btn.Text = name .. " [" .. (defaultOn and "ON" or "OFF") .. "]"
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 16
    btn.Parent = parent
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 9)
    btnCorner.Parent = btn
    
    local isOn = defaultOn or false
    
    btn.MouseButton1Click:Connect(function()
        isOn = not isOn
        btn.BackgroundColor3 = isOn and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(180, 40, 40)
        btn.Text = name .. " [" .. (isOn and "ON" or "OFF") .. "]"
        callback(isOn)
    end)
end

local function createTab(tabName)
    local tabBtn = Instance.new("TextButton")
    tabBtn.Size = UDim2.new(0, 70, 1, 0)
    tabBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 65)
    tabBtn.Text = tabName
    tabBtn.TextColor3 = Color3.new(1,1,1)
    tabBtn.Font = Enum.Font.Gotham
    tabBtn.TextSize = 15
    tabBtn.Parent = tabsBar
    
    local tabCorner = Instance.new("UICorner")
    tabCorner.CornerRadius = UDim.new(0, 8)
    tabCorner.Parent = tabBtn
    
    tabBtn.MouseButton1Click:Connect(function()
        if currentTabName == tabName then return end
        currentTabName = tabName
        
        for _, btn in ipairs(tabsBar:GetChildren()) do
            if btn:IsA("TextButton") then
                btn.BackgroundColor3 = Color3.fromRGB(60, 60, 65)
            end
        end
        tabBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 0)
        
        contentScroll:ClearAllChildren()
        contentLayout:Clone().Parent = contentScroll
        
        if tabName == "Main" then
            addToggleBtn(contentScroll, "MAIN CHAOS", function(on)
                chaosRunning = on
                if on then playEarRape() else cleanup() end
            end, false)
            addToggleBtn(contentScroll, "RAINBOW", function(on) rainbowOn = on end, false)
        elseif tabName == "Move" then
            addToggleBtn(contentScroll, "FLY", function(on)
                flyEnabled = on
                if on then startFly() else stopFly() end
            end, false)
            addToggleBtn(contentScroll, "NOCLIP", function(on) noclipEnabled = on toggleNoclip(on) end, false)
        elseif tabName == "Visual" then
            addToggleBtn(contentScroll, "INVISIBLE", function(on) invisible = on toggleInvisible(on) end, false)
            addToggleBtn(contentScroll, "RAINBOW", function(on) rainbowOn = on end, false)
        elseif tabName == "Troll" then
            addToggleBtn(contentScroll, "KILLAURA", function(on) killAura = on toggleKillAura(on) end, false)
            addToggleBtn(contentScroll, "FLING", function(on) flingMode = on end, false)
        elseif tabName == "Reset" then
            local panicBtn = Instance.new("TextButton")
            panicBtn.Size = UDim2.new(1, -20, 0, 70)
            panicBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
            panicBtn.Text = "PANIC - STOP ALL"
            panicBtn.TextColor3 = Color3.new(1,1,1)
            panicBtn.TextSize = 22
            panicBtn.Font = Enum.Font.GothamBlack
            panicBtn.Parent = contentScroll
            
            local panicCorner = Instance.new("UICorner")
            panicCorner.CornerRadius = UDim.new(0, 12)
            panicCorner.Parent = panicBtn
            
            panicBtn.MouseButton1Click:Connect(function()
                chaosRunning = false
                flyEnabled = false
                noclipEnabled = false
                invisible = false
                killAura = false
                flingMode = false
                rainbowOn = false
                cleanup()
                stopFly()
                toggleNoclip(false)
                toggleInvisible(false)
                toggleKillAura(false)
                print("PANIC - EVERYTHING OFF 💔")
            end)
        end
    end)
end

createTab("Main")
createTab("Move")
createTab("Visual")
createTab("Troll")
createTab("Reset")

-- OLD SCHOOL DRAG RESTORED (worked in older delta)
local dragging = false
local dragStart = nil
local startPos = nil

titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

titleBar.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- AUTO LOAD MAIN TAB
for _, tabBtn in ipairs(tabsBar:GetChildren()) do
    if tabBtn:IsA("TextButton") and tabBtn.Text == "Main" then
        tabBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 0)
        currentTabName = "Main"
        contentScroll:ClearAllChildren()
        contentLayout:Clone().Parent = contentScroll
        addToggleBtn(contentScroll, "I FARTED", function(on)
            chaosRunning = on
            if on then playEarRape() else cleanup() end
        end, false)
        addToggleBtn(contentScroll, "RAINBOW", function(on) rainbowOn = on end, false)
    end
end

print("Veveve")
