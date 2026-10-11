local RunService = game:GetService("RunService")
local Giant = require(script.Parent.Giant)
local PerformerClock = require(script.Parent.PerformerClock)

local function step(state)
	if state.Destroyed then
		return
	end

	local showing

	if state.Guest == nil then
		showing = false
	else
		showing = PerformerClock.show(state.Event, state.Session, workspace:GetServerTimeNow())
	end

	if state.Showing == showing then
		return
	end

	state.Showing = showing

	if showing then
		state.Guest.Yaw = state.Host.Yaw
	end

	Giant.setVisible(state.Host, not showing)
	Giant.setVisible(state.Guest, showing)
end

local Performer = {
	create = function(host, parent, session, ready)
		local v = {
			Host = host,
			Parent = parent,
			Session = session,
			Ready = ready,
			Showing = false
		}
		v.Connection = RunService.RenderStepped:Connect(function()
			step(v)
		end)
		return v
	end
}

local function clearGuest(state) -- 2 equivalent calls inferred from this helper
	local loading = state.Loading
	state.Loading = nil

	if loading then
		loading.Folder:Destroy()
	end

	Giant.destroy(state.Guest)

	if state.GuestFolder then
		state.GuestFolder:Destroy()
	end

	state.Guest = nil
	state.GuestFolder = nil
end

function Performer:setState(event)
	if not self or self.Destroyed then
		return
	end

	if self.Event and event and self.Event.id == event.id then
		self.Event = event
		step(self)
	else
		self.Event = event
		Giant.setVisible(self.Host, true)
		clearGuest(self) -- inferred equivalent call
		self.Showing = false

		if not PerformerClock.winner(event, self.Session, workspace:GetServerTimeNow()) then
			return
		end

		local folder = Instance.new("Folder")
		local parent = self.Parent
		folder.Name = "WinnerGiant"
		folder.Parent = parent
		local loading = { Folder = folder }
		self.Loading = loading
		task.spawn(function()
			local clone = table.clone(self.Session)
			local adminUserId = event.adminUserId
			local adminDisplayName = event.adminDisplayName
			clone.adminUserId = adminUserId
			clone.adminDisplayName = adminDisplayName
			clone.hasVerifiedBadge = true

			for i = 1, 3 do
				if self.Destroyed or self.Loading ~= loading then
					return
				end

				local success, result = pcall(Giant.create, folder, clone, { Hidden = true })

				if
					self.Destroyed
					or self.Loading ~= loading
					or not PerformerClock.winner(event, clone, workspace:GetServerTimeNow())
				then
					if success then
						Giant.destroy(result)
					end

					folder:Destroy()

					if not self.Destroyed and self.Loading == loading then
						self.Loading = nil
						self.Ready()
					end

					return
				elseif success and result then
					local v = self
					local v2 = self
					self.Guest = result
					v.GuestFolder = folder
					v2.Loading = nil
					step(self)
					self.Ready()
					return
				else
					warn(`Contest winner avatar attempt {i} failed: {result}`)
					folder:ClearAllChildren()
					task.wait(1)
				end
			end

			if self.Destroyed or self.Loading ~= loading then
				return
			end

			folder:Destroy()
			self.Loading = nil
			self.Ready()
		end)
	end
end

function Performer.getGiant(data, p)
	if not data or data.Destroyed or not p or not data.Event or p.id ~= data.Event.id then
		return data and data.Host
	end

	step(data)

	if data.Guest then
		return data.Guest
	end

	if data.Loading and PerformerClock.winner(p, data.Session, workspace:GetServerTimeNow()) then
		return nil
	end

	return data.Host
end

function Performer:destroy()
	if not self or self.Destroyed then
		return
	end

	self.Destroyed = true
	self.Connection:Disconnect()
	Giant.setVisible(self.Host, true)
	clearGuest(self) -- inferred equivalent call
end

return Performer