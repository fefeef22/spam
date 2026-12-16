-- spamBlock_ui.lua — v2: سرعة تصل 1000+ هرتز
-- Slider من 1 إلى 1000.
-- الزر ينضغط down + up مرة وحدة في نفس الإطار (بدون تأخير).
-- كل ما زادت السرعة، الـ heartbeat loop يرسل أكثر في الثانية.

local Players           = game:GetService("Players")
local UserInputService  = game:GetService("UserInputService")
local RunService        = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local player = Players.LocalPlayer

local config = {
    pressKey  = Enum.KeyCode.F,
    toggleKey = Enum.KeyCode.RightShift,
    rateHz    = 100,
    running   = false,
}

local isPickingKey = false
local pickCallback = nil

-- ============================================================
-- UI
-- ============================================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SpamBlockUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 340, 0, 400)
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
titleLabel.Size = UDim2.new(1, -80, 1, 0)
titleLabel.Position = UDim2.new(0, 12, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "SpamBlock v2"
titleLabel.TextColor3 = Color3.fromRGB(230, 230, 240)
titleLabel.TextSize = 16
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = titleBar

local hideBtn = Instance.new("TextButton")
hideBtn.Size = UDim2.new(0, 28, 0, 24)
hideBtn.Position = UDim2.new(1, -36, 0, 6)
hideBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
hideBtn.BorderSizePixel = 0
hideBtn.Text = "–"
hideBtn.TextColor3 = Color3.fromRGB(230, 230, 240)
hideBtn.TextSize = 18
hideBtn.Font = Enum.Font.GothamBold
hideBtn.Parent = titleBar
local hc = Instance.new("UICorner"); hc.CornerRadius = UDim.new(0, 4); hc.Parent = hideBtn

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 24)
closeBtn.Position = UDim2.new(1, -64, 0, 6)
closeBtn.BackgroundColor3 = Color3.fromRGB(180, 60, 60)
closeBtn.BorderSizePixel = 0
closeBtn.Text = "×"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextSize = 18
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = titleBar
local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 4); cc.Parent = closeBtn

local function makeRow(parent, yOffset, labelText)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -24, 0, 44)
    row.Position = UDim2.new(0, 12, 0, yOffset)
    row.BackgroundColor3 = Color3.fromRGB(32, 32, 38)
    row.BorderSizePixel = 0
    row.Parent = parent
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 6); c.Parent = row

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0, 110, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = labelText
    lbl.TextColor3 = Color3.fromRGB(200, 200, 210)
    lbl.TextSize = 13
    lbl.Font = Enum.Font.Gotham
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    return row, lbl
end

local pressRow = makeRow(main, 48, "Press Key")
local pressBtn = Instance.new("TextButton")
pressBtn.Size = UDim2.new(0, 150, 0, 28)
pressBtn.Position = UDim2.new(1, -160, 0, 8)
pressBtn.BackgroundColor3 = Color3.fromRGB(50, 90, 160)
pressBtn.BorderSizePixel = 0
pressBtn.Text = config.pressKey.Name
pressBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
pressBtn.TextSize = 13
pressBtn.Font = Enum.Font.GothamBold
pressBtn.Parent = pressRow
local pbc = Instance.new("UICorner"); pbc.CornerRadius = UDim.new(0, 5); pbc.Parent = pressBtn

local toggleRow = makeRow(main, 100, "Toggle Key")
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 150, 0, 28)
toggleBtn.Position = UDim2.new(1, -160, 0, 8)
toggleBtn.BackgroundColor3 = Color3.fromRGB(50, 90, 160)
toggleBtn.BorderSizePixel = 0
toggleBtn.Text = config.toggleKey.Name
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.TextSize = 13
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.Parent = toggleRow
local tbc = Instance.new("UICorner"); tbc.CornerRadius = UDim.new(0, 5); tbc.Parent = toggleBtn

-- ============================================================
-- Speed slider (1 - 1000)
-- ============================================================
local SPEED_MIN = 1
local SPEED_MAX = 1000

