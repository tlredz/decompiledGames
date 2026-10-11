local TweenService = game:GetService("TweenService")
local ModelUtil = {}

function ModelUtil.HideModel(_, folder, flag: boolean, p)
	for _, part in ipairs(folder:GetDescendants()) do
		if not part:IsA("BasePart") then
			continue
		end

		if not part:GetAttribute("StartTransparnecy") then
			part:SetAttribute("StartTransparnecy", part.Transparency)
		end

		if p then
			TweenService:Create(part, p, {
				Transparency = flag and 1 or part:GetAttribute("StartTransparnecy")
			}):Play()
		else
			part.Transparency = flag and 1 or part:GetAttribute("StartTransparnecy")
		end
	end
end

function ModelUtil.TweenModelScale(_, instance, p: number, p2)
	local numberValue = Instance.new("NumberValue")
	numberValue.Value = instance:GetScale()

	local function OnValueChanged()
		instance:ScaleTo(numberValue.Value)
	end

	numberValue:GetPropertyChangedSignal("Value"):Connect(OnValueChanged)
	local tween = TweenService:Create(numberValue, p2, { Value = p })
	tween.Destroying:Connect(function()
		numberValue:Destroy()
	end)
	tween.Completed:Once(function()
		tween:Destroy()
	end)
	tween:Play()
	return tween
end

function ModelUtil.TweenModel(_, instance, cframe: CFrame, p, callback)
	local cframeValue = Instance.new("CFrameValue")
	cframeValue.Value = instance:GetPivot()

	local function OnValueChanged()
		instance:PivotTo(cframeValue.Value)
	end

	cframeValue:GetPropertyChangedSignal("Value"):Connect(OnValueChanged)
	local tween = TweenService:Create(cframeValue, p, { Value = cframe })
	tween.Destroying:Connect(function()
		cframeValue:Destroy()
	end)
	tween.Completed:Once(function()
		tween:Destroy()

		if callback then
			callback()
		end
	end)
	tween:Play()
	return tween
end

return ModelUtil