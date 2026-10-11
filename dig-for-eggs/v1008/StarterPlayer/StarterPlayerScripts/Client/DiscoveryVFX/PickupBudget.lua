local v = {
	new = function(callback)
		local v = {}
		local v2 = { Own = -1e999, Other = -1e999 }
		local v3 = -1e999
		return function(own)
			local v4 = callback()
			local count = 0
			local count2 = 0

			for k in v do
				if k.Expires <= v4 then
					v[k] = nil
				else
					count += 1

					if not k.Own then
						count2 += 1
					end
				end
			end

			local v5 = own and "Own" or "Other"

			if count >= 4 or not own and count2 >= 2 or v4 < v2[v5] or v4 < v3 then
				return nil
			end

			local v6 = {
				Own = own,
				Expires = v4 + 1
			}
			v[v6] = true
			v2[v5] = v4 + (own and 0.1 or 0.25)
			v3 = v4 + 1 / 60
			return function()
				v[v6] = nil
			end
		end
	end
}
v.acquire = v.new(os.clock)
return table.freeze(v)