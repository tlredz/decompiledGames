game:GetService("Players")
local v = {
	Mermaid = {
		Man = {
			Idle1 = "rbxassetid://18181341155",
			Idle2 = "rbxassetid://18181345574",
			Walk = "rbxassetid://17865618121",
			Run = "rbxassetid://17865621216"
		},
		Woman = {
			Idle1 = "rbxassetid://18181341155",
			Idle2 = "rbxassetid://18181345574",
			Walk = "rbxassetid://17865618121",
			Run = "rbxassetid://17865621216"
		}
	},
	Human = {
		Man = {
			Idle1 = "rbxassetid://16054158840",
			Idle2 = "rbxassetid://16054158840",
			Walk = "rbxassetid://17502846275",
			Run = "rbxassetid://17502847887"
		},
		Woman = {
			Idle1 = "rbxassetid://18110807486",
			Idle2 = "rbxassetid://18110814582",
			Walk = "rbxassetid://18322253389",
			Run = "rbxassetid://18322246554"
		}
	}
}
local v2 = {}

for _, v3 in v do
	for _, v4 in v3 do
		for _, v5 in v4 do
			table.insert(v2, v5)
		end
	end
end

local function replace(instance, animationId)
	local animation = Instance.new("Animation")
	local numberValue = instance:FindFirstChild("Weight") and Instance.new("NumberValue", animation)

	if numberValue then
		numberValue.Name = "Weight"
		numberValue.Value = instance.Weight.Value
	end

	animation.Name = instance.Name
	animation.AnimationId = animationId
	local parent = instance.Parent
	instance:Destroy()
	animation.Parent = parent
end

local function MermaidTail(p)
	local parent = script.Parent
	local humanoid = parent.Humanoid
	local animate = script.Parent:FindFirstChild("Animate")

	if not animate then
		warn("early retrun")
		return
	end

	warn(animate:GetFullName(), animate:GetChildren(), animate:FindFirstChild("walk"))
	local v3 = (p and v.Mermaid or v.Human)[script.Parent.Gender.Value]

	if p then
		replace(animate.walk.WalkAnim, v3.Walk)
		replace(animate.idle.Animation1, v3.Idle1)
		replace(animate.idle.Animation2, v3.Idle2)
		replace(animate.run.RunAnim, v3.Run)
	end

	task.wait()
	local playingAnimationTracks = parent:FindFirstChild("Humanoid").Animator:GetPlayingAnimationTracks()

	for _, playingAnimationTrack in playingAnimationTracks do
		playingAnimationTrack:Stop()
	end

	if p then
		local track = humanoid.Animator:LoadAnimation(animate.idle.Animation1)
		track:Play()
		humanoid.Animator.AnimationPlayed:Once(function()
			track:Stop()
			track:Destroy()
		end)
	else
		print("sending update pack event")
		script.UpdatePack:Fire()
	end
end

local child = script:WaitForChild(script.Parent:WaitForChild("Gender").Value)
child.Name = "Animate"
child.Parent = script.Parent
script.Name = "AnimationHandler"
child.Enabled = true
task.wait(3)
script:Destroy()