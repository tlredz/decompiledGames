local parent = script.Parent.Parent
local StateDependent = script.Parent:WaitForChild("StateDependent")
local Blocker = StateDependent:WaitForChild("Blocker")
local fx = StateDependent:WaitForChild("FX")
local adPortal = parent:WaitForChild("BasePortal"):WaitForChild("Door"):WaitForChild("AdPortal")

local function configureBlockerEffect(part, flag: boolean) -- 2 equivalent calls inferred from this helper
	if part:IsA("Part") then
		part.Transparency = flag and 1 or 0
		part.CanCollide = not flag
	end
end

local function configureVisualEffect(descendant, flag: boolean)
	if descendant:IsA("ParticleEmitter") or descendant:IsA("Light") or descendant:IsA("Beam") then
		descendant.Enabled = flag
	elseif descendant:IsA("UnionOperation") then
		descendant.Transparency = flag and 0 or 1

		if descendant.Name ~= "Arrow" then
			descendant.CanCollide = flag
		end
	elseif descendant:IsA("Sound") then
		if flag then
			descendant:Play()
		else
			descendant:Stop()
		end
	end
end

local function onAdStatusChange()
	local v = adPortal.Status == Enum.AdUnitStatus.Active

	for _, descendant in pairs(Blocker:GetDescendants()) do
		configureBlockerEffect(descendant, v) -- inferred equivalent call
	end

	for _, descendant in pairs(fx:GetDescendants()) do
		configureVisualEffect(descendant, v)
	end
end

adPortal:GetPropertyChangedSignal("Status"):Connect(onAdStatusChange)
Blocker.DescendantAdded:Connect(function(descendant)
	configureBlockerEffect(descendant, adPortal.Status == Enum.AdUnitStatus.Active) -- inferred equivalent call
end)
fx.DescendantAdded:Connect(function(descendant)
	configureVisualEffect(descendant, adPortal.Status == Enum.AdUnitStatus.Active)
end)
onAdStatusChange()