local LocalPlayer = game.Players.LocalPlayer
require(game.ReplicatedStorage.CatalogModule)
local GearLists = require(game.ReplicatedStorage.Data.GearLists)
require(game.ReplicatedStorage.Configs)
local Transitions = require(game.ReplicatedStorage.Modules.UI.Transitions)
game:GetService("AvatarEditorService")
game:GetService("CollectionService")
local TeleportService = game:GetService("TeleportService")
local GuiService = game:GetService("GuiService")
local chatCommands = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("ChatCommands")
local scriptTemplates = chatCommands:WaitForChild("ScriptTemplates")
local holder = chatCommands:WaitForChild("Holder")
local commandsFrame = holder:WaitForChild("CommandsFrame")
local topbarKeepOutPadding = holder:WaitForChild("TopbarKeepOutPadding")
local v = false

local function SetCommandsOpen(flag: boolean) -- 4 equivalent calls inferred from this helper
	v = flag

	if not flag then
		Transitions.Hide(holder, commandsFrame)
		return
	end

	topbarKeepOutPadding.PaddingTop = UDim.new(0, GuiService.TopbarInset.Max.Y)
	Transitions.Show(holder, commandsFrame)
end

local CommandsList = require(script.CommandsList)
local v2 = {
	game.TextChatService.ChatCommands.DeleteAllClones,
	game.TextChatService.ChatCommands.DeleteNearestClone,
	game.TextChatService.ChatCommands.SyncNearestClone,
	game.TextChatService.ChatCommands.SyncAllClones,
	game.TextChatService.ChatCommands.UnsyncNearestClone,
	game.TextChatService.ChatCommands.UnsyncAllClones,
	game.TextChatService.ChatCommands.UpdateNearestClone,
	game.TextChatService.ChatCommands.UpdateAllClones,
	game.TextChatService.ChatCommands.RenameNearestClone,
	game.TextChatService.ChatCommands.UnnameNearestClone,
	game.TextChatService.ChatCommands.DeleteNearestClone2,
	game.TextChatService.ChatCommands.CreateClone
}
local cframes = {}

for _, v3 in pairs(v2) do
	if script.OldCloneSystemUsingChatCommands.Enabled == false then
		v3.Triggered:Connect(function(player, _: string)
			if player.UserId == LocalPlayer.UserId then
				LocalPlayer.Character.Humanoid:UnequipTools()
				local cloneTool = LocalPlayer.Backpack:FindFirstChild("CloneTool")

				if cloneTool then
					cloneTool:Destroy()
				else
					local clone = game.ReplicatedStorage.Assets.Tools.CloneTool:Clone()
					clone.Parent = LocalPlayer.Backpack
					game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Clone tool added to your inventory!")
				end
			end
		end)
	else
		v3.AutocompleteVisible = true
	end
end

game.TextChatService.ChatCommands.Commands.Triggered:Connect(function(_, _: string)
	SetCommandsOpen(not v) -- inferred equivalent call
end)
game.TextChatService.ChatCommands.Cmds.Triggered:Connect(function(_, _: string)
	SetCommandsOpen(not v) -- inferred equivalent call
end)
game.TextChatService.ChatCommands.SaveToRoblox.Triggered:Connect(function(_, _: string)
	game.ReplicatedStorage.Events.ClientSaveOutfitToRoblox:Fire(nil, nil, nil, true, true)
end)
game.TextChatService.ChatCommands.EquipAllWhitelistedGears.Triggered:Connect(function(_, _: string)
	for _, id in pairs(GearLists.Whitelisted) do
		game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
			Action = "ToggleGear",
			Id = id
		})
	end
end)
game.TextChatService.ChatCommands.MobilePortraitMode.Triggered:Connect(function(_, _: string)
	game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Rotate your mobile device to enter portrait mode.", 3)
	LocalPlayer.PlayerGui.ScreenOrientation = Enum.ScreenOrientation.Sensor
end)
game.TextChatService.ChatCommands.Speed.Triggered:Connect(function(_, value: string)
	local v3 = string.match(value, "%d+") or 16
	LocalPlayer.Character.Humanoid.WalkSpeed = tonumber(v3)
end)

for _, v3 in pairs({
	game.TextChatService.ChatCommands.Bodyless,
	game.TextChatService.ChatCommands.Bodyless_VeD_DeV_YouTube_Profile_Picture_Video_Tutorial
}) do
	v3.Triggered:Connect(function(_, _: string)
		for _, part in pairs(LocalPlayer.Character:GetChildren()) do
			if not (part:IsA("BasePart") and part.Name ~= "Head") then
				continue
			end

			if part.LocalTransparencyModifier == 1 then
				part.LocalTransparencyModifier = 0
			else
				part.LocalTransparencyModifier = 1
			end
		end
	end)
end

