local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
local Analytics = require(game.ReplicatedStorage.Modules.Analytics)
game.ReplicatedStorage.Events.LoadLastOutfitPrompt.OnClientEvent:Connect(function(properties, rigType, p)
	local function WearOutfit(source: string)
		game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
			Action = "CreateAndWearHumanoidDescription",
			Properties = properties,
			RigType = rigType
		})
		Analytics.Log("OutfitLoaded", {
			Source = source,
			Items = Analytics.ItemsBucket(CatalogModule:FromDictionary(properties))
		})
	end

	local function TellServerPromptClosed() -- 1 equivalent call inferred from this helper
		game.ReplicatedStorage.Events.LoadLastOutfitPrompt:FireServer({ Action = "PromptClosed" })
	end

	if p and game.ReplicatedStorage.Events.ClientGetSetting:Invoke("AutoEquipLastOutfitOnRejoin") then
		WearOutfit("AutoEquipOnRejoin")
	elseif ModalPrompt.Prompt({
		Title = "Wear your last outfit?",
		HumanoidDescription = CatalogModule:FromDictionary(properties),
		RigType = rigType,
		Buttons = {
			{ Text = "No", Id = "No", Style = "Secondary" },
			{ Text = "Yes", Id = "Yes", Style = "Primary" }
		}
	}) == "Yes" then
		WearOutfit("LastOutfitPrompt")
	end

	TellServerPromptClosed() -- inferred equivalent call
end)