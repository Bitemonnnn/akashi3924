_G.BoxFarm = true

local player = game.Players.LocalPlayer
local camera = workspace.CurrentCamera
local tweenService = game:GetService("TweenService")
local vim = game:GetService("VirtualInputManager")
local flySpeed = 130
local holdDuration = 2.6

local TakeBoxPos = Vector3.new(-23.70, 3.50, -456.97)
local DropBoxPos = Vector3.new(49.30, 2.50, -473.44)

local function smoothMove(targetPos)
    local char = player.Character or player.CharacterAdded:Wait()
    local hrp = char:WaitForChild("HumanoidRootPart", 5)
    if not hrp then return end
    
    local distance = (hrp.Position - targetPos).Magnitude
    local duration = distance / flySpeed
    
    local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Linear)
    local tween = tweenService:Create(hrp, tweenInfo, {CFrame = CFrame.new(targetPos)})
    tween:Play()
    tween.Completed:Wait()
end

local function mobileTapHold()
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp then
        hrp.Anchored = true
        
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("ProximityPrompt") then
                local part = obj.Parent
                if part and part:IsA("BasePart") and (part.Position - hrp.Position).Magnitude <= 15 then
                    obj:InputHoldBegin()
                    task.wait(holdDuration)
                    obj:InputHoldEnd()
                    break
                end
            end
        end
        
        pcall(function()
            if camera and camera.ViewportSize then
                local screenX = camera.ViewportSize.X / 2
                local screenY = camera.ViewportSize.Y / 2
                vim:SendTouchImpulse(Enum.TouchType.TouchDown, Vector2.new(screenX, screenY), 1)
                task.wait(holdDuration)
                vim:SendTouchImpulse(Enum.TouchType.TouchUp, Vector2.new(screenX, screenY), 1)
            end
        end)
        
        hrp.Anchored = false
    end
end

task.spawn(function()
    while _G.BoxFarm do
        local char = player.Character or player.CharacterAdded:Wait()
        local hrp = char:WaitForChild("HumanoidRootPart", 5)
        
        if hrp then
            smoothMove(TakeBoxPos)
            task.wait(0.5)
            mobileTapHold()
            task.wait(0.5)
            
            smoothMove(DropBoxPos)
            task.wait(0.5)
            mobileTapHold()
            task.wait(0.5)
        else
            task.wait(1)
        end
    end
end)
