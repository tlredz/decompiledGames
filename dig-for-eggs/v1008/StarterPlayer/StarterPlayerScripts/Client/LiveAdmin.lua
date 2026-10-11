local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local LiveAdminConfig = require(ReplicatedStorage.Shared.LiveAdminConfig)
local AdminAbuseEligibility = require(ReplicatedStorage.Shared.AdminAbuseEligibility)
local Giant = require(script.Giant)
local FrenzyHover = require(script.FrenzyHover)
local Performer = require(script.Performer)
local Cutscene = require(script.Cutscene)
local Events = require(script.Parent.Announcements.Events)
local AbuseEventConfig = require(ReplicatedStorage.Shared.AbuseEventConfig)
local Music = require(script.Music)
local Effects = require(script.Effects)
local AbuseEvents = require(script.Parent.AbuseEvents)
local LiveAdmin = {}
local flag = false
local v = nil
local v2 = nil
local revision = -1
local v3 = nil
local v4 = nil
local flag2 = false
local serverTimeNow = -1e999
local v5 = {}

local function visibleState(state)
	local clone = table.clone(state)

	for _, v6 in { "event", "digFrenzy" } do
		local v7 = clone[v6]

		if v7 and (type(v7.startTime) ~= "number" or v7.startTime <= serverTimeNow) then
			clone[v6] = nil
		end
	end

	return clone
end

local function applyEvent(data)
	if not data.Giant or v ~= data then
		return
	end

	local v6 = visibleState(data.State)
	local session = data.Session
	FrenzyHover.setState(data.Hover, v6)
	Performer.setState(data.Performer, v6.event)
	local event = v6.event
	local v7 = not event and 0 or event.startTime - AbuseEventConfig.SpectacleLeadSeconds - workspace:GetServerTimeNow()

	if v7 > 0 then
		local id = event.id
		task.delay(v7, function()
			local event2 = data.State.event

			if event2 and event2.id == id then
				applyEvent(data)
			end
		end)
		event = nil
	end

	local giant = Performer.getGiant(data.Performer, event)

	if not giant then
		return
	end

	AbuseEvents.setState(event, {
		Folder = data.Folder,
		Giant = giant,
		SessionId = data.Id,
		GroundPosition = session.groundPosition,
		MapSize = session.mapSize,
		GetEggPlan = function(p)
			return v3.GetEggPlan:InvokeServer(p)
		end,
		ClaimEgg = function(p, p2)
			return v3.ClaimEgg:InvokeServer(p, p2)
		end,
		ClaimWave = function(p, p2)
			return v3.ClaimWave:InvokeServer(p, p2)
		end
	}, v6.eggRains)
end

local function stop(p)
	if p then
		for k in v5 do
			Giant.destroy(k.Giant)
			k.Folder:Destroy()
		end

		table.clear(v5)
	end

	local v6 = v

	if v6 then
		v = nil
		Performer.destroy(v6.Performer)
		FrenzyHover.destroy(v6.Hover)
		AbuseEvents.stop()
		Cutscene.cancel(v6.Cutscene)
		Music.stop(p)

		if p then
			Giant.destroy(v6.Giant)
			v6.Folder:Destroy()
			Effects.clear()
		else
			Giant.sink(v6.Giant)
			v5[v6] = true
			task.delay(LiveAdminConfig.SinkSeconds + 1, function()
				if not v5[v6] then
					return
				end

				v5[v6] = nil
				Giant.destroy(v6.Giant)
				v6.Folder:Destroy()
			end)
		end
	elseif p then
		Music.stop(true)
		Effects.clear()
	end
end

local function build(state, p)
	for i = 1, 3 do
		if v ~= state then
			break
		end

		local success, result = pcall(Giant.create, state.Folder, p)

		if v == state then
			if success and result then
				state.Giant = result
				state.Hover = FrenzyHover.create(result, p)
				state.Performer = Performer.create(result, state.Folder, p, function()
					applyEvent(state)
				end)

				if not state.SkipCutscene then
					state.Cutscene = Cutscene.play(result, p)
				end

				applyEvent(state)
				break
			else
				warn(`Live admin avatar attempt {i} failed: {result}`)
				state.Folder:ClearAllChildren()
				task.wait(1)
			end
		else
			if success and result then
				Giant.destroy(result)
			end

			state.Folder:Destroy()
			break
		end
	end
end

local function apply(state, skipCutscene)
	if type(state) ~= "table" or type(state.revision) ~= "number" or state.revision < revision then
		return
	end

	revision = state.revision
	v4 = state

	if AdminAbuseEligibility.allowed(LocalPlayer) then
		if flag2 then
			serverTimeNow = workspace:GetServerTimeNow()
			flag2 = false
			skipCutscene = true
		end

		local session = state.live and state.session

		if session then
			if not v or v.Id ~= session.id then
				stop()
				local folder = Instance.new("Folder")
				local workspace = workspace
				folder.Name = "LocalLiveAdminEffects"
				folder.Parent = workspace
				v = {
					Id = session.id,
					Folder = folder,
					State = state,
					Session = session,
					SkipCutscene = skipCutscene
				}
				Music.start()
				task.spawn(build, v, session)
			end
		else
			stop()
		end

		if v then
			local v6 = v
			v.State = state
			v6.Session = session
			applyEvent(v)
		end

		local v6 = visibleState(state)
		Events.setState(v2, v6)
	else
		flag2 = true
		stop(true)
		Events.setState(v2, nil)
	end
end

function LiveAdmin.start()
	if flag then
		return
	end

	flag = true
	v2 = Events.create()

	for _, v6 in { "TutorialStage", "DataResetting" } do
		LocalPlayer:GetAttributeChangedSignal(v6):Connect(function()
			if v4 then
				apply(v4, true)
			end
		end)
	end

	local child = ReplicatedStorage:WaitForChild(LiveAdminConfig.RemotesName)
	v3 = {
		GetEggPlan = child:WaitForChild("GetEggPlan"),
		ClaimEgg = child:WaitForChild("ClaimEgg"),
		ClaimWave = child:WaitForChild("ClaimWave")
	}
	child:WaitForChild("StateChanged").OnClientEvent:Connect(apply)
	local getState = child:WaitForChild("GetState")
	task.spawn(function()
		local result

		while true do
			local success
			success, result = pcall(function()
				return getState:InvokeServer()
			end)

			if success then
				break
			end

			task.wait(3)
		end

		apply(result)
	end)
end

return LiveAdmin