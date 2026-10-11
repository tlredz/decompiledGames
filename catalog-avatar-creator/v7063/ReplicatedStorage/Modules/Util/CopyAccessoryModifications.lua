local LocalPlayer = game.Players.LocalPlayer
local AccessoryRefinementUtil = require(game.ReplicatedStorage.Modules.Util.AccessoryRefinementUtil)
return {
	Apply = function(_, p)
		for _, accessoryDescription in pairs(LocalPlayer.Character.Humanoid:FindFirstChildOfClass("HumanoidDescription"):GetChildren()) do
			if not accessoryDescription:IsA("AccessoryDescription") then
				continue
			end

			local v = game.ReplicatedStorage.Events.AccessoryRefinementRemoteFunction:InvokeServer({
				Action = "GetAppliedInstance",
				AccessoryDescription = accessoryDescription
			})

			if not v then
				continue
			end

			local flag = false

			for k, _ in pairs(v:GetAttributes()) do
				if not string.match(k, "^Modified") then
					continue
				end

				flag = true
				break
			end

			if not flag then
				continue
			end

			local appliedInstanceFromCharacterModel = AccessoryRefinementUtil:GetAppliedInstanceFromCharacterModel(
				p,
				accessoryDescription.AssetId
			)

			if not appliedInstanceFromCharacterModel then
				continue
			end

			appliedInstanceFromCharacterModel.Handle.Color = v.Handle.Color
			appliedInstanceFromCharacterModel.Handle.Reflectance = v.Handle.Reflectance
			appliedInstanceFromCharacterModel.Handle.Transparency = v.Handle.Transparency

			if appliedInstanceFromCharacterModel.Handle:IsA("MeshPart") then
				appliedInstanceFromCharacterModel.Handle.TextureID = v.Handle.TextureID
			else
				local specialMesh = appliedInstanceFromCharacterModel.Handle:FindFirstChildOfClass("SpecialMesh")

				if specialMesh then
					specialMesh.TextureId = v.Handle:FindFirstChildOfClass("SpecialMesh").TextureId
				end
			end
		end
	end
}