local function index(value: string) -- 3 equivalent calls inferred from this helper
	return `|{value:gsub("|", "\\|")}`
end

local function addLock(instance, attributeName: string, value: string?)
	local attribute = tostring(instance:GetAttribute(attributeName) or "")
	local v = index(value or "Default") -- inferred equivalent call

	if not attribute:find(v) then
		instance:SetAttribute(attributeName, attribute .. v)
	end
end

local function removeLock(instance, attributeName: string, value: string?)
	local attribute = tostring(instance:GetAttribute(attributeName) or "")
	local v = index(value or "Default") -- inferred equivalent call

	if attribute:find(v) then
		instance:SetAttribute(attributeName, (attribute:gsub(v, "")))
	end
end

local function hasLock(instance, attributeName: string, value: string?)
	local attribute = tostring(instance:GetAttribute(attributeName) or "")

	if value then
		return attribute:find(index(value)) ~= nil -- inferred equivalent call
	end

	return attribute ~= ""
end

local function getLockChangedSignal(object, p: string)
	return object:GetAttributeChangedSignal(p)
end

return table.freeze({
	AddLock = addLock,
	HasLock = hasLock,
	RemoveLock = removeLock,
	GetLockChangedSignal = getLockChangedSignal,
	DefaultKey = "Default"
})