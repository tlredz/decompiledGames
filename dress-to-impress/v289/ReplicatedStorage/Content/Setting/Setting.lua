local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
require(Content.Types)
local Setting = {
	Type = { Slider = "Slider", Toggle = "Toggle", ListSelection = "ListSelection" }
}

function Setting.new(p)
	assert(p.Id, `SettingProp 'Id' must be defined for props: {p}!`)
	assert(p.Type and Setting.Type[p.Type], `SettingProp 'Type' has an invalid value of {p.Type}!`)
	return p
end

function Setting.getDefaultValue(p)
	if p.Type == Setting.Type.Slider then
		return p.Metadata.Percentage / 100
	end

	if p.Type == Setting.Type.Toggle then
		return p.Metadata.Enabled
	end

	if p.Type == Setting.Type.ListSelection then
		for _, selection in p.Metadata.Selections do
			if selection.Metadata.Default then
				return selection.Name
			end
		end
	end

	return nil
end

return Setting