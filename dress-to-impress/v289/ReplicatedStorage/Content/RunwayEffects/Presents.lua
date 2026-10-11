local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local ActiveClones = workspace.ActiveClones
local RunwayEffects = ReplicatedStorage.Assets.RunwayEffects
local RunwayEffectUtils = require(ReplicatedStorage.Utilities.RunwayEffectUtils)
local ModelUtil = require(ReplicatedStorage.Utilities.ModelUtil)
local random = Random.new()
local _ = {
	{ Box = "rbxassetid://112874302367989", Bow = Color3.fromRGB(255, 211, 108) },
	{ Box = "rbxassetid://140462393267503", Bow = Color3.fromRGB(198, 44, 212) },
	{ Box = "rbxassetid://87499210676143", Bow = Color3.fromRGB(103, 170, 209) }
}

local function CreateToy(pivot: CFrame, parent)
	local children = RunwayEffects.Presents.Toys:GetChildren()
	local integer = random:NextInteger(1, #children)
	local v = children[integer]

	if not v then
		warn(integer, children)
		return
	end

	local clone = v:Clone()
	clone:ScaleTo(clone:GetScale() * 1.3)
	clone:PivotTo(CFrame.new(pivot.Position + createVector(0, 0.25, 0)) * CFrame.Angles(0, math.rad((random:NextNumber(-45, 45))), 0))
	clone.Parent = parent
	task.delay(2.5, function()
		ModelUtil:HideModel(clone, true, TweenInfo.new(0.5))
	end)
end

local function ShakePresent(clone, parent)
	local cframe = clone.PrimaryPart.CFrame

	for _ = 1, math.random(9, 12) do
		local cframe2 = CFrame.Angles(
			(math.random() - 0.5) * 0.3,
			(math.random() - 0.5) * 0.3,
			(math.random() - 0.5) * 0.3
		)

		if not (clone.Parent and clone.PrimaryPart) then
			return
		end

		TweenService:Create(clone.PrimaryPart, TweenInfo.new(0.05, Enum.EasingStyle.Linear), {
			CFrame = cframe * cframe2
		}):Play()
		task.wait(0.05)
	end

	if not (clone.Parent and clone.PrimaryPart) then
		return
	end

	RunwayEffectUtils:emitParticle("PresentPoof", clone.PrimaryPart.CFrame, 2, parent)
	clone.PrimaryPart.Poof.PlaybackSpeed = math.random(97, 103) / 100
	clone.PrimaryPart.Poof:Play()
	CreateToy(clone:GetPivot(), parent)
	ModelUtil:TweenModelScale(
		clone,
		clone:GetScale() * 1.35,
		TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
	)
	ModelUtil:HideModel(clone, true, TweenInfo.new(0.3))
end

local function CreateGifts(p, p2, folder)
	local clones = {}
	local integer = random:NextInteger(-180, 180)
	local total = 0.95
	local children = RunwayEffects.Presents.Gifts:GetChildren()

	if #children == 0 then
		return
	end

	local v = integer

	for i = 1, p2 do
		local clone = children[random:NextInteger(1, #children)]:Clone()
		local v2 = random:NextNumber(8, 11) / 10
		clone:ScaleTo(0.01)
		clone:PivotTo((CFrame.new(p.Position + Vector3.new(math.cos(v) * 4.5, 0, math.sin(v) * 4.5), p.Position)))
		clone.Parent = folder
		RunwayEffectUtils:scaleModel(
			clone,
			v2,
			TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			function(p3)
				clone:ScaleTo(p3)
			end
		)
		v = 6.283185307179586 / p2 * i + integer
		table.insert(clones, clone)
		clone.PrimaryPart.Jingle.PitchShift.Octave = total
		clone.PrimaryPart.Jingle:Play()
		total += 0.05
		local number = random:NextNumber(0.35, 1)
		task.delay(number, function()
			ShakePresent(clone, folder)
		end)
		task.wait(0.175)
	end

	return clones
end

return function()
	local folder = Instance.new("Folder")
	folder.Name = "DebrisCatcher"
	folder.Parent = workspace.Debris
	local count = #ActiveClones:GetChildren()

	if count < 1 then
		return
	end

	local v = 5 / count

	for _, child in ActiveClones:GetChildren() do
		local v2 = child
		task.spawn(function()
			CreateGifts(v2:GetPivot() * CFrame.new(0, -4, 0), v, folder)
			task.delay(6, function()
				folder:Destroy()
			end)
		end)
	end
end