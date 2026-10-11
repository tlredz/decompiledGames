local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Controllers = ReplicatedStorage.Client.Controllers
local Utilities = ReplicatedStorage.Utilities
local Packages = ReplicatedStorage.Packages
local DataController = require(Controllers.DataController)
local InventoryController = require(Controllers.InventoryController)
local InterfaceController = require(Controllers.InterfaceController)
local Fusion = require(Packages.Fusion)
local GetRemoteFunction = require(Utilities.GetRemoteFunction)
local GetRemoteEvent = require(Utilities.GetRemoteEvent)
local Registry = require(ReplicatedStorage.Content.Item.Registry)
local Place = require(ReplicatedStorage.Content.Place)
local ButtonHandler = require(ReplicatedStorage.LocalModules.ButtonHandler)
local PromptControl = require(script.Parent.Parent.Controls.PromptControl)
local Hydrate = Fusion.Hydrate
local Computed = Fusion.Computed
local remoteFunction = GetRemoteFunction("GetWeeklyShop")
local remoteEvent = GetRemoteEvent("UpdateWeeklyShop")
local v = DataController:WaitForMyReplica()
local v2 = {}

local function getTimeLeft(p: number)
	local v3 = p / 86400
	local v4 = p % 86400
	local v5 = (v4 - v4 % 60) / 60
	local v6 = v4 - v5 * 60
	local v7 = (v5 - v5 % 60) / 60
	local v8 = v5 - v7 * 60
	local v9 = string.format("%0.2i", v8)
	local v10 = string.format("%0.2i", v6)
	local v11 = not (v7 > 0) and "" or string.format("%0.2i", v7) .. "h "

	if math.floor(v3) > 0 then
		return string.format("%0.2i", (math.floor(v3))) .. "d " .. string.format("%0.2i", v7) .. "h " .. v10 .. "s"
	end

	return v11 .. v9 .. "m " .. v10 .. "s"
end

local function setupShop(data)
	for _, image in data.Content:GetChildren() do
		if not image:IsA("ImageLabel") then
			continue
		end

		local v3 = image
		ButtonHandler(image.Buy, function()
			local v4 = v2[tonumber(v3.Name)]

			if InventoryController:HasItem(v4) then
				return
			end

			local v5 = Registry:Get(v4)

			if not v5 then
				return
			end

			PromptControl.promptConfirm(v4, v5.Metadata.Price, "Clothing")
		end)
	end
end

local function updateWeeklyRotation(data)
	for _, image in data.Content:GetChildren() do
		if not image:IsA("ImageLabel") then
			continue
		end

		image.Size = UDim2.fromScale(#v2 == 5 and 0.18 or 0.215, 0.77)
		image.Visible = tonumber(image.Name) <= #v2

		if tonumber(image.Name) > #v2 then
			continue
		end

		local v3 = v2[tonumber(image.Name)]
		local v4 = Registry:Get(v3)

		if v4 then
			local v5 = not v4.Metadata.Price and "N/A" or v4.Metadata.Price or "N/A"
			image.ItemPrice.Text = "$" .. v5
			image.Icon.Image = v4.Render[2] or v4.Render[1]
			image.ItemName.Text = v4.Name
			image.Buy.Label.Text = InventoryController:HasItem(v4.Name) and "Owned" or "Purchase"
		else
			warn(v3 .. " doesn't have a valid item registy!")
		end
	end
end

return {
	init = function(data)
		if game.PlaceId == Place.StyleShowdownGame then
			data.Content.Visible = false
			data.Disabled.Visible = true
		else
			setupShop(data)
		end

		v:ListenToArrayInsert("Inventory", function(_, p)
			if table.find(v2, p.Name) then
				local index = table.find(v2, p.Name)

				if data.Content:FindFirstChild((tostring(index))) then
					data.Content[tostring(index)].Buy.Label.Text = "Owned"
				end
			end
		end)
		v2 = remoteFunction:InvokeServer()
		updateWeeklyRotation(data)
		remoteEvent.OnClientEvent:Connect(function(p)
			v2 = p
			updateWeeklyRotation(data)
		end)

		if not workspace:GetAttribute("NextShopRotation") then
			repeat
				task.wait(0.1)
			until workspace:GetAttribute("NextShopRotation")
		end

		Hydrate(data.Timer)({
			Text = Computed(function()
				return (getTimeLeft(math.max(
					workspace:GetAttribute("NextShopRotation") - InterfaceController.CurrentTimestamp:get(),
					0
				)))
			end)
		})
	end
}