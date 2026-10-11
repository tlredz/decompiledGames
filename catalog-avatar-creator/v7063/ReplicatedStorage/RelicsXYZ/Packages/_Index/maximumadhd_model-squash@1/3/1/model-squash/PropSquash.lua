local parent = script.Parent.Parent
local Squash = require(parent.Squash)
local ArraySquash = require(parent.ArraySquash)
local Accumulated = ArraySquash.Accumulated
local Interleaved = ArraySquash.Interleaved
local i32 = Accumulated.I32
local v = Squash.u8()
local u16 = Squash.u16()
local u32 = Squash.u32()
local f32 = Squash.f32()
local vlq = Squash.vlq()
local str = Squash.string()
local cframe = Squash.CFrame(f32)
local boolean = Squash.boolean()
local frozen = table.freeze({
	Attributes = 1,
	Axes = 2,
	Bool = 3,
	BrickColor = 4,
	CFrame = 5,
	Color3 = 6,
	Color3uint8 = 7,
	ColorSequence = 8,
	Content = 9,
	ContentId = 10,
	EnumItem = 11,
	Faces = 12,
	Float32 = 13,
	Float64 = 14,
	Font = 15,
	Int32 = 16,
	Int64 = 17,
	NumberSequence = 18,
	PhysicalProperties = 19,
	Ray = 20,
	Rect = 21,
	Region3int16 = 22,
	String = 23,
	UDim = 24,
	UDim2 = 25,
	Tags = 26,
	Vector2 = 27,
	NumberRange = 28,
	Vector3 = 29,
	Vector3int16 = 30,
	OptionalCFrame = 31,
	Ref = 32
})
local typeIds = {}
local fn
local fn2

for k, v2 in pairs(frozen) do
	typeIds[v2] = k
end

