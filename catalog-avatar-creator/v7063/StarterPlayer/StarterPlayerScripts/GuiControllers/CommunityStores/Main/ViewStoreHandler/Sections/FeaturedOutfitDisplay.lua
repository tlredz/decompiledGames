local FeaturedOutfitDisplay = {}
local communityStores = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CommunityStores")
local scriptTemplates = communityStores:WaitForChild("ScriptTemplates")
communityStores:WaitForChild("Holder")
local LocalPlayer = game.Players.LocalPlayer
require(script.Parent.Parent.Parent)
local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
local AvatarViewportFactory = require(game.ReplicatedStorage.CatalogModule.AvatarViewportFactory)
local HumanoidDescriptionItemsList = require(game.ReplicatedStorage.CatalogModule.AssetButtonFactory.HumanoidDescriptionItemsList)
local Analytics = require(game.ReplicatedStorage.Modules.Analytics)
game:GetService("AvatarEditorService")
local v = { Type = script.Name, HeaderText = "Featured Outfit", LayoutOrder = 0 }

function DestroyObjectsInLocation(instance, className)
	for _, child in pairs(instance:GetChildren()) do
		if child:IsA(className) then
			child:Destroy()
		end
	end
end

function FeaturedOutfitDisplay.New(_, data)
	setmetatable(data, { __index = v })
	local clone = scriptTemplates.SectionAssets.FeaturedOutfit:Clone()
	local main = clone:WaitForChild("Main")
	clone.LayoutOrder = data.LayoutOrder
	local configuration = Instance.new("Configuration", clone)
	configuration.Name = "Configs"
	configuration:SetAttribute("HeaderText", data.HeaderText)
	configuration:SetAttribute("RigType", data.RigType or LocalPlayer.Character.Humanoid.RigType.Name);
	(data.OutfitProperties and CatalogModule:FromDictionary(data.OutfitProperties) or LocalPlayer.Character.Humanoid:GetAppliedDescription()).Parent = configuration

	for _, guiObject in pairs(main.ItemsList:GetChildren()) do
		if guiObject:IsA("GuiObject") then
			guiObject:Destroy()
		end
	end

	HumanoidDescriptionItemsList:Setup(
		main.ItemsList,
		main.OutfitDisplay.ViewportHolder,
		main.Price.TextLabel,
		"<PRICE> Total"
	)

	local function Reload()
		clone.Header.HeaderText.Text = configuration:GetAttribute("HeaderText") or ""

		if not clone:GetAttribute("IsRendered") then
			repeat
				clone:GetAttributeChangedSignal("IsRendered"):Wait()
			until clone:GetAttribute("IsRendered")
		end

		local draggableVPFNPC = AvatarViewportFactory:CreateDraggableVPFNPC(
			configuration:FindFirstChildOfClass("HumanoidDescription"),
			Enum.HumanoidRigType[configuration:GetAttribute("RigType") or "R15"]
		)
		draggableVPFNPC:SetAttribute("ZoomingEnabled", false)
		draggableVPFNPC:SetAttribute("CameraOffsettingDisabled", true)

		if clone.Parent == nil then
			draggableVPFNPC:Destroy()
			return
		end

		main.OutfitDisplay.ViewportHolder:ClearAllChildren()
		draggableVPFNPC.Parent = main.OutfitDisplay.ViewportHolder
	end

	clone:GetAttributeChangedSignal("Reload"):Connect(Reload)
	clone:SetAttribute("Reload", 1)
	main.OutfitDisplay.Update.Activated:Connect(function()
		ModalPrompt.Prompt({
			Title = "Update outfit?",
			Text = "Would you like to update this outfit to what you are currently wearing?",
			HumanoidDescription = LocalPlayer.Character.Humanoid:GetAppliedDescription(),
			RigType = LocalPlayer.Character.Humanoid.RigType,
			Buttons = {
				{ Text = "Cancel" },
				{
					Text = "Update",
					OnClick = function()
						configuration:SetAttribute("RigType", LocalPlayer.Character.Humanoid.RigType.Name)
						DestroyObjectsInLocation(configuration, "HumanoidDescription")
						local appliedDescription = LocalPlayer.Character.Humanoid:GetAppliedDescription()
						appliedDescription.Parent = configuration
						clone:SetAttribute("Reload", (clone:GetAttribute("Reload") or 0) + 1)
					end
				}
			}
		})
	end)
	main.OutfitDisplay.WearOutfit.Activated:Connect(function()
		game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
			Action = "CreateAndWearHumanoidDescription",
			RigType = Enum.HumanoidRigType[configuration:GetAttribute("RigType") or "R15"],
			Properties = CatalogModule:ToDictionary(configuration:FindFirstChildOfClass("HumanoidDescription") or LocalPlayer.Character.Humanoid:GetAppliedDescription())
		})
		Analytics.Log("OutfitLoaded", {
			Source = "CommunityStore",
			Items = Analytics.ItemsBucket(configuration:FindFirstChildOfClass("HumanoidDescription"))
		})
	end)
	main.Price.SaveToRoblox.Activated:Connect(function()
		game.ReplicatedStorage.Events.ClientSaveOutfitToRoblox:Fire(
			configuration:FindFirstChildOfClass("HumanoidDescription"),
			nil,
			Enum.HumanoidRigType[configuration:GetAttribute("RigType") or "R15"],
			nil,
			true
		)
	end)
	return clone
end

function FeaturedOutfitDisplay.Serialize(_, p)
	local attributes = p.Configs:GetAttributes()
	attributes.Type = script.Name
	attributes.LayoutOrder = p.LayoutOrder
	attributes.OutfitProperties = CatalogModule:ToDictionary(p.Configs:FindFirstChildOfClass("HumanoidDescription"))
	return attributes
end

return FeaturedOutfitDisplay