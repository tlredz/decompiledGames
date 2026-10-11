game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Maid = require(ReplicatedStorage.Utilities.Maid)
local ActiveClones = workspace.ActiveClones
local RunwayEffects = ReplicatedStorage.Assets.RunwayEffects
local VFXUtil = require(ReplicatedStorage.Utilities.VFXUtil)
local UIPart = RunwayEffects.Snowman.UIPart
local maid = Maid.new()

local function getAspectRatio(p) -- 1 equivalent call inferred from this helper
	return p.X / p.Y
end

local function getHeight(_, p, p2) -- 1 equivalent call inferred from this helper
	return -2 * p * p2
end

local function getWidth(viewportSize, p, p2) -- 1 equivalent call inferred from this helper
	return -2 * (getAspectRatio(viewportSize) * p) * p2 -- inferred equivalent call
end

local tweenInfo = TweenInfo.new(0.75, Enum.EasingStyle.Exponential)
TweenInfo.new(0.5, Enum.EasingStyle.Back)
local Size = UIPart.Size
local CurrentCamera = workspace.CurrentCamera

local function SetPartSize(clone)
	local v = math.tan(math.rad(CurrentCamera.FieldOfView) / 2)
	local viewportSize = CurrentCamera.ViewportSize
	clone.CFrame = CurrentCamera.CFrame * CFrame.new(0, 0, -1.5)
	clone.Size = Vector3.new(getWidth(viewportSize, v, -1), getHeight(nil, v, -1), 1) -- inferred equivalent call
end

return function()
	if maid then
		maid:DoCleaning()
	end

	if #ActiveClones:GetChildren() < 1 then
		return
	end

	local clone = UIPart:Clone()
	local clone2 = RunwayEffects.Snowman.SnowmanModel:Clone()
	local clone3 = RunwayEffects.Snowman.SnowmanModel:Clone()
	clone3.Parent = workspace.Debris
	clone2.Parent = workspace.Debris
	SetPartSize(clone)
	local vector = Vector3.new(clone.Size.X * 1.15, -clone.Size.Y * 1.15, 0)
	local vector2 = Vector3.new(-clone.Size.X * 1.15, -clone.Size.Y * 1.15, 0)
	maid:GiveTask(function()
		VFXUtil:ToggleEnable(clone, false)
		TweenService:Create(clone, TweenInfo.new(0.4), { Transparency = 1 }):Play()
		local lastTime = tick()
		local renderSteppedConnection = nil
		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			SetPartSize(clone)
			vector = Vector3.new(clone.Size.X * 1.15, -clone.Size.Y * 1.15, 0)
			vector2 = Vector3.new(-clone.Size.X * 1.15, -clone.Size.Y * 1.15, 0)
			local v = tick() - lastTime

			if v > 0.495 then
				clone2:Destroy()
				clone:Destroy()
				clone3:Destroy()
				renderSteppedConnection:Disconnect()
				renderSteppedConnection = nil
			else
				local value = TweenService:GetValue(v / 0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.In)
				clone.Left.Position = clone.Left.Position:Lerp(vector, value)
				clone.Right.Position = clone.Right.Position:Lerp(vector2, value)
				clone2.Transparency = value - 0.05
				clone3.Transparency = value - 0.05
				clone2.CFrame = clone.Left.WorldCFrame
				clone3.CFrame = clone.Right.WorldCFrame
			end
		end)
	end)
	clone.Left.Position = vector
	clone.Right.Position = vector2
	local lastTime = tick()
	maid:GiveTask(RunService.RenderStepped:Connect(function()
		SetPartSize(clone)
		vector = Vector3.new(clone.Size.X * 1.15, -clone.Size.Y * 1.15, 0)
		vector2 = Vector3.new(-clone.Size.X * 1.15, -clone.Size.Y * 1.15, 0)
		local v = tick() - lastTime

		if v > 0.85 then
			clone.Left.Position = clone.Left.Position:Lerp(
				Vector3.new(clone.Size.X / 1.5, -clone.Size.Y / 1.75, 0),
				0.07
			)
			clone.Right.Position = clone.Right.Position:Lerp(
				Vector3.new(-clone.Size.X / 1.5, -clone.Size.Y / 1.75, 0),
				0.07
			)
		else
			local value = TweenService:GetValue(v / 0.85, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			clone.Left.Position = vector:Lerp(Vector3.new(clone.Size.X / 1.5, -clone.Size.Y / 1.75, 0), value)
			clone.Right.Position = vector2:Lerp(Vector3.new(-clone.Size.X / 1.5, -clone.Size.Y / 1.75, 0), value)
		end

		clone2.CFrame = clone.Left.WorldCFrame
		clone3.CFrame = clone.Right.WorldCFrame
	end))
	clone.Parent = workspace
	TweenService:Create(clone, tweenInfo, { Transparency = 0.86 }):Play()
	VFXUtil:EmitAll(clone2)
	VFXUtil:EmitAll(clone3)
	VFXUtil:EmitAll(clone)
	local snowflakes = clone:FindFirstChild("Snowflakes")

	if snowflakes then
		snowflakes.Enabled = true
	end

	task.delay(4.5, function()
		maid:DoCleaning()
	end)
	maid:GiveTask(ActiveClones:GetChildren()[1].AncestryChanged:Connect(function(_, parent)
		if parent == nil then
			maid:DoCleaning()
		end
	end))
end