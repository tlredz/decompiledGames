local LocalPlayer = game.Players.LocalPlayer
local promptOutfitFolderSelection = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("PromptOutfitFolderSelection")
local scriptTemplates = promptOutfitFolderSelection:WaitForChild("ScriptTemplates")
local main = promptOutfitFolderSelection:WaitForChild("Main")
local Transitions = require(game.ReplicatedStorage.Modules.UI.Transitions)
local v = {}

local function GetAllOutfitFolderNames()
	local result = {}
	local v2 = {}
	v = {}

	for _, child in pairs(LocalPlayer.Outfits:GetChildren()) do
		local outfitFolders = child.Configs:GetAttribute("OutfitFolders")

		if not outfitFolders then
			continue
		end

		for _, v3 in pairs(string.split(outfitFolders, ",")) do
			if not v2[v3] then
				v2[v3] = true
				table.insert(result, v3)
			end

			v[v3] = v[v3] or {}
			table.insert(v[v3], child)
		end
	end

	table.sort(result)
	return result
end

function UpdateFoldersList()
	for _, button in pairs(main.List:GetChildren()) do
		if button:IsA("GuiButton") then
			button:Destroy()
		end
	end

	local allOutfitFolderNames = GetAllOutfitFolderNames()

	if #allOutfitFolderNames == 0 then
		main.List.Visible = false
		main.NoOutfitFolders.Visible = true
	else
		main.List.Visible = true
		main.NoOutfitFolders.Visible = false
	end

	for k, v2 in pairs(allOutfitFolderNames) do
		local clone = scriptTemplates.FolderButton:Clone()
		clone.Name = v2
		clone.TextLabel.Text = v2
		clone.LayoutOrder = k
		clone.Parent = main.List
		clone.Activated:Connect(function()
			clone.UIStroke.Enabled = not clone.UIStroke.Enabled
		end)
	end
end

function GetSelectedFolderNames()
	local names = {}

	for _, button in pairs(main.List:GetChildren()) do
		if button:IsA("GuiButton") and button.UIStroke.Enabled then
			table.insert(names, button.Name)
		end
	end

	table.sort(names)
	return names
end

function GetOutfitsFromMultipleFolders(items)
	local v2 = {}
	local result = {}

	for _, item in pairs(items) do
		for _, v3 in pairs(v[item]) do
			if v2[v3] then
				continue
			end

			v2[v3] = true
			table.insert(result, v3)
		end
	end

	return result
end

function OnPrompted(_)
	local connections = {}
	local v2 = nil
	local v3 = (script:GetAttribute("PromptNumber") or 0) + 1
	script:SetAttribute("PromptNumber", v3)
	script:SetAttribute(`Response{v3}`, "AwaitingResponse")
	UpdateFoldersList()
	table.insert(connections, script:GetAttributeChangedSignal("PromptNumber"):Once(function()
		script:SetAttribute(`Response{v3}`, nil)
	end))
	table.insert(connections, main.Exit.Activated:Connect(function()
		script:SetAttribute(`Response{v3}`, nil)
	end))
	table.insert(connections, main.Options.ConfirmSelection.Activated:Connect(function()
		local folders = GetSelectedFolderNames()
		v2 = {
			Folders = folders,
			Outfits = GetOutfitsFromMultipleFolders(folders)
		}
		script:SetAttribute(`Response{v3}`, "ResponseVariable")
	end))
	Transitions.ShowPanel(main)
	script:GetAttributeChangedSignal(`Response{v3}`):Wait()
	local attribute = script:GetAttribute(`Response{v3}`)
	print("Prompt Number:", v3, "Response:", attribute, "ResponseVariable:", v2)
	Transitions.HidePanel(main)

	for _, connection in pairs(connections) do
		connection:Disconnect()
	end

	if attribute == "ResponseVariable" then
		attribute = v2 or "ResponseVariable"
	end

	return attribute
end

game.ReplicatedStorage.Events.ClientPromptOutfitFolderSelection.OnInvoke = OnPrompted