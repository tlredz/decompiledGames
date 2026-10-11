local SelectionList = require(script.Parent.SelectionList)
return function(data)
	local selectionList = SelectionList({
		selections = { "Yes", "No" },
		initialSelection = typeof(data.initialToggle) ~= "boolean" and "Yes" or data.initialToggle and "Yes" or "No",
		onSelect = function(p: string)
			data.onToggle(p == "Yes")
		end,
		size = data.size,
		listName = data.toggleName
	})
	return {
		set = function(self, flag: boolean, flag2: boolean?)
			selectionList:set(flag and "Yes" or "No", flag2)
		end,
		instance = selectionList.instance
	}
end