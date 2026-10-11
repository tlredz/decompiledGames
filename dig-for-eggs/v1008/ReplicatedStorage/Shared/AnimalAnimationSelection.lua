return function(items, p)
	local v = {}

	for k in items do
		table.insert(v, k)
	end

	table.sort(v)

	for _, v2 in p == "Walk" and { "walk", "fly", "swim" } or { "idle" } do
		for _, v3 in v do
			if string.find(string.lower(v3), v2, 1, true) then
				return v3
			end
		end
	end

	return nil
end