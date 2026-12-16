-- spam_only.lua
-- استخراج Manual Spam من Ice Hub.
-- يرسل الـ Parry RemoteEvent بسرعة عالية (1000 هرتز).
-- بدون auto-parry، بدون UI معقد، بس spam.

local Players, RunService, ReplicatedStorage =
    game:GetService("Players"),
    game:GetService("RunService"),
    game:GetService("ReplicatedStorage")

local LP = Players.LocalPlayer

-- ============================================================
-- 1) إيجاد الـ sender (نفس طريقة Ice Hub)
-- ============================================================
local sender = nil

local function resolveSender()
    local ok, pry = pcall(function()
        return require(ReplicatedStorage.Controllers["SwordsController \012"].PRY)
    end)
    if not ok or not pry then
        warn("[spam] failed to require PRY: " .. tostring(pry))
        return nil
    end

    local prySource = debug.info(pry, "s")
    local found = nil

    for _, f in pairs(getgc(true)) do
        if type(f) == "function" and not iscclosure(f) and debug.info(f, "s") == prySource then
            local seen = {}
            for _, raw in pairs(debug.getupvalues(f)) do
                local stack = { { raw, 0 } }
                while #stack > 0 do
                    local it = table.remove(stack)
                    local v, d = it[1], it[2]
                    if typeof(v) == "Instance" and v:IsA("RemoteEvent") then
                        found = f
                        break
                    elseif type(v) == "table" and d < 4 and not seen[v] then
                        seen[v] = true
                        for _, x in pairs(v) do
                            stack[#stack + 1] = { x, d + 1 }
                        end
                    end
                end
                if found then break end
            end
        end
        if found then break end
    end

    return found
end

-- ============================================================
-- 2) دالة الإرسال (نفس fire() حقت Ice Hub)
-- ============================================================
local function fire()
    if not sender then return false, "no sender" end
    local ok, err = pcall(function()
        sender("OK",
            math.floor(workspace:GetServerTimeNow() * 100),
            0.5,
            workspace.CurrentCamera.CFrame,
            {},
            { 0, 0 },
            false
        )
    end)
    return ok, err
end

-- ============================================================
-- 3) الإعدادات
-- ============================================================
local config = {
    rateHz    = 500,          -- السرعة (هرتز)
    toggleKey = Enum.KeyCode.RightShift,
    running   = false,
}

-- ============================================================
-- 4) الـ UI (بسيط)
-- ============================================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SpamOnlyUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = LP:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 300, 0, 240)
main.Position = UDim2.new(0, 20, 0, 20)
main.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = screenGui
local mc = Instance.new("UICorner"); mc.CornerRadius = UDim.new(0, 8); mc.Parent = main
local ms = Instance.new("UIStroke"); ms.Color = Color3.fromRGB(60, 60, 70); ms.Thickness = 1; ms.Parent = main

local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 36)
titleBar.BackgroundColor3 = Color3.fromRGB(32, 32, 38)
titleBar.BorderSizePixel = 0
titleBar.Parent = main
local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(0, 8); tc.Parent = titleBar
local tp = Instance.new("Frame")
tp.Size = UDim2.new(1, 0, 0, 8); tp.Position = UDim2.new(0, 0, 1, -8)
tp.BackgroundColor3 = Color3.fromRGB(32, 32, 38); tp.BorderSizePixel = 0; tp.Parent = titleBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -50, 1, 0)
titleLabel.Position = UDim2.new(0, 12, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Spam Only"
titleLabel.TextColor3 = Color3.fromRGB(230, 230, 240)
titleLabel.TextSize = 16
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = titleBar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 24)
closeBtn.Position = UDim2.new(1, -36, 0, 6)
closeBtn.BackgroundColor3 = Color3.fromRGB(180, 60, 60)
closeBtn.BorderSizePixel = 0
closeBtn.Text = "×"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextSize = 18
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = titleBar
local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 4); cc.Parent = closeBtn

-- Speed slider (1 - 1000, log scale)
local SPEED_MIN, SPEED_MAX = 1, 1000

local speedRow = Instance.new("Frame")
speedRow.Size = UDim2.new(1, -24, 0, 60)
speedRow.Position = UDim2.new(0, 12, 0, 48)
speedRow.BackgroundColor3 = Color3.fromRGB(32, 32, 38)
speedRow.BorderSizePixel = 0
speedRow.Parent = main
local src = Instance.new("UICorner"); src.CornerRadius = UDim.new(0, 6); src.Parent = speedRow

local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(0, 100, 0, 20)
speedLabel.Position = UDim2.new(0, 10, 0, 8)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "Speed (Hz)"
speedLabel.TextColor3 = Color3.fromRGB(200, 200, 210)
speedLabel.TextSize = 13
speedLabel.Font = Enum.Font.Gotham
speedLabel.TextXAlignment = Enum.TextXAlignment.Left
speedLabel.Parent = speedRow

