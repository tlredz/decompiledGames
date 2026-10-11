local parent = script.Parent
local Squash = require(parent.Squash)
local vlq = Squash.vlq()
local f32 = Squash.f32()
local i32 = Squash.i32()
local u32 = Squash.u32()
local v = Squash.u8()

local function createSerInterleaved(p: number, flag: boolean, callback) -- 4 equivalent calls inferred from this helper
	return function(p2, list)
		local count = #list
		local v2 = {}

		for i = 1, p do
			v2[i] = {}
		end

		for k, _ in list do
			callback(p2, list, k)

			for i = 1, p do
				v2[i][k] = v.des(p2)
			end
		end

		for i = p, 1, -1 do
			local v3 = v2[i]

			for j = count, 1, -1 do
				v.ser(p2, v3[j])
			end
		end

		if flag then
			return
		end

		vlq.ser(p2, count)
	end
end

local function createDesInterleaved(p: number, callback) -- 2 equivalent calls inferred from this helper
	return function(p2)
		local des = vlq.des(p2)
		local v2 = {}

		for i = 1, p do
			v2[i] = {}
		end

		for i = 1, p do
			local v3 = v2[i]

			for j = 1, des do
				v3[j] = v.des(p2)
			end
		end

		local result = {}

		for i = 1, des do
			for j = p, 1, -1 do
				local v3 = v2[j]
				v.ser(p2, v3[i])
			end

			result[i] = callback(p2, result, i)
		end

		return result
	end
end

local function compressF32(p, p2, p3: number)
	local v2 = p2[p3]
	f32.ser(p, v2)
	local des = u32.des(p)
	local v3 = bit32.bor(bit32.lshift(des, 1), (bit32.rshift(des, 31)))
	u32.ser(p, v3)
end

local function decompressF32(p, _, _: number)
	local des = u32.des(p)
	local v2 = bit32.bor(bit32.rshift(des, 1), (bit32.lshift(bit32.band(des, 1), 31)))
	u32.ser(p, v2)
	return f32.des(p)
end

local desInterleaved = createDesInterleaved(4, decompressF32) -- inferred equivalent call
local serInterleaved = createSerInterleaved(4, false, compressF32) -- inferred equivalent call
local serInterleaved2 = createSerInterleaved(4, true, compressF32) -- inferred equivalent call

local function compressI32(p, p2, p3: number)
	local v2 = p2[p3]
	i32.ser(p, v2)
	local des = i32.des(p)
	local v3 = des < 0 and 1 or 0
	local v4 = bit32.lshift(math.abs(des), 1) + v3
	u32.ser(p, v4)
end

local function decompressI32(p, _, _: number)
	local des = u32.des(p)
	local v2 = des % 2 > 0 and -1 or 1
	return bit32.rshift(des, 1) * v2
end

local desInterleaved2 = createDesInterleaved(4, decompressI32) -- inferred equivalent call
local serInterleaved3 = createSerInterleaved(4, false, compressI32) -- inferred equivalent call
local serInterleaved4 = createSerInterleaved(4, true, compressI32) -- inferred equivalent call

