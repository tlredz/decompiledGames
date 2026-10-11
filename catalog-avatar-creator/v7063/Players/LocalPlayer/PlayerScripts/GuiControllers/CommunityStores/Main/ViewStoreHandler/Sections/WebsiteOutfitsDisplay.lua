local WebsiteOutfitsDisplay = {}
local communityStores = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CommunityStores")
local scriptTemplates = communityStores:WaitForChild("ScriptTemplates")
local parentModule = require(script.Parent.Parent.Parent)
local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
local AvatarViewportFactory = require(game.ReplicatedStorage.CatalogModule.AvatarViewportFactory)
local HumanoidDescriptionItemsList = require(game.ReplicatedStorage.CatalogModule.AssetButtonFactory.HumanoidDescriptionItemsList)
local Analytics = require(game.ReplicatedStorage.Modules.Analytics)
game:GetService("AvatarEditorService")
local TweenService = game:GetService("TweenService")
local configureWebsiteOutfitsDisplay = communityStores:WaitForChild("Holder"):WaitForChild("Main"):WaitForChild("Prompts"):WaitForChild("ConfigureWebsiteOutfitsDisplay")
local list = configureWebsiteOutfitsDisplay:WaitForChild("Options"):WaitForChild("List")
local v = {
	Type = script.Name,
	LayoutOrder = 0,
	TargetUserId = game.Players.LocalPlayer.UserId,
	HeaderText = "My Outfits"
}

function ZoomOnHover(parent, scale: number)
	local v2 = nil
	parent.MouseEnter:Connect(function()
		v2 = v2 or Instance.new("UIScale", parent)
		TweenService:Create(v2, TweenInfo.new(0.35, Enum.EasingStyle.Quint), { Scale = scale }):Play()
	end)
	parent.MouseLeave:Connect(function()
		if v2 then
			TweenService:Create(v2, TweenInfo.new(0.35, Enum.EasingStyle.Quint), { Scale = 1 }):Play()
		end
	end)
end

function WebsiteOutfitsDisplay.New(_, data)
	setmetatable(data, { __index = v })
	local clone = scriptTemplates.SectionAssets.OutfitDisplayer:Clone()
	local main = clone:WaitForChild("Main")
	local outfitsList = main:WaitForChild("OutfitsList")
	local viewportHolder = main:WaitForChild("ViewportHolder")
	local itemsList = main:WaitForChild("ItemsList")
	clone.Header.OwnerControls.Configure.Visible = true
	clone.Header.OwnerControls.Delete.Visible = false
	clone.LayoutOrder = data.LayoutOrder
	local configuration = Instance.new("Configuration", clone)
	configuration.Name = "Configs"
	configuration:SetAttribute("HeaderText", data.HeaderText)
	configuration:SetAttribute("TargetUserId", data.TargetUserId)
	main.TotalPrice.Text = ""
	HumanoidDescriptionItemsList:Setup(itemsList, viewportHolder, main.TotalPrice)
	local connections = {}

	local function SelectOutfit(p, p2, clone2)
		viewportHolder:ClearAllChildren()

		for _, connection in pairs(connections) do
			connection:Disconnect()
		end

		connections = {}

		for _, child in pairs(outfitsList:GetChildren()) do
			if child:FindFirstChild("UIStroke") then
				child.UIStroke.Enabled = child == clone2
			end
		end

		local humanoidDescriptionFromUserId = p2 == "Avatar" and game.Players:GetHumanoidDescriptionFromUserId(p)
			or game.Players:GetHumanoidDescriptionFromOutfitId(p)
		local draggableVPFNPC = AvatarViewportFactory:CreateDraggableVPFNPC(
			humanoidDescriptionFromUserId,
			Enum.HumanoidRigType.R15
		)
		draggableVPFNPC:SetAttribute("ZoomingEnabled", false)
		draggableVPFNPC.Parent = viewportHolder
		table.insert(connections, main.WearOutfit.Activated:Connect(function()
			game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
				Action = "CreateAndWearHumanoidDescription",
				Properties = CatalogModule:ToDictionary(humanoidDescriptionFromUserId)
			})
			Analytics.Log("OutfitLoaded", {
				Source = "CommunityStore",
				Items = Analytics.ItemsBucket(humanoidDescriptionFromUserId)
			})
		end))
		table.insert(connections, main.SaveToRoblox.Activated:Connect(function()
			game.ReplicatedStorage.Events.ClientSaveOutfitToRoblox:Fire(
				humanoidDescriptionFromUserId,
				nil,
				Enum.HumanoidRigType.R15,
				nil,
				true
			)
		end))
	end

	local function AddOutfitToList(p: number, p2: string, flag: boolean?)
		local clone2 = outfitsList.UIGridLayout.OutfitButton:Clone()
		clone2.ViewportHolder.OutfitImage.Image = `rbxthumb://type={p2}&id={p}&w=420&h=420`
		clone2.Delete:Destroy()

		if p2 == "Outfit" then
			clone2.ViewportHolder.OutfitImage.Position = UDim2.fromScale(0.5, 0.535)
		end

		ZoomOnHover(clone2.ViewportHolder.OutfitImage, 1.2)
		clone2.Activated:Connect(function()
			SelectOutfit(p, p2, clone2)
		end)

		if flag then
			SelectOutfit(p, p2, clone2)
		end

		clone2.LayoutOrder = #outfitsList:GetChildren()
		clone2.Parent = outfitsList
	end

	local function Reload()
		clone.Header.HeaderText.Text = configuration:GetAttribute("HeaderText")

		for _, button in pairs(outfitsList:GetChildren()) do
			if button:IsA("GuiButton") then
				button:Destroy()
			end
		end

		task.defer(function()
			if not clone:GetAttribute("IsRendered") then
				repeat
					clone:GetAttributeChangedSignal("IsRendered"):Wait()
				until clone:GetAttribute("IsRendered")
			end

			local targetUserId = clone.Configs:GetAttribute("TargetUserId")
			AddOutfitToList(targetUserId, "Avatar", true)
			local v2 = game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
					Action = "GetOutfitsFromUserId",
					UserId = targetUserId
				})
				or {}

			for _, v3 in pairs(v2.data or {}) do
				AddOutfitToList(v3.id, "Outfit")
			end
		end)
	end

	clone:GetAttributeChangedSignal("Reload"):Connect(Reload)
	clone:SetAttribute("Reload", 1)
	clone:GetAttributeChangedSignal("IsRendered"):Connect(function()
		if clone:GetAttribute("IsRendered") then
			outfitsList.Visible = true
			itemsList.Visible = true
			viewportHolder.Visible = true
		else
			outfitsList.Visible = false
			itemsList.Visible = false
			viewportHolder.Visible = false
		end
	end)
	return clone
