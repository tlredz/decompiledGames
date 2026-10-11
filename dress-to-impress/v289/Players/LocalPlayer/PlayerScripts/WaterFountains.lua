local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local v = { 3, 5 }
local parent = script.Parent
local v2 = {
	NumberSequenceKeypoint.new(0, 0.5),
	NumberSequenceKeypoint.new(0.396, 0.498),
	NumberSequenceKeypoint.new(0.861, 1),
	NumberSequenceKeypoint.new(1, 1)
}

local function toggleVFX(folder, enabled)
	for _, effect in folder:GetDescendants() do
		if effect:IsA("ParticleEmitter") then
			effect.Enabled = enabled
		elseif effect:IsA("Beam") then
			local numberValue = Instance.new("NumberValue")
			numberValue.Value = 0

			if enabled == true then
				local v3 = effect

				local function updateTransparency(value)
					if value == 1 then
						v3.Transparency = NumberSequence.new(v2)
						return
					elseif value == 0 then
						v3.Transparency = NumberSequence.new(1)
						return
					end

					local numberSequenceKeypoints = {}

					for _, v4 in v2 do
						if v4.Time == 0 or v4.Time == 1 then
							table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(v4.Time, v4.Value))
						else
							table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(v4.Time * value, v4.Value))
						end
					end

					v3.Transparency = NumberSequence.new(numberSequenceKeypoints)
				end

				updateTransparency(numberValue.Value)
				numberValue.Changed:Connect(updateTransparency)
			else
				local v3 = effect

				local function updateTransparency(value)
					if value == 1 then
						v3.Transparency = NumberSequence.new(1)
						return
					elseif value == 0 then
						v3.Transparency = NumberSequence.new(v2)
						return
					end

					local numberSequenceKeypoints = { NumberSequenceKeypoint.new(0, 1) }
					local v4

					if value > 0 and value < 1 then
						v4 = math.clamp(value, 0.001, 0.999)
						table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(v4, 1))
					else
						v4 = 0.001
					end

					for _, v5 in v2 do
						if v5.Time == 1 then
							table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(v5.Time, v5.Value))
						elseif v5.Time == 0 then
							table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(v4 + 0.001, v5.Value))
						else
							local v6 = 1 - v4
							local v7 = v4 + v5.Time * v6

							if not (v7 >= 1 or numberSequenceKeypoints[#numberSequenceKeypoints].Time - v7 < 0.001) then
								table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(v7, v5.Value))
							end
						end
					end

					v3.Transparency = NumberSequence.new(numberSequenceKeypoints)
				end

				updateTransparency(numberValue.Value)
				numberValue.Changed:Connect(updateTransparency)
			end

			TweenService:Create(numberValue, TweenInfo.new(0.5), { Value = 1 }):Play()
			task.delay(0.5, function()
				numberValue:Destroy()
			end)
		end
	end
end

local v3 = {}

local function initPart(instance)
	if v3[instance] then
		return
	end

	v3[instance] = { conns = {} }
	toggleVFX(instance, false)
	table.insert(v3[instance].conns, instance.AncestryChanged:Connect(function()
		if instance:IsDescendantOf(workspace) then
			local lastLoop = newproxy()
			v3[instance].lastLoop = lastLoop

			while instance:IsDescendantOf(workspace) and lastLoop == v3[instance].lastLoop do
				task.wait(Random.new():NextNumber(v[1], v[2]))

				if not instance:IsDescendantOf(workspace) or lastLoop ~= v3[instance].lastLoop then
					break
				end

				toggleVFX(instance, true)
				task.wait(5)
				toggleVFX(instance, false)
			end
		end
	end))
end

for _, v4 in CollectionService:GetTagged("FountainArchVFX") do
	initPart(v4)
end

CollectionService:GetInstanceAddedSignal("FountainArchVFX"):Connect(initPart)
CollectionService:GetInstanceRemovedSignal("FountainArchVFX"):Connect(function(p)
	if not v3[p] then
		return
	end

	for k, conn in v3[p].conns do
		conn:Disconnect()
		v3[p].conns[k] = nil
	end

	v3[p] = nil
end)