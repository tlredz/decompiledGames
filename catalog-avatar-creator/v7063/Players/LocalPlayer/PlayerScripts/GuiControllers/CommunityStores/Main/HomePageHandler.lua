local parentModule = require(script.Parent)
local CommunityStoresRemoteFunction = game.ReplicatedStorage.Events:WaitForChild("CommunityStoresRemoteFunction")
local LocalPlayer = game.Players.LocalPlayer
game:GetService("PolicyService")
game:GetService("TweenService")
local communityStores = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CommunityStores")
communityStores:WaitForChild("ScriptTemplates")
local holder = communityStores:WaitForChild("Holder")
local homePage = holder:WaitForChild("Main"):WaitForChild("Frames"):WaitForChild("HomePage")

for _, child in pairs(homePage.List:GetChildren()) do
	local header = child:FindFirstChild("Header")
	local headerText = header and header:FindFirstChild("HeaderText")

	if not (header and headerText) then
		continue
	end

	local hint = child.Header.HeaderText:FindFirstChild("Hint")

	if hint then
		hint:Destroy()
	end
end

local endReachedChangedConnections = {}
local endReachedChangedConnections2 = {}

function UpdateHomePageSorts(flag: boolean?)
	if flag then
		for _, connection in pairs(endReachedChangedConnections2) do
			connection:Disconnect()
		end

		endReachedChangedConnections2 = {}

		for _, guiObject in pairs(homePage.List.Sponsored.DisplayArea.PageHolder:GetChildren()) do
			if guiObject:IsA("GuiObject") then
				guiObject:Destroy()
			end
		end
	else
		for _, connection in pairs(endReachedChangedConnections) do
			connection:Disconnect()
		end

		endReachedChangedConnections = {}

		for _, child in pairs(homePage.List:GetChildren()) do
			if not child:GetAttribute("Action") then
				continue
			end

			for _, guiObject in pairs(child.DisplayArea.PageHolder:GetChildren()) do
				if guiObject:IsA("GuiObject") then
					guiObject:Destroy()
				end
			end
		end
	end

	local v = flag and { homePage.List.Sponsored } or homePage.List:GetChildren()

	for _, v2 in pairs(v) do
		if not (v2:GetAttribute("Action") and v2.Visible) then
			continue
		end

		local count = 0
		local flag2 = true
		local attributes = v2:GetAttributes()
		local v3 = v2

		local function DisplayNextBatch()
			if flag2 then
				flag2 = false
				attributes.BatchNumber = count + 1
				attributes.BatchSize = attributes.BatchSize or 10

				if attributes.Action == "GetSponsoredStores" then
					attributes.ExcludedStoreIds = {}

					for _, button in pairs(v3.DisplayArea.PageHolder:GetChildren()) do
						if button:IsA("GuiButton") then
							table.insert(attributes.ExcludedStoreIds, button.Name)
						end
					end
				end

				local v4 = CommunityStoresRemoteFunction:InvokeServer(attributes)

				if v4.Success and v4.Result then
					for k, v5 in pairs(v4.Result) do
						local storeButton = parentModule:CreateStoreButton(v5)
						storeButton.LayoutOrder = (attributes.BatchNumber - 1) * attributes.BatchSize + k
						storeButton.Parent = v3.DisplayArea.PageHolder
					end

					count += 1

					if #v4.Result == 0 then
						return
					end
				end

				flag2 = true
			end
		end

		task.defer(DisplayNextBatch)
		local v4 = v2
		local endReachedChangedConnection = v2:GetAttributeChangedSignal("EndReached"):Connect(function()
			if v4:GetAttribute("EndReached") then
				DisplayNextBatch()
				v4:SetAttribute("EndReached", nil)
			end
		end)
		table.insert(endReachedChangedConnections, endReachedChangedConnection)

		if v2 == homePage.List.Sponsored then
			table.insert(endReachedChangedConnections2, endReachedChangedConnection)
		end
	end
end

holder:GetPropertyChangedSignal("Visible"):Connect(function()
	if holder.Visible then
		UpdateHomePageSorts()
	end
end)
task.defer(function() end)
local flag = true
homePage.List.Sponsored.Header.HeaderText.Refresh.Activated:Connect(function()
	if flag then
		flag = false
		task.delay(1, function()
			flag = true
		end)
		UpdateHomePageSorts(true)
	end
end)
return {}