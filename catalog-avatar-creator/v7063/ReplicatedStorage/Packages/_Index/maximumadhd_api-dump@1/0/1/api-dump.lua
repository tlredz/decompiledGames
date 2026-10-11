local HttpService = game:GetService("HttpService")
local v = nil

if not shared.ApiDumpCache then
	shared.ApiDumpCache = {}
end

local ApiDumpCache = shared.ApiDumpCache
local v2 = {}

for _, v3 in Enum.SecurityCapability:GetEnumItems() do
	v2[v3.Name] = SecurityCapabilities.new(v3)
end

local function getAsync(p: string)
	local success, result = pcall(function()
		return HttpService:GetAsync(p, true)
	end)

	if success then
		return true, result
	end

	warn("Failed to call HttpService:GetAsync", p, "Error:", result)
	return false, "{}"
end

local function getTags(p)
	local result = {}

	if p.Tags ~= nil then
		for _, tag in pairs(p.Tags) do
			result[tag] = true
		end
	end

	if p.Name == "Terrain" then
		result.NotCreatable = nil
	end

	return result
end

local function getApiDump()
	if v and v.Success then
		return v
	end

	local v3 = nil
	local v4 = version()

	if ApiDumpCache then
		local Rawget

		if type(ApiDumpCache) == "table" then
			Rawget = rawget
		elseif ApiDumpCache:IsA("Plugin") then
			Rawget = ApiDumpCache.GetSetting
		else
			Rawget = ApiDumpCache.GetAsync
		end

		local Rawget2 = Rawget(ApiDumpCache, "ApiDumpVersion")

		if Rawget2 and v4 == Rawget2 then
			local apiDump = Rawget(ApiDumpCache, "ApiDump")
			v3 = apiDump and { Success = true, ApiDump = apiDump } or v3
		end
	end

	if v3 then
		v = v3
		return v3
	end

	local v5
	v5 = "https://raw.githubusercontent.com/MaximumADHD/Roblox-Client-Tracker/roblox/Mini-API-Dump.json"
	local success, result = pcall(function()
		return HttpService:GetAsync(v5, true)
	end)
	local flag

	if success then
		flag = true
	else
		warn(
			"Failed to call HttpService:GetAsync",
			"https://raw.githubusercontent.com/MaximumADHD/Roblox-Client-Tracker/roblox/Mini-API-Dump.json",
			"Error:",
			result
		)
		flag = false
		result = "{}"
	end

	local apiDump = flag and HttpService:JSONDecode(result)

	if flag then
		if ApiDumpCache then
			local Rawset

			if type(ApiDumpCache) == "table" then
				Rawset = rawset
			elseif ApiDumpCache:IsA("Plugin") then
				Rawset = ApiDumpCache.SetSetting
			else
				Rawset = ApiDumpCache.SetAsync
			end

			Rawset(ApiDumpCache, "ApiDumpVersion", v4)
			Rawset(ApiDumpCache, "ApiDump", apiDump)
		end

		v3 = { Success = true, ApiDump = apiDump }
	end

	if not v3 then
		return { Success = false }
	end

	v = v3
	return v3
end

local function getClassMap(state)
	if state.__classMap then
		return state.__classMap
	end

	local classesByName = {}
	state.__classMap = classesByName

	for _, class in ipairs(state.Classes) do
		classesByName[class.Name] = class
	end

	return classesByName
end

local function getMembersOfClass(p, className: string)
	local membersByName = {}
	local classMap = getClassMap(p)
	local v3 = classMap[className]

	if not v3 then
		return membersByName
	end

	if v3.__memberCache then
		return v3.__memberCache
	end

	v3.__memberCache = membersByName

	while v3 do
		for _, member in ipairs(v3.Members) do
			membersByName[member.Name] = member
		end

		v3 = classMap[v3.Superclass]
	end

	return membersByName
end

local function getDefaultValues(p, className: string)
	local v3 = getClassMap(p)[className]
	local __defaultValues = v3 and v3.__defaultValues

	if __defaultValues then
		return __defaultValues
	end

	local membersOfClass = getMembersOfClass(p, className)
	local success, result = pcall(function()
		return Instance.new(className)
	end)

	if not success then
		return nil
	end

	local result2 = {}
	v3.__defaultValues = result2

	for k, v4 in pairs(membersOfClass) do
		if v4.MemberType ~= "Property" then
			continue
		end

		local v5 = k
		local success2, result3 = pcall(function()
			return result[v5]
		end)

		if success2 then
			result2[k] = result3 == nil and "NULL" or result3
		end
	end

	return result2
end

local function setCacheSource(p)
	ApiDumpCache = p
end

return table.freeze({
	Get = getApiDump,
	GetTags = getTags,
	GetClassMap = getClassMap,
	GetMembersOfClass = getMembersOfClass,
	GetDefaultValues = getDefaultValues,
	SetCacheSource = setCacheSource
})