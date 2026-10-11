local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local SellLootView = require(script.Parent.SellLootView)
local SaleReward = require(script.Parent.SaleReward)
local Audio = require(script.Parent.Parent.Audio)
return {
	new = function(object)
		local lootMarket = ReplicatedStorage:WaitForChild("MarketRemotes"):WaitForChild("LootMarket")
		local v = {
			Snapshot = { Items = {}, Total = 0 },
			Busy = false
		}
		local fn

		local function fn2()
			local v2 = SellLootView.render(object, v.Snapshot)
			local spareEggs = v.Snapshot.SpareEggs
			local storedPets = v.Snapshot.StoredPets
			v2.Loot.Activated:Connect(function()
				if not v.Busy and (v.Snapshot.Total or 0) > 0 then
					fn("SellAll", nil, v2, v2.Loot)
				end
			end)
			v2.Eggs.Activated:Connect(function()
				if v.Busy or not spareEggs or spareEggs.Count <= 0 then
					return
				end

				fn("SellSpareEggs", spareEggs.Quote, v2, v2.Eggs)
			end)
			v2.Pets.Activated:Connect(function()
				if v.Busy or not storedPets or storedPets.Count <= 0 then
					return
				end

				fn("SellStoredPets", storedPets.Quote, v2, v2.Pets)
			end)
			return v2
		end

		fn = function(p, p2, p3, object2)
			local absolutePosition = object2.Root.AbsolutePosition
			local absoluteSize = object2.Root.AbsoluteSize
			local vector = Vector2.new(absolutePosition.X + absoluteSize.X / 2, absolutePosition.Y + absoluteSize.Y / 2)
			local v2

			if p == "SellAll" then
				v2 = Players.LocalPlayer:GetAttribute("TutorialStage") == "Sell"
			else
				v2 = false
			end

			object.Gui:SetAttribute("TutorialSalePending", v2 and true or nil)
			v.Busy = true
			object2:SetLoading(true)
			task.spawn(function()
				local success, result = pcall(function()
					return lootMarket:InvokeServer(p, p2)
				end)
				v.Busy = false
				object.Gui:SetAttribute("TutorialSalePending", nil)

				if success then
					if type(result) == "table" then
						success = type(result.Items) == "table"
					else
						success = false
					end
				end

				local v3 = not success and 0 or result.CashAdded or 0
				Audio.play(v3 > 0 and "SellAll" or "Error")

				if v3 > 0 then
					SaleReward.play(object.Gui.Parent, v3, vector)
				end

				if not object.IsOpen or p3.Page.Parent ~= object.Body then
					return
				end

				if success then
					v.Snapshot = result
				end

				if v2 and v3 > 0 then
					object:Hide()
				else
					fn2()
				end
			end)
		end

		function v:Open()
			self.Snapshot = { Items = {}, Total = 0 }
			local v2 = fn2()
			local success, result = pcall(function()
				return lootMarket:InvokeServer("Open")
			end)

			if not object.IsOpen or v2.Page.Parent ~= object.Body then
				return
			end

			if success and type(result) == "table" and type(result.Items) == "table" then
				self.Snapshot = result
			end

			fn2()
		end

		return v
	end
}