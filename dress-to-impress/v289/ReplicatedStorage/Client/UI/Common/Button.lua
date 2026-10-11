local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Sound = require(ReplicatedStorage.Utilities.Sound)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local Hydrate = Fusion.Hydrate
local New = Fusion.New
local Children = Fusion.Children
local value = Fusion.Value
local Cleanup = Fusion.Cleanup
local OnEvent = Fusion.OnEvent
return function(instance, p)
	local v = Janitor.new()
	local v2 = value(false)
	local v3 = value(false)
	local v4 = {}
	local computed = Fusion.Computed(function()
		if v3:get() then
			return 0.9
		end

		if v2:get() then
			return 1.1
		end

		return 1
	end)
	local spring = Fusion.Spring(computed, 20, 0.7)
	local uiScale = instance:FindFirstChildOfClass("UIScale")

	if p.resizeOnInteraction then
		if uiScale then
			Hydrate(uiScale)({ Scale = spring })
		else
			table.insert(v4, New("UIScale")({ Scale = spring }))
		end
	end

	return Hydrate(instance)({
		[Children] = v4,
		[Cleanup] = function()
			v:Destroy()
		end,
		[OnEvent("MouseEnter")] = function()
			v2:set(true)
		end,
		[OnEvent("MouseLeave")] = function()
			v2:set(false)
		end,
		[OnEvent("InputBegan")] = function(p2)
			if
				p2.UserInputState == Enum.UserInputState.Begin
				and (p2.UserInputType == Enum.UserInputType.MouseButton1 or p2.UserInputType == Enum.UserInputType.Touch)
			then
				v3:set(true)
			end
		end,
		[OnEvent("InputEnded")] = function(p2)
			if
				p2.UserInputState == Enum.UserInputState.End
				and (p2.UserInputType == Enum.UserInputType.MouseButton1 or p2.UserInputType == Enum.UserInputType.Touch)
			then
				v3:set(false)
			end
		end,
		[OnEvent("Activated")] = function()
			Sound.byName("Click")({ Parent = workspace })

			if p.onActivated then
				p.onActivated()
			end
		end
	})
end