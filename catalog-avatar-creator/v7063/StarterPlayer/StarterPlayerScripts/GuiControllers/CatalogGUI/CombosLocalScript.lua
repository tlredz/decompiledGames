local LocalPlayer = game.Players.LocalPlayer
local CollectionService = game:GetService("CollectionService")
local CombosRemote = game.ReplicatedStorage.Events:WaitForChild("CombosRemote")
local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
local catalogGUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CatalogGUI")
local scriptTemplates = catalogGUI:WaitForChild("ScriptTemplates")
local combos = catalogGUI:WaitForChild("Holder"):WaitForChild("Main"):WaitForChild("Catalog"):WaitForChild("MainFrames"):WaitForChild("Combos")
local searchBox = catalogGUI and catalogGUI:FindFirstChild("SearchBox", true)
local connections = {}

function Clear()
	for _, v in pairs(CollectionService:GetTagged(script:GetFullName())) do
		v:Destroy()
	end

	for _, connection in pairs(connections) do
		connection:Disconnect()
	end

	connections = {}
end

function ToggleOptionsOpenOn(instance)
	instance:SetAttribute("OptionsOpen", not instance:GetAttribute("OptionsOpen"))

	for _, v in pairs(CollectionService:GetTagged(script:GetFullName())) do
		if v ~= instance then
			v:SetAttribute("OptionsOpen", nil)
		end
	end
end

function CreateComboButton(comboInfo, value: number?)
	local clone = scriptTemplates.ComboButton:Clone()
	local clone2 = game.ReplicatedStorage.Assets.HumanoidDescriptions.DummyHumanoidDescription:Clone()

	for k, property in pairs(comboInfo.Properties) do
		local v = k
		local v2 = property
		local success, result = pcall(function()
			if v ~= "LayeredAccessories" or typeof(v2) ~= "table" then
				clone2[v] = v2
				return
			end

			for _, v3 in pairs(v2) do
				if typeof(v3.AccessoryType) == "string" then
					v3.AccessoryType = Enum.AccessoryType[v3.AccessoryType]
				end
			end

			clone2:SetAccessories(v2, false)
		end)

		if not success then
			warn("Create Button Creation Error:", result)
		end
	end

	local equippedAssetIds = CatalogModule:GetEquippedAssetIds(clone2)

	for i = 1, 4 do
		local equippedAssetId = equippedAssetIds[i]

		if equippedAssetId then
			clone.Items.Display[tostring(i)].Image = "rbxthumb://type=Asset&id=" .. equippedAssetId .. "&w=150&h=150"
			clone.Items.Display[tostring(i)].Visible = true
		else
			clone.Items.Display[tostring(i)].Visible = false
		end
	end

	if #equippedAssetIds > 4 then
		clone.Items.Display["4"].Visible = false
		clone.Items.Display.PlusMore.Text = "+" .. #equippedAssetIds - 3
		clone.Items.Display.PlusMore.Visible = true
	else
		clone.Items.Display.PlusMore.Visible = false
	end

	clone.Info.NumItems.Text = #equippedAssetIds .. " Items"
	clone.Info.ComboName.Text = comboInfo.Metadata.Name
	clone.Name = comboInfo.Metadata.Name
	clone.LayoutOrder = value or -1
	clone.Items.Options.Wear.Activated:Connect(function()
		clone:SetAttribute("OptionsOpen", false)
		local v = clone.Items.Options.Wear.Text ~= "TAKE OFF"
		clone.Items.Options.Wear.Text = v and "TAKE OFF" or "WEAR"
		CombosRemote:InvokeServer({
			Action = v and "EquipCombo" or "UnequipCombo",
			ComboInfo = comboInfo
		})
	end)
	clone.Items.Options.View.Activated:Connect(function()
		clone:SetAttribute("OptionsOpen", false)
		local v = clone.Items.Options.Wear.Text == "TAKE OFF"
		game.ReplicatedStorage.Events.ClientInspectHumanoidDescription:Fire({
			HumanoidDescription = clone2,
			RigType = LocalPlayer.Character.Humanoid.RigType,
			Title = comboInfo.Metadata.Name or "Unknown Combo",
			FramePosition = UDim2.fromScale(0.65, 0.5),
			WearButtonText = v and "Take Off" or "Wear",
			OnWearButtonActivated = function()
				local v2 = not v
				clone.Items.Options.Wear.Text = v2 and "TAKE OFF" or "WEAR"
				CombosRemote:InvokeServer({
					Action = v2 and "EquipCombo" or "UnequipCombo",
					ComboInfo = comboInfo
				})
			end
		})
	end)
	clone.Items.Options.Delete.Activated:Connect(function()
		ModalPrompt.Prompt({
			Title = "Delete combo?",
			Text = "Are you sure you would like to delete this combo?",
			Buttons = {
				{ Text = "Cancel" },
				{
					Text = "Delete",
					OnClick = function()
						clone.Visible = false
						CombosRemote:InvokeServer({ Action = "DeleteCombo", ComboInfo = comboInfo })
					end
				}
			}
		})
	end)
	clone:GetAttributeChangedSignal("OptionsOpen"):Connect(function()
		if not clone:GetAttribute("OptionsOpen") then
			clone.Items.Options:TweenPosition(
				UDim2.fromScale(0.5, 1.5),
				Enum.EasingDirection.Out,
				Enum.EasingStyle.Quint,
				0.35,
				true
			)
			return
		end

		clone.Items.Options.Position = UDim2.fromScale(1.5, 0.5)
		clone.Items.Options:TweenPosition(
			UDim2.fromScale(0.5, 0.5),
			Enum.EasingDirection.Out,
			Enum.EasingStyle.Back,
			0.35,
			true
		)
	end)
	clone.Activated:Connect(function()
		ToggleOptionsOpenOn(clone)
	end)
	CollectionService:AddTag(clone, script:GetFullName())
	clone.Parent = combos
