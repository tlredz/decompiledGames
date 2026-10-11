local Players = game:GetService("Players")
local NativePrompts = require(script.Parent.UI.NativePrompts)
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VerificationConfig = require(ReplicatedStorage.Shared.VerificationConfig)
local VerificationHostsConfig = require(ReplicatedStorage.Shared.VerificationHostsConfig)
local VerificationRules = require(ReplicatedStorage.Shared.VerificationRules)
local UI = require(script.Parent.UI)
local Audio = require(script.Parent.Audio)
local Reward = require(script.Parent.Market.Reward)
local View = require(script.View)
local Hosts = require(script.Hosts)
local Verification = {}
local flag = false
local v = {
	Loading = "Loading your rewards...",
	Busy = "Please try again in a moment.",
	Failed = "Could not verify. Try again.",
	EmptyUsername = "Enter your @username first.",
	FirstAttempt = "invalid",
	NotMember = "Join our community first.",
	CommunityUnavailable = "The game must belong to a Roblox community.",
	MembershipUnavailable = "Could not check membership. Try again.",
	Invalid = "Unknown reward."
}

function Verification.start()
	if flag then
		return
	end

	flag = true
	Hosts.start()
	local localPlayer = Players.LocalPlayer
	local child = ReplicatedStorage:WaitForChild(VerificationConfig.RemoteName)
	local menu = UI.Menu.new({
		Name = "VerificationMenu",
		Title = VerificationRules.title(0),
		Icon = VerificationConfig.Icon,
		HeaderTone = "Blue"
	})
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "VerificationCelebration"
	screenGui.ResetOnSpawn = false
	screenGui.DisplayOrder = 90
	screenGui.Parent = localPlayer:WaitForChild("PlayerGui")
	local v2 = {}
	local v3 = nil
	local flag2 = false
	local count = 0

	local function visible() -- 5 equivalent calls inferred from this helper
		return menu.IsOpen and v3 and v3.Summary.Parent == menu.Body
	end

	local function refresh() -- 1 equivalent call inferred from this helper
		if visible() then -- inferred equivalent call
			v3:Refresh(v2, flag2)
		end
	end

	local function status(p, p2) -- 5 equivalent calls inferred from this helper
		if menu.IsOpen and v3 and v3.Summary.Parent == menu.Body then
			v3:Message(p, p2)
		end
	end

	local function focus(p)
		if not menu.IsOpen or not v3 or v3.Summary.Parent ~= menu.Body then
			return
		end

		local v4 = p and v3.Rows[p]
		local v5

		if v4 and not (v2.Claims and v2.Claims[p]) then
			v5 = v4.Input or v4.Button.Root
		else
			v5 = v3:First(v2)
		end

		menu:Select(v5)
	end

	local function fn(p, p2, p3)
		if flag2 then
			return
		end

		flag2 = true
		local v4 = count

		if menu.IsOpen and v3 and v3.Summary.Parent == menu.Body then
			v3:Refresh(v2, flag2)
		end

		status(p2, p == "Snapshot" and "Loading your rewards..." or "Checking...") -- inferred equivalent call
		task.spawn(function()
			local success, result = pcall(function()
				return child:InvokeServer(p, p2, p3)
			end)
			flag2 = false
			local v5 = (not success or type(result) ~= "table") and "Failed" or result.Code

			if success and type(result) == "table" and result.Claims then
				v2 = result
			end

			if v5 == "Verified" then
				Audio.play("Unlock")
				Reward.play(
					screenGui,
					string.upper(VerificationConfig.Rewards[p2].Reward) .. " FOREVER!",
					VerificationConfig.Rewards[p2].Tone
				)
			elseif p == "Claim" and v5 ~= "AlreadyClaimed" then
				Audio.play("Error")
			end

			if menu.IsOpen and v3 and v3.Summary.Parent == menu.Body then
				v3:Refresh(v2, flag2)
			end

			if v4 == count then
				if not menu.IsOpen or not v3 or v3.Summary.Parent ~= menu.Body then
					return
				end

				if p2 and v3.Rows[p2].Input then
					v3.Rows[p2].Input.Text = ""
				end

				status(nil, nil) -- inferred equivalent call

				if v[v5] then
					status(p2, v[v5]) -- inferred equivalent call
				end

				focus(p2)

				if v5 == "FirstAttempt" or v5 == "EmptyUsername" then
					task.delay(2.5, function()
						if v4 == count and visible() and not flag2 and visible() then -- inferred equivalent call
							v3:Refresh(v2, flag2)
						end
					end)
				elseif p == "Snapshot" and (v5 == "Loading" or v5 == "Busy") then
					task.delay(0.6, function()
						if v4 == count and visible() and not flag2 then -- inferred equivalent call
							fn("Snapshot")
						end
					end)
				end
			elseif visible() then -- inferred equivalent call
				fn("Snapshot")
			end
		end)
	end

	local function activate(p)
		if flag2 or not menu.IsOpen or not v3 or v3.Summary.Parent ~= menu.Body or v2.Claims and v2.Claims[p] then
			return
		end

		if p ~= "community" then
			fn("Claim", p, VerificationRules.proof(v3.Rows[p].Input.Text))
		elseif v2.GroupId then
			flag2 = true

			if menu.IsOpen and v3 and v3.Summary.Parent == menu.Body then
				v3:Refresh(v2, flag2)
			end

			task.spawn(function()
				local joinGroup, v4 = NativePrompts.joinGroup(v2.GroupId)
				flag2 = false

				if menu.IsOpen and v3 and v3.Summary.Parent == menu.Body then
					v3:Refresh(v2, flag2)
				end

				if
					joinGroup
					and (v4 == Enum.GroupMembershipStatus.Joined or v4 == Enum.GroupMembershipStatus.AlreadyMember)
				then
					fn("Claim", p, "")
					return
				end

				status( -- inferred equivalent call
					p,
					not joinGroup and "Could not open community prompt." or v4 == Enum.GroupMembershipStatus.JoinRequestPending and "Join request pending." or "Join the community to claim."
				)
				focus(p)
			end)
		else
			status(p, "The game must belong to a Roblox community.") -- inferred equivalent call
		end
	end

	function Verification.open()
		if
			menu.IsOpen
			or not menu:Show(
				VerificationRules.title(VerificationRules.count(v2.Claims)),
				VerificationConfig.Icon,
				"Blue",
				View.Geometry
			)
		then
			return
		end

		count += 1
		v3 = View.new(menu, activate)
		refresh() -- inferred equivalent call
		focus()
		fn("Snapshot")
	end

	function Verification.toggle()
		if not menu.IsOpen then
			Verification.open()
			return
		end

		count += 1
		menu:Hide()
	end

	ProximityPromptService.PromptTriggered:Connect(function(player, p)
		if player.Name == VerificationHostsConfig.PromptName and (p == nil or p == localPlayer) then
			Audio.play("Click")
			Verification.open()
		end
	end)
end

return Verification