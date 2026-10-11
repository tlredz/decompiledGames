local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DigMaterialConfig = require(ReplicatedStorage.Shared.DigMaterialConfig)
local DepthZonePopup = require(script.Parent.DepthZonePopup)
return {
	new = function(p)
		local v = DepthZonePopup.new(p)
		local v2 = 1
		local v3 = nil
		return function(p2, p3)
			if p2 and not (p2 <= 0) then
				local v4 = 1

				for k, layer in DigMaterialConfig.Layers do
					if p2 < layer.MinDepth then
						break
					else
						v4 = k
					end
				end

				if v4 ~= v2 then
					local v5

					if v2 < v4 then
						v5 = v4
					end

					v3 = v5
					v2 = v4

					if not v3 then
						v:Hide()
					end
				end

				if not p3 then
					v:Hide()
					return
				end

				if v3 then
					v:Show(DigMaterialConfig.Layers[v3])
					v3 = nil
				end

				v:Update()
			else
				v2 = 1
				v3 = nil
				v:Hide()
			end
		end
	end
}