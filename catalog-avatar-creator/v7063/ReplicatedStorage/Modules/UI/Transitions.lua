local Transitions = {}
local TweenService = game:GetService("TweenService")
Transitions.TweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
Transitions.PanelStartScale = 0.96

local function GetBasePosition(canvasGroup) -- 3 equivalent calls inferred from this helper
	if canvasGroup:GetAttribute("TransitionSliding") then
		return canvasGroup:GetAttribute("TransitionBasePosition") or canvasGroup.Position
	end

	return canvasGroup.Position
end

local function GetPanelScale(canvasGroup) -- 3 equivalent calls inferred from this helper
	local v = canvasGroup:FindFirstChild("TransitionScale")

	if not v then
		v = Instance.new("UIScale")
		v.Name = "TransitionScale"
		v.Parent = canvasGroup
	end

	return v
end

local function GetCanvasStrokes(canvasGroup)
	local uiStrokes = {}

	for _, uiStroke in canvasGroup:GetChildren() do
		if not uiStroke:IsA("UIStroke") then
			continue
		end

		if uiStroke:GetAttribute("TransitionBaseTransparency") == nil then
			uiStroke:SetAttribute("TransitionBaseTransparency", uiStroke.Transparency)
		end

		table.insert(uiStrokes, uiStroke)
	end

	return uiStrokes
end

local function BumpGeneration(instance) -- 2 equivalent calls inferred from this helper
	local v = (instance:GetAttribute("TransitionGeneration") or 0) + 1
	instance:SetAttribute("TransitionGeneration", v)
	return v
end

local function Open(instance, p, canvasGroup, p2)
	local bumpGeneration = BumpGeneration(instance) -- inferred equivalent call
	local slide = p2 and p2.Slide
	local v

	if canvasGroup == nil or slide ~= nil then
		v = false
	else
		v = p2 == nil or p2.ScalePanel ~= false
	end

	if p then
		local backgroundTransparency = p.BackgroundTransparency
		p.BackgroundTransparency = 1
		TweenService:Create(p, Transitions.TweenInfo, {
			BackgroundTransparency = backgroundTransparency
		}):Play()
	end

	instance.Visible = true

	if canvasGroup then
		if canvasGroup:IsA("CanvasGroup") then
			canvasGroup.GroupTransparency = 1
			TweenService:Create(canvasGroup, Transitions.TweenInfo, { GroupTransparency = 0 }):Play()

			for _, v2 in GetCanvasStrokes(canvasGroup) do
				v2.Transparency = 1
				TweenService:Create(v2, Transitions.TweenInfo, {
					Transparency = v2:GetAttribute("TransitionBaseTransparency")
				}):Play()
			end
		end

		local panelScale = GetPanelScale(canvasGroup) -- inferred equivalent call

		if v then
			panelScale.Scale = Transitions.PanelStartScale
			TweenService:Create(panelScale, Transitions.TweenInfo, { Scale = 1 }):Play()
		else
			panelScale.Scale = 1
		end

		if slide then
			local position = GetBasePosition(canvasGroup) -- inferred equivalent call
			canvasGroup:SetAttribute("TransitionBasePosition", position)
			canvasGroup:SetAttribute("TransitionSliding", true)
			canvasGroup.Position = position + UDim2.fromOffset(slide.X, slide.Y)
			local tween = TweenService:Create(canvasGroup, Transitions.TweenInfo, {
				Position = position
			})
			tween:Play()
			tween.Completed:Once(function()
				if instance:GetAttribute("TransitionGeneration") == bumpGeneration then
					canvasGroup:SetAttribute("TransitionSliding", nil)
				end
			end)
		elseif canvasGroup:GetAttribute("TransitionSliding") then
			canvasGroup.Position = GetBasePosition(canvasGroup) -- inferred equivalent call
			canvasGroup:SetAttribute("TransitionSliding", nil)
		end
	end
end

local function Close(instance, p, canvasGroup, p2)
	if not instance.Visible then
		return
	end

	local bumpGeneration = BumpGeneration(instance) -- inferred equivalent call
	local slide = p2 and p2.Slide
	local v

	if canvasGroup == nil or slide ~= nil then
		v = false
	else
		v = p2 == nil or p2.ScalePanel ~= false
	end

	local v2 = {}
	local backgroundTransparency = p and p.BackgroundTransparency

	if p then
		table.insert(v2, TweenService:Create(p, Transitions.TweenInfo, {
			BackgroundTransparency = 1
		}))
	end

	if v then
		table.insert(
			v2,
			TweenService:Create(GetPanelScale(canvasGroup), Transitions.TweenInfo, { -- inferred equivalent call
				Scale = Transitions.PanelStartScale
			})
		)
	end

	if canvasGroup and canvasGroup:IsA("CanvasGroup") then
		table.insert(v2, TweenService:Create(canvasGroup, Transitions.TweenInfo, {
			GroupTransparency = 1
		}))

		for _, v3 in GetCanvasStrokes(canvasGroup) do
			table.insert(v2, TweenService:Create(v3, Transitions.TweenInfo, { Transparency = 1 }))
		end
	end

	local position

	if canvasGroup and slide then
		position = GetBasePosition(canvasGroup) -- inferred equivalent call
		canvasGroup:SetAttribute("TransitionBasePosition", position)
		canvasGroup:SetAttribute("TransitionSliding", true)
		table.insert(v2, TweenService:Create(canvasGroup, Transitions.TweenInfo, {
			Position = position + UDim2.fromOffset(slide.X, slide.Y)
		}))
	end

	for _, v3 in v2 do
		v3:Play()
	end

	if #v2 > 0 then
		v2[1].Completed:Wait()
	else
		task.wait(Transitions.TweenInfo.Time)
	end

	if instance:GetAttribute("TransitionGeneration") ~= bumpGeneration then
		return
	end

	instance.Visible = false

	if p and backgroundTransparency then
		p.BackgroundTransparency = backgroundTransparency
	end

	if canvasGroup then
		local panelScale = GetPanelScale(canvasGroup) -- inferred equivalent call
		panelScale.Scale = 1

		if canvasGroup:IsA("CanvasGroup") then
			canvasGroup.GroupTransparency = 0

			for _, v3 in GetCanvasStrokes(canvasGroup) do
				v3.Transparency = v3:GetAttribute("TransitionBaseTransparency")
			end
		end

		if position then
			canvasGroup.Position = position
			canvasGroup:SetAttribute("TransitionSliding", nil)
		end
	end
end

function Transitions.Show(p, parent, p2)
	Open(p, p, parent, p2)
end

function Transitions.Hide(p, parent, p2)
	Close(p, p, parent, p2)
end

function Transitions.ShowPanel(parent, p)
	Open(parent, nil, parent, p)
end

function Transitions.HidePanel(parent, p)
	Close(parent, nil, parent, p)
end

return Transitions