local Players = game:GetService("Players")
game:GetService("RunService")
local CleanupEvent = script:WaitForChild("CleanupEvent")
local v = {}
local LazyLoadAnimation = {}

local function CreateTrack(animator, animationId: string)
	local animation = Instance.new("Animation")

	if tonumber(animationId) == nil then
		animation.AnimationId = animationId
	else
		animation.AnimationId = "rbxassetid://" .. animationId
	end

	local track = animator:LoadAnimation(animation)
	animation:Destroy()
	return track
end

function LazyLoadAnimation.Load(p, p2: string, animator, animationId: string, items)
	if not (p and p2 and animator and animationId) then
		return
	end

	if not v[p.UserId] then
		v[p.UserId] = {}
	end

	local track

	if v[p.UserId][p2] then
		track = v[p.UserId][p2]
	else
		local animation = Instance.new("Animation")

		if tonumber(animationId) == nil then
			animation.AnimationId = animationId
		else
			animation.AnimationId = "rbxassetid://" .. animationId
		end

		track = animator:LoadAnimation(animation)
		animation:Destroy()
		v[p.UserId][p2] = track
	end

	if items then
		for k, item in items do
			track[k] = item
		end
	end

	return track
end

function LazyLoadAnimation.Initialize()
	CleanupEvent.OnClientEvent:Connect(function()
		LazyLoadAnimation.CleanUp(Players.LocalPlayer)
	end)
end

function LazyLoadAnimation.CleanUp(p)
	if not v[p.UserId] then
		return
	end

	for _, v2 in v[p.UserId] do
		v2:Stop()
		v2:Destroy()
	end

	v[p.UserId] = nil
end

function LazyLoadAnimation.CleanUpClient(player)
	CleanupEvent:FireClient(player)
end

return LazyLoadAnimation