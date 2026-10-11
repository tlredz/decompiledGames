local createVector = vector.create
local v = { X = 0, Y = 0, Z = 0, W = 1 }
local TrackerRole = require(script.Parent.Parent:WaitForChild("Data"):WaitForChild("TrackerRole"))
local StringDeserializer = require(script.Parent:WaitForChild("StringDeserializer"))
local v2 = {}

local function WarnOnce(p: string) -- 2 equivalent calls inferred from this helper
	if v2[p] then
		return
	end

	v2[p] = true
	warn(p)
end

return function(p: string)
	local v3 = StringDeserializer.new(p)
	local number = v3:ReadNumber()
	local number2 = v3:ReadNumber()

	if number ~= 1 and number ~= 2 then
		WarnOnce(`Enigma protocol version {number} is unsupported and might not work as expected. Supported versions: 1, 2`) -- inferred equivalent call
	end

	local result = {}

	if number == 1 then
		for _ = 1, number2 do
			local trackerRole = TrackerRole[v3:ReadNumber() + 1] or "Unsupported"
			local vector3 = v3:ReadVector3()
			local quaternion = v3:ReadQuaternion()
			local vector3_2 = v3:ReadVector3()
			table.insert(result, {
				TrackerRole = trackerRole,
				FloorRelativeCFrame = CFrame.new(
					vector3.X,
					vector3.Y,
					vector3.Z,
					quaternion.X,
					quaternion.Y,
					quaternion.Z,
					quaternion.W
				),
				FloorRelativeVelocity = vector3_2
			})
		end
	else
		for _ = 1, number2 do
			local v4 = v
			local trackerRole = "Unsupported"
			local v5 = createVector(0, 0, 0)
			local floorRelativeVelocity = createVector(0, 0, 0)

			for _ = 1, v3:ReadNumber() do
				local number3 = v3:ReadNumber()
				local number4 = v3:ReadNumber()

				if number3 == 0 then
					trackerRole = TrackerRole[v3:ReadNumber() + 1] or "Unsupported"
				elseif number3 == 1 then
					v5 = v3:ReadVector3()
				elseif number3 == 2 then
					v4 = v3:ReadQuaternion()
				elseif number3 == 3 then
					floorRelativeVelocity = v3:ReadVector3()
				else
					local v6 = {}

					for _ = 1, number4 do
						table.insert(v6, v3:ReadString())
					end

					WarnOnce(`Unsupported property id {number3} sent with {number4} values: {table.concat(v6, "|")}`) -- inferred equivalent call
				end
			end

			table.insert(result, {
				TrackerRole = trackerRole,
				FloorRelativeCFrame = CFrame.new(v5.X, v5.Y, v5.Z, v4.X, v4.Y, v4.Z, v4.W),
				FloorRelativeVelocity = floorRelativeVelocity
			})
		end
	end

	return result
end