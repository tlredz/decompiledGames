local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local VRService = game:GetService("VRService")
local Audio = require(script.Parent.Parent.Audio)
return {
	play = function(object, callback)
		local root = object.Root

		if not root.Parent then
			callback(false)
			return
		end

		local rotation = root.Rotation
		local uiScale = Instance.new("UIScale")
		uiScale.Name = "RebirthChargeScale"
		uiScale.Scale = 1
		uiScale.Parent = root
		object:SetEnabled(true)
		object:SetLoading(true)
		Audio.play("RebirthCharge", { Source = root })
		local total = 0
		local flag = false
		local renderSteppedConnection = nil
		local destroyingConnection = nil

		local function finish(p, p2)
			if flag then
				return
			end

			flag = true

			if renderSteppedConnection then
				renderSteppedConnection:Disconnect()
			end

			if destroyingConnection then
				destroyingConnection:Disconnect()
			end

			if not p2 and root.Parent then
				root.Rotation = rotation
				uiScale:Destroy()
				object:SetLoading(false)
				object:SetEnabled(false)
			end

			callback(p and root.Parent ~= nil)
		end

		destroyingConnection = root.Destroying:Connect(function()
			if flag then
				return
			end

			flag = true

			if renderSteppedConnection then
				renderSteppedConnection:Disconnect()
			end

			if destroyingConnection then
				destroyingConnection:Disconnect()
			end

			callback(false)
		end)
		renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
			total += dt
			local v = math.clamp(total / 0.42, 0, 1)

			if GuiService.ReducedMotionEnabled or VRService.VREnabled then
				local v2 = root
				uiScale.Scale = 1
				v2.Rotation = rotation
			else
				uiScale.Scale = (1 - (1 - v) ^ 2) * 0.1 + 1
				root.Rotation = rotation + math.sin(total * 65) * 2.5 * v
			end
		end)
		task.delay(0.42, function()
			finish(true, false)
		end)
	end
}