require(game.ReplicatedStorage.CatalogModule)
local AvatarViewportFactory = require(game.ReplicatedStorage.CatalogModule.AvatarViewportFactory)
local LocalPlayer = game.Players.LocalPlayer
local avatarReference = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("AvatarReference")
local main = avatarReference:WaitForChild("Main")
main.Visible = false

local function LoadAvatarReference()
	main.ViewportHolder:ClearAllChildren()
	game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(false, {}, true)
	game.ReplicatedStorage.Events.ClientOnGuiOpened:Fire(avatarReference)
	local appliedDescription = LocalPlayer.Character.Humanoid:GetAppliedDescription()
	main.SkinTone.ColourFrame.BackgroundColor3 = appliedDescription.HeadColor
	main.SkinTone.HexColour.Text = "#" .. appliedDescription.HeadColor:ToHex():upper()
	local avatarReference2 = AvatarViewportFactory:CreateAvatarReference(
		appliedDescription,
		LocalPlayer.Character.Humanoid.RigType
	)
	avatarReference2.Parent = main.ViewportHolder
	avatarReference2:SetAttribute("MoveUp", 0)
	game.ReplicatedStorage.Events.ClientOnGuiOpened:Fire(avatarReference)
	main.Visible = true
end

local function Clear() -- 2 equivalent calls inferred from this helper
	main.Visible = false
	game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(true)
	main.ViewportHolder:ClearAllChildren()
end

game.TextChatService.ChatCommands.AvatarReference.Triggered:Connect(function(_, _: string)
	LoadAvatarReference()
end)
task.defer(function()
	local avatarReference2 = LocalPlayer.PlayerGui:WaitForChild("Buttons"):WaitForChild("TopBar"):WaitForChild("DropdownMenu"):WaitForChild("List"):WaitForChild(
		"AvatarReference",
		5
	)

	if not avatarReference2 then
		return
	end

	avatarReference2.Activated:Connect(function()
		LoadAvatarReference()
	end)
end)
main.Exit.Activated:Connect(function()
	Clear() -- inferred equivalent call
end)
game.ReplicatedStorage.Events.ClientOnGuiOpened.Event:Connect(function(p)
	if p ~= avatarReference and main.Visible then
		Clear() -- inferred equivalent call
	end
end)