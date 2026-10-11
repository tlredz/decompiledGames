local AssetService = game:GetService("AssetService")
local v = {}
local v2 = nil

local function applyPatches()
	v2 = nil

	for k, v3 in v do
		if k.Parent then
			local meshContent = v3.MeshContent or k.MeshContent
			local v4 = v3
			local v5 = k
			task.spawn(function()
				local meshPartAsync = AssetService:CreateMeshPartAsync(meshContent, {
					CollisionFidelity = v4.CollisionFidelity or v5.CollisionFidelity,
					RenderFidelity = v4.RenderFidelity or v5.RenderFidelity,
					FluidFidelity = v4.FluidFidelity or v5.FluidFidelity
				})
				meshPartAsync.TextureContent = v5.TextureContent
				v5:ApplyMesh(meshPartAsync)
			end)
		else
			v[k] = nil
		end
	end

	table.clear(v)
end

return {
	PatchMeshPart = function(p, p2, p3)
		local v3 = v[p]

		if not v3 then
			v[p] = {}
			v3 = v[p]
		end

		v3[p2] = p3
		v2 = v2 or task.defer(applyPatches)
	end
}