local createVector = vector.create
game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
TweenInfo.new(5)
local ActiveClones = workspace.ActiveClones
local _ = {
	"Head",
	"LeftFoot",
	"UpperTorso",
	"LeftUpperLeg",
	"LowerTorso",
	"LeftUpperArm",
	"LeftLowerLeg",
	"LeftHand",
	"LeftLowerArm",
	"RightFoot",
	"RightUpperLeg",
	"RightUpperArm",
	"RightLowerLeg",
	"RightHand",
	"RightLowerArm"
}
local RunwayEffectUtils = require(ReplicatedStorage.Utilities.RunwayEffectUtils)
local RunwayEffects = ReplicatedStorage.Assets.RunwayEffects
local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
local random = Random.new()
return function()
	local folder = Instance.new("Folder")
	folder.Name = "DebrisCatcher"
	folder.Parent = workspace.Debris

	for _, child in ActiveClones:GetChildren() do
		local folder2 = child
		task.spawn(function()
			local pivot = folder2:GetPivot()
			RunwayEffectUtils:emitParticle("Explode", pivot, 1, folder)
			raycastParams.FilterDescendantsInstances = { folder2:GetDescendants() }

			local function launch(clone, p, p2)
				local vector = Vector3.new(random:NextNumber(-6, 6), 0, random:NextNumber(-6, 6))
				local raycast = RunwayEffectUtils:raycast(
					pivot.Position + vector,
					createVector(-0, -1, -0),
					25,
					raycastParams
				)

				if raycast then
					local number = random:NextNumber(1, 2)
					local number2 = random:NextNumber(1, 2)
					RunwayEffectUtils:debrisPart(
						clone,
						CFrame.new(raycast.Position + createVector(0, 1, 0)),
						Vector3.new(number, number2, number),
						p2,
						p,
						Vector3.new(
							random:NextNumber(-1.5, 1.5),
							random:NextNumber(0.5, 2),
							random:NextNumber(-1.5, 1.5)
						),
						random:NextNumber(15, 25),
						raycast.Instance.Color,
						raycast.Instance.Material,
						folder
					)
				end
			end

			for _ = 1, 10 do
				launch(RunwayEffects.ExplosionDebris1:Clone(), true, random:NextNumber(2, 3))
			end

			for _ = 1, 8 do
				launch(RunwayEffects.ExplosionDebris2:Clone(), false, random:NextNumber(1, 1.5))
			end
		end)
	end

	task.delay(5, function()
		folder:Destroy()
	end)
end