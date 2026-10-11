local Players = game:GetService("Players")
local Preferences = require(script.Parent.Preferences)
local HeldPets = {}
local v = {}
local v2 = {}
local folder = Instance.new("Folder")
folder.Name = "HiddenHeldPets"

local function refresh(parent, data)
	local model = data.model

	if not model or data.destroyed then
		return
	end

	if Preferences.hidden(data.player.UserId) and parent.Parent == data.player.Character then
		parent = folder
	end

	model.Parent = parent
end

local function forget(parent)
	local v3 = v2[parent]

	if not v3 then
		return
	end

	v2[parent] = nil

	for _, connection in v3.connections do
		connection:Disconnect()
	end

	if v3.model and v3.model.Parent == folder then
		v3.model.Parent = parent
	end
end

local function watchTool(player, tool)
	if not tool:IsA("Tool") or v2[tool] then
		return
	end

	local v3 = { player = player, connections = {} }
	v2[tool] = v3

	local function scan()
		if tool:GetAttribute("ItemId") ~= "Pet" then
			return
		end

		if not v3.model then
			v3.model = tool:FindFirstChild("Pet")

			if v3.model then
				table.insert(v3.connections, v3.model.Destroying:Connect(function()
					v3.model = nil
				end))
			end
		end

		local parent = tool
		local v4 = v3
		local model = v4.model

		if model then
			if v4.destroyed then
				return
			end

			if Preferences.hidden(v4.player.UserId) and parent.Parent == v4.player.Character then
				parent = folder
			end

			model.Parent = parent
		end
	end

	table.insert(v3.connections, tool.ChildAdded:Connect(scan))
	table.insert(v3.connections, tool:GetAttributeChangedSignal("ItemId"):Connect(scan))
	table.insert(v3.connections, tool.Destroying:Connect(function()
		v3.destroyed = true

		if v3.model and v3.model.Parent == folder then
			v3.model:Destroy()
		end

		forget(tool)
	end))
	scan()
end

function HeldPets.start()
	local function watchPlayer(player)
		local v3 = { connections = {} }
		v[player] = v3

		local function characterAdded(character)
			for _, connection in v3.connections do
				connection:Disconnect()
			end

			for k, v4 in v2 do
				if v4.player == player then
					forget(k)
				end
			end

			v3.connections = {
				character.ChildAdded:Connect(function(child)
					watchTool(player, child)
				end),
				character.ChildRemoved:Connect(forget)
			}

			for _, child in character:GetChildren() do
				watchTool(player, child)
			end
		end

		v3.added = player.CharacterAdded:Connect(characterAdded)

		if player.Character then
			characterAdded(player.Character)
		end
	end

	Preferences.Changed:Connect(function()
		for k, v3 in v2 do
			local model = v3.model

			if not model or v3.destroyed then
				continue
			end

			if Preferences.hidden(v3.player.UserId) and k.Parent == v3.player.Character then
				k = folder
			end

			model.Parent = k
		end
	end)
	Players.PlayerAdded:Connect(watchPlayer)
	Players.PlayerRemoving:Connect(function(player)
		local v3 = v[player]

		if not v3 then
			return
		end

		v3.added:Disconnect()

		for _, connection in v3.connections do
			connection:Disconnect()
		end

		for k, v4 in v2 do
			if v4.player == player then
				forget(k)
			end
		end

		v[player] = nil
	end)

	for _, v3 in Players:GetPlayers() do
		watchPlayer(v3)
	end
end

return HeldPets