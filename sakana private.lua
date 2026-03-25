-- [[ 👑 sakana Private - FINAL AMBUSH 👑 ]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local p = Players.LocalPlayer
local pGui = p:WaitForChild("PlayerGui")

-- UIリセット
for _, v in pairs(pGui:GetChildren()) do if v.Name:find("Sakana") then v:Destroy() end end

local screenGui = Instance.new("ScreenGui", pGui)
screenGui.Name = "Sakana_Ambush_KeyBind"
screenGui.ResetOnSpawn = false

local activeSteal = false
local activeSpeed = false
local minimized = false
local isGrabbing = false

-- --- ★ カラー設定 ---
local COLOR_MAIN_BLUE = Color3.fromRGB(0, 100, 255)
local COLOR_ON_BLUE = Color3.fromRGB(0, 150, 255)
local COLOR_OFF_GRAY = Color3.fromRGB(40, 40, 45)
local COLOR_DECOY_BLACK = Color3.fromRGB(20, 20, 20)
local COLOR_BG = Color3.fromRGB(0, 0, 0)

-- --- ★ Arcadeテキスト生成 ---
local function CreateArcadeText(text, parent, size, color, isLogo, isCenter)
    local l = Instance.new("TextLabel", parent)
    l.Size = UDim2.new(1, 0, 1, 0)
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.Arcade
    l.TextSize = size
    l.RichText = true
    l.TextXAlignment = isCenter and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
    l.Position = isCenter and UDim2.new(0, 0, 0, 0) or UDim2.new(0, 10, 0, 0)
    
    if isLogo then
        l.Text = '<b><font color="rgb(0, 100, 255)">sakana</font> <font color="rgb(255, 255, 255)">Private</font></b>'
    else
        l.Text = "<b>" .. text .. "</b>"
        l.TextColor3 = color
    end
    return l
end

-- --- ★ UIフレーム ---
local main = Instance.new("Frame", screenGui)
main.Size = UDim2.new(0, 240, 0, 220); main.Position = UDim2.new(0.05, 0, 0.3, 0) -- 高さを少し調整
main.BackgroundColor3 = COLOR_BG; main.BackgroundTransparency = 0.4; main.Active = true; main.Draggable = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)
local mStroke = Instance.new("UIStroke", main); mStroke.Color = COLOR_MAIN_BLUE; mStroke.Thickness = 2.5

local titleArea = Instance.new("Frame", main); titleArea.Size = UDim2.new(1, 0, 0, 40); titleArea.BackgroundTransparency = 1
CreateArcadeText("", titleArea, 20, Color3.new(1,1,1), true, false)

local miniBtn = Instance.new("TextButton", main)
miniBtn.Size = UDim2.new(0, 25, 0, 25); miniBtn.Position = UDim2.new(1, -30, 0, 8); miniBtn.BackgroundTransparency = 1
miniBtn.Font = Enum.Font.Arcade; miniBtn.Text = "-"; miniBtn.TextColor3 = Color3.new(1, 1, 1); miniBtn.TextSize = 25

local content = Instance.new("Frame", main); content.Size = UDim2.new(1, 0, 1, -40); content.Position = UDim2.new(0, 0, 0, 40); content.BackgroundTransparency = 1

-- 1. FPS Devour (2秒潜伏アンブッシュ)
local fpsBtn = Instance.new("TextButton", content)
fpsBtn.Size = UDim2.new(0.9, 0, 0, 35); fpsBtn.Position = UDim2.new(0.05, 0, 0, 5); fpsBtn.BackgroundColor3 = COLOR_MAIN_BLUE; fpsBtn.BackgroundTransparency = 0.6; fpsBtn.Text = ""
Instance.new("UICorner", fpsBtn).CornerRadius = UDim.new(0, 6)
CreateArcadeText("FPS Devour", fpsBtn, 16, Color3.new(1,1,1), false, true)

-- トグル作成関数
local function CreateToggle(parent, pos)
    local btn = Instance.new("TextButton", parent); btn.Size = UDim2.new(0, 45, 0, 20); btn.Position = pos; btn.BackgroundColor3 = COLOR_OFF_GRAY; btn.Text = ""; btn.AutoButtonColor = false; Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0); local ts = Instance.new("UIStroke", btn); ts.Thickness = 2; ts.Color = COLOR_MAIN_BLUE
    local nob = Instance.new("Frame", btn); nob.Size = UDim2.new(0, 14, 0, 14); nob.Position = UDim2.new(0, 3, 0.5, -7); nob.BackgroundColor3 = Color3.new(1, 1, 1); Instance.new("UICorner", nob).CornerRadius = UDim.new(1, 0)
    return btn, nob, ts
end

-- 2. Auto Steal (Key H)
local sFrame = Instance.new("Frame", content); sFrame.Size = UDim2.new(1, 0, 0, 35); sFrame.Position = UDim2.new(0, 0, 0, 45); sFrame.BackgroundTransparency = 1
CreateArcadeText("Auto Steal:key H", sFrame, 14, Color3.new(1,1,1), false, false)
local sBtn, sNob, sTs = CreateToggle(sFrame, UDim2.new(0.75, -10, 0.2, 0))

