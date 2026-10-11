local v = { PetIndexMenu = true, RobuxShop = true }
return {
	start = function(instance, object)
		local v2 = {}
		local v3 = false
		local backpackEnabled = true
		local flag = false

		local function update()
			flag = false
			local v4 = false

			for k in v2 do
				if not (k.Parent == instance and k.Enabled and (v[k.Name] or k:GetAttribute("HideToolbar") == true)) then
					continue
				end

				v4 = true
				break
			end

			if v4 == v3 then
				return
			end

			v3 = v4

			if not v3 then
				object:SetBackpackEnabled(backpackEnabled)
				return
			end

			backpackEnabled = object:GetBackpackEnabled()
			object:SetBackpackEnabled(false)
		end

		local function queue() -- 2 equivalent calls inferred from this helper
			if flag then
				return
			end

			flag = true
			task.defer(update)
		end

		local function watch(screenGui)
			if
				not screenGui:IsA("ScreenGui")
				or not v[screenGui.Name] and screenGui.Name ~= "MarketMenu"
				or v2[screenGui]
			then
				return
			end

			v2[screenGui] = {
				screenGui:GetPropertyChangedSignal("Enabled"):Connect(queue),
				screenGui:GetAttributeChangedSignal("HideToolbar"):Connect(queue)
			}
			queue() -- inferred equivalent call
		end

		instance.ChildAdded:Connect(watch)
		instance.ChildRemoved:Connect(function(child)
			if not v2[child] then
				return
			end

			for _, connection in v2[child] do
				connection:Disconnect()
			end

			v2[child] = nil
			queue() -- inferred equivalent call
		end)

		for _, child in instance:GetChildren() do
			watch(child)
		end
	end
}