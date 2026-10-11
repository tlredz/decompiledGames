local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local OnboardingFindLayout = require(Shared.OnboardingFindLayout)
return {
	new = function(instance, p, items, items2)
		local v = {}
		local connections = {}

		local function plain(instance2, p2) -- 2 equivalent calls inferred from this helper
			return instance2.Name == "DirtBlock"
				and instance2.Transparency < 1
				and p2.CanCollide
				and not instance2:GetAttribute("FindKind")
		end

		local function updateSupports()
			for k, item in items2 do
				local v2 = false

				for k2, v3 in v do
					if not (k2.Parent == instance and v3.Key == k and v3.Support and plain(k2, v3)) then -- inferred equivalent call
						continue
					end

					v2 = true
					break
				end

				item.Transparency = v2 and 1 or 0
			end
		end

		local function apply(part, state)
			local v2 = not state.Support

			if not v2 then
				v2 = not plain(part, state) -- inferred equivalent call
			end

			state.Forced = {
				LocalTransparencyModifier = v2 and 1 or state.LocalTransparencyModifier,
				CanCollide = false,
				CanQuery = false
			}

			for k, v3 in state.Forced do
				part[k] = v3
			end

			part:SetAttribute("TutorialHidden", v2 and true or state.TutorialHidden)
			updateSupports()
		end

		local function remove(instance2, p2)
			local v2 = v[instance2]

			if not v2 then
				return
			end

			v[instance2] = nil

			for _, connection in v2.Connections do
				connection:Disconnect()
			end

			if p2 then
				local localTransparencyModifier = v2.LocalTransparencyModifier
				local canCollide = v2.CanCollide
				local canQuery = v2.CanQuery
				instance2.LocalTransparencyModifier = localTransparencyModifier
				instance2.CanCollide = canCollide
				instance2.CanQuery = canQuery
				instance2:SetAttribute("TutorialHidden", v2.TutorialHidden)
			end

			updateSupports()
		end

		local function add(part)
			if v[part] or part.Parent ~= instance or not part:IsA("BasePart") then
				return
			end

			local v2 = nil

			for k, item in items do
				if not OnboardingFindLayout.matches(part, item.Support) then
					continue
				end

				v2 = k
				break
			end

			if not (v2 or OnboardingFindLayout.onSurface(part, p)) then
				return
			end

			local v3 = {
				Key = v2,
				Support = v2 ~= nil,
				LocalTransparencyModifier = part.LocalTransparencyModifier,
				CanCollide = part.CanCollide,
				CanQuery = part.CanQuery,
				TutorialHidden = part:GetAttribute("TutorialHidden"),
				Connections = {}
			}
			v[part] = v3

			for _, propertyName in {
				"LocalTransparencyModifier",
				"CanCollide",
				"CanQuery",
				"Name",
				"Transparency"
			} do
				local v4 = propertyName
				table.insert(v3.Connections, part:GetPropertyChangedSignal(propertyName):Connect(function()
					if v[part] ~= v3 or v3.Forced and part[v4] == v3.Forced[v4] then
						return
					end

					if v4 == "LocalTransparencyModifier" or v4 == "CanCollide" or v4 == "CanQuery" then
						v3[v4] = part[v4]
					end

					apply(part, v3)
				end))
			end

			table.insert(v3.Connections, part:GetAttributeChangedSignal("FindKind"):Connect(function()
				apply(part, v3)
			end))
			apply(part, v3)
		end

		table.insert(connections, instance.ChildAdded:Connect(add))
		table.insert(connections, instance.ChildRemoved:Connect(function(child)
			remove(child, true)
		end))

		for _, child in instance:GetChildren() do
			add(child)
		end

		updateSupports()
		return {
			destroy = function()
				for _, connection in connections do
					connection:Disconnect()
				end

				local v2 = {}

				for k in v do
					table.insert(v2, k)
				end

				for _, v3 in v2 do
					remove(v3, true)
				end
			end
		}
	end
}