local speedValueLabel = Instance.new("TextLabel")
speedValueLabel.Size = UDim2.new(0, 80, 0, 20)
speedValueLabel.Position = UDim2.new(1, -90, 0, 8)
speedValueLabel.BackgroundTransparency = 1
speedValueLabel.Text = config.rateHz .. " Hz"
speedValueLabel.TextColor3 = Color3.fromRGB(230, 230, 240)
speedValueLabel.TextSize = 13
speedValueLabel.Font = Enum.Font.GothamBold
speedValueLabel.TextXAlignment = Enum.TextXAlignment.Right
speedValueLabel.Parent = speedRow

local speedSlider = Instance.new("TextButton")
speedSlider.Size = UDim2.new(0, 250, 0, 14)
speedSlider.Position = UDim2.new(0, 12, 0, 36)
speedSlider.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
speedSlider.BorderSizePixel = 0
speedSlider.Text = ""
speedSlider.AutoButtonColor = false
speedSlider.Parent = speedRow
local ssc = Instance.new("UICorner"); ssc.CornerRadius = UDim.new(1, 0); ssc.Parent = speedSlider

local speedFill = Instance.new("Frame")
speedFill.Size = UDim2.new(0, 0, 1, 0)
speedFill.BackgroundColor3 = Color3.fromRGB(80, 160, 100)
speedFill.BorderSizePixel = 0
speedFill.Parent = speedSlider
local sfc = Instance.new("UICorner"); sfc.CornerRadius = UDim.new(1, 0); sfc.Parent = speedFill

local speedKnob = Instance.new("Frame")
speedKnob.Size = UDim2.new(0, 16, 0, 16)
speedKnob.BackgroundColor3 = Color3.fromRGB(230, 230, 240)
speedKnob.BorderSizePixel = 0
speedKnob.Parent = speedSlider
local skc = Instance.new("UICorner"); skc.CornerRadius = UDim.new(1, 0); skc.Parent = speedKnob

local function rateToPct(rate)
    return math.log(math.max(rate, 1), 10) / math.log(SPEED_MAX, 10)
end
local function pctToRate(pct)
    pct = math.clamp(pct, 0, 1)
    local rate = 10 ^ (pct * math.log(SPEED_MAX, 10))
    if rate < 10 then rate = math.floor(rate + 0.5) end
    if rate < 100 then rate = math.floor(rate / 5 + 0.5) * 5 end
    if rate >= 100 then rate = math.floor(rate / 25 + 0.5) * 25 end
    return math.clamp(rate, SPEED_MIN, SPEED_MAX)
end

local function updateSlider(rate)
    rate = math.clamp(rate, SPEED_MIN, SPEED_MAX)
    config.rateHz = rate
    speedValueLabel.Text = rate .. " Hz"
    local pct = rateToPct(rate)
    speedFill.Size = UDim2.new(pct, 0, 1, 0)
    speedKnob.Position = UDim2.new(pct, -8, 0.5, -8)
end
updateSlider(config.rateHz)

local draggingSlider = false
local function sliderFromMouse(mouseX)
    local absPos = speedSlider.AbsolutePosition.X
    local absSize = speedSlider.AbsoluteSize.X
    local pct = math.clamp((mouseX - absPos) / absSize, 0, 1)
    updateSlider(pctToRate(pct))
end
speedSlider.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingSlider = true
        sliderFromMouse(input.Position.X)
    end
end)
game:GetService("UserInputService").InputChanged:Connect(function(input)
    if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        sliderFromMouse(input.Position.X)
    end
end)
game:GetService("UserInputService").InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingSlider = false
    end
end)

-- Toggle key row
local keyRow = Instance.new("Frame")
keyRow.Size = UDim2.new(1, -24, 0, 44)
keyRow.Position = UDim2.new(0, 12, 0, 116)
keyRow.BackgroundColor3 = Color3.fromRGB(32, 32, 38)
keyRow.BorderSizePixel = 0
keyRow.Parent = main
local krc = Instance.new("UICorner"); krc.CornerRadius = UDim.new(0, 6); krc.Parent = keyRow

local keyLabel = Instance.new("TextLabel")
keyLabel.Size = UDim2.new(0, 110, 1, 0)
keyLabel.Position = UDim2.new(0, 10, 0, 0)
keyLabel.BackgroundTransparency = 1
keyLabel.Text = "Toggle Key"
keyLabel.TextColor3 = Color3.fromRGB(200, 200, 210)
keyLabel.TextSize = 13
keyLabel.Font = Enum.Font.Gotham
keyLabel.TextXAlignment = Enum.TextXAlignment.Left
keyLabel.Parent = keyRow

local keyBtn = Instance.new("TextButton")
keyBtn.Size = UDim2.new(0, 140, 0, 28)
keyBtn.Position = UDim2.new(1, -150, 0, 8)
keyBtn.BackgroundColor3 = Color3.fromRGB(50, 90, 160)
keyBtn.BorderSizePixel = 0
keyBtn.Text = config.toggleKey.Name
keyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
keyBtn.TextSize = 13
keyBtn.Font = Enum.Font.GothamBold
keyBtn.Parent = keyRow
local kbc = Instance.new("UICorner"); kbc.CornerRadius = UDim.new(0, 5); kbc.Parent = keyBtn

