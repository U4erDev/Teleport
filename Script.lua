-- VØRTX Team | Teleport to Nearest Player
-- Delta Executor | Client-side

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

-- ===== UI: Black / Violet / White =====
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "VORTX_TP_UI"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 260, 0, 130)
mainFrame.Position = UDim2.new(0.5, -130, 0.5, -65)
mainFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = mainFrame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(138, 43, 226)
stroke.Thickness = 2
stroke.Parent = mainFrame

local title = Instance.new("TextLabel")
title.Name = "Title"
title.Size = UDim2.new(1, -32, 0, 32)
title.Position = UDim2.new(0, 0, 0, 0)
title.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
title.BorderSizePixel = 0
title.Text = "VØRTX"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 10)
titleCorner.Parent = title

-- ===== Tombol keluar (X) =====
local closeButton = Instance.new("TextButton")
closeButton.Name = "CloseButton"
closeButton.Size = UDim2.new(0, 28, 0, 28)
closeButton.Position = UDim2.new(1, -32, 0, 2)
closeButton.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
closeButton.BorderSizePixel = 0
closeButton.Text = "X"
closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
closeButton.TextScaled = true
closeButton.Font = Enum.Font.GothamBold
closeButton.AutoButtonColor = false
closeButton.ZIndex = 5
closeButton.Parent = mainFrame

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 6)
closeCorner.Parent = closeButton

local status = Instance.new("TextLabel")
status.Name = "Status"
status.Size = UDim2.new(1, -20, 0, 24)
status.Position = UDim2.new(0, 10, 0, 38)
status.BackgroundTransparency = 1
status.Text = "Loading..."
status.TextColor3 = Color3.fromRGB(255, 255, 255)
status.TextScaled = true
status.Font = Enum.Font.Gotham
status.Parent = mainFrame

local button = Instance.new("TextButton")
button.Name = "TeleportButton"
button.Size = UDim2.new(1, -20, 0, 46)
button.Position = UDim2.new(0, 10, 0, 72)
button.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
button.BorderSizePixel = 0
button.Text = "Teleport to the nearest player."
button.TextColor3 = Color3.fromRGB(255, 255, 255)
button.TextScaled = true
button.Font = Enum.Font.GothamBold
button.AutoButtonColor = false
button.Parent = mainFrame

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 8)
btnCorner.Parent = button

-- ===== Loading animation =====
local loadingThread = task.spawn(function()
    local dots = 0
    while true do
        dots = (dots + 1) % 4
        status.Text = "Loading" .. string.rep(".", dots)
        task.wait(0.35)
    end
end)

-- ===== Core: nearest player =====
local function getNearestPlayer()
    local myChar = LocalPlayer.Character
    if not myChar then return nil end
    local myRoot = myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return nil end

    local nearest, nearestDist = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local root = plr.Character:FindFirstChild("HumanoidRootPart")
            if root then
                local dist = (root.Position - myRoot.Position).Magnitude
                if dist < nearestDist then
                    nearest, nearestDist = plr, dist
                end
            end
        end
    end
    return nearest
end

local function teleportTo(target)
    if not target or not target.Character then return false end
    local targetRoot = target.Character:FindFirstChild("HumanoidRootPart")
    local myChar = LocalPlayer.Character
    if not targetRoot or not myChar then return false end
    local myRoot = myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return false end

    local offset = targetRoot.CFrame.LookVector * -2
    myRoot.CFrame = CFrame.new(targetRoot.Position + offset, targetRoot.Position)
    return true
end

local tpConnection = button.MouseButton1Click:Connect(function()
    local ok, err = pcall(function()
        local target = getNearestPlayer()
        if not target then
            status.Text = "No player nearby."
            return
        end
        if teleportTo(target) then
            status.Text = "Teleported to " .. target.Name
        else
            status.Text = "Teleport failed."
        end
    end)
    if not ok then
        status.Text = "Error: " .. tostring(err)
    end
end)

-- ===== Cleanup / Exit =====
local function shutdown()
    if tpConnection then
        tpConnection:Disconnect()
        tpConnection = nil
    end
    if loadingThread then
        task.cancel(loadingThread)
        loadingThread = nil
    end
    if screenGui and screenGui.Parent then
        screenGui:Destroy()
    end
end

closeButton.MouseButton1Click:Connect(shutdown)

-- opsional: tombol Delete di keyboard buat keluar cepat
local UserInputService = game:GetService("UserInputService")
local inputConn
inputConn = UserInputService.InputBegan:Connect(function(input, gp)
    if not gp and input.KeyCode == Enum.KeyCode.Delete then
        shutdown()
        if inputConn then
            inputConn:Disconnect()
            inputConn = nil
        end
    end
end)

status.Text = "Loading..."
