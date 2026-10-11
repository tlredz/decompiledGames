local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")
local UI = require(script.Parent.UI)
local NotificationBadge = require(script.Parent.UI.NotificationBadge)
local View = require(script.View)
local Reward = require(script.Reward)
local Audio = require(script.Parent.Audio)
local PetIndexRules = require(ReplicatedStorage.Shared.PetIndexRules)
return {
	start = function()
		local localPlayer = Players.LocalPlayer
		local child = ReplicatedStorage:WaitForChild(PetIndexRules.RemoteName)
		local menu = UI.Menu.new({
			Name = "PetIndexMenu",
			Title = "PET INDEX",
			Icon = "",
			HeaderTone = "Blue"
		})
		local screenGui = Instance.new("ScreenGui")
		screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		local playerGui = localPlayer:WaitForChild("PlayerGui")
		screenGui.Name = "IndexRewards"
		screenGui.ResetOnSpawn = false
		screenGui.DisplayOrder = 90
		screenGui.Parent = playerGui
		local v = false
		local pages = View.pages(v)
		local v2 = 1
		local v3 = {}
		local v4 = nil
		local v5 = pages[1].Species[1]
		local flag = false
		local v6 = 0
		local flag2 = false
		local fn
		local v7 = {
			Loading = "Loading...",
			Failed = "Could not load. Reopen to retry.",
			Busy = "Please try again.",
			Locked = "Hatch this animal first!",
			Claimed = "Already claimed!",
			NoRewards = "All discovered rewards claimed!",
			BalanceFull = "Balance full. Reward kept for later."
		}

		local function visible() -- 8 equivalent calls inferred from this helper
			return menu.IsOpen and v4 and v4.All.Root:IsDescendantOf(menu.Body)
		end

		local function refresh(p) -- 4 equivalent calls inferred from this helper
			if visible() then -- inferred equivalent call
				View.refresh(v4, v3, v5, flag, p)
			end
		end

		local function focus()
			if not visible() then -- inferred equivalent call
				return
			end

			local v8

			if v3.Unlocked and v3.Unlocked[v5] and not v3.Claimed[v5] and not flag then
				v8 = v4.Details.Claim.Root
			else
				v8 = v4.Cards[v5].Button.Root
			end

			menu:Select(v8)
		end

		local function fn2(p)
			if flag or not visible() then -- inferred equivalent call
				return
			end

			flag = true
			flag2 = false
			local v8 = v6
			local rarity = pages[v2].Rarity
			local v9 = v5
			refresh(p == "Snapshot" and "Loading..." or "Claiming...") -- inferred equivalent call
			task.spawn(function()
				local success, result = pcall(function()
					return child:InvokeServer(p, v9, rarity, v)
				end)
				flag = false
				local v10 = (not success or type(result) ~= "table") and "Failed" or result.Code

				if v10 == "Rewarded" then
					Audio.play("Unlock")
					Reward.play(screenGui, result.Reward)
				elseif p ~= "Snapshot" then
					Audio.play("Error")
				end

				if v8 ~= v6 or not visible() then -- inferred equivalent call
					return
				end

				if success and type(result) == "table" and result.Unlocked then
					v3 = result
				end

				refresh(result and type(result) == "table" and result.Partial and "Some rewards kept: balance full." or v7[v10]) -- inferred equivalent call
				focus()

				if v10 == "Busy" or v10 == "Loading" then
					task.delay(0.35, function()
						if v8 == v6 and visible() and not flag then -- inferred equivalent call
							fn2("Snapshot")
						end
					end)
				end

				if flag2 then
					task.delay(0.25, function()
						if visible() and not flag then -- inferred equivalent call
							fn2("Snapshot")
						end
					end)
				end
			end)
		end

		local function select(p)
			if not v4.Cards[p] then
				return
			end

			v5 = p
			refresh(nil) -- inferred equivalent call
		end

		local function fn3(p)
			if flag then
				return
			end

			local v8 = (v2 - 1 + p) % #pages + 1

			if not menu:Show("PET INDEX", UI.HudIcons.Index, "Blue", View.Geometry) then
				return
			end

			local v9 = v6 + 1
			v2 = v8
			v6 = v9
			v5 = pages[v2].Species[1]

			for _, v10 in pages[v2].Species do
				if not v3.Unlocked or not v3.Unlocked[v10] or v3.Claimed[v10] then
					continue
				end

				v5 = v10
				break
			end

			v4 = View.create(menu, pages[v2], {
				Select = select,
				Claim = function()
					fn2("Claim")
				end,
				All = function()
					fn2("ClaimAll")
				end,
				Page = fn3,
				Tab = function(p2)
					fn(p2)
				end
			})
			refresh("Loading...") -- inferred equivalent call
			focus()
			fn2("Snapshot")
		end

		fn = function(p)
			if flag or v == p then
				return
			end

			v = p
			pages = View.pages(v)
			fn3(0)
		end

		local function toggle()
			if not menu.IsOpen then
				fn3(0)
				return
			end

			v6 += 1
			menu:Hide()
		end

		local button = UI.Button.new({
			Parent = UI.HudButtons.getContainer(screenGui.Parent),
			Name = "Index",
			Text = "INDEX",
			Tone = "Blue",
			Icon = UI.HudIcons.Index,
			AnchorPoint = Vector2.zero,
			LayoutOrder = 3,
			Size = UI.HudButtons.ButtonSize,
			AspectRatio = 3,
			OnActivated = toggle
		})
		UI.HudButtons.applyStyle(button)
		UI.ControllerMenu.register("Index", button)
		local v8 = NotificationBadge.new(button, "IndexUnread", 1, nil, 0)

		local function badge()
			local petIndexAvailable = localPlayer:GetAttribute("PetIndexAvailable") or 0
			v8(petIndexAvailable)
		end

		localPlayer:GetAttributeChangedSignal("PetIndexAvailable"):Connect(badge)
		v8(localPlayer:GetAttribute("PetIndexAvailable") or 0)
		localPlayer:GetAttributeChangedSignal("PetIndexRevision"):Connect(function()
			flag2 = true
			task.delay(0.25, function()
				if flag2 and visible() and not flag then -- inferred equivalent call
					fn2("Snapshot")
				end
			end)
		end)
		ContextActionService:BindActionAtPriority("PetIndexActions", function(_, p, p2)
			if not visible() or UserInputService:GetFocusedTextBox() then -- inferred equivalent call
				return Enum.ContextActionResult.Pass
			end

			if p ~= Enum.UserInputState.Begin then
				return Enum.ContextActionResult.Sink
			end

			if p2.KeyCode == Enum.KeyCode.ButtonX then
				v4.Details.Claim:Activate("Gamepad")
			elseif p2.KeyCode == Enum.KeyCode.ButtonY then
				v4.All:Activate("Gamepad")
			elseif p2.KeyCode == Enum.KeyCode.ButtonL1 then
				fn3(-1)
			elseif p2.KeyCode == Enum.KeyCode.ButtonR1 then
				fn3(1)
			elseif p2.KeyCode == Enum.KeyCode.ButtonL2 then
				fn(false)
			elseif p2.KeyCode == Enum.KeyCode.ButtonR2 then
				fn(true)
			elseif p2.KeyCode == Enum.KeyCode.ButtonR3 then
				fn("Titanic")
			end

			return Enum.ContextActionResult.Sink
		end, false, 3500, Enum.KeyCode.ButtonX, Enum.KeyCode.ButtonY, Enum.KeyCode.ButtonL1, Enum.KeyCode.ButtonR1, Enum.KeyCode.ButtonL2, Enum.KeyCode.ButtonR2, Enum.KeyCode.ButtonR3)
	end
}