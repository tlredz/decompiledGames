local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GearConfig = require(ReplicatedStorage.Shared.GearConfig)
local GearModel = require(ReplicatedStorage.Shared.GearModel)
local HeldItemLabel = require(script.Parent.Parent.UI.HeldItemLabel)
return {
	start = function()
		local localPlayer = Players.LocalPlayer
		local v = {}
		local connections = {}

		local function remove(k)
			local v2 = v[k]

			if not v2 then
				return
			end

			v[k] = nil

			for _, connection in v2.Connections do
				connection:Disconnect()
			end

			if v2.Label then
				v2.Label.destroy()
			end

			if v2.Model then
				v2.Model:Destroy()
			end
		end

		local function watch(tool)
			if not tool:IsA("Tool") or v[tool] then
				return
			end

			local v2 = { Connections = {} }
			v[tool] = v2

			local function refresh()
				if v[tool] ~= v2 or v2.Model or tool.Parent ~= localPlayer.Character then
					return
				end

				local gearId = tool:GetAttribute("GearId")
				local kind = GearConfig.Types[gearId]
				local handle = tool:FindFirstChild("Handle")

				if not (kind and handle and handle:IsA("BasePart")) then
					return
				end

				local model = GearModel.create(gearId)
				v2.Model = model
				model.Name = "LocalHeldGear"
				model:PivotTo(handle.CFrame)

				for _, part in model:GetChildren() do
					if not part:IsA("BasePart") then
						continue
					end

					part.Anchored = false
					local weldConstraint = Instance.new("WeldConstraint")
					weldConstraint.Part0 = handle
					weldConstraint.Part1 = part
					weldConstraint.Parent = part
				end

				model.Parent = tool
				v2.Label = HeldItemLabel.attach(tool, handle, kind)
			end

			table.insert(v2.Connections, tool.ChildAdded:Connect(refresh))
			table.insert(v2.Connections, tool:GetAttributeChangedSignal("GearId"):Connect(refresh))
			refresh()
		end

		local function clear()
			for _, connection in connections do
				connection:Disconnect()
			end

			table.clear(connections)

			for k in v do
				remove(k)
			end
		end

		local function characterAdded(character)
			clear()
			table.insert(connections, character.ChildAdded:Connect(watch))
			table.insert(connections, character.ChildRemoved:Connect(remove))

			for _, child in character:GetChildren() do
				watch(child)
			end
		end

		localPlayer.CharacterRemoving:Connect(clear)
		localPlayer.CharacterAdded:Connect(characterAdded)

		if localPlayer.Character then
			characterAdded(localPlayer.Character)
		end
	end
}