local pickingKey = false
keyBtn.MouseButton1Click:Connect(function()
    pickingKey = true
    keyBtn.Text = "Press a key..."
end)

game:GetService("UserInputService").InputBegan:Connect(function(input, gp)
    if gp then return end
    if pickingKey then
        config.toggleKey = input.KeyCode
        keyBtn.Text = input.KeyCode.Name
        pickingKey = false
        return
    end
end)

-- Start / Stop
local startBtn = Instance.new("TextButton")
startBtn.Size = UDim2.new(0, 130, 0, 40)
startBtn.Position = UDim2.new(0, 12, 0, 170)
startBtn.BackgroundColor3 = Color3.fromRGB(40, 130, 70)
startBtn.BorderSizePixel = 0
startBtn.Text = "START"
startBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
startBtn.TextSize = 14
startBtn.Font = Enum.Font.GothamBold
startBtn.Parent = main
local sc = Instance.new("UICorner"); sc.CornerRadius = UDim.new(0, 6); sc.Parent = startBtn

local stopBtn = Instance.new("TextButton")
stopBtn.Size = UDim2.new(0, 130, 0, 40)
stopBtn.Position = UDim2.new(1, -142, 0, 170)
stopBtn.BackgroundColor3 = Color3.fromRGB(150, 50, 50)
stopBtn.BorderSizePixel = 0
stopBtn.Text = "STOP"
stopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
stopBtn.TextSize = 14
stopBtn.Font = Enum.Font.GothamBold
stopBtn.Parent = main
local stc = Instance.new("UICorner"); stc.CornerRadius = UDim.new(0, 6); stc.Parent = stopBtn

-- Status
local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -24, 0, 24)
statusLabel.Position = UDim2.new(0, 12, 0, 216)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Status: waiting for sender..."
statusLabel.TextColor3 = Color3.fromRGB(180, 180, 190)
statusLabel.TextSize = 11
statusLabel.Font = Enum.Font.Gotham
statusLabel.Parent = main

-- ============================================================
-- 5) Spam loop
-- ============================================================
local spamConn = nil
local lastSend = 0
local counter = 0

local function startSpam()
    if spamConn then return end
    if not sender then
        statusLabel.Text = "Status: sender not found — wait a moment"
        return
    end
    config.running = true
    statusLabel.Text = "Status: RUNNING " .. config.rateHz .. " Hz"
    statusLabel.TextColor3 = Color3.fromRGB(120, 220, 140)
    counter = 0

    spamConn = RunService.Heartbeat:Connect(function()
        if not config.running then return end
        local now = os.clock()
        local interval = 1 / config.rateHz
        if now - lastSend >= interval then
            local sends = math.max(1, math.floor((now - lastSend) / interval))
            sends = math.min(sends, 100)  -- cap per frame
            for _ = 1, sends do
                local ok = fire()
                if ok then counter = counter + 1 end
            end
            lastSend = now
            statusLabel.Text = "Status: RUNNING  " .. config.rateHz .. " Hz  (" .. counter .. " sent)"
        end
    end)
end

local function stopSpam()
    config.running = false
    if spamConn then
        spamConn:Disconnect()
        spamConn = nil
    end
    statusLabel.Text = "Status: IDLE"
    statusLabel.TextColor3 = Color3.fromRGB(180, 180, 190)
end

startBtn.MouseButton1Click:Connect(startSpam)
stopBtn.MouseButton1Click:Connect(stopSpam)

-- Toggle via keybind
game:GetService("UserInputService").InputBegan:Connect(function(input, gp)
    if gp then return end
    if pickingKey then return end
    if input.KeyCode == config.toggleKey then
        if config.running then stopSpam() else startSpam() end
    end
end)

closeBtn.MouseButton1Click:Connect(function()
    stopSpam()
    screenGui:Destroy()
end)

-- ============================================================
-- 6) Resolve sender in background
-- ============================================================
task.spawn(function()
    local ok, result = pcall(resolveSender)
    if ok and result then
        sender = result
        statusLabel.Text = "Status: ready (press START)"
        statusLabel.TextColor3 = Color3.fromRGB(120, 220, 140)
        print("[spam] sender resolved")
    else
        warn("[spam] sender not found: " .. tostring(ok and "no match" or result))
        statusLabel.Text = "Status: sender NOT found"
        statusLabel.TextColor3 = Color3.fromRGB(220, 120, 120)
    end
end)

_G.spamOnly = {
    start = startSpam,
    stop = stopSpam,
    setRate = updateSlider,
    isRunning = function() return config.running end,
    hasSender = function() return sender ~= nil end,
}

print("[spam] loaded. UI opened. waiting for sender...")