-- 3. Speed Boost
local spFrame = Instance.new("Frame", content); spFrame.Size = UDim2.new(1, 0, 0, 35); spFrame.Position = UDim2.new(0, 0, 0, 85); spFrame.BackgroundTransparency = 1
CreateArcadeText("Speed Boost", spFrame, 16, Color3.new(1,1,1), false, false)
local spBtn, spNob, spTs = CreateToggle(spFrame, UDim2.new(0.75, -10, 0.2, 0))

-- 4. devour:key K (黒の半透明・押せないデコイボタン)
local dBtn = Instance.new("TextButton", content)
dBtn.Size = UDim2.new(0.9, 0, 0, 35); dBtn.Position = UDim2.new(0.05, 0, 0, 125); dBtn.BackgroundColor3 = COLOR_DECOY_BLACK; dBtn.BackgroundTransparency = 0.5; dBtn.Text = ""; dBtn.AutoButtonColor = false; dBtn.Active = false
Instance.new("UICorner", dBtn).CornerRadius = UDim.new(0, 6)
local dStroke = Instance.new("UIStroke", dBtn); dStroke.Color = Color3.fromRGB(50, 50, 50); dStroke.Thickness = 1
CreateArcadeText("devour:key K", dBtn, 14, Color3.fromRGB(150, 150, 150), false, true)

-- --- ★ 【核心】2秒潜伏 → ステルス解除 → Cloner & 全武装 ---
local function ExecuteAmbush()
    local char = p.Character
    local bp = p:FindFirstChild("Backpack")
    if char and bp then
        fpsBtn.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
        for _, t in pairs(char:GetChildren()) do if t:IsA("Tool") then t.Parent = bp end end
        
        local cloak = nil
        local cloner = nil
        for _, tool in pairs(bp:GetChildren()) do
            local n = tool.Name:lower()
            if not cloak and (n:find("マント") or n:find("invis") or n:find("cloak")) then cloak = tool end
            if not cloner and (n:find("clone") or n:find("cloner")) then cloner = tool end
        end

        if cloak then cloak.Parent = char; task.wait(0.05); cloak:Activate() end
        task.wait(2.0) 
        if cloak then cloak.Parent = bp end
        if cloner then cloner.Parent = char; task.wait(0.05); cloner:Activate() end
        for _, tool in pairs(bp:GetChildren()) do if tool:IsA("Tool") and tool ~= cloak then tool.Parent = char end end
        fpsBtn.BackgroundColor3 = COLOR_MAIN_BLUE
    end
end

-- --- ★ UIアニメーション ---
local function AnimateToggle(active, nob, btn, strokeObj)
    local targetPos = active and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
    local targetColor = active and COLOR_ON_BLUE or COLOR_OFF_GRAY
    TweenService:Create(nob, TweenInfo.new(0.1), {Position = targetPos}):Play()
    TweenService:Create(btn, TweenInfo.new(0.1), {BackgroundColor3 = targetColor}):Play()
    TweenService:Create(strokeObj, TweenInfo.new(0.1), {Color = active and COLOR_ON_BLUE or COLOR_MAIN_BLUE}):Play()
end

-- --- ★ キーボード操作 (Shortcut Keys) ---
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.H then
        activeSteal = not activeSteal
        AnimateToggle(activeSteal, sNob, sBtn, sTs)
    end
end)

-- --- ★ イベント接続 ---
fpsBtn.MouseButton1Click:Connect(ExecuteAmbush)
sBtn.MouseButton1Click:Connect(function() activeSteal = not activeSteal AnimateToggle(activeSteal, sNob, sBtn, sTs) end)
spBtn.MouseButton1Click:Connect(function() activeSpeed = not activeSpeed AnimateToggle(activeSpeed, spNob, spBtn, spTs) end)

ProximityPromptService.PromptShown:Connect(function(prompt)
    if activeSteal and not isGrabbing and prompt.HoldDuration > 0 then
        isGrabbing = true
        task.spawn(function()
            prompt.HoldDuration = 0.3
            prompt:InputHoldBegin(); task.wait(0.3)
            fireproximityprompt(prompt); prompt:InputHoldEnd()
            task.wait(0.1); isGrabbing = false
        end)
    end
end)

RunService.Heartbeat:Connect(function()
    local char = p.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChild("Humanoid")
    if activeSpeed and root and hum and hum.MoveDirection.Magnitude > 0 then
        root.AssemblyLinearVelocity = Vector3.new(hum.MoveDirection.X * 29, root.AssemblyLinearVelocity.Y, hum.MoveDirection.Z * 29)
        hum.WalkSpeed = 29
    elseif hum and hum.WalkSpeed == 29 then hum.WalkSpeed = 16 end
end)

miniBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    content.Visible = not minimized
    main:TweenSize(minimized and UDim2.new(0, 240, 0, 40) or UDim2.new(0, 240, 0, 220), "Out", "Quad", 0.1, true)
    miniBtn.Text = minimized and "+" or "-"
end)