end

function WebsiteOutfitsDisplay.Serialize(_, p)
	local attributes = p.Configs:GetAttributes()
	attributes.Type = script.Name
	attributes.LayoutOrder = p.LayoutOrder
	return attributes
end

local connections = {}

local function StopConfiguring() -- 5 equivalent calls inferred from this helper
	for _, connection in pairs(connections) do
		connection:Disconnect()
	end

	configureWebsiteOutfitsDisplay.Visible = false
	table.clear(connections)
end

function WebsiteOutfitsDisplay.Configure(_, instance)
	StopConfiguring() -- inferred equivalent call
	parentModule:DisplayPrompt(configureWebsiteOutfitsDisplay)

	local function GetUsername(p)
		local success, result = pcall(function()
			return game.Players:GetNameFromUserIdAsync(p)
		end)

		if success then
			return result
		end
	end

	local function GetUserId(p)
		local success, result = pcall(function()
			return game.Players:GetUserIdFromNameAsync(p)
		end)

		if success then
			return result
		end
	end

	list.ChangeUsername.TextBox.Text = ""
	list.CurrentUser.ImageLabel.Image = `rbxthumb://type=AvatarHeadShot&id={instance.Configs:GetAttribute("TargetUserId")}&w=150&h=150`
	local textLabel = list.CurrentUser.TextLabel
	local targetUserId = instance.Configs:GetAttribute("TargetUserId")
	local success, result = pcall(function()
		return game.Players:GetNameFromUserIdAsync(targetUserId)
	end)

	if not success then
		result = nil
	end

	textLabel.Text = result or "[Username N/A]"
	table.insert(connections, list.ChangeUsername.TextBox.FocusLost:Connect(function()
		local text = list.ChangeUsername.TextBox.Text
		local success2, result2 = pcall(function()
			return game.Players:GetUserIdFromNameAsync(text)
		end)

		if not success2 then
			result2 = nil
		end

		if result2 then
			list.CurrentUser.ImageLabel.Image = `rbxthumb://type=AvatarHeadShot&id={result2}&w=150&h=150`
			local success3, result3 = pcall(function()
				return game.Players:GetNameFromUserIdAsync(result2)
			end)

			if not success3 then
				result3 = nil
			end

			list.CurrentUser.TextLabel.Text = result3 or "[Username N/A]"
		else
			list.ChangeUsername.TextBox.Text = ""
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> Invalid username!")
		end
	end))
	table.insert(connections, list.ApplyChangesOrDeleteSection.Apply.Activated:Once(function()
		StopConfiguring() -- inferred equivalent call
		local text = list.CurrentUser.TextLabel.Text
		local success2, result2 = pcall(function()
			return game.Players:GetUserIdFromNameAsync(text)
		end)

		if not success2 then
			result2 = nil
		end

		instance.Configs:SetAttribute(
			"TargetUserId",
			result2 or instance.Configs:GetAttribute("TargetUserId") or game.Players.LocalPlayer.UserId
		)
		instance:SetAttribute("Reload", (instance:GetAttribute("Reload") or 0) + 1)
	end))
	table.insert(connections, list.ApplyChangesOrDeleteSection.Delete.Activated:Connect(function()
		ModalPrompt.Prompt({
			Title = "Delete section?",
			Text = `Are you sure you would like to delete this section ("{instance.Header.HeaderText.Text}")?`,
			Buttons = {
				{ Text = "Cancel" },
				{
					Text = "Delete",
					OnClick = function()
						StopConfiguring() -- inferred equivalent call
						instance:Destroy()
					end
				}
			}
		})
	end))
	table.insert(connections, configureWebsiteOutfitsDisplay.Options.Exit.Activated:Once(function()
		StopConfiguring() -- inferred equivalent call
	end))
	table.insert(connections, configureWebsiteOutfitsDisplay:GetPropertyChangedSignal("Visible"):Connect(function()
		StopConfiguring() -- inferred equivalent call
	end))
end

return WebsiteOutfitsDisplay