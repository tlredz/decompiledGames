local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local AnalyticsService = game:GetService("AnalyticsService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local VRService = game:GetService("VRService")
local v = {}
local v2 = { Enum.AnalyticsCustomFieldKeys.CustomField01.Name, Enum.AnalyticsCustomFieldKeys.CustomField02.Name }
local name = Enum.AnalyticsCustomFieldKeys.CustomField03.Name
v.Events = {
	ClickButton = {
		Fields = { "Name", "Location" }
	},
	Search = {
		Fields = { "Location" }
	},
	PanelOpened = {
		Fields = { "Panel", "EntryPoint" }
	},
	CatalogCategorySelected = {
		Fields = { "Category", "Subcategory" }
	},
	CatalogSearchOptions = {
		Fields = { "SortType", "Filters" }
	},
	CommunityOutfitSearchOptions = {
		Fields = { "SortType", "Filters" }
	},
	SettingChanged = {
		Fields = { "Setting", "Value" }
	},
	ChatCommandUsed = {
		Fields = { "Command" }
	},
	OutfitSaved = {
		Fields = { "Destination", "Items" },
		Values = {
			Destination = { "SavedOutfits", "RobloxOutfit", "RobloxOutfitUpdate", "RobloxAvatar" }
		}
	},
	OutfitLoaded = {
		Fields = { "Source", "Items" },
		Values = {
			Source = {
				"SavedOutfit",
				"RobloxOutfit",
				"RobloxAvatar",
				"LastOutfitPrompt",
				"AutoEquipOnRejoin",
				"CommunityOutfit",
				"CommunityStore"
			}
		}
	},
	OutfitExported = {
		Fields = { "Result" }
	},
	AvatarReset = {
		Fields = { "Type", "Items" },
		Values = {
			Type = { "ResetAvatar", "CreateNewAvatar" }
		}
	},
	UndoRedo = {
		Fields = { "Direction", "HistoryDepth" },
		Values = {
			Direction = { "Undo", "Redo" }
		}
	},
	ItemsReordered = {
		Fields = { "Type", "Items" },
		Values = {
			Type = { "LayeredClothing", "Makeup" }
		}
	},
	BuggedAssetDetected = {
		Fields = { "Action", "Count" },
		Values = {
			Action = { "Detected", "Dismissed", "Unequipped" }
		}
	},
	CommunityOutfit = {
		Fields = { "Action", "Source" },
		Values = {
			Action = {
				"FeedSelected",
				"Viewed",
				"TriedOn",
				"Favorited",
				"Unfavorited",
				"Reported",
				"Published"
			}
		}
	},
	CommunityStore = {
		Fields = { "Action", "Source" },
		Values = {
			Action = { "Visited", "SortSelected", "ItemTriedOn", "Created", "Sponsored" }
		}
	}
}
local v3 = { "PC", "Mobile", "Tablet", "Console", "VR" }

for k, event in pairs(v.Events) do
	assert(#event.Fields <= #v2, `Analytics event {k} declares more than {#v2} fields`)
end

v.OnboardingSteps = { "Joined", "OpenedCatalog", "TriedOnItem", "SavedOutfit", "PurchasedItem" }
v.Funnels = {
	ItemPurchase = { "TriedOn", "DetailsViewed", "PurchasePrompted", "PurchaseCompleted" },
	SaveToRoblox = { "OpenedMenu", "PromptAnswered", "Saved" },
	CommunityOutfitPublish = { "OpenedMenu", "OpenedPublishDialog", "Confirmed", "Published" },
	StoreCreation = {
		"OpenedStores",
		"ReachedCreateSplash",
		"CreatedStore",
		"ListedItems",
		"FirstSale"
	}
}
local v4 = {
	{ 0, "0" },
	{ 1, "1" },
	{ 3, "2-3" },
	{ 5, "4-5" },
	{ 10, "6-10" },
	{ 15, "11-15" },
	{ 20, "16-20" },
	{ 30, "21-30" },
	{ 50, "31-50" }
}

function v.Bucket(value: number?)
	if typeof(value) ~= "number" then
		return "Unknown"
	end

	for _, v5 in ipairs(v4) do
		if value <= v5[1] then
			return v5[2]
		end
	end

	return "51+"
end

function v.ItemCount(p)
	local success, result = pcall(function()
		local v5 = p or Players.LocalPlayer.Character.Humanoid:GetAppliedDescription()
		local CatalogModule = require(ReplicatedStorage:WaitForChild("CatalogModule"))
		return #CatalogModule:GetEquippedAssetIds(v5)
	end)
	return success and result or nil
end

function v.ItemsBucket(p)
	return v.Bucket(v.ItemCount(p))
end

function v.UserSession(p)
	local v5 = p or Players.LocalPlayer
	return `User:{v5 and v5.UserId or 0}`
end

local function IsValidSessionId(value) -- 2 equivalent calls inferred from this helper
	return typeof(value) == "string" and #value > 0 and #value <= 64 and string.match(value, "^[%w%-_:.]+$") ~= nil
end

local function GetStepIndex(list, value)
	return typeof(value) == "string" and table.find(list, value) or nil
end

local function SanitizeValue(p)
	local typeName = typeof(p)

	if p == nil then
		return "Unknown"
	end

	if typeName ~= "string" and typeName ~= "number" and typeName ~= "boolean" then
		return "Invalid"
	end

	local v5 = tostring(p)
	local v6 = string.gsub(v5, "[^%w%s%-_%./:+()&,']", "")
	local v7 = string.gsub(v6, "%s+", " ")
	local v8 = string.gsub(v7, "^ ", "")
	local v9 = string.sub(string.gsub(v8, " $", ""), 1, 40)
	return (v9 == "" or not v9) and "Unknown" or v9
end

if RunService:IsServer() then
	local v5 = {}
	local v6 = {}
	local v7 = {}
	local v8 = {}

	local function TakeToken(player)
		local now = os.clock()
		local v9 = v7[player]

		if not v9 then
			v9 = { Tokens = 20, Last = now }
			v7[player] = v9
		end

		v9.Tokens = math.min(20, v9.Tokens + (now - v9.Last) * 0.5)
		v9.Last = now

		if v9.Tokens >= 1 then
			v9.Tokens -= 1
			return true
		else
			return false
		end
	end

	local function IsNewStep(player, p: string)
		local v9 = v8[player]

		if not v9 or v9.Count >= 400 then
			v9 = { Set = {}, Count = 0 }
			v8[player] = v9
		end

		if v9.Set[p] then
			return false
		end

		v9.Set[p] = true
		v9.Count += 1
		return true
	end

	local function IsPlayer(player) -- 4 equivalent calls inferred from this helper
		return typeof(player) == "Instance" and player:IsA("Player") and player:IsDescendantOf(Players)
	end

	local function PlatformFields(p) -- 2 equivalent calls inferred from this helper
		return {
			[v2[1]] = `Platform - {v5[p] or "Unknown"}`
		}
	end

	Players.PlayerRemoving:Connect(function(player)
		v5[player] = nil
		v6[player] = nil
		v7[player] = nil
		v8[player] = nil
	end)

	function v.SetClientInfo(player, p, value)
		if IsPlayer(player) then -- inferred equivalent call
			v5[player] = table.find(v3, p) and p or "Unknown"

			if IsValidSessionId(value) then -- inferred equivalent call
				v6[player] = value
			end
		end
	end

	function v.ItemSessionFor(p, p2)
		return `{v6[p] or "Unknown"}:{tostring(p2)}`
	end

	function v.LogFor(player, p: string, p2, value: number?)
		local event = v.Events[p]

		if not event then
			warn(`[Analytics] Unknown event '{tostring(p)}' (declare it in Analytics.Events)`)
			return false
		end

		if not (IsPlayer(player) and TakeToken(player)) then -- inferred equivalent call
			return false
		end

		local v9 = {}

		for i, field in ipairs(event.Fields) do
			local v10

			if typeof(p2) == "table" then
				v10 = p2[field] or nil
			end

			local sanitizeValue = SanitizeValue(v10)
			local v11 = event.Values and event.Values[field]
			local v12 = v11 and not table.find(v11, sanitizeValue) and "Invalid" or sanitizeValue
			v9[v2[i]] = `{field} - {v12}`
		end

		v9[name] = `Platform - {v5[player] or "Unknown"}`
		local v10 = typeof(value) ~= "number" and 1 or math.clamp(value, 0, 1000) or 1
		local success, result = pcall(function()
			AnalyticsService:LogCustomEvent(player, p, v10, v9)
		end)

		if not success then
			warn(`[Analytics] LogCustomEvent {p} failed: {result}`)
		end

		return success
	end

	function v.OnboardingStepFor(player, value: string)
		local onboardingSteps = v.OnboardingSteps
		local index

		if typeof(value) == "string" then
			index = table.find(onboardingSteps, value) or nil
		else
			index = nil
		end

		if not index then
			warn(`[Analytics] Unknown onboarding step '{tostring(value)}'`)
			return false
		end

		if not (IsPlayer(player) and IsNewStep(player, `Onboarding|{value}`) and TakeToken(player)) then -- inferred equivalent call
			return false
		end

		local success, result = pcall(function()
			AnalyticsService:LogOnboardingFunnelStepEvent(player, index, value, PlatformFields(player)) -- inferred equivalent call
		end)

		if not success then
			warn(`[Analytics] LogOnboardingFunnelStepEvent {value} failed: {result}`)
		end

		return success
	end

	function v.FunnelStepFor(player, p: string, value: string, value2: string)
		local index = v.Funnels[p]

		if index then
			if typeof(value) == "string" then
				index = table.find(index, value) or nil
			else
				index = nil
			end
		end

		if not index then
			warn(`[Analytics] Unknown funnel step '{tostring(p)}' / '{tostring(value)}' (declare it in Analytics.Funnels)`)
			return false
		end

		if not IsPlayer(player) then -- inferred equivalent call
			return false
		end

		if not IsValidSessionId(value2) then -- inferred equivalent call
			return false
		end

		if not (IsNewStep(player, `{p}|{value2}|{value}`) and TakeToken(player)) then
			return false
		end

		local success, result = pcall(function()
			AnalyticsService:LogFunnelStepEvent(player, p, value2, index, value, PlatformFields(player)) -- inferred equivalent call
		end)

		if not success then
			warn(`[Analytics] LogFunnelStepEvent {p}/{value} failed: {result}`)
		end

		return success
	end

	function v.Log()
		error("Analytics.Log is client-only; on the server use Analytics.LogFor(Player, EventName, Fields)")
	end

	function v.OnboardingStep()
		error("Analytics.OnboardingStep is client-only; on the server use Analytics.OnboardingStepFor(Player, StepName)")
	end

	function v.FunnelStep()
		error("Analytics.FunnelStep is client-only; on the server use Analytics.FunnelStepFor(Player, FunnelName, StepName, SessionId)")
	end

	return v
else
	local analyticsRemoteEvent = ReplicatedStorage:WaitForChild("Events"):WaitForChild("AnalyticsRemoteEvent")
	local nows = {}
	local v5 = {}
	local v6 = {}
	local v7 = nil
	v.PlaySessionId = HttpService:GenerateGUID(false)

	local function DetectPlatform()
		if GuiService:IsTenFootInterface() then
			return "Console"
		end

		if VRService.VREnabled then
			return "VR"
		end

		if not UserInputService.TouchEnabled or UserInputService.KeyboardEnabled or UserInputService.MouseEnabled then
			return "PC"
		end

		local viewportSize = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.zero

		if math.min(viewportSize.X, viewportSize.Y) >= 600 then
			return "Tablet"
		end

		return "Mobile"
	end

	task.spawn(function()
		while not workspace.CurrentCamera or workspace.CurrentCamera.ViewportSize.X <= 1 do
			task.wait(0.1)
		end

		v.Platform = DetectPlatform()
		analyticsRemoteEvent:FireServer({
			Event = "ClientInfo",
			Platform = v.Platform,
			PlaySessionId = v.PlaySessionId
		})
	end)

	function v.Log(event2: string, fields, p: number?)
		local event = v.Events[event2]

		if not event then
			warn(`[Analytics] Unknown event '{tostring(event2)}' (declare it in Analytics.Events)`)
			return
		end

		local v8 = event2

		for _, field in ipairs(event.Fields) do
			local v9

			if typeof(fields) == "table" then
				v9 = fields[field] or nil
			end

			v8 ..= "|" .. tostring(v9)
		end

		local now = os.clock()

		if nows[v8] and now - nows[v8] < 1.5 then
			return
		end

		nows[v8] = now
		analyticsRemoteEvent:FireServer({ Event = event2, Fields = fields, Value = p })
	end

	function v.OnboardingStep(step: string)
		local onboardingSteps = v.OnboardingSteps
		local v8

		if typeof(step) == "string" then
			v8 = table.find(onboardingSteps, step) or nil
		end

		if not v8 then
			warn(`[Analytics] Unknown onboarding step '{tostring(step)}'`)
			return
		end

		local formatted = `Onboarding|{step}`

		if v5[formatted] then
			return
		end

		v5[formatted] = true
		analyticsRemoteEvent:FireServer({ Event = "OnboardingStep", Step = step })
	end

	function v.StartFunnel(p: string)
		local guid = HttpService:GenerateGUID(false)
		v6[p] = { Id = guid, Time = os.clock() }
		return guid
	end

	function v.CurrentFunnelSession(p: string, p2: number?)
		local v8 = v6[p]

		if v8 and (not p2 or os.clock() - v8.Time <= p2) then
			return v8.Id
		end

		return nil
	end

	function v.ItemSession(p)
		return `{v.PlaySessionId}:{tostring(p)}`
	end

	function v.FunnelStep(funnel2: string, step: string, p: string?)
		local funnel = v.Funnels[funnel2]

		if funnel then
			local v8

			if typeof(step) == "string" then
				v8 = table.find(funnel, step) or nil
			end

			if v8 then
				local sessionId = p or v.CurrentFunnelSession(funnel2) or v.StartFunnel(funnel2)
				local formatted = `{funnel2}|{sessionId}|{step}`

				if v5[formatted] then
					return
				end

				v5[formatted] = true
				analyticsRemoteEvent:FireServer({
					Event = "FunnelStep",
					Funnel = funnel2,
					Step = step,
					SessionId = sessionId
				})
				return
			end
		end

		warn(`[Analytics] Unknown funnel step '{tostring(funnel2)}' / '{tostring(step)}' (declare it in Analytics.Funnels)`)
	end

	function v.NoteInteraction(kind: string, name2: string)
		v7 = { Kind = kind, Name = name2, Time = os.clock() }
	end

	function v.RecentInteraction(p: number)
		if v7 and os.clock() - v7.Time <= p then
			return `{v7.Kind}:{v7.Name}`
		end

		return nil
	end

	function v.LogFor()
		error("Analytics.LogFor is server-only; on the client use Analytics.Log(EventName, Fields)")
	end

	function v.OnboardingStepFor()
		error("Analytics.OnboardingStepFor is server-only; on the client use Analytics.OnboardingStep(StepName)")
	end

	function v.FunnelStepFor()
		error("Analytics.FunnelStepFor is server-only; on the client use Analytics.FunnelStep(FunnelName, StepName, SessionId)")
	end

	return v
end