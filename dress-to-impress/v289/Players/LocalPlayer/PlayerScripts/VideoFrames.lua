local CollectionService = game:GetService("CollectionService")
game:GetService("RunService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local CurrentCamera = workspace.CurrentCamera
local v = {}

local function init(instance)
	if v[instance] then
		return
	end

	v[instance] = instance:FindFirstChildWhichIsA("VideoFrame", true)
end

local function clean(p)
	v[p] = nil
end

for _, v2 in CollectionService:GetTagged("MovingBillboard") do
	task.spawn(init, v2)
end

CollectionService:GetInstanceAddedSignal("MovingBillboard"):Connect(init)
CollectionService:GetInstanceRemovedSignal("MovingBillboard"):Connect(clean)

local function check()
	if not next(v) then
		return
	end

	local v2 = {}

	for k in v do
		local cframe = k.CFrame
		local size = k.Size
		local v3 = false

		for _, v4 in {
			cframe * CFrame.new(size.X / 2, size.Y / 2, 0),
			cframe * CFrame.new(-size.X / 2, size.Y / 2, 0),
			cframe * CFrame.new(size.X / 2, -size.Y / 2, 0),
			cframe * CFrame.new(-size.X / 2, -size.Y / 2, 0),
			cframe
		} do
			local _, v5 = CurrentCamera:WorldToViewportPoint(v4.Position)

			if not v5 then
				continue
			end

			v3 = true
			break
		end

		if v3 ~= false then
			table.insert(v2, {
				board = k,
				distance = LocalPlayer:DistanceFromCharacter(cframe.Position)
			})
		end
	end

	table.sort(v2, function(a, b)
		return a.distance < b.distance
	end)

	local function getIndex(k) -- 2 equivalent calls inferred from this helper
		for k2, v3 in v2 do
			if v3.board == k then
				return k2
			end
		end
	end

	for k, v3 in v do
		local index = getIndex(k) -- inferred equivalent call

		if (not index or index > 2) and v3.Playing == true then
			v3:Pause()
		end
	end

	for k, v3 in v do
		local index = getIndex(k) -- inferred equivalent call

		if not index or index > 2 or v3.Playing ~= false then
			continue
		end

		v3:Play()
	end
end

CurrentCamera:GetPropertyChangedSignal("CFrame"):Connect(check)
check()