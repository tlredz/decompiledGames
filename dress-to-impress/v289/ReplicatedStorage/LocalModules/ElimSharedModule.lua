local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GetData = ReplicatedStorage.ElimAssets.ElimData.GetData
local ReceiveData = ReplicatedStorage.ElimAssets.ElimData.ReceiveData
local v = {}
local ElimSharedModule = {
	AddListener = function(name: string, p)
		if v[name] then
			table.insert(v[name].Callbacks, p)
			return v[name]
		end

		v[name] = {
			Name = name,
			Callbacks = { p },
			Break = function(p2)
				local index = table.find(v, p2)

				if index then
					table.remove(v, index)
				end
			end
		}
		return v[name]
	end,
	ReceiveDataUpdate = function(p, ...)
		if not v[p] then
			warn(string.format("Nothing listening to %s", p))
			return
		end

		for _, callback in pairs(v[p].Callbacks) do
			callback(...)
		end
	end,
	GetData = function(p)
		return GetData:InvokeServer(p)
	end,
	UpdateClientData = function(player, p, ...)
		ReceiveData:FireClient(player, p, ...)
	end
}
local RunService = game:GetService("RunService")

if RunService:IsClient() then
	ReceiveData.OnClientEvent:Connect(ElimSharedModule.ReceiveDataUpdate)
end

return ElimSharedModule