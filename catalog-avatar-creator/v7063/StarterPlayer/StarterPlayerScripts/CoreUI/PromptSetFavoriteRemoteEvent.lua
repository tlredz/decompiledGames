game.ReplicatedStorage:WaitForChild("Events"):WaitForChild("PromptSetFavoriteRemoteEvent").OnClientEvent:Connect(function(p)
	local AvatarEditorService = game:GetService("AvatarEditorService")
	AvatarEditorService:PromptSetFavorite(p, Enum.AvatarItemType.Asset, true)
end)