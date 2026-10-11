local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local Content = ReplicatedStorage.Content
local LocalModules = ReplicatedStorage.LocalModules
local Spring = require(LocalModules.Spring)
local parentModule = require(script.Parent)
local Selection = require(Content.Selection)
local v = {
	Day = {
		Generic = { ClockTime = 16 }
	},
	Night = {
		Generic = { ClockTime = 0 }
	}
}
local v2 = false
return parentModule.new({
	Id = script.Name,
	DisplayName = "Time of Day",
	Layout = 1,
	Metadata = {
		Selections = {
			Selection.new({
				Name = "Day",
				Metadata = { LayoutOrder = 1, Default = true }
			}),
			Selection.new({
				Name = "Night",
				Metadata = { LayoutOrder = 2 }
			})
		}
	},
	OnChangeLocal = function(_, p: string)
		if v[p] == nil then
			return
		end

		if not v2 then
			v2 = true
			return
		end

		local v3 = v[p]
		local instances = {}
		task.spawn(function()
			for k, v4 in v3.Generic do
				local v5 = v4
				local v6 = k
				task.defer(function()
					local instance = Instance.new(typeof(v5) == "number" and "NumberValue" or typeof(v5) == "Color3" and "Color3Value" or false)
					instance.Value = Lighting[v6]
					instance:GetPropertyChangedSignal("Value"):Connect(function()
						Lighting[v6] = instance.Value

						if p == "Night" then
							Lighting:SetAttribute(v6, instance.Value)
						else
							Lighting:SetAttribute(v6, nil)
						end
					end)
					table.insert(instances, instance)
					Spring.target(instance, 1, 1, { Value = v5 })
				end)
			end
		end)
		task.delay(1.25, function()
			for _, v4 in instances do
				v4:Destroy()
			end
		end)
	end,
	Type = parentModule.Type.ListSelection,
	DoesNotSave = true
})