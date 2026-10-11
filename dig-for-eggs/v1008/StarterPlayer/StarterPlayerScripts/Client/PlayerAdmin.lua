local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage.Shared
local LiveAdminConfig = require(Shared.LiveAdminConfig)
local AdminContestRules = require(Shared.AdminContestRules)
local AdminContestNotices = require(Shared.AdminContestNotices)
local AdminAbuseEligibility = require(Shared.AdminAbuseEligibility)
local Card = require(script.Parent.Announcements.Card)
local View = require(script.View)
local CheckmarkBubbles = require(script.CheckmarkBubbles)
return {
	start = function()
		local localPlayer = Players.LocalPlayer
		local child = ReplicatedStorage:WaitForChild(LiveAdminConfig.RemotesName)
		task.spawn(CheckmarkBubbles.start, child)
		local chooseAdminEvent = child:WaitForChild("ChooseAdminEvent")
		local getState = child:WaitForChild("GetState")
		local v = View.new()
		local v2 = nil
		local v3 = nil
		local v4 = nil
		local v5 = nil
		local v6 = nil
		local v7 = -1
		local total = 0

		local function apply(p)
			if type(p) ~= "table" or type(p.revision) ~= "number" or p.revision < v7 then
				return
			end

			local revision = p.revision
			local contest = p.contest
			v7 = revision
			v2 = contest
		end

		local function snapshot() -- 1 equivalent call inferred from this helper
			local success, result = pcall(function()
				return getState:InvokeServer()
			end)

			if not success or type(result) ~= "table" or type(result.revision) ~= "number" or result.revision < v7 then
				return success
			end

			local revision = result.revision
			local contest = result.contest
			v7 = revision
			v2 = contest
			return success
		end

		local function choose(p)
			if v5 or not (v2 and AdminContestRules.canChoose(v2, localPlayer.UserId, v2.id, p)) then
				return
			end

			local id = v2.id
			v5 = true
			View.busy(v, true)
			task.spawn(function()
				local success, result = pcall(function()
					return chooseAdminEvent:InvokeServer(id, p)
				end)
				v5 = false

				if success and type(result) == "table" and result.ok then
					v6 = id
					View.hide(v)
				else
					View.busy(v, false, "PLEASE CHOOSE AGAIN")
				end

				snapshot() -- inferred equivalent call
			end)
		end

		child:WaitForChild("StateChanged").OnClientEvent:Connect(apply)
		task.spawn(function()
			while true do
				local success, result = pcall(function()
					return getState:InvokeServer()
				end)

				if
					success
					and type(result) == "table"
					and type(result.revision) == "number"
					and not (result.revision < v7)
				then
					local revision = result.revision
					local contest = result.contest
					v7 = revision
					v2 = contest
				end

				if success then
					break
				else
					task.wait(3)
				end
			end
		end)
		RunService.Heartbeat:Connect(function(dt)
			total += dt

			if total < 0.1 then
				return
			end

			total = 0
			local allowed = AdminAbuseEligibility.allowed(localPlayer)
			local v8

			if allowed then
				v8 = AdminContestNotices.message(v2, workspace:GetServerTimeNow())
			end

			if v3 and (not v8 or v3 ~= v8.id or v4 ~= v8.adminUserId) then
				Card.hide(v3)
				v3 = nil
			end

			if v8 then
				if not Card.update(v8) then
					Card.show(v8, true)
				end

				local id = v8.id
				local adminUserId = v8.adminUserId
				v3 = id
				v4 = adminUserId
			end

			if allowed and v2 and v2.phase == "awarded" and v2.winner.userId == localPlayer.UserId and v6 ~= v2.id then
				View.show(v, choose, v2.kind)
			else
				View.hide(v)
			end
		end)
	end
}