local speedRow = makeRow(main, 152, "Speed (Hz)")
local speedValueLabel = Instance.new("TextLabel")
speedValueLabel.Size = UDim2.new(0, 70, 0, 24)
speedValueLabel.Position = UDim2.new(1, -76, 0, 10)
speedValueLabel.BackgroundTransparency = 1
speedValueLabel.Text = config.rateHz .. " Hz"
speedValueLabel.TextColor3 = Color3.fromRGB(230, 230, 240)
speedValueLabel.TextSize = 13
speedValueLabel.Font = Enum.Font.GothamBold
speedValueLabel.TextXAlignment = Enum.TextXAlignment.Right
speedValueLabel.Parent = speedRow

local speedSlider = Instance.new("TextButton")
speedSlider.Size = UDim2.new(0, 230, 0, 14)
speedSlider.Position = UDim2.new(0, 12, 0, 28)
speedSlider.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
speedSlider.BorderSizePixel = 0
speedSlider.Text = ""
speedSlider.AutoButtonColor = false
speedSlider.Parent = speedRow
local ssc = Instance.new("UICorner"); ssc.CornerRadius = UDim.new(1, 0); ssc.Parent = speedSlider

local speedFill = Instance.new("Frame")
speedFill.Size = UDim2.new(0, 1, 0, 0)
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

-- تحويل قيمة الخطية إلى log عشان 1-1000 يكون قابل للتحكم
local function rateToPct(rate)
    -- log scale: pct 0 = 1 Hz, pct 1 = 1000 Hz
    return math.log(math.max(rate, 1), 10) / math.log(SPEED_MAX, 10)
end

local function pctToRate(pct)
    pct = math.clamp(pct, 0, 1)
    local rate = 10 ^ (pct * math.log(SPEED_MAX, 10))
    -- تقريب لأقرب رقم منطقي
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

UserInputService.InputChanged:Connect(function(input)
    if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        sliderFromMouse(input.Position.X)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingSlider = false
    end
end)

-- ============================================================
-- أزرار Start / Stop
-- ============================================================
local startBtn = Instance.new("TextButton")
startBtn.Size = UDim2.new(0, 150, 0, 40)
startBtn.Position = UDim2.new(0, 12, 0, 208)
startBtn.BackgroundColor3 = Color3.fromRGB(40, 130, 70)
startBtn.BorderSizePixel = 0
startBtn.Text = "START"
startBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
startBtn.TextSize = 14
startBtn.Font = Enum.Font.GothamBold
startBtn.Parent = main
local sc = Instance.new("UICorner"); sc.CornerRadius = UDim.new(0, 6); sc.Parent = startBtn

local stopBtn = Instance.new("TextButton")
stopBtn.Size = UDim2.new(0, 150, 0, 40)
stopBtn.Position = UDim2.new(1, -162, 0, 208)
stopBtn.BackgroundColor3 = Color3.fromRGB(150, 50, 50)
stopBtn.BorderSizePixel = 0
stopBtn.Text = "STOP"
stopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
stopBtn.TextSize = 14
stopBtn.Font = Enum.Font.GothamBold
stopBtn.Parent = main
local stc = Instance.new("UICorner"); stc.CornerRadius = UDim.new(0, 6); stc.Parent = stopBtn

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -24, 0, 30)
statusLabel.Position = UDim2.new(0, 12, 0, 258)
statusLabel.BackgroundColor3 = Color3.fromRGB(32, 32, 38)
statusLabel.BorderSizePixel = 0
statusLabel.Text = "Status: IDLE"
statusLabel.TextColor3 = Color3.fromRGB(180, 180, 190)
statusLabel.TextSize = 13
statusLabel.Font = Enum.Font.Gotham
statusLabel.Parent = main
local stcorner = Instance.new("UICorner"); stcorner.CornerRadius = UDim.new(0, 6); stcorner.Parent = statusLabel