game.TextChatService.ChatCommands.CreateNewCamera.Triggered:Connect(function(_, _: string)
	table.insert(cframes, workspace.CurrentCamera.CFrame)
	game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Camera has been saved! Type \"/camera " .. #cframes .. "\" to switch back to this camera position.")
end)
game.TextChatService.ChatCommands.Camera.Triggered:Connect(function(_, value: string)
	if #cframes == 0 then
		return game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> You have not created any camera positions. Type \"/new camera\" to create one.")
	end

	local v3 = tonumber(string.match(value, "%d+"))

	if v3 then
		local cframe = cframes[v3]

		if not cframe then
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> Camera #" .. v3 .. " does not exist.")
			return
		end

		workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
		workspace.CurrentCamera.CFrame = cframe
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
			"<font color=\"#00ff00\">[Success]:</font> Switched to Camera #" .. v3 .. ". Type \"/reset camera\" to exit.",
			3
		)
	else
		workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
			"<font color=\"#00ff00\">[Success]:</font> Your camera has been reset.",
			2
		)
	end
end)
game.TextChatService.ChatCommands.ResetCamera.Triggered:Connect(function(_, _: string)
	workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
		"<font color=\"#00ff00\">[Success]:</font> Your camera has been reset.",
		2
	)
end)
game.TextChatService.ChatCommands.Glitch.Triggered:Connect(function(_, value: string)
	if workspace:FindFirstChild("GlitchBaseplate") then
		workspace.GlitchBaseplate:Destroy()
	end

	local v3 = math.clamp(tonumber((string.match(value, "%d+"))) or 900000, 50000, 10000000)
	local clone

	if workspace.Baseplate.Transparency == 1 then
		clone = game.ReplicatedStorage.Assets.Themes.Baseplates.DefaultBaseplate:Clone()
	else
		clone = workspace.Baseplate:Clone()
	end

	clone.Name = "GlitchBaseplate"
	clone.Position = Vector3.new(v3, 0, v3)
	clone.Parent = workspace
	LocalPlayer.Character:MoveTo(clone.Position)
end)
game.TextChatService.ChatCommands.Unglitch.Triggered:Connect(function(_, _: string)
	LocalPlayer.Character:MoveTo(workspace.Baseplate.Position)
end)
game.TextChatService.ChatCommands.TryOnShirtTemplate.Triggered:Connect(function(_, value: string)
	local v3 = string.match(value, "%d+")
	local shirt = v3 and tonumber(v3) and LocalPlayer.Character:FindFirstChildOfClass("Shirt")

	if shirt then
		shirt.ShirtTemplate = "rbxthumb://type=Asset&id=" .. v3 .. "&w=420&h=420"
	end
end)
game.TextChatService.ChatCommands.TryOnPantsTemplate.Triggered:Connect(function(_, value: string)
	local v3 = string.match(value, "%d+")
	local pants = v3 and tonumber(v3) and LocalPlayer.Character:FindFirstChildOfClass("Pants")

	if pants then
		pants.PantsTemplate = "rbxthumb://type=Asset&id=" .. v3 .. "&w=420&h=420"
	end
end)
game.TextChatService.ChatCommands.AI.Triggered:Connect(function()
	TeleportService:Teleport(90645325222168, LocalPlayer)
end)
game.TextChatService.ChatCommands.Leaderboard.Triggered:Connect(function()
	local StarterGui = game:GetService("StarterGui")
	local playerList = Enum.CoreGuiType.PlayerList
	local StarterGui2 = game:GetService("StarterGui")
	StarterGui:SetCoreGuiEnabled(playerList, not StarterGui2:GetCoreGuiEnabled(Enum.CoreGuiType.PlayerList))
end)
commandsFrame.Exit.Activated:Connect(function()
	SetCommandsOpen(false) -- inferred equivalent call
end)

for k, v3 in pairs(CommandsList) do
	if not (not v3.AccessFilter or v3.AccessFilter()) then
		continue
	end

	if v3.SectionName then
		local clone = scriptTemplates.CommandSection:Clone()
		clone.LayoutOrder = k
		clone.Text = v3.SectionName
		clone.Parent = commandsFrame.List
	else
		local clone = scriptTemplates.CommandListItem:Clone()
		clone.LayoutOrder = k
		local v4 = {}

		for _, v5 in pairs(typeof(v3.Command) == "table" and v3.Command or { v3.Command }) do
			if string.match(v5, "^%p") == nil and string.match(v5, ":") == nil then
				v5 = "/" .. v5
			end

			table.insert(v4, v5)
		end

		clone.Command.Text = "👉 " .. table.concat(v4, " | ")
		clone.Description.Text = v3.Description or "N/A"
		clone.Parent = commandsFrame.List
	end
end

LocalPlayer.PlayerGui:WaitForChild("Buttons"):WaitForChild("TopBar"):WaitForChild("DropdownMenu"):WaitForChild("List"):WaitForChild("List"):WaitForChild("ChatCommands").Activated:Connect(function()
	SetCommandsOpen(not v) -- inferred equivalent call
end)