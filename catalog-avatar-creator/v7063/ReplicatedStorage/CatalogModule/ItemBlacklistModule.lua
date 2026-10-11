local ItemBlacklistModule = {}
local RunService = game:GetService("RunService")
local BlacklistedTerms = require(game.ReplicatedStorage.Data.BlacklistedTerms)
local Hidden = BlacklistedTerms.Hidden
local Banned = BlacklistedTerms.Banned
local Caution = BlacklistedTerms.Caution
local ExactMatches = BlacklistedTerms.ExactMatches
local v = {
	["%$"] = "s",
	["@"] = "a",
	["0"] = "o",
	["1"] = "i",
	["2"] = "z",
	["3"] = "e",
	["4"] = "a",
	["5"] = "s",
	["8"] = "b",
	["9"] = "g"
}
local v2 = {}

function ItemBlacklistModule:SetDynamicBlacklistedTerms(options)
	v2 = options or {}
end

function ItemBlacklistModule.GetDynamicBlacklistedTerms(_)
	return v2
end

function ItemBlacklistModule.GetHardcodedBlacklistedTerms(_)
	return { Hidden = Hidden, Banned = Banned, Caution = Caution }
end

local v3 = false

if RunService:IsClient() then
	game.TextChatService.ChatCommands.BypassBlacklist.Triggered:Connect(function()
		if game.Players.LocalPlayer:GetAttribute("Supervisor") then
			v3 = not v3
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v3 and "You are now bypassing the outfits blacklist." or "Blacklist has been re-enabled.")
		end
	end)
	game.TextChatService.ChatCommands.BypassBlacklist.AutocompleteVisible = game.Players.LocalPlayer:GetAttribute("Supervisor")
		and true
	game.Players.LocalPlayer:GetAttributeChangedSignal("Supervisor"):Connect(function()
		game.TextChatService.ChatCommands.BypassBlacklist.AutocompleteVisible = game.Players.LocalPlayer:GetAttribute("Supervisor")
			and true
	end)
end

function ItemBlacklistModule.CanItemBeShown(_, value: string)
	if v3 then
		return true, nil
	end

	local name = value or ""

	if typeof(name) == "table" then
		name = name.Name or ""
	end

	local names = { name }

	for k, v4 in pairs(v) do
		name = string.gsub(name, k, v4)
	end

	table.insert(names, name)

	for _, v4 in pairs(names) do
		if ExactMatches[v4:lower()] then
			return false, "Banned"
		end

		for _, v5 in pairs(Hidden) do
			if string.find(string.gsub(v4:lower(), "%s", ""), string.gsub(v5:lower(), "%s", "")) then
				return false, "Hidden"
			end
		end

		for _, v5 in pairs(Banned) do
			if string.find(string.gsub(v4:lower(), "%s", ""), string.gsub(v5:lower(), "%s", "")) then
				return false, "Banned"
			end
		end

		for _, v5 in ipairs(v2) do
			if not (typeof(v5) == "table" and typeof(v5.Term) == "string") then
				continue
			end

			if v5.W == true then
				local lower = v4:lower()
				local term = v5.Term:lower()
				local success, result = pcall(function()
					return string.match(lower, "^" .. term .. "$")
						or string.match(lower, "%A" .. term .. "%A")
						or string.match(lower, "^" .. term .. "%A")
						or string.match(lower, "%A" .. term .. "$")
				end)

				if success and result then
					return false, "Banned"
				end
			else
				local success, result = pcall(
					string.find,
					string.gsub(v4:lower(), "%s", ""),
					string.gsub(v5.Term:lower(), "%s", "")
				)

				if success and result then
					return false, "Banned"
				end
			end
		end

		for _, v5 in pairs(Caution) do
			if not string.find(string.gsub(v4, "%s", ""):lower(), string.gsub(v5:lower(), "%s", "")) then
				continue
			end

			if string.match(v4:lower(), "^" .. v5:lower() .. "$") then
				return false, "Banned"
			end

			if string.match(v4:lower(), "%A" .. v5:lower() .. "%A") then
				return false, "Banned"
			end

			if string.match(v4:lower(), "^" .. v5:lower() .. "%A") then
				return false, "Banned"
			end

			if string.match(v4:lower(), "%A" .. v5:lower() .. "$") then
				return false, "Banned"
			end
		end
	end

	return true, nil
end

if RunService:IsClient() then
	task.spawn(function()
		local getBlacklistedTerms = game.ReplicatedStorage:WaitForChild("GetBlacklistedTerms", 30)

		if not getBlacklistedTerms then
			warn("[ItemBlacklistModule]: GetBlacklistedTerms RemoteFunction not found - dynamic blacklisted terms unavailable.")
			return
		end

		local success, result = pcall(function()
			return getBlacklistedTerms:InvokeServer()
		end)

		if success and typeof(result) == "table" then
			ItemBlacklistModule:SetDynamicBlacklistedTerms(result)
		else
			warn("[ItemBlacklistModule]: Failed to fetch dynamic blacklisted terms:", result)
		end

		local blacklistedTermsUpdated = game.ReplicatedStorage:WaitForChild("BlacklistedTermsUpdated", 30)

		if blacklistedTermsUpdated then
			blacklistedTermsUpdated.OnClientEvent:Connect(function(p)
				if typeof(p) == "table" then
					ItemBlacklistModule:SetDynamicBlacklistedTerms(p)
				end
			end)
		end
	end)
end

return ItemBlacklistModule