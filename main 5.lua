local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- SETTINGS
local walkSpeed, jumpPower = 20, 70
local flying, noclip, autoChase = false, false, false
local flyVelocity, chaseSpeed = 50, 5
local activeConnections = {}

-- GUI SETUP
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = playerGui
ScreenGui.ResetOnSpawn = false

local MainUI = Instance.new("Frame")
MainUI.Size = UDim2.new(0, 300, 0, 400)
MainUI.Position = UDim2.new(0, 10, 0, 10)
MainUI.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
MainUI.Parent = ScreenGui

local UIList = Instance.new("UIListLayout")
UIList.Parent = MainUI
UIList.Padding = UDim.new(0,5)
UIList.SortOrder = Enum.SortOrder.LayoutOrder

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,30)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(255,255,255)
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.Text = "Aura Battles Script"
title.Parent = MainUI

-- GUI Toggle Button
local guiToggle = Instance.new("TextButton")
guiToggle.Size = UDim2.new(0,80,0,25)
guiToggle.Position = UDim2.new(0,10,0,0)
guiToggle.Text = "Hide GUI"
guiToggle.Parent = ScreenGui
guiToggle.MouseButton1Click:Connect(function()
    MainUI.Visible = not MainUI.Visible
    guiToggle.Text = MainUI.Visible and "Hide GUI" or "Show GUI"
end)

-- UTILITY FUNCTIONS
local function CreateButton(name, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1,0,0,30)
    btn.TextColor3 = Color3.fromRGB(255,255,255)
    btn.Text = name.." OFF"
    btn.BackgroundColor3 = Color3.fromRGB(50,50,50)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14
    btn.Parent = MainUI
    local state = false
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.Text = name.." "..(state and "ON" or "OFF")
        callback(state)
    end)
    return btn
end

local function CreateSlider(name, min, max, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1,0,0,40)
    frame.BackgroundTransparency = 1
    frame.Parent = MainUI

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1,0,0,20)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(255,255,255)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 14
    label.Text = name..": "..default
    label.Parent = frame

    local textbox = Instance.new("TextBox")
    textbox.Size = UDim2.new(1,0,0,20)
    textbox.Position = UDim2.new(0,0,0,20)
    textbox.Text = tostring(default)
    textbox.BackgroundColor3 = Color3.fromRGB(50,50,50)
    textbox.TextColor3 = Color3.fromRGB(255,255,255)
    textbox.ClearTextOnFocus = false
    textbox.Font = Enum.Font.GothamBold
    textbox.TextSize = 14
    textbox.Parent = frame

    textbox:GetPropertyChangedSignal("Text"):Connect(function()
        local val = tonumber(textbox.Text)
        if val then
            if val<min then val=min end
            if val>max then val=max end
            callback(val)
            label.Text = name..": "..val
        end
    end)
end

-- BUTTONS
CreateButton("Infinite Jump", function(state)
    if state then
        activeConnections.infiniteJump = UIS.JumpRequest:Connect(function()
            local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
    else
        if activeConnections.infiniteJump then
            activeConnections.infiniteJump:Disconnect()
            activeConnections.infiniteJump = nil
        end
    end
end)

CreateButton("Flying", function(state) flying=state end)
CreateButton("Noclip", function(state) noclip=state end)
CreateButton("Auto Chase", function(state) autoChase=state end)

-- SLIDERS
CreateSlider("Walk Speed", 16, 500, walkSpeed, function(val) walkSpeed=val end)
CreateSlider("Jump Power", 50, 500, jumpPower, function(val) jumpPower=val end)
CreateSlider("Chase Speed", 1, 20, chaseSpeed, function(val) chaseSpeed=val end)

-- MAIN LOOP
RunService.RenderStepped:Connect(function()
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp then return end

    hum.WalkSpeed = walkSpeed
    hum.JumpPower = jumpPower

    if flying then
        if not activeConnections.flyVel then
            local bv = Instance.new("BodyVelocity")
            bv.MaxForce = Vector3.new(0, math.huge, 0)
            bv.Velocity = Vector3.new(0,0,0)
            bv.Parent = hrp
            activeConnections.flyVel = bv
        end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then
            activeConnections.flyVel.Velocity = Vector3.new(0,flyVelocity,0)
        else
            activeConnections.flyVel.Velocity = Vector3.new(0,0,0)
        end
    else
        if activeConnections.flyVel then
            activeConnections.flyVel:Destroy()
            activeConnections.flyVel = nil
        end
    end

    if noclip then
        for _, part in pairs(char:GetChildren()) do
            if part:IsA("BasePart") then
                part.CanCollide=false
            end
        end
    end

    if autoChase then
        local target
        local minDist=math.huge
        for _,plr in pairs(Players:GetPlayers()) do
            if plr~=player and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                local dist=(plr.Character.HumanoidRootPart.Position-hrp.Position).Magnitude
                if dist<minDist then minDist=dist target=plr end
            end
        end
        if target then
            local dir = (target.Character.HumanoidRootPart.Position-hrp.Position)
            local step = math.min(chaseSpeed,dir.Magnitude)
            hrp.CFrame = hrp.CFrame + dir.Unit*step
        end
    end
end)