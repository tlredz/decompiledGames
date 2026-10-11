local createVector = vector.create
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VerificationHostsConfig = require(ReplicatedStorage.Shared.VerificationHostsConfig)
local BottomHostNameplate = require(script.Parent.Parent.BottomHostNameplate)
local Progress = require(script.Parent.Progress)
local flag = false
return {
	start = function()
		if flag then
			return
		end

		flag = true
		Progress.start()
		local v = {}

		local function remove(p)
			local v2 = v[p]

			if not v2 then
				return
			end

			if v2.Connection then
				v2.Connection:Disconnect()
			end

			if v2.Nameplate then
				v2.Nameplate:Destroy()
			end

			v[p] = nil
		end

		local function add(model)
			if not model:IsA("Model") or v[model] then
				return
			end

			local v2 = {}
			v[model] = v2

			local function attach()
				if v2.Nameplate or v[model] ~= v2 then
					return
				end

				v2.Nameplate = BottomHostNameplate(model)

				if v2.Nameplate then
					v2.Nameplate.Name = "VerificationHostNameplate"
					v2.Nameplate.AlwaysOnTop = false

					if model.Name == "Kasper" then
						v2.Nameplate.StudsOffsetWorldSpace += createVector(0, 0.5, 0)
					end

					if v2.Connection then
						v2.Connection:Disconnect()
						v2.Connection = nil
					end
				end
			end

			v2.Connection = model.ChildAdded:Connect(attach)
			attach()
		end

		CollectionService:GetInstanceAddedSignal(VerificationHostsConfig.HostTag):Connect(add)
		CollectionService:GetInstanceRemovedSignal(VerificationHostsConfig.HostTag):Connect(remove)

		for _, v2 in CollectionService:GetTagged(VerificationHostsConfig.HostTag) do
			add(v2)
		end
	end
}