end

function DisplayCombos(p)
	Clear()
	local v = p or CombosRemote:InvokeServer({ Action = "GetCombos" })
	table.sort(v, function(a, b)
		return (a.Metadata and a.Metadata.Created or 0) > (b.Metadata and b.Metadata.Created or 0)
	end)
	local count = 0

	local function LoadNextBatch()
		count += 1

		for i = (count - 1) * 30 + 1, count * 30 do
			if v[i] then
				CreateComboButton(v[i], i)
			end
		end
	end

	LoadNextBatch()
	local v2 = {}
	table.insert(connections, combos:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		local v3 = math.round(combos.CanvasPosition.Y + combos.AbsoluteSize.Y)
		local y = math.round(combos.AbsoluteCanvasSize.Y)

		if v3 == y and not v2[y] then
			v2[y] = true
			LoadNextBatch()
		end
	end))
	table.insert(connections, searchBox.FocusLost:Connect(function()
		task.defer(function()
			local v3 = string.gsub(searchBox.Text:lower(), "%s", "")

			for _, v4 in pairs(CollectionService:GetTagged(script:GetFullName())) do
				if string.match(string.gsub(v4.Name:lower(), "%s", ""), v3) then
					v4.Visible = true
				else
					v4.Visible = false
				end
			end
		end)
	end))
end

combos.CreateNew.Activated:Connect(function()
	game.ReplicatedStorage.Events.ClientOpenCreateCombo:Fire()
end)
local count = 0
game.ReplicatedStorage.Events.OnComboCreated.OnClientEvent:Connect(function(p)
	count += 1
	CreateComboButton(p, -count)
end)
combos.Visible = false
combos:GetPropertyChangedSignal("Visible"):Connect(function()
	if combos.Visible then
		DisplayCombos()
	else
		Clear()
	end
end)