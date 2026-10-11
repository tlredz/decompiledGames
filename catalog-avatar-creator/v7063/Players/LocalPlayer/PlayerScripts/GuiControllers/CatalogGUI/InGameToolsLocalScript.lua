local MarketplaceService = game:GetService("MarketplaceService")
local LocalPlayer = game.Players.LocalPlayer
local inGameTools = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CatalogGUI"):WaitForChild("Holder"):WaitForChild("Main"):WaitForChild("Catalog"):WaitForChild("MainFrames"):WaitForChild("InGameTools")
local toolsList = inGameTools:WaitForChild("ToolsList")
local rewardedVideoAdRemoteFunction = game.ReplicatedStorage:WaitForChild("Events"):WaitForChild("RewardedVideoAdRemoteFunction")
local v = {
	{
		Card = toolsList:WaitForChild("CloneTool"),
		ToolName = "CloneTool",
		DisplayName = "Clone tool"
	},
	{
		Card = toolsList:WaitForChild("CameraTool"),
		ToolName = "CameraTool",
		DisplayName = "Camera tool"
	}
}
local v2 = {
	{
		Card = toolsList:WaitForChild("BigAvatarPotion"),
		Key = "BigAvatarPotion",
		ToolName = "SizePotion",
		DisplayName = "Big Avatar Potion",
		ProductId = 3602740967,
		ClaimedAttribute = "ClaimedAdReward_SizePotion"
	},
	{
		Card = toolsList:WaitForChild("BonkHammer"),
		Key = "BonkHammer",
		ToolName = "BONK! Hammer",
		DisplayName = "BONK! Hammer",
		ProductId = 3709170704,
		ClaimedAttribute = "ClaimedAdReward_BonkHammer"
	},
	{
		Card = toolsList:WaitForChild("CustomizableTextSign"),
		Key = "CustomizableTextSign",
		ToolName = "CustomizableTextSign",
		DisplayName = "Customizable Text Sign",
		ProductId = 3709724754,
		ClaimedAttribute = "ClaimedAdReward_CustomizableTextSign"
	}
}

local function FindToolPassive(childName: string) -- 5 equivalent calls inferred from this helper
	return LocalPlayer.Backpack:FindFirstChild(childName)
		or LocalPlayer.Character and LocalPlayer.Character:FindFirstChild(childName)
end

local function FindTool(toolName: string) -- 3 equivalent calls inferred from this helper
	local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")

	if humanoid then
		humanoid:UnequipTools()
	end

	return FindToolPassive(toolName) -- inferred equivalent call
end

local v3 = {}

local function UpdateAllButtons() -- 5 equivalent calls inferred from this helper
	for _, v4 in pairs(v3) do
		v4()
	end
end

for _, v4 in pairs(v) do
	local equipButton = v4.Card:WaitForChild("EquipButton")
	local v5 = v4

	local function UpdateButton() -- 1 equivalent call inferred from this helper
		equipButton.Text = FindToolPassive(v5.ToolName) and "Unequip" or "Equip" -- inferred equivalent call
	end

	table.insert(v3, UpdateButton)
	local v6 = v4
	equipButton.Activated:Connect(function()
		local tool = FindTool(v6.ToolName) -- inferred equivalent call

		if tool then
			tool:Destroy()
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v6.DisplayName .. " removed from your backpack")
		else
			local clone = game.ReplicatedStorage.Assets.Tools[v6.ToolName]:Clone()
			clone.Parent = LocalPlayer.Backpack
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v6.DisplayName .. " added to your backpack!")
		end

		UpdateButton() -- inferred equivalent call
	end)
	equipButton.Text = FindToolPassive(v4.ToolName) and "Unequip" or "Equip" -- inferred equivalent call
end

local equipButton = toolsList:WaitForChild("PropGenerator"):WaitForChild("EquipButton")
local InGameToolsRemote = game.ReplicatedStorage.Events:WaitForChild("InGameToolsRemote")

local function UpdateButton() -- 1 equivalent call inferred from this helper
	equipButton.Text = FindToolPassive("PropGenerator") and "Unequip" or "Equip" -- inferred equivalent call
end

table.insert(v3, UpdateButton)
equipButton.Activated:Connect(function()
	local v4 = FindTool("PropGenerator") == nil -- inferred equivalent call
	InGameToolsRemote:FireServer(game.ReplicatedStorage.Assets.Tools.PropGenerator, v4)
	game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v4 and "Prop Generator added to your backpack!" or "Prop Generator removed from your backpack")
end)
UpdateButton() -- inferred equivalent call
local autoButtonColor = true

