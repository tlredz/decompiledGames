local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PackCatalog = require(script.Parent.PackCatalog)
local PackLayers = require(script.Parent.PackLayers)
local Tuning = require(script.Parent.Tuning)
local Prime = require(script.Parent.Prime)
local v = {}

local function single(parent, data, p, p2, p3, p4)
	local discoveryVFXPack = ReplicatedStorage:FindFirstChild("DiscoveryVFXPack")
	local child = discoveryVFXPack and discoveryVFXPack:FindFirstChild(data.Template)
	local v2 = PackCatalog[data.Template]

	if child and v2 then
		local clone = child:Clone()

		if data.OmitTextures then
			for _, emitter in clone:GetDescendants() do
				if emitter:IsA("ParticleEmitter") and data.OmitTextures[emitter.Texture] then
					emitter:Destroy()
				end
			end
		end

		local layers = PackLayers.read(clone, data.Tint, data.PlaybackSpeed, data.Opacity)
		local v3 = math.min(layers.Weight, p3)

		for _, emitter in layers.Emitters do
			local v4 = 0.5 / #layers.Emitters + 0.5 * emitter.Weight / math.max(1, layers.Weight)
			emitter.Object.Rate = v3 * v4
			emitter.Object.Enabled = not p2
			emitter.Count = math.max(1, (math.floor(p4 * v4)))
		end

		local v4 = { Layers = layers, Model = clone }

		function v4:Step(p5, p6)
			local v5 = p5 * CFrame.new(0, p6 * (v2.Lift or 0), 0)
			PackLayers.pose(layers, v5, p6 * (data.Footprint or Tuning.footprint(data.Tier)) / v2.Radius)
		end

		function v4:Burst(p5)
			for _, emitter in layers.Emitters do
				if p5 then
					Prime.emit(emitter.Object, emitter.Count, data.PlaybackSpeed ~= nil)
				else
					emitter.Object:Emit(emitter.Count)
				end
			end
		end

		v4:Step(parent.CFrame, p)
		clone.Parent = parent
		return v4
	else
		if not v[data.Template] then
			warn("Missing purchased VFX template: DiscoveryVFXPack/" .. tostring(data.Template))
			v[data.Template] = true
		end

		return nil
	end
end

return {
	new = function(parent, data, p, p2)
		local rate = Tuning.rate(data.Tier)
		local burstCount = Tuning.burstCount(data.Tier)
		local v2 = math.clamp(data.RateScale or 1, 0, 1)
		local v3 = rate * v2
		local v4 = burstCount * v2

		if not data.Companions then
			return (single(parent, data, p, p2, v3, v4))
		end

		local weight = data.Weight or 1
		local clones = { data }

		for _, companion in data.Companions do
			local clone = table.clone(data)
			clone.Companions = nil

			for k, v5 in companion do
				clone[k] = v5
			end

			table.insert(clones, clone)
			weight += clone.Weight or 1
		end

		local v5 = {}
		local v6 = {
			Layers = { Parts = {}, Attachments = {}, Emitters = {}, Weight = 0 }
		}

		for _, v7 in clones do
			local v8 = (v7.Weight or 1) / weight
			local v9 = single(parent, v7, p, p2, v3 * v8, v4 * v8)

			if v9 then
				table.insert(v5, v9)

				for _, v10 in { "Parts", "Attachments", "Emitters" } do
					for _, v11 in v9.Layers[v10] do
						table.insert(v6.Layers[v10], v11)
					end
				end

				v6.Layers.Weight += v9.Layers.Weight
			else
				for _, v10 in v5 do
					v10.Model:Destroy()
				end

				return nil
			end
		end

		function v6:Step(p3, p4)
			for _, v7 in v5 do
				v7:Step(p3, p4)
			end
		end

		function v6:Burst(p3)
			for _, v7 in v5 do
				v7:Burst(p3)
			end
		end

		return v6
	end
}