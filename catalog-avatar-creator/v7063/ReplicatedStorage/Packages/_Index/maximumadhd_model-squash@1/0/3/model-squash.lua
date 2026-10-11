local parent = script.Parent
local Squash = require(parent.Squash)
local ApiDump = require(parent.ApiDump)
local PropSquash = require(script.PropSquash)
local ArraySquash = require(parent.ArraySquash)
local i32 = ArraySquash.Accumulated.I32
local str = Squash.string()
local vlq = Squash.vlq()
local v = {
	Tags = function(instance, items)
		for _, tag in items do
			instance:AddTag(tag)
		end
	end,
	Attributes = function(instance, items)
		for k, item in items do
			instance:SetAttribute(k, item)
		end
	end
}

local function serialize(folder)
	local cursor = Squash.cursor()
	local v2 = ApiDump.Get()

	if not v2.Success then
		error("ModelSquash - API Dump source not set or failed to load!")
	end

	local descendants = folder:GetDescendants()
	table.insert(descendants, 1, folder)
	local v3 = {}
	local v4 = {}
	local classNames = {}

	for k, descendant in descendants do
		local className = descendant.ClassName
		local v5 = v3[className]

		if not v5 then
			local v6 = #classNames + 1
			classNames[v6] = className
			v3[className] = { Index = v6, ObjectIds = {} }
			v5 = v3[className]
		end

		v4[descendant] = k
		descendant:SetAttribute("__msref", k)
		table.insert(v5.ObjectIds, k)
	end

	local apiDump = v2.ApiDump
	local v5 = {}

	for i, v6 in ipairs(classNames) do
		local membersOfClass = ApiDump.GetMembersOfClass(apiDump, v6)
		local defaultValues = ApiDump.GetDefaultValues(apiDump, v6)

		if not defaultValues then
			continue
		end

		local v7 = v3[v6]
		local objectIds = v7.ObjectIds

		for k, defaultValue in defaultValues do
			local v8 = membersOfClass[k]

			if v8.MemberType ~= "Property" then
				continue
			end

			local tags = ApiDump.GetTags(v8)

			if tags.ReadOnly or tags.Deprecated or tags.NotReplicated then
				continue
			end

			local name = k:sub(1, 1):upper() .. k:sub(2)

			if v8.Security.Write ~= "None" then
				continue
			end

			local valueType = v8.ValueType
			local category = valueType.Category
			local v9 = category == "Class" and "Ref" or category == "Enum" and "EnumItem" or valueType.Name
			local typeIndex = PropSquash.TypeEnum[v9]

			if typeIndex == nil then
				local systemType = PropSquash.SystemTypes[v9]

				if not systemType then
					continue
				end

				typeIndex = PropSquash.TypeEnum[systemType]
			end

			local v10 = { Name = name, ClassIndex = i, TypeIndex = typeIndex, Values = {} }

			for _, objectId in ipairs(objectIds) do
				local descendant = descendants[objectId]
				local success, result = pcall(function()
					return descendant[name]
				end)

				if not success then
					warn("ModelSquash - Could not get property value:", v6, name, result)
					result = defaultValue
				end

				table.insert(v10.Values, result)
			end

			table.insert(v5, v10)
		end

		local tagsByObjectId = {}
		local attributesByObjectId = {}

		for _, objectId in objectIds do
			local descendant = descendants[objectId]
			local attributes = descendant:GetAttributes()
			local tags = descendant:GetTags()

			if #tags > 0 then
				tagsByObjectId[objectId] = tags
			end

			if next(attributes) then
				attributesByObjectId[objectId] = attributes
			end
		end

		for k, v8 in pairs({ Tags = tagsByObjectId, Attributes = attributesByObjectId }) do
			if not next(v8) then
				continue
			end

			local v9 = { Name = k, ClassIndex = i, TypeIndex = PropSquash.TypeEnum[k], Values = {} }

			for j, objectId in ipairs(v7.ObjectIds) do
				v9.Values[j] = v8[objectId] or {}
			end

			table.insert(v5, v9)
		end
	end

	local v6 = {}

	for k, _ in descendants do
		local parent2 = descendants[k].Parent
		v6[k] = not parent2 and 0 or v4[parent2] or 0
	end

	i32.ser(cursor, v6)

	for i = #v5, 1, -1 do
		local v7 = v5[i]
		local values = v7.Values
		local typeId = PropSquash.TypeIds[v7.TypeIndex]
		PropSquash.CompressArray(cursor, typeId, values)
		vlq.ser(cursor, v7.TypeIndex)
		vlq.ser(cursor, v7.ClassIndex)
		str.ser(cursor, v7.Name)
	end

	vlq.ser(cursor, #v5)

	for i = #classNames, 1, -1 do
		local v7 = classNames[i]
		local v8 = v3[v7]
		i32.ser(cursor, v8.ObjectIds)
		vlq.ser(cursor, v8.Index)
		str.ser(cursor, v7)
	end

	vlq.ser(cursor, #classNames)
	vlq.ser(cursor, 1)
	str.ser(cursor, "RBXMSQSH")

	for _, descendant in descendants do
		descendant:SetAttribute("__msref", nil)
	end

	return Squash.tobuffer(cursor)
end

local function deserialize(buf: buffer)
	local frombuffer = Squash.frombuffer(buf)
	assert(str.des(frombuffer) == "RBXMSQSH", "ModelSquash - Provided buffer is not a valid ModelSquash buffer!")

	if vlq.des(frombuffer) ~= 1 then
		error("ModelSquash - Unsupported format version! (Expected 1)")
	end

	local instancesByDe = {}
	local v2 = {}

	for _ = 1, vlq.des(frombuffer) do
		local des = str.des(frombuffer)
		local des2 = vlq.des(frombuffer)
		local des3 = i32.des(frombuffer)

		for _, de in des3 do
			instancesByDe[de] = Instance.new(des)
		end

		v2[des2] = { Name = des, ObjectIds = des3 }
	end

	for _ = 1, vlq.des(frombuffer) do
		local des = str.des(frombuffer)
		local des2 = vlq.des(frombuffer)
		local des3 = vlq.des(frombuffer)
		local typeId = PropSquash.TypeIds[des3]
		local v3 = v2[des2]
		local objectIds = v3.ObjectIds
		local v4 = v[des]
		local decompressArray, v5 = PropSquash.DecompressArray(frombuffer, typeId)
		local v6 = decompressArray and v5 or {}

		for i, objectId in ipairs(objectIds) do
			local v7 = instancesByDe[objectId]
			local v8 = v6[i]

			if typeId == "Ref" then
				v8 = instancesByDe[v8]
			end

			if v4 then
				v4(v7, v8)
			elseif not pcall(function()
				v7[des] = v8
			end) then
				warn("ModelSquash - Could not set property value:", v3.Name, des, v8)
			end
		end
	end

	local des = i32.des(frombuffer)

	for i, v3 in ipairs(instancesByDe) do
		local de = des[i]

		if de > 0 then
			v3.Parent = instancesByDe[de]
		end
	end

	return instancesByDe[1]
end

return table.freeze({
	ser = serialize,
	des = deserialize,
	Serialize = serialize,
	Deserialize = deserialize,
	SetApiDumpCacheSource = ApiDump.SetCacheSource
})