local hintLabel = Instance.new("TextLabel")
hintLabel.Size = UDim2.new(1, -24, 0, 90)
hintLabel.Position = UDim2.new(0, 12, 0, 298)
hintLabel.BackgroundTransparency = 1
hintLabel.Text = "1) Press Key — اختر الزر\n2) Toggle Key — مفتاح التشغيل\n3) Speed — من 1 إلى 1000\n4) START أو اضغط Toggle Key\n\nملاحظة: 1000 Hz ≈ 1000 ضغطة/ثانية.\nلو السيرفر كشفك، خفّض السرعة."
hintLabel.TextColor3 = Color3.fromRGB(140, 140, 150)
hintLabel.TextSize = 11
hintLabel.Font = Enum.Font.Gotham
hintLabel.TextXAlignment = Enum.TextXAlignment.Left
hintLabel.TextYAlignment = Enum.TextYAlignment.Top
hintLabel.TextWrapped = true
hintLabel.Parent = main

-- ============================================================
-- اختيار الزر
-- ============================================================
local function startPicking(button, configField)
    isPickingKey = true
    pickCallback = function(keyCode)
        config[configField] = keyCode
        button.Text = keyCode.Name
        isPickingKey = false
        pickCallback = nil
        statusLabel.Text = "Picked: " .. keyCode.Name
    end
    button.Text = "Press a key..."
    statusLabel.Text = "Waiting for key..."
end

pressBtn.MouseButton1Click:Connect(function()
    startPicking(pressBtn, "pressKey")
end)

toggleBtn.MouseButton1Click:Connect(function()
    startPicking(toggleBtn, "toggleKey")
end)

-- ============================================================
-- حلقة الإرسال — بدون تأخير، down + up مرة وحدة
-- ============================================================
local sendConn = nil
local lastSend = 0

local function startLoop()
    if sendConn then return end
    config.running = true
    statusLabel.Text = "Status: RUNNING (" .. config.rateHz .. " Hz, " .. config.pressKey.Name .. ")"
    statusLabel.TextColor3 = Color3.fromRGB(120, 220, 140)

    sendConn = RunService.Heartbeat:Connect(function()
        if not config.running then return end
        local now = os.clock()
        local interval = 1 / config.rateHz
        -- نرسل أكثر من مرة في الإطار لو السرعة عالية
        if now - lastSend >= interval then
            local sends = math.max(1, math.floor((now - lastSend) / interval))
            -- حد أقصى للإرسال في الإطار الواحد عشان ما يجمّد اللعبة
            sends = math.min(sends, 20)
            for _ = 1, sends do
                pcall(function()
                    VirtualInputManager:SendKeyEvent(true, config.pressKey, false, game)
                    VirtualInputManager:SendKeyEvent(false, config.pressKey, false, game)
                end)
            end
            lastSend = now
        end
    end)
end

local function stopLoop()
    config.running = false
    if sendConn then
        sendConn:Disconnect()
        sendConn = nil
    end
    statusLabel.Text = "Status: IDLE"
    statusLabel.TextColor3 = Color3.fromRGB(180, 180, 190)
end

startBtn.MouseButton1Click:Connect(startLoop)
stopBtn.MouseButton1Click:Connect(stopLoop)

-- ============================================================
-- مفتاح التشغيل/الإيقاف
-- ============================================================
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if isPickingKey and pickCallback then
        pickCallback(input.KeyCode)
        return
    end
    if input.KeyCode == config.toggleKey then
        if config.running then stopLoop() else startLoop() end
    end
end)

-- ============================================================
-- إخفاء وإغلاق
-- ============================================================
local minimized = false
hideBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    for _, child in ipairs(main:GetChildren()) do
        if child ~= titleBar and child ~= tp then
            child.Visible = not minimized
        end
    end
    main.Size = minimized and UDim2.new(0, 340, 0, 36) or UDim2.new(0, 340, 0, 400)
    hideBtn.Text = minimized and "+" or "–"
end)

closeBtn.MouseButton1Click:Connect(function()
    stopLoop()
    screenGui:Destroy()
end)

_G.spamBlockUI = {
    start = startLoop,
    stop = stopLoop,
    setRate = updateSlider,
    isRunning = function() return config.running end,
}

print("[SpamBlockUI v2] loaded")
print("  Press Key  : " .. config.pressKey.Name)
print("  Toggle Key : " .. config.toggleKey.Name)
print("  Speed      : " .. config.rateHz .. " Hz (max 1000)")
