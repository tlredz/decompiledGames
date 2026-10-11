local parent = script.Parent.Parent
require(parent.PubTypes)

local function updateAll(p)
	local count = 0
	local v = {}
	local v2 = {}
	local v3 = 1
	local v4 = {}

	for k in p.dependentSet do
		count += 1
		v[count] = k
		v2[k] = true
	end

	while v3 <= count do
		local v5 = v[v3]
		local v6 = v4[v5]
		v4[v5] = v6 == nil and 1 or v6 + 1

		if v5.dependentSet ~= nil then
			for k in v5.dependentSet do
				count += 1
				v[count] = k
			end
		end

		v3 += 1
	end

	local v5 = 1

	while v5 <= count do
		local v6 = v[v5]
		local v7 = v4[v6] - 1
		v4[v6] = v7

		if v7 == 0 and v2[v6] and v6:update() and v6.dependentSet ~= nil then
			for k in v6.dependentSet do
				v2[k] = true
			end
		end

		v5 += 1
	end
end

return updateAll