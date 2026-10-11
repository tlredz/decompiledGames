local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Content.Types)

local function GetPositionOnCurve(pivot: CFrame, cframe: CFrame, cframe2: CFrame, value: number) -- 1 equivalent call inferred from this helper
	local v = math.clamp(value, 0, 1)
	return pivot:Lerp(cframe, v):Lerp(cframe:Lerp(cframe2, v), v)
end

return function(data)
	local object = data.Object
	local target = data.Target

	if not object then
		warn("Missing Object")
		return
	end

	if not target then
		warn("Missing Target")
		return
	end

	local pivot = nil

	if object:IsA("Model") then
		pivot = object:GetPivot()
	elseif object:IsA("BasePart") then
		pivot = object.CFrame
	end

	local cframe = nil

	if typeof(target) == "CFrame" then
		cframe = target
	elseif target:IsA("Model") then
		cframe = target.PrimaryPart.CFrame
	end

	local v = pivot:Lerp(cframe, 0.5) + Vector3.new(0, data.MiddleHeight or 0, 0)
	local numberValue = Instance.new("NumberValue")
	numberValue:GetPropertyChangedSignal("Value"):Connect(function()
		if typeof(target) == "CFrame" then
			cframe = target
		elseif target:IsA("Model") then
			cframe = target.PrimaryPart.CFrame
		end

		local positionOnCurve = GetPositionOnCurve(pivot, v, cframe, numberValue.Value) -- inferred equivalent call

		if data.AddtionalRotation then
			positionOnCurve *= data.AddtionalRotation
		end

		if data.ShouldSpin then
			positionOnCurve *= CFrame.Angles(0, 0.4363323129985824, 0)
		end

		object:PivotTo(positionOnCurve)
	end)
	local v2 = (pivot.Position - cframe.Position).Magnitude / (data.Speed or 2)
	local tween = TweenService:Create(numberValue, TweenInfo.new(v2, Enum.EasingStyle.Linear), {
		Value = 1
	})
	tween:Play()

	if data.SkipYield then
		tween.Completed:Connect(function(_)
			tween:Destroy()
			numberValue:Destroy()

			if not object.Parent then
				return
			end

			if data.Callback then
				data.Callback()
			end

			if data.ShouldRemove then
				object:Destroy()
			end
		end)
		return tween
	end

	tween.Completed:Wait()
	tween:Destroy()
	numberValue:Destroy()

	if not object.Parent then
		return
	end

	if data.Callback then
		data.Callback()
	end

	if data.ShouldRemove then
		object:Destroy()
	end
end