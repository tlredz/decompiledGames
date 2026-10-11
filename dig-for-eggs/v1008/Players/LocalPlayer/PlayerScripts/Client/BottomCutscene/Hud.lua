local StarterGui = game:GetService("StarterGui")
return {
	hide = function(instance, p)
		local v = {}
		local connections = {}

		local function hide(screenGui)
			if screenGui == p or not screenGui:IsA("ScreenGui") or v[screenGui] then
				return
			end

			local v2 = { Enabled = screenGui.Enabled, Changing = false }
			v[screenGui] = v2

			local function suppress()
				if v2.Changing then
					return
				end

				if screenGui.Enabled then
					local v3 = v2
					v2.Enabled = true
					v3.Changing = true
					screenGui.Enabled = false
					v2.Changing = false
				end
			end

			table.insert(connections, screenGui:GetPropertyChangedSignal("Enabled"):Connect(suppress))

			if v2.Changing then
				return
			end

			if screenGui.Enabled then
				v2.Enabled = true
				v2.Changing = true
				screenGui.Enabled = false
				v2.Changing = false
			end
		end

		table.insert(connections, instance.ChildAdded:Connect(hide))
		local v2 = {}

		for _, child in instance:GetChildren() do
			hide(child)
		end

		for _, v3 in {
			Enum.CoreGuiType.Backpack,
			Enum.CoreGuiType.Chat,
			Enum.CoreGuiType.PlayerList,
			Enum.CoreGuiType.Health,
			Enum.CoreGuiType.EmotesMenu
		} do
			local v4 = v3
			local success, result = pcall(function()
				return StarterGui:GetCoreGuiEnabled(v4)
			end)

			if not success then
				continue
			end

			v2[v3] = result
			local v5 = v3
			pcall(function()
				StarterGui:SetCoreGuiEnabled(v5, false)
			end)
		end

		local flag = false
		return function()
			if flag then
				return
			end

			flag = true

			for _, connection in connections do
				connection:Disconnect()
			end

			for k, v3 in v do
				if k.Parent == instance then
					k.Enabled = v3.Enabled
				end
			end

			for k, v3 in v2 do
				local v4 = k
				local v5 = v3
				pcall(function()
					StarterGui:SetCoreGuiEnabled(v4, v5)
				end)
			end
		end
	end
}