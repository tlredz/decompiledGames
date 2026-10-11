local AvatarEditorService = game:GetService("AvatarEditorService")
local v = {
	"red",
	"orange",
	"yellow",
	"green",
	"blue",
	"purple",
	"pink",
	"indigo",
	"violet",
	"cyan",
	"black",
	"white",
	"grey",
	"brown",
	"blonde",
	"ruby",
	"emerald",
	"bombastic",
	"rainbow",
	"bluesteel",
	"wanwood",
	"camo",
	"void",
	"corrupt",
	"azure",
	"ice",
	"diamond",
	"bronze",
	"silver",
	"gold",
	"pastel",
	"neon",
	"beige",
	"dark",
	"light",
	"nougat",
	"lilac",
	"bright",
	"navy",
	"crimson",
	"olive",
	"sapphire",
	"aqua",
	"peach",
	"amber",
	"magenta",
	"lime",
	"lavender"
}
local joined = table.concat(v, ","):lower()
return {
	Find = function(_, data)
		local flag = false

		for _, v2 in pairs(v) do
			if not string.match(data.Name:lower(), v2) then
				continue
			end

			flag = true
			break
		end

		if flag then
			local name = data.Name

			for _, v2 in pairs(v) do
				name = string.gsub(name:lower(), "%S*" .. v2:lower() .. "%S*", "")
			end

			if string.gsub(name, "%s", "") ~= "" then
				local catalogSearchParams = CatalogSearchParams.new()
				catalogSearchParams.SearchKeyword = name
				catalogSearchParams.CreatorName = data.CreatorName
				catalogSearchParams.AssetTypes = { Enum.AvatarAssetType[data.AssetType] }
				catalogSearchParams.CreatorType = Enum.CreatorTypeFilter:FromName(data.CreatorType)
				local success, result = pcall(function()
					return AvatarEditorService:SearchCatalog(catalogSearchParams)
				end)

				if not success then
					return {}
				end

				local result2 = {}

				for _, v2 in pairs(result:GetCurrentPage()) do
					local flag2 = true

					if v2.Id == data.Id then
						flag2 = false
					else
						for _, v3 in pairs(string.split(v2.Name:lower(), " ")) do
							local v4 = string.gsub(v3, "%(", "%%(")
							local v5 = string.gsub(v4, "%)", "%%)")
							local v6 = string.gsub(v5, "%[", "%%[")
							local v7 = string.gsub(v6, "%]", "%%]")

							if string.match(name, v7) or string.match(joined, v7) then
								continue
							end

							flag2 = false
							break
						end
					end

					if flag2 then
						table.insert(result2, v2)
					end
				end

				return result2
			end
		end

		return {}
	end
}