local VisibilityHandler = {}
local main = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("OutfitLoaderV2"):WaitForChild("Main")
local Transitions = require(game.ReplicatedStorage.Modules.UI.Transitions)
local v = false

function VisibilityHandler:ToggleVisibility(flag: boolean?)
	if flag == nil then
		v = not v
	else
		v = flag
	end

	game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(not v, {}, true)

	if v then
		Transitions.ShowPanel(main)
	else
		Transitions.HidePanel(main)
	end
end

function VisibilityHandler.IsOpen(_)
	return v
end

game.Players.LocalPlayer.PlayerGui:WaitForChild("Buttons"):WaitForChild("Left"):WaitForChild("OpenOutfitLoader").Activated:Connect(function()
	VisibilityHandler:ToggleVisibility()
end)
main:WaitForChild("OutfitLoader"):WaitForChild("TopRow").Close.Activated:Connect(function()
	VisibilityHandler:ToggleVisibility(false)
end)
return VisibilityHandler