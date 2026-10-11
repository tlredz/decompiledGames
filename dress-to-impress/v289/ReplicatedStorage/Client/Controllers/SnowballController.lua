local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
game:GetService("CollectionService")
local Players = game:GetService("Players")
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local QuickAnimator = require(ReplicatedStorage.Utilities.QuickAnimator)
local Maid = require(ReplicatedStorage.Utilities.Maid)
local remoteEvent = GetRemoteEvent("Snowballs")
local VFXUtil = require(ReplicatedStorage.Utilities.VFXUtil)
local snowballHit = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("VFX"):WaitForChild("SnowballHit")
local LocalPlayer = Players.LocalPlayer
local hud = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("HUD")
local snowball = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Snowball")
local holdingSnowball = false
local maid = Maid.new()
local highlight = Instance.new("Highlight")
highlight.FillTransparency = 1
highlight.OutlineColor = Color3.new(1, 1, 1)
local TouchEnabled = UserInputService.TouchEnabled

if TouchEnabled then
	local mouseEnabled = UserInputService.KeyboardEnabled and UserInputService.MouseEnabled
	TouchEnabled = not mouseEnabled
end

local function initFrameData()
	local snowball2 = hud.Snowball
	snowball2.Text = (TouchEnabled and "Double Tap" or "Click") .. " to throw!"
	snowball2.TextLabel.Text = (TouchEnabled and "Double Tap" or "Click") .. " to throw!"
end

local function GetPositionOnCurve(cframe: CFrame, cframe2: CFrame, cframe3: CFrame, value: number) -- 1 equivalent call inferred from this helper
	local v = math.clamp(value, 0, 1)
	return cframe:Lerp(cframe2, v):Lerp(cframe2:Lerp(cframe3, v), v)
end

local SnowballController = { Name = "SnowballController" }

function SnowballController:MakeVFX(position: Vector3)
	local clone = snowballHit:Clone()
	clone.Position = position
	clone.Parent = workspace
	VFXUtil:EmitAll(clone)
	task.delay(2, function()
		clone:Destroy()
	end)
end

function SnowballController:Throw(instance, position: Vector3)
	local rightHand = instance:FindFirstChild("RightHand")

	if not rightHand then
		warn("Cannon find Thrower's hand")
		return
	end

	local clone = snowball:Clone()
	clone:PivotTo(CFrame.new(rightHand.Position, position))
	clone.PrimaryPart:SetAttribute("Thrown", true)
	clone.Parent = workspace:FindFirstChild("Snowballs") or workspace.Debris
	VFXUtil:ToggleEnable(clone, true)
	clone.PrimaryPart.Trail.Enabled = true
	local cframe = rightHand.CFrame
	local cframe2 = CFrame.new(position)
	local v = cframe:Lerp(cframe2, 0.5) + createVector(0, 5, 0)
	local numberValue = Instance.new("NumberValue")
	numberValue:GetPropertyChangedSignal("Value"):Connect(function()
		local positionOnCurve = GetPositionOnCurve(cframe, v, cframe2, numberValue.Value) -- inferred equivalent call
		clone:PivotTo(positionOnCurve)
	end)
	local v2 = (cframe.Position - cframe2.Position).Magnitude / 50
	local tween = TweenService:Create(numberValue, TweenInfo.new(v2, Enum.EasingStyle.Linear), {
		Value = 1
	})
	tween:Play()
	tween.Completed:Wait()
	tween:Destroy()
	numberValue:Destroy()
	local position2 = clone.PrimaryPart.Position
	clone.PrimaryPart.Transparency = 1
	clone.PrimaryPart.Trail.Enabled = false
	clone.PrimaryPart.Trail.Lifetime = 0.15
	VFXUtil:ToggleEnable(clone, false)
	self:MakeVFX(position2)
	task.wait(1)
	clone:Destroy()
end

local function ToggleInfo(visible) -- 2 equivalent calls inferred from this helper
	hud.Snowball.Visible = visible
end

local mouse = LocalPlayer:GetMouse()

local function TrackSnowball(character)
	character:WaitForChild("Humanoid")
	character:WaitForChild("HumanoidRootPart")
	character:GetAttributeChangedSignal("HoldingSnowball"):Connect(function()
		holdingSnowball = character:GetAttribute("HoldingSnowball")

		if not holdingSnowball then
			maid:DoCleaning()
			return
		end

		local v = 0

		local function OnActivated() -- 1 equivalent call inferred from this helper
			local now = os.clock()

			if now - v < 0.25 then
				return true
			end

			v = now
			return false
		end

		maid:GiveTask(UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if gameProcessed then
				return
			end

			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonR2 then
				remoteEvent:FireServer(mouse.Hit.Position)
				maid:DoCleaning()
			elseif input.UserInputType == Enum.UserInputType.Touch and OnActivated() then -- inferred equivalent call
				remoteEvent:FireServer(mouse.Hit.Position)
				maid:DoCleaning()
			end
		end))
		maid:GiveTask(function()
			highlight.Parent = script
			ToggleInfo(false) -- inferred equivalent call
		end)
		ToggleInfo(true) -- inferred equivalent call
	end)
end

function SnowballController.Start(_)
	local v = nil

	local function SetAnimator(character) -- 2 equivalent calls inferred from this helper
		if v then
			v:Destroy()
		end

		character:WaitForChild("Humanoid")
		v = QuickAnimator.new(character, { Throw = 135577978700165 })
	end

	LocalPlayer.CharacterAdded:Connect(function(character)
		character:WaitForChild("Humanoid")
		SetAnimator(character) -- inferred equivalent call
		TrackSnowball(character)
	end)
	local character = LocalPlayer.Character

	if character then
		SetAnimator(character) -- inferred equivalent call
		TrackSnowball(character)
	end

	remoteEvent.OnClientEvent:Connect(function(p, p2)
		if p == LocalPlayer.Character and v then
			v:Play("Throw")
		end

		task.wait(0.25)
		SnowballController:Throw(p, p2)
	end)
	task.delay(2, function()
		local snowball2 = hud.Snowball
		snowball2.Text = (TouchEnabled and "Double Tap" or "Click") .. " to throw!"
		snowball2.TextLabel.Text = (TouchEnabled and "Double Tap" or "Click") .. " to throw!"
	end)
end

function SnowballController.Init(_) end

return SnowballController