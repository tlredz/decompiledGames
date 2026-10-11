local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")
local Drawer = require(script.Parent.UI.SidePanels.Drawer)
local Dock = require(script.Parent.UI.SidePanels.Dock)
local PlotUpgradeConfig = require(ReplicatedStorage.Shared.PlotUpgradeConfig)
local Audio = require(script.Parent.Audio)
local View = require(script.View)
local fn
local Pets = {}

function Pets.open()
	if fn then
		fn()
	end
end

function Pets.start()
	local localPlayer = Players.LocalPlayer
	local petCollection = ReplicatedStorage:WaitForChild("PetCollection")
	local child = ReplicatedStorage:WaitForChild(PlotUpgradeConfig.RemoteName)
	local petsDrawer = Drawer.new("PetsDrawer", "0/3 Active")
	local v = { Pets = 0, Page = 1 }
	v.Pets = {}
	local flag = false
	local v2 = false
	local v3 = nil
	local v4 = {
		Failed = "Please try again.",
		Loading = "Loading pets...",
		Busy = "Please try again.",
		PenFull = "Your plot is full. Unequip a pet or add a slot.",
		NotEnoughCash = "Not enough Cash.",
		Prompted = "Confirm your purchase.",
		Pending = "Purchase already open.",
		RobuxUnavailable = "Robux purchase unavailable.",
		Changed = "The upgrade changed. Please try again.",
		MaxLevel = "Maximum plot capacity reached."
	}
	local function fn2(p, p2, p3)
		if flag then
			if p == "Snapshot" then
				v2 = true
			end
		else
			if not petsDrawer.IsOpen then
				return
			end

			flag = true
			v2 = false
			local revision = petsDrawer.Revision
			local page = v.Page or 1
			local equipped = false

			for _, pet in v.Pets do
				if pet.Id ~= p2 then
					continue
				end

				equipped = pet.Equipped
				break
			end

			v3:SetBusy(true)
			task.spawn(function()
				local success, result = pcall(function()
					if p ~= "Upgrade" then
						return petCollection:InvokeServer(p, p2, p3 or page)
					end

					local v5 = child:InvokeServer(nil, "Cash", p2)

					if
						type(v5) == "table"
						and v5.Code == "NotEnoughCash"
						and petsDrawer.IsOpen
						and revision == petsDrawer.Revision
					then
						return child:InvokeServer(nil, "Robux", p2)
					end

					return v5
				end)
				flag = false
				local v5 = (not success or type(result) ~= "table") and "Failed" or result.Code

				if p ~= "Snapshot" then
					Audio.result(v5, p == "Upgrade" and "Upgrade" or equipped and "Unequip" or "Equip")
				end

				if success and type(result) == "table" and result.Pets then
					v = result
				end

				if petsDrawer.IsOpen and revision == petsDrawer.Revision then
					v3:Update(v, false, v4[v5], p2)

					if p == "Upgrade" or v2 or v5 == "Busy" or v5 == "Loading" then
						task.delay(0.3, function()
							if petsDrawer.IsOpen then
								fn2("Snapshot")
							end
						end)
					end
				elseif v2 and petsDrawer.IsOpen then
					fn2("Snapshot")
				end
			end)
		end
	end

	v3 = View.new(petsDrawer, fn2)

	fn = function()
		if not petsDrawer:Show() then
			return
		end

		v3:Update(v, flag, "Loading pets...")
		fn2("Snapshot", nil, 1)
	end

	local v5 = Dock.add("Pets", function()
		if petsDrawer.IsOpen then
			petsDrawer:Hide()
		else
			fn()
		end
	end)
	local badge = Dock.badge(v5, "EquipBestNeeded")
	local badge2 = Dock.badge(v3.Best, "EquipBestNeeded", 1, nil, 0)

	local function updateBadges() -- 1 equivalent call inferred from this helper
		local petEquipBestNeeded = localPlayer:GetAttribute("PetEquipBestNeeded") == true
		badge(petEquipBestNeeded)
		badge2(petEquipBestNeeded)
	end

	localPlayer:GetAttributeChangedSignal("PetEquipBestNeeded"):Connect(updateBadges)
	updateBadges() -- inferred equivalent call

	for _, v6 in { "PetCollectionRevision", "PlotLevel" } do
		localPlayer:GetAttributeChangedSignal(v6):Connect(function()
			if petsDrawer.IsOpen then
				task.delay(0.2, function()
					if petsDrawer.IsOpen then
						fn2("Snapshot")
					end
				end)
			end
		end)
	end

	ContextActionService:BindActionAtPriority("PetsDrawerActions", function(_, p, p2)
		if not petsDrawer.IsOpen then
			return Enum.ContextActionResult.Pass
		end

		if p ~= Enum.UserInputState.Begin then
			return Enum.ContextActionResult.Sink
		end

		if p2.KeyCode == Enum.KeyCode.ButtonY then
			v3.Best:Activate("Gamepad")
		elseif p2.KeyCode == Enum.KeyCode.ButtonX then
			v3.Upgrade:Activate("Gamepad")
		elseif p2.KeyCode == Enum.KeyCode.ButtonL1 then
			v3.Previous:Activate("Gamepad")
		elseif p2.KeyCode == Enum.KeyCode.ButtonR1 then
			v3.Next:Activate("Gamepad")
		end

		return Enum.ContextActionResult.Sink
	end, false, 3100, Enum.KeyCode.ButtonY, Enum.KeyCode.ButtonX, Enum.KeyCode.ButtonL1, Enum.KeyCode.ButtonR1)
end

return Pets