local CollectionService = game:GetService("CollectionService")
local parentModule = require(script.Parent)
local HeldItemLabel = require(script.Parent.Parent.UI.HeldItemLabel)
local v = {}
return {
	start = function(tag, attributeName, p, p2, options)
		if v[tag] then
			return
		end

		v[tag] = true
		local v2 = {}

		local function remove(tool)
			local v3 = v2[tool]

			if not v3 then
				return
			end

			v2[tool] = nil

			for _, connection in v3.Connections do
				connection:Disconnect()
			end

			if v3.Effect then
				v3.Effect.destroy()
			end

			if v3.Label then
				v3.Label.destroy()
			end
		end

		local function add(tool)
			if not tool:IsA("Tool") or v2[tool] then
				return
			end

			local v3 = { Connections = {}, Queued = false }
			v2[tool] = v3

			local function refresh() -- 2 equivalent calls inferred from this helper
				if v3.Queued then
					return
				end

				v3.Queued = true
				task.defer(function()
					v3.Queued = false

					if v2[tool] ~= v3 then
						return
					end

					if v3.Effect then
						v3.Effect.destroy()
						v3.Effect = nil
					end

					if v3.Label then
						v3.Label.destroy()
						v3.Label = nil
					end

					local handle = tool:FindFirstChild("Handle")
					local attribute = tool:GetAttribute(attributeName)
					local v4 = p[attribute]

					if not (handle and handle:IsA("BasePart")) then
						return
					end

					local v5 = p2 and p2[attribute]

					if v5 then
						v3.Label = HeldItemLabel.attach(tool, handle, v5)
					end

					if not v4 then
						return
					end

					local clone = table.clone(options or {})
					clone.Reveal = false
					v3.Effect = parentModule.attach(tool, handle, v4, clone)
					v3.Effect.show(true)
				end)
			end

			local function partsChanged(part)
				if part:IsA("BasePart") then
					refresh() -- inferred equivalent call
				end
			end

			table.insert(v3.Connections, tool.ChildAdded:Connect(partsChanged))
			table.insert(v3.Connections, tool.ChildRemoved:Connect(partsChanged))
			table.insert(v3.Connections, tool:GetAttributeChangedSignal(attributeName):Connect(refresh))
			table.insert(v3.Connections, tool.Destroying:Connect(function()
				remove(tool)
			end))
			refresh() -- inferred equivalent call
		end

		CollectionService:GetInstanceAddedSignal(tag):Connect(add)
		CollectionService:GetInstanceRemovedSignal(tag):Connect(remove)

		for _, v3 in CollectionService:GetTagged(tag) do
			add(v3)
		end
	end
}