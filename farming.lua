-- [[ XENO SLOW TWEEN - NEW COMBO 1-2-3-4 - SPEED 15 ]] --
local LP = game:GetService("Players").LocalPlayer
local TS = game:GetService("TweenService")
local VIM = game:GetService("VirtualInputManager")

local StartPos = nil
local Running = false
local TweenSpeed = 15 
local RestTime = 330 -- 10:30 دقيقة

-- وظيفة الكومبو الجديد (1E -> 2E -> 3E -> 4E)
local function playCombo(target)
    local keys = {"One", "Two", "Three", "Four"}
    
    for _, keyName in ipairs(keys) do
        if not Running then break end
        
        -- ضغط الرقم
        VIM:SendKeyEvent(true, keyName, false, game)
        task.wait(0.15)
        VIM:SendKeyEvent(false, keyName, false, game)
        task.wait(0.4)
        
        -- تفعيل القدر (E)
        fireproximityprompt(target)
        task.wait(0.5) -- وقت إضافي عشان اللعبة تسجل الحركة
    end
end

-- وظيفة الـ Tween البطيء
local function slowTween(targetCF)
    local root = LP.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    
    local distance = (root.Position - targetCF.p).Magnitude
    local duration = distance / TweenSpeed
    local groundCF = CFrame.new(targetCF.p.X, root.Position.Y, targetCF.p.Z)
    
    local tween = TS:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = groundCF})
    tween:Play()
    tween.Completed:Wait()
end

-- GUI
local Gui = Instance.new("ScreenGui", game.CoreGui)
local Main = Instance.new("Frame", Gui)
Main.Size = UDim2.new(0, 180, 0, 100)
Main.Position = UDim2.new(0.5, -90, 0.1, 0)
Main.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Main.Draggable = true
Main.Active = true

local SaveBtn = Instance.new("TextButton", Main)
SaveBtn.Text = "1. حفظ مكان المكتب"
SaveBtn.Size = UDim2.new(1, 0, 0.5, 0)
SaveBtn.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
SaveBtn.TextColor3 = Color3.new(1,1,1)

local StartBtn = Instance.new("TextButton", Main)
StartBtn.Text = "2. بدء (كومبو 1-2-3-4)"
StartBtn.Size = UDim2.new(1, 0, 0.5, 0)
StartBtn.Position = UDim2.new(0, 0, 0.5, 0)
StartBtn.BackgroundColor3 = Color3.fromRGB(231, 76, 60)
StartBtn.TextColor3 = Color3.new(1,1,1)

SaveBtn.MouseButton1Click:Connect(function()
    if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
        StartPos = LP.Character.HumanoidRootPart.CFrame
        SaveBtn.Text = "تم الحفظ ✅"
        task.wait(1)
        SaveBtn.Text = "1. حفظ مكان المكتب"
    end
end)

StartBtn.MouseButton1Click:Connect(function()
    if not StartPos then return end
    Running = not Running
    StartBtn.Text = Running and "إيقاف" or "2. بدء (كومبو 1-2-3-4)"
    
    if Running then
        task.spawn(function()
            while Running do
                local pots = {}
                for _, v in pairs(workspace:GetDescendants()) do
                    if v:IsA("ProximityPrompt") and v.Parent.Name:lower():find("pot") then
                        local pCF = v.Parent:IsA("BasePart") and v.Parent.CFrame or v.Parent:GetModelCFrame()
                        table.insert(pots, {obj = v, cf = pCF, dist = (LP.Character.HumanoidRootPart.Position - pCF.p).Magnitude})
                    end
                end
                table.sort(pots, function(a, b) return a.dist < b.dist end)
                
                -- العمل على 3 قدور
                for i = 1, 3 do
                    if not Running or not pots[i] then break end
                    slowTween(pots[i].cf * CFrame.new(0, 0, 2.5))
                    task.wait(0.5)
                    playCombo(pots[i].obj)
                    task.wait(0.5)
                end
                
                -- الرجوع للمكتب
                slowTween(StartPos)
                
                -- استراحة 10:30 دقيقة
                if Running then
                    local startRest = tick()
                    while tick() - startRest < RestTime and Running do
                        local remaining = math.floor(RestTime - (tick() - startRest))
                        local mins = math.floor(remaining / 60)
                        local secs = remaining % 60
                        StartBtn.Text = string.format("باقي: %02d:%02d", mins, secs)
                        task.wait(1)
                    end
                    if Running then StartBtn.Text = "إيقاف السكربت" end
                end
            end
        end)
    end
end)