local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
assert(LocalPlayer, "JumpButton must only be required on the client.")
local v = nil
local v2 = true
local v3 = false
local lastTime = nil
local bindableEvent = Instance.new("BindableEvent")
local bindableEvent2 = Instance.new("BindableEvent")
RunService:BindToRenderStep("JumpButtonRunner", Enum.RenderPriority.Input.Value + 1, function()
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildWhichIsA("Humanoid")

	if humanoid then
		local jump = humanoid.Jump

		if jump ~= v3 then
			v3 = jump

			if jump then
				lastTime = os.clock()
				bindableEvent:Fire()
			else
				lastTime = nil
				bindableEvent2:Fire()
			end
		end
	end
end)
local JumpUtil = {
	OnPress = bindableEvent.Event,
	OnRelease = bindableEvent2.Event,
	setDefaultBufferDuration = function(p: number?)
		v = p
	end,
	setAutoKillOnJump = function(flag: boolean)
		v2 = flag
	end,
	isPressed = function()
		return v3
	end,
	killBuffer = function()
		lastTime = nil
	end,
	peekBufferStart = function()
		return lastTime
	end
}

function JumpUtil.useBufferStart()
	local v4 = lastTime
	JumpUtil.killBuffer()
	return v4
end

function JumpUtil.peekIsBuffered()
	return not not lastTime and (not v or os.clock() - lastTime <= v)
end

function JumpUtil.useIsBuffered()
	local v4 = JumpUtil.peekIsBuffered()
	JumpUtil.killBuffer()
	return v4
end

local connection = nil

local function onCharacterAdded(character) -- 1 equivalent call inferred from this helper
	if not character then
		return
	end

	if connection then
		connection:Disconnect()
		connection = nil
	end

	local childAddedConnection = nil
	childAddedConnection = character.ChildAdded:Connect(function(humanoid)
		if humanoid:IsA("Humanoid") and childAddedConnection then
			childAddedConnection:Disconnect()

			if connection == childAddedConnection then
				connection = nil
			end

			childAddedConnection = nil
			humanoid.Jumping:Connect(function(flag: boolean)
				if flag and v2 then
					JumpUtil.killBuffer()
				end
			end)
		end
	end)
	connection = childAddedConnection
end

LocalPlayer.CharacterAdded:Connect(onCharacterAdded)
onCharacterAdded(LocalPlayer.Character) -- inferred equivalent call
table.freeze(JumpUtil)
return JumpUtil