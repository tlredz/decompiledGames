local createVector = vector.create
local Players = game:GetService("Players")
local ContextActionService = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")
local Menu = require(script.Parent.Parent.UI.Menu)
local CaptureInput = {}

function CaptureInput.create(p, attributeName)
	local localPlayer = Players.LocalPlayer
	local v = { Connections = {}, Locked = false, Destroyed = false }

	local function unlock() -- 1 equivalent call inferred from this helper
		if not v.Locked then
			return
		end

		v.Locked = false
		ContextActionService:UnbindAction("AbuseTrainingLiftMovement")
		Menu.release(v)
	end

	v.Hide = unlock

	local function refresh()
		if v.Destroyed then
			return
		end

		local character = localPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")

		if localPlayer:GetAttribute(attributeName) == p and humanoid and not (humanoid.Health <= 0) then
			if v.Locked then
				return
			end

			v.Locked = true
			Menu.acquire(v)
			ContextActionService:BindActionAtPriority("AbuseTrainingLiftMovement", function()
				return Enum.ContextActionResult.Sink
			end, false, 5000, table.unpack(Enum.PlayerActions:GetEnumItems()))
		else
			unlock() -- inferred equivalent call
		end
	end

	table.insert(v.Connections, localPlayer:GetAttributeChangedSignal(attributeName):Connect(refresh))
	table.insert(v.Connections, localPlayer.CharacterRemoving:Connect(unlock))
	table.insert(v.Connections, RunService.RenderStepped:Connect(function()
		refresh()
		local humanoid = v.Locked and localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")

		if humanoid then
			humanoid:Move(createVector(0, 0, 0), false)
			humanoid.Jump = false
		end
	end))
	v.Unlock = unlock
	refresh()
	return v
end

function CaptureInput.destroy(state)
	if not state or state.Destroyed then
		return
	end

	state.Destroyed = true
	state.Unlock()

	for _, connection in state.Connections do
		connection:Disconnect()
	end
end

return CaptureInput