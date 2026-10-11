game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local function IsAbsolutelyVisible(instance)
	if instance == nil then
		return false
	end

	if instance:IsA("ScreenGui") then
		return instance.Enabled
	end

	if instance:IsA("GuiObject") then
		return instance.Visible and IsAbsolutelyVisible(instance.Parent)
	end

	if instance.Parent then
		return IsAbsolutelyVisible(instance.Parent)
	end

	return false
end

local function SetupAbsolutelyVisibleAttribute(instance) -- 1 equivalent call inferred from this helper
	local function TrackVisibility(instance2)
		if instance2:IsA("ScreenGui") then
			instance2:GetPropertyChangedSignal("Enabled"):Connect(function()
				if instance2.Enabled then
					instance:SetAttribute("AbsolutelyVisible", IsAbsolutelyVisible(instance))
				else
					instance:SetAttribute("AbsolutelyVisible", false)
				end
			end)
		elseif instance2:IsA("GuiObject") then
			instance2:GetPropertyChangedSignal("Visible"):Connect(function()
				if instance2.Visible then
					instance:SetAttribute("AbsolutelyVisible", IsAbsolutelyVisible(instance))
				else
					instance:SetAttribute("AbsolutelyVisible", false)
				end
			end)
			TrackVisibility(instance2.Parent)
		elseif instance2.Parent then
			TrackVisibility(instance2.Parent)
		end
	end

	TrackVisibility(instance)
	instance:SetAttribute("AbsolutelyVisible", IsAbsolutelyVisible(instance))
end

function SetupLoadingCircles(instance)
	local children = {}
	local v = {}
	local v2 = false

	local function CreateTweens()
		v2 = true

		for _, child in pairs(instance:GetChildren()) do
			if child.Name ~= "Circle" then
				continue
			end

			table.insert(children, child)
			v[child] = {
				Big = TweenService:Create(child, TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
					Size = UDim2.fromScale(0.6, 0.6),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				}),
				Small = TweenService:Create(
					child,
					TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					{ Size = child.Size, BackgroundColor3 = child.BackgroundColor3 }
				)
			}
			local v3 = child
			v[child].Big.Completed:Connect(function()
				v[v3].Small:Play()
			end)
		end

		table.sort(children, function(a, b)
			return a.LayoutOrder < b.LayoutOrder
		end)
	end

	instance:GetAttributeChangedSignal("AbsolutelyVisible"):Connect(function()
		if instance:GetAttribute("AbsolutelyVisible") then
			if not v2 then
				CreateTweens()
			end

			while instance:GetAttribute("AbsolutelyVisible") do
				for _, v3 in pairs(children) do
					v[v3].Big:Play()
					task.wait(0.1)
				end

				task.wait(0.5)
			end
		end
	end)
	SetupAbsolutelyVisibleAttribute(instance) -- inferred equivalent call
end

CollectionService:GetInstanceAddedSignal("LoadingCircles"):Connect(SetupLoadingCircles)

for _, v in pairs(CollectionService:GetTagged("LoadingCircles")) do
	SetupLoadingCircles(v)
end