local function serInterleavedRaw_Vector2(p, list, flag: boolean?)
	local v2 = {}
	local v3 = {}

	for k, v4 in list do
		v2[k] = v4.X
		v3[k] = v4.Y
	end

	serInterleaved2(p, v3)
	serInterleaved2(p, v2)

	if not flag then
		vlq.ser(p, #list)
	end
end

local function serInterleaved_Vector2(p, p2)
	serInterleavedRaw_Vector2(p, p2, false)
end

local function desInterleaved_Vector2(p)
	local des = vlq.des(p)
	vlq.ser(p, des)
	local v2 = { (desInterleaved(p)) }
	vlq.ser(p, des)
	v2[2] = desInterleaved(p)
	local v3, v4 = unpack(v2)
	local vectors = {}

	for i = 1, des do
		vectors[i] = Vector2.new(v3[i], v4[i])
	end

	return vectors
end

local function serInterleaved_Vector3(p, list)
	local v2 = {}
	local v3 = {}
	local zes = {}

	for k, v4 in list do
		v2[k] = v4.X
		v3[k] = v4.Y
		zes[k] = v4.Z
	end

	serInterleaved2(p, zes)
	serInterleaved2(p, v3)
	serInterleaved2(p, v2)
	vlq.ser(p, #list)
end

local function serInterleavedRaw_UDim(p, list, flag: boolean)
	local scales = {}
	local offsets = {}

	for k, v2 in list do
		scales[k] = v2.Scale
		offsets[k] = v2.Offset
	end

	serInterleaved4(p, offsets)
	serInterleaved2(p, scales)

	if not flag then
		vlq.ser(p, #list)
	end
end

local function fn(p)
	local des = vlq.des(p)
	vlq.ser(p, des)
	local v2 = desInterleaved(p)
	vlq.ser(p, des)
	local v3 = desInterleaved2(p)
	local udims = {}

	for i = 1, des do
		udims[i] = UDim.new(v2[i], v3[i])
	end

	return udims
end

local function serInterleaved_UDim2(p, list)
	local v2 = {}
	local v3 = {}

	for k, v4 in list do
		v2[k] = v4.X
		v3[k] = v4.Y
	end

	serInterleavedRaw_UDim(p, v3, true)
	serInterleavedRaw_UDim(p, v2, true)
	vlq.ser(p, #list)
end

local function desInterleaved_UDim2(p)
	local des = vlq.des(p)
	vlq.ser(p, des)
	local v2 = { (fn(p)) }
	vlq.ser(p, des)
	v2[2] = fn(p)
	local v3, v4 = unpack(v2)
	local udims = {}

	for i = 1, des do
		udims[i] = UDim2.new(v3[i], v4[i])
	end

	return udims
end

local function serInterleaved_Rect(p, list)
	local mins = {}
	local maxes = {}

	for k, v2 in list do
		mins[k] = v2.Min
		maxes[k] = v2.Max
	end

	serInterleavedRaw_Vector2(p, maxes, true)
	serInterleavedRaw_Vector2(p, mins, true)
	vlq.ser(p, #list)
end

local function desInterleaved_Rect(p)
	local des = vlq.des(p)
	vlq.ser(p, des)
	local v2 = { (desInterleaved_Vector2(p)) }
	vlq.ser(p, des)
	v2[2] = desInterleaved_Vector2(p)
	local v3, v4 = unpack(v2)
	local rects = {}

	for i = 1, des do
		rects[i] = Rect.new(v3[i], v4[i])
	end

	return rects
end

local function createSerAccumulated(serInterleaved5) -- 2 equivalent calls inferred from this helper
	return function(p, items)
		local v2 = 0
		local v3 = {}

		for k, item in items do
			v3[k] = item - v2
			v2 = item
		end

		serInterleaved5(p, v3)
	end
end

local function createDesAccumulated(desInterleaved3) -- 2 equivalent calls inferred from this helper
	return function(p)
		local v2 = desInterleaved3(p)
		local total = 0
		local result = {}

		for k, v3 in v2 do
			total += v3
			result[k] = total
		end

		return result
	end
end

return table.freeze({
	Interleaved = table.freeze({
		F32 = table.freeze({ ser = serInterleaved, des = desInterleaved }),
		I32 = table.freeze({ ser = serInterleaved3, des = desInterleaved2 }),
		BrickColor = table.freeze({
			ser = function(p, items)
				local numbers = {}

				for k, item in items do
					numbers[k] = item.Number
				end

				serInterleaved3(p, numbers)
			end,
			des = function(p)
				local v2 = desInterleaved2(p)
				local brickColors = {}

				for k, v3 in v2 do
					brickColors[k] = BrickColor.new(v3)
				end

				return brickColors
			end
		}),
		Color3 = table.freeze({
			ser = function(p, list)
				local rs = {}
				local gs = {}
				local bs = {}

				for k, v2 in list do
					rs[k] = v2.R
					gs[k] = v2.G
					bs[k] = v2.B
				end

				serInterleaved2(p, bs)
				serInterleaved2(p, gs)
				serInterleaved2(p, rs)
				vlq.ser(p, #list)
			end,
			des = function(p)
				local des = vlq.des(p)
				local v2 = {}

				for i = 1, 3 do
					vlq.ser(p, des)
					v2[i] = desInterleaved(p)
				end

				local v3, v4, v5 = unpack(v2)
				local colors = {}

				for i = 1, des do
					colors[i] = Color3.new(v3[i], v4[i], v5[i])
				end

				return colors
			end
		}),
		Rect = table.freeze({ ser = serInterleaved_Rect, des = desInterleaved_Rect }),
		Vector2 = table.freeze({ ser = serInterleaved_Vector2, des = desInterleaved_Vector2 }),
		Vector3 = table.freeze({
			ser = serInterleaved_Vector3,
			des = function(p)
				local des = vlq.des(p)
				local v2 = {}

				for i = 1, 3 do
					vlq.ser(p, des)
					v2[i] = desInterleaved(p)
				end

				local v3, v4, v5 = unpack(v2)
				local vectors = {}

				for i = 1, des do
					vectors[i] = Vector3.new(v3[i], v4[i], v5[i])
				end

				return vectors
			end
		}),
		UDim = table.freeze({
			ser = function(p, p2)
				serInterleavedRaw_UDim(p, p2, false)
			end,
			des = fn
		}),
		UDim2 = table.freeze({ ser = serInterleaved_UDim2, des = desInterleaved_UDim2 })
	}),
	Accumulated = table.freeze({
		F32 = table.freeze({
			ser = createSerAccumulated(serInterleaved), -- inferred equivalent call
			des = createDesAccumulated(desInterleaved) -- inferred equivalent call
		}),
		I32 = table.freeze({
			ser = createSerAccumulated(serInterleaved3), -- inferred equivalent call
			des = createDesAccumulated(desInterleaved2) -- inferred equivalent call
		})
	})
})