for _, v4 in pairs(v2) do
	local adButton = v4.Card:WaitForChild("AdButton")
	local buyButton = v4.Card:WaitForChild("BuyButton")
	local equipButton2 = v4.Card:WaitForChild("EquipButton")
	local flag = false
	local flag2 = false
	local v5 = v4

	local function UpdateButtons()
		local visible = LocalPlayer:GetAttribute(v5.ClaimedAttribute) == true
		adButton.Visible = not visible
		buyButton.Visible = not visible
		equipButton2.Visible = visible

		if flag then
			adButton.Text = "Loading Ad..."
		elseif autoButtonColor then
			adButton.Text = "📺 Free with Ad"
		else
			adButton.Text = "No Ads Available"
		end

		adButton.AutoButtonColor = autoButtonColor
		adButton.BackgroundColor3 = autoButtonColor and Color3.fromRGB(85, 170, 255) or Color3.fromRGB(75, 83, 97)
		equipButton2.Text = FindToolPassive(v5.ToolName) and "Unequip" or "Equip" -- inferred equivalent call
	end

	table.insert(v3, UpdateButtons)
	local v6 = v4
	adButton.Activated:Connect(function()
		if not autoButtonColor then
			return game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
				"[No Ads Available 📺]: The " .. v6.DisplayName .. " is free with an ad whenever one is available - check back later!",
				5
			)
		end

		if flag or LocalPlayer:GetAttribute(v6.ClaimedAttribute) then
			return
		end

		flag = true
		UpdateButtons()
		local v7 = rewardedVideoAdRemoteFunction:InvokeServer({
			Action = "ClaimToolWithAd",
			Tool = v6.Key
		})
		flag = false

		if typeof(v7) == "table" and v7.Success then
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#00ff00\">[Success]:</font> " .. v6.DisplayName .. " added to your backpack! You get to keep it for this play session.")
		elseif typeof(v7) == "table" and v7.Error then
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> " .. v7.Error)
		end

		UpdateButtons()
	end)
	local v7 = v4
	buyButton.Activated:Connect(function()
		MarketplaceService:PromptProductPurchase(LocalPlayer, v7.ProductId)
	end)
	local v8 = v4
	equipButton2.Activated:Connect(function()
		if flag2 then
			return
		end

		flag2 = true
		local v9 = rewardedVideoAdRemoteFunction:InvokeServer({
			Action = "SetToolEquipped",
			Tool = v8.Key,
			Equipped = FindTool(v8.ToolName) == nil -- inferred equivalent call
		})
		flag2 = false

		if typeof(v9) == "table" and v9.Error then
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> " .. v9.Error)
		end

		UpdateButtons()
	end)
	LocalPlayer:GetAttributeChangedSignal(v4.ClaimedAttribute):Connect(UpdateButtons)
	local v9 = v4
	task.spawn(function()
		local success, result = pcall(function()
			return MarketplaceService:GetProductInfo(v9.ProductId, Enum.InfoType.Product)
		end)

		if success and typeof(result) == "table" and tonumber(result.PriceInRobux) then
			buyButton.Text = utf8.char(57346) .. " " .. result.PriceInRobux
		end
	end)
	UpdateButtons()
end

local AdService = game:GetService("AdService")
local v4 = {}

local function RegisterAdOpportunities()
	for _, v5 in pairs(v2) do
		if v4[v5.Key] or LocalPlayer:GetAttribute(v5.ClaimedAttribute) == true then
			continue
		end

		v4[v5.Key] = true
		local v6 = v5
		task.spawn(function()
			pcall(function()
				AdService:RegisterAdOpportunityAsync(v6.Card.AdButton)
			end)
		end)
	end
end

local RunService = game:GetService("RunService")

local function RefreshAdAvailability() -- 1 equivalent call inferred from this helper
	if RunService:IsStudio() then
		return
	end

	task.spawn(function()
		local success, result = pcall(function()
			return AdService:GetAdAvailabilityNowAsync(Enum.AdFormat.RewardedVideo)
		end)
		local v5 = false

		if success and result ~= nil then
			pcall(function()
				v5 = result.AdAvailabilityResult == Enum.AdAvailabilityResult.IsAvailable
			end)
		end

		autoButtonColor = v5
		UpdateAllButtons() -- inferred equivalent call
	end)
end

inGameTools:GetPropertyChangedSignal("Visible"):Connect(function()
	if inGameTools.Visible then
		RegisterAdOpportunities()

		if RunService:IsStudio() then
			return
		else
			task.spawn(function()
				local success, result = pcall(function()
					return AdService:GetAdAvailabilityNowAsync(Enum.AdFormat.RewardedVideo)
				end)
				local v5 = false

				if success and result ~= nil then
					pcall(function()
						v5 = result.AdAvailabilityResult == Enum.AdAvailabilityResult.IsAvailable
					end)
				end

				autoButtonColor = v5
				UpdateAllButtons() -- inferred equivalent call
			end)
		end
	end
end)

if inGameTools.Visible then
	RegisterAdOpportunities()
	RefreshAdAvailability() -- inferred equivalent call
end

local v5 = {}

for _, v6 in pairs(v) do
	v5[v6.ToolName] = true
end

for _, v6 in pairs(v2) do
	v5[v6.ToolName] = true
end

v5.PropGenerator = true

local function OnToolContainerChanged(p)
	if v5[p.Name] then
		task.defer(UpdateAllButtons)
	end
end

local function WatchContainer(instance) -- 4 equivalent calls inferred from this helper
	instance.ChildAdded:Connect(OnToolContainerChanged)
	instance.ChildRemoved:Connect(OnToolContainerChanged)
end

WatchContainer(LocalPlayer:WaitForChild("Backpack")) -- inferred equivalent call
LocalPlayer.ChildAdded:Connect(function(backpack)
	if backpack:IsA("Backpack") then
		WatchContainer(backpack) -- inferred equivalent call
		UpdateAllButtons() -- inferred equivalent call
	end
end)
LocalPlayer.CharacterAdded:Connect(function(character)
	WatchContainer(character) -- inferred equivalent call
	UpdateAllButtons() -- inferred equivalent call
end)

if LocalPlayer.Character then
	WatchContainer(LocalPlayer.Character) -- inferred equivalent call
end

UpdateAllButtons() -- inferred equivalent call