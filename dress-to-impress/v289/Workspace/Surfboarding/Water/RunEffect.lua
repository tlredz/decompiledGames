local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")
local MaterialService = game:GetService("MaterialService")
require(ReplicatedStorage:WaitForChild("Utilities"):WaitForChild("VFXUtil_Version2"))
local random = Random.new()
local Top = script.Parent:WaitForChild("Top")
local Middle = script.Parent:WaitForChild("Middle")
local Bottom = script.Parent:WaitForChild("Bottom")
local Ocean = MaterialService:WaitForChild("Ocean")
local plane002 = Top:WaitForChild("Plane.002")
local texture = Bottom:WaitForChild("Plane.002"):WaitForChild("Texture")
coroutine.resume(coroutine.create(function()
	while true do
		local main = plane002:WaitForChild("Main")
		main.OffsetStudsU += 0.1
		local main2 = plane002:WaitForChild("Main")
		main2.OffsetStudsV += 0.1
		local main2_2 = plane002:WaitForChild("Main2")
		main2_2.OffsetStudsU += 0.125
		local main2_3 = plane002:WaitForChild("Main2")
		main2_3.OffsetStudsV += 0.125
		local secondary = plane002:WaitForChild("Secondary")
		secondary.OffsetStudsU += 0.15
		local secondary2 = plane002:WaitForChild("Secondary")
		secondary2.OffsetStudsV += 0.15
		texture.OffsetStudsU += 0.075
		texture.OffsetStudsV += 0.075
		task.wait(0.02)
	end
end))
coroutine.resume(coroutine.create(function()
	while true do
		for i = 1, #Ocean:GetChildren() do
			plane002.MaterialVariant = tostring(i)
			task.wait(0.05)
		end
	end
end))

local function sineEase(alpha) -- 1 equivalent call inferred from this helper
	return -(math.cos(3.141592653589793 * alpha) - 1) / 2
end

local function lerpBone(bone)
	local alpha = bone:GetAttribute("alpha")
	local from = bone:GetAttribute("from")
	local goal = bone:GetAttribute("goal")
	local speed = bone:GetAttribute("speed")
	local name = bone.Name
	local v = alpha + speed
	local lerped = from:Lerp(goal, sineEase(alpha)) -- inferred equivalent call
	bone.CFrame = lerped
	local child = Middle:WaitForChild("Plane.002"):FindFirstChild(name)
	local child2 = Bottom:WaitForChild("Plane.002"):FindFirstChild(name)

	if child then
		child.CFrame = lerped
	end

	if child2 then
		child2.CFrame = lerped
	end

	bone:SetAttribute("alpha", v)
end

local function setBone(bone)
	bone:SetAttribute("from", bone.CFrame)
	bone:SetAttribute("goal", bone:GetAttribute("originalPlace") * CFrame.new(0, random:NextNumber(-3, 0.5), 0))
	bone:SetAttribute("alpha", 0)
	bone:SetAttribute("speed", random:NextNumber(0.001, 0.006))
end

coroutine.resume(coroutine.create(function()
	for _, bone in pairs(plane002:GetChildren()) do
		if bone:IsA("Bone") then
			bone:SetAttribute(
				"originalPlace",
				CFrame.new(bone.Position.X, 144.194, bone.Position.Z) * bone.CFrame.Rotation
			)
		end
	end

	while true do
		for _, bone in pairs(plane002:GetChildren()) do
			if not bone:IsA("Bone") or bone:GetAttribute("dontMove") then
				continue
			end

			local alpha = bone:GetAttribute("alpha")

			if not alpha or alpha >= 1 then
				setBone(bone)
			end

			lerpBone(bone)
		end

		task.wait(0.01)
	end
end))