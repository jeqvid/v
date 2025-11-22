-- extrajector - FINAL FIXED (ESP boxes disappear on death + true levitate)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

-- === ESP ===
local ESP = {}
local espEnabled = false

local function RemoveESP(part)
    if ESP[part] then
        ESP[part].box:Destroy()
        ESP[part].bill:Destroy()
        ESP[part] = nil
    end
end

local function AddESP(head, color, text)
    if not head or ESP[head] then return end
    local box = Instance.new("BoxHandleAdornment")
    box.Size = head.Size + Vector3.new(1,2,1)
    box.Color3 = color
    box.Transparency = 0.65
    box.AlwaysOnTop = true
    box.ZIndex = 10
    box.Adornee = head
    box.Parent = CoreGui

    local bill = Instance.new("BillboardGui")
    bill.Adornee = head
    bill.Size = UDim2.new(0,120,0,40)
    bill.StudsOffset = Vector3.new(0,3.5,0)
    bill.AlwaysOnTop = true
    bill.Parent = CoreGui

    local label = Instance.new("TextLabel", bill)
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1,0,1,0)
    label.Text = text
    label.TextColor3 = color
    label.TextStrokeTransparency = 0.4
    label.Font = Enum.Font.GothamBold
    label.TextSize = 16

    ESP[head] = {box = box, bill = bill}
end

local function UpdateESP()
    if not espEnabled then
        for part,_ in pairs(ESP) do RemoveESP(part) end
        return
    end

    -- Clean dead/invalid parts first
    for head,_ in pairs(ESP) do
        if not head or not head.Parent or not head.Parent.Parent then
            RemoveESP(head)
        end
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer then continue end
        local char = plr.Character
        if not char then continue end
        local head = char:FindFirstChild("Head")
        local hum = char:FindFirstChild("Humanoid")

        -- Remove if dead or no head
        if not head or not hum or hum.Health <= 0 then
            if head and ESP[head] then RemoveESP(head) end
            continue
        end

        local enemy = (LocalPlayer.Team ~= plr.Team) or (not LocalPlayer.Team or not plr.Team)
        AddESP(head, enemy and Color3.fromRGB(255,0,0) or Color3.fromRGB(0,255,0),
               plr.DisplayName .. (enemy and " [ENEMY]" or " [TEAM]"))
    end
end

-- === TRUE LEVITATE (Hold T = Float in place) ===
local levitateEnabled = false
local holdingT = false
local levitateBV = nil
local levitateBG = nil

local function updateLevitate()
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not root then
        if levitateBV then levitateBV:Destroy() levitateBV = nil end
        if levitateBG then levitateBG:Destroy() levitateBG = nil end
        return
    end

    if levitateEnabled and holdingT then
        if not levitateBV then
            levitateBV = Instance.new("BodyVelocity")
            levitateBV.MaxForce = Vector3.new(0, math.huge, 0)
            levitateBV.Velocity = Vector3.zero
            levitateBV.P = 1250
            levitateBV.Parent = root
        end
        if not levitateBG then
            levitateBG = Instance.new("BodyGyro")
            levitateBG.MaxTorque = Vector3.new(0, math.huge, 0)
            levitateBG.P = 10000
            levitateBG.D = 500
            levitateBG.Parent = root
        end
        levitateBV.Velocity = Vector3.zero
    else
        if levitateBV then levitateBV:Destroy() levitateBV = nil end
        if levitateBG then levitateBG:Destroy() levitateBG = nil end
    end
end

UserInputService.InputBegan:Connect(function(i,gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.T then
        holdingT = true
        updateLevitate()
    end
end)

UserInputService.InputEnded:Connect(function(i)
    if i.KeyCode == Enum.KeyCode.T then
        holdingT = false
        updateLevitate()
    end
end)

-- === GUI ===
local sg = Instance.new("ScreenGui", CoreGui)
sg.Name = "Extrajector"
sg.ResetOnSpawn = false

local frame = Instance.new("Frame", sg)
frame.Size = UDim2.new(0, 260, 0, 180)
frame.Position = UDim2.new(0.02, 0, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(20,20,30)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Visible = false
Instance.new("UICorner", frame).CornerRadius = UDim.new(0,12)

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1,0,0,40)
title.BackgroundTransparency = 1
title.Text = "extrajector"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.GothamBold
title.TextSize = 22
spawn(function()
    local h = 0
    while wait(0.03) do
        h = (h + 0.01) % 1
        title.TextColor3 = Color3.fromHSV(h,1,1)
    end
end)

-- ESP Button
local espBtn = Instance.new("TextButton", frame)
espBtn.Size = UDim2.new(0.9,0,0,40)
espBtn.Position = UDim2.new(0.05,0,0,50)
espBtn.BackgroundColor3 = Color3.fromRGB(40,40,50)
espBtn.Text = "ESP: OFF"
espBtn.TextColor3 = Color3.fromRGB(255,0,0)
espBtn.Font = Enum.Font.Gotham
espBtn.TextSize = 18
Instance.new("UICorner", espBtn).CornerRadius = UDim.new(0,8)
espBtn.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled
    espBtn.Text = "ESP: "..(espEnabled and "ON" or "OFF")
    espBtn.TextColor3 = espEnabled and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,0,0)
    if not espEnabled then for part,_ in pairs(ESP) do RemoveESP(part) end end
end)

-- Levitate Button
local levBtn = Instance.new("TextButton", frame)
levBtn.Size = UDim2.new(0.9,0,0,40)
levBtn.Position = UDim2.new(0.05,0,0,100)
levBtn.BackgroundColor3 = Color3.fromRGB(40,40,50)
levBtn.Text = "Levitate: OFF (Hold T)"
levBtn.TextColor3 = Color3.fromRGB(255,0,0)
levBtn.Font = Enum.Font.Gotham
levBtn.TextSize = 18
Instance.new("UICorner", levBtn).CornerRadius = UDim.new(0,8)
levBtn.MouseButton1Click:Connect(function()
    levitateEnabled = not levitateEnabled
    levBtn.Text = "Levitate: "..(levitateEnabled and "ON (Hold T)" or "OFF (Hold T)")
    levBtn.TextColor3 = levitateEnabled and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,0,0)
end)

-- Toggle menu
UserInputService.InputBegan:Connect(function(i,gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.Backspace then
        frame.Visible = not frame.Visible
    end
end)

-- Main loops
RunService.Heartbeat:Connect(function()
    pcall(UpdateESP)
    updateLevitate()
end)

-- Clean ESP when player leaves/dies
Players.PlayerRemoving:Connect(function(plr)
    if plr.Character then
        local head = plr.Character:FindFirstChild("Head")
        if head then RemoveESP(head) end
    end
end)

print("extrajector loaded | Backspace = menu | Hold T = float | ESP fixed 100%")