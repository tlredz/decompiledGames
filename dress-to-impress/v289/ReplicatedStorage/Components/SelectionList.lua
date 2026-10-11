local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalModules = ReplicatedStorage.LocalModules
local ButtonHandler = require(LocalModules.ButtonHandler)

local function SelectionList(data)
	local clone = ReplicatedStorage.Assets.UI.Templates.SelectionList:Clone()
	local clonesBySelection = {}

	local function onSelect(p: string, flag: boolean?)
		if data.onSelect and typeof(data.onSelect) == "function" and flag ~= false then
			data.onSelect(p)
		end

		for _, selection in data.selections do
			local v = clonesBySelection[selection]

			if v then
				v.SelectionMark.Visible = selection == p
			end
		end
	end

	for _, selection in data.selections do
		local clone2 = clone.Buttons.Selection:Clone()
		clone2.TextLabel.Text = selection
		clone2.SelectionMark.Visible = data.initialSelection == selection
		clone2.Visible = true
		ButtonHandler(clone2)
		local v = selection
		clone2.Activated:Connect(function()
			onSelect(v)
		end)
		clonesBySelection[selection] = clone2
		clone2.Parent = clone.Buttons
	end

	clone.Size = data.size

	if data.listName then
		clone.Name = data.listName
		clone.ListName.Text = data.listName
	else
		clone.Name = "Selection List"
		clone.ListName.Visible = false
	end

	return {
		instance = clone,
		set = function(_, p: string, flag: boolean?)
			onSelect(p, flag)
		end,
		editSelectionProps = function(_, p: string, items)
			local v = clonesBySelection[p]

			if v then
				for k, item in items do
					local v2 = k
					local v3 = item
					pcall(function()
						v[v2] = v3
					end)
				end
			end
		end
	}
end

return SelectionList