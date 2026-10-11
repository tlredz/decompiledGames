local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local GrowingEggsConfig = require(ReplicatedStorage.Shared.GrowingEggsConfig)
local Drawer = require(script.Parent.UI.SidePanels.Drawer)
local Dock = require(script.Parent.UI.SidePanels.Dock)
local Audio = require(script.Parent.Audio)
local View = require(script.View)
return {
	start = function()
		local localPlayer = Players.LocalPlayer
		local eggRemotes = ReplicatedStorage:WaitForChild("EggRemotes")
		local child = eggRemotes:WaitForChild(GrowingEggsConfig.RemoteName)
		local growingEggsDrawer = Drawer.new("GrowingEggsDrawer", "Growing Eggs")
		local flag = false
		local v = false
		local v2 = {}
		local v3 = { Eggs = 0, Credits = 0 }
		v3.Eggs = {}
		local v4 = nil
		local v5 = nil
		local v6 = { Busy = true, Loading = true, NotReady = true }
		local v7 = {
			Loading = "Loading eggs...",
			Failed = "Couldn't confirm the request. Refreshing your eggs...",
			Invalid = "That egg is no longer available.",
			NotReady = "That egg is still growing.",
			Restricted = "This egg is unavailable for your account.",
			NoReady = "No eggs are ready to open.",
			Pending = "Finish your current purchase first.",
			NoGrowing = "All your eggs are already grown!",
			RobuxUnavailable = "Grow All is currently unavailable.",
			Grown = "Your eggs are ready to open!"
		}
		local function fn(p, p2)
			if flag then
				if p == "Snapshot" then
					v = true
				end
			else
				if p ~= "Snapshot" and not growingEggsDrawer.IsOpen then
					return
				end

				flag = true
				v = false
				local revision = growingEggsDrawer.Revision
				local selectedObject = GuiService.SelectedObject
				local v8 = p2 or selectedObject and selectedObject:GetAttribute("CollectionId")
				local v9 = p == "Hatch" or p == "HatchAll"

				if p == "Hatch" then
					v2[p2] = true
				end

				if p == "HatchAll" then
					local serverTimeNow = workspace:GetServerTimeNow()

					for _, egg in v3.Eggs do
						if egg.Hatching or not (egg.ReadyAt <= serverTimeNow) then
							continue
						end

						v2[egg.Id] = true
					end
				end

				v4:Update(v3, true, nil, v2)
				v5(v4:Tick(true))
				task.spawn(function()
					local success = nil
					local result = nil
					local v10 = nil

					for i = 1, 4 do
						success, result = pcall(function()
							return child:InvokeServer(p, p2)
						end)
						v10 = (not success or type(result) ~= "table") and "Failed" or result.Code

						if
							not v9
							or not v6[v10]
							or i == 4
							or not localPlayer.Parent
							or not growingEggsDrawer.IsOpen
							or revision ~= growingEggsDrawer.Revision
						then
							break
						end

						task.wait(0.35)

						if
							not localPlayer.Parent
							or not growingEggsDrawer.IsOpen
							or revision ~= growingEggsDrawer.Revision
						then
							break
						end
					end

					flag = false

					if v9 then
						table.clear(v2)
					end

					if success and type(result) == "table" and result.Eggs then
						v3 = result
					end

					if p ~= "Snapshot" and v10 ~= "Hatching" then
						if v10 == "Grown" then
							Audio.play("Upgrade")
						elseif v10 ~= "Prompted" and v10 ~= "NoReady" and not v6[v10] then
							Audio.play("Error")
						end
					end

					local v11 = v4
					local v12 = v3
					local v13 = flag
					local v14

					if revision == growingEggsDrawer.Revision then
						v14 = v7[v10]
					end

					v11:Update(v12, v13, v14, v2)
					v5(v4:Tick(false))

					if growingEggsDrawer.IsOpen and revision == growingEggsDrawer.Revision then
						local v15 = v8 and v4.List:Find(v8)
						local primary

						if v15 then
							primary = v15.Primary
						elseif selectedObject and selectedObject.Parent then
							primary = selectedObject
						else
							primary = growingEggsDrawer.Close.Root
						end

						growingEggsDrawer:Select(primary)
					end

					if v or v10 == "Loading" or v10 == "Busy" or v10 == "Failed" then
						task.delay(0.5, function()
							if localPlayer.Parent then
								fn("Snapshot")
							end
						end)
					end
				end)
			end
		end

		v4 = View.new(growingEggsDrawer, fn)

		local function toggle()
			if growingEggsDrawer.IsOpen then
				growingEggsDrawer:Hide()
				return
			end

			if not growingEggsDrawer:Show() then
				return
			end

			v4:Update(v3, flag, nil, v2)
			fn("Snapshot")
		end

		local v8 = Dock.add("Eggs", toggle)
		v5 = Dock.badge(v8, "ReadyEggs", 0.96, Color3.fromRGB(67, 232, 20), 0.01)
		eggRemotes:WaitForChild("Effect").OnClientEvent:Connect(function(p, p2)
			if p == "Hatch" and p2 == localPlayer then
				fn("Snapshot")
			end
		end)
		eggRemotes:WaitForChild("Plant").OnClientEvent:Connect(function(p)
			if p then
				fn("Snapshot")
			end
		end)

		for _, v9 in {
			GrowingEggsConfig.RevisionAttribute,
			"DoubleGrowth",
			"InstantHatchRevision",
			"CurrenciesReady"
		} do
			localPlayer:GetAttributeChangedSignal(v9):Connect(function()
				task.delay(0.3, function()
					fn("Snapshot")
				end)
			end)
		end

		ContextActionService:BindActionAtPriority("GrowAllFromDrawer", function(_, p)
			if not growingEggsDrawer.IsOpen then
				return Enum.ContextActionResult.Pass
			end

			if p == Enum.UserInputState.Begin then
				v4.Grow:Activate("Gamepad")
			end

			return Enum.ContextActionResult.Sink
		end, false, 3100, Enum.KeyCode.ButtonY)
		ContextActionService:BindActionAtPriority("OpenAllFromDrawer", function(_, p)
			if not growingEggsDrawer.IsOpen then
				return Enum.ContextActionResult.Pass
			end

			if p == Enum.UserInputState.Begin then
				v4.OpenAll:Activate("Gamepad")
			end

			return Enum.ContextActionResult.Sink
		end, false, 3100, Enum.KeyCode.ButtonX)
		fn("Snapshot")
		task.spawn(function()
			local total = 0

			while growingEggsDrawer.Gui.Parent do
				task.wait(0.25)
				v5(v4:Tick(flag))
				total += 0.25

				if not (total >= 4) then
					continue
				end

				total = 0

				if growingEggsDrawer.IsOpen then
					fn("Snapshot")
				end
			end
		end)
	end
}