local frozen2 = table.freeze({
	boolean = "Bool",
	number = "Float64",
	string = "String",
	bool = "Bool",
	int = "Int32",
	int64 = "Int64",
	float = "Float32",
	double = "Float64",
	OptionalCoordinateFrame = "OptionalCFrame",
	CoordinateFrame = "CFrame",
	RefType = "Ref",
	Rect2D = "Rect",
	Enum = "EnumItem"
})
local v2 = {
	Attributes = {
		des = function(p)
			local result = {}

			for _ = 1, vlq.des(p) do
				local des = str.des(p)
				local v2 = typeIds[u16.des(p)]
				local v3, v4 = fn(p, v2)

				if v3 then
					result[des] = v4
				else
					local formatted = ("ModelSquash - Could not decode attribute value of type %q: %s"):format(
						typeof(v4),
						(tostring(v4))
					)
					warn(formatted)
				end
			end

			return result
		end,
		ser = function(p, items)
			local count = 0

			for k in items do
				if k ~= "__msref" then
					count += 1
				end
			end

			for k, item in items do
				if k == "__msref" then
					continue
				end

				local typeName = typeof(item)
				local v2 = frozen2[typeName] or typeName

				if not frozen[v2] then
					continue
				end

				fn2(p, v2, item)
				u16.ser(p, frozen[v2])
				str.ser(p, k)
			end

			vlq.ser(p, count)
		end
	},
	Axes = Squash.Axes(),
	BrickColor = Squash.BrickColor(),
	Bool = boolean,
	CFrame = cframe,
	Color3 = Squash.Color3(),
	Color3uint8 = {
		des = function(p)
			local des = v.des(p)
			local des2 = v.des(p)
			local des3 = v.des(p)
			return Color3.fromRGB(des, des2, des3)
		end,
		ser = function(p, color: Color3)
			local v2 = math.clamp(math.round(color.R * 255), 0, 255)
			local v3 = math.clamp(math.round(color.G * 255), 0, 255)
			local v4 = math.clamp(math.round(color.B * 255), 0, 255)
			v.ser(p, v4)
			v.ser(p, v3)
			v.ser(p, v2)
		end
	},
	ColorSequence = Squash.ColorSequence(),
	Content = {
		des = function(p)
			local des = Squash.EnumItem(Enum.ContentSourceType).des(p)

			if des == Enum.ContentSourceType.Uri then
				local des2 = str.des(p)
				return Content.fromUri(des2)
			end

			if des ~= Enum.ContentSourceType.None then
				warn("Deserializing Content of SourceType", des.Name, "is not supported!")
			end

			return Content.none
		end,
		ser = function(p, p2)
			local sourceType = p2.SourceType

			if sourceType == Enum.ContentSourceType.Uri then
				str.ser(p, p2.Uri or "")
			elseif sourceType ~= Enum.ContentSourceType.None then
				warn("Serializing Content of SourceType", tostring(sourceType), "is not supported!")
			end

			Squash.EnumItem(Enum.ContentSourceType).ser(p, sourceType)
		end
	},
	ContentId = str,
	EnumItem = {
		des = function(p)
			local des = str.des(p)
			local des2 = u32.des(p)
			return Enum[des]:FromValue(des2)
		end,
		ser = function(p, p2)
			u32.ser(p, p2.Value)
			str.ser(p, (tostring(p2.EnumType)))
		end
	},
	Faces = Squash.Faces(),
	Float32 = f32,
	Float64 = Squash.f64(),
	Font = Squash.Font(),
	Int32 = Squash.i32(),
	Int64 = Squash.i64(),
	NumberSequence = Squash.NumberSequence(f32),
	NumberRange = Squash.NumberRange(f32),
	OptionalCFrame = {
		des = function(p)
			if boolean.des(p) then
				return cframe.des(p)
			end

			return nil
		end,
		ser = function(p, p2)
			if p2 ~= nil then
				cframe.ser(p, p2)
			end

			boolean.ser(p, p2 ~= nil)
		end
	},
	PhysicalProperties = Squash.opt(Squash.PhysicalProperties()),
	Ray = Squash.Ray(f32),
	Rect = Squash.Rect(f32),
	Region3int16 = Squash.Region3int16(),
	String = str,
	UDim = Squash.UDim(f32),
	UDim2 = Squash.UDim2(f32),
	Ref = {
		des = vlq.des,
		ser = function(p, instance)
			if instance then
				local __msref = instance:GetAttribute("__msref")

				if type(__msref) == "number" then
					vlq.ser(p, __msref)
					return
				end
			end

			vlq.ser(p, 0)
		end
	},
	Tags = {
		ser = function(p, list)
			for i = #list, 1, -1 do
				local v2 = list[i]
				str.ser(p, v2)
			end

			vlq.ser(p, #list)
		end,
		des = function(p)
			local des = vlq.des(p)
			local result = table.create(des, "")

			for i = 1, des do
				result[i] = str.des(p)
			end

			return result
		end
	},
	Vector2 = Squash.Vector2(f32),
	Vector3 = Squash.Vector3(f32),
	Vector3int16 = Squash.Vector3int16()
}
local v3 = {
	Bool = Squash.array(boolean),
	BrickColor = Interleaved.BrickColor,
	Color3 = Interleaved.Color3,
	Float32 = Interleaved.F32,
	Int32 = Interleaved.I32,
	EnumItem = {
		ser = function(p, list)
			local v3 = {}

			for i = 1, #list do
				v3[i] = list[i].Value
			end

			local enumType = tostring(list[1].EnumType)
			Interleaved.I32.ser(p, v3)
			str.ser(p, enumType)
		end,
		des = function(p)
			local des = str.des(p)
			local v3 = Enum[des]
			local des2 = Interleaved.I32.des(p)
			local result = {}

			for i = 1, #des2 do
				result[i] = v3:FromValue(des2[i])
			end

			return result
		end
	},
	UDim = Interleaved.UDim,
	UDim2 = Interleaved.UDim2,
	Rect = Interleaved.Rect,
	Ref = {
		des = i32.des,
		ser = function(p, list)
			local v3 = {}

			for i = 1, #list do
				local v4 = list[i]
				local v5 = 0

				if v4 then
					local __msref = v4:GetAttribute("__msref")

					if type(__msref) == "number" then
						v5 = __msref
					end
				end

				v3[i] = v5
			end

			i32.ser(p, v3)
		end
	},
	String = {
		ser = function(p, list)
			local v3 = {}
			local v4 = {}
			local v5 = {}

			for i, v6 in ipairs(list) do
				if v3[v6] == nil then
					local v7 = #v5 + 1
					v5[v7] = v6
					v3[v6] = v7
				end

				v4[i] = v3[v6]
			end

			for i = #v4, 1, -1 do
				local v6 = v4[i]
				vlq.ser(p, v6)
			end

			vlq.ser(p, #v4)

			for i = #v5, 1, -1 do
				local v6 = v5[i]
				str.ser(p, v6)
			end

			vlq.ser(p, #v5)
		end,
		des = function(p)
			local des = vlq.des(p)
			local v3 = table.create(des, "")

			for i = 1, des do
				v3[i] = str.des(p)
			end

			local des2 = vlq.des(p)
			local result = table.create(des2, "")

			for i = 1, des2 do
				result[i] = v3[vlq.des(p)]
			end

			return result
		end
	},
	Vector2 = Interleaved.Vector2,
	Vector3 = Interleaved.Vector3
}

fn = function(p, p2: string)
	local v4 = v2[p2]

	if v4 then
		return true, v4.des(p)
	end

	return false, ("ModelSquash - Missing decoder for property type %q"):format(p2)
end

local function fn3(p, p2)
	local v4 = v3[p2]

	if v4 then
		return true, v4.des(p)
	end

	local v5 = v2[p2]

	if v5 == nil then
		return false, "Couldn't decode values: " .. tostring(p2)
	end

	return true, Squash.array(v5).des(p)
end

fn2 = function(p, p2: string, item)
	local v4 = v2[p2]

	if not v4 then
		return false, ("ModelSquash - Missing encoder for property type %q"):format(p2)
	end

	v4.ser(p, item)
	return true
end

local function fn4(p, p2, p3)
	assert(p2 ~= nil, "ModelSquash - Property type descriptor is required")

	if v2[p2] == nil and v3[p2] == nil then
		p2 = frozen2[p2] or p2
	end

	local v4 = v3[p2]

	if v4 then
		v4.ser(p, p3)
		return true
	end

	local v5 = v2[p2]

	if not v5 then
		return false, ("ModelSquash - Missing encoder for property type %q"):format(p2)
	end

	Squash.array(v5).ser(p, p3)
	return true
end

local function getTypeIndexFromEngineType(p: string)
	local v4 = frozen[p]

	if v4 == nil then
		local v5 = frozen2[p]

		if v5 then
			return frozen[v5]
		end
	end

	return v4
end

return table.freeze({
	GetTypeIndexFromEngineType = getTypeIndexFromEngineType,
	TypeAliases = frozen2,
	TypeEnum = frozen,
	TypeIds = typeIds,
	DecompressArray = fn3,
	CompressArray = fn4,
	Decompress = fn,
	Compress = fn2
})