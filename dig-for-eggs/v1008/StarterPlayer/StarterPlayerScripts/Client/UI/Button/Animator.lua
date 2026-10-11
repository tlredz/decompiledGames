local TweenService = game:GetService("TweenService")
local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
require(script.Parent:WaitForChild("View"))
local Animator = {}
Animator.__index = Animator

local function tween(data, p: string, p2, p3, items)
	local tween2 = data.Tweens[p]
	local goal = data.Goals[p]
	local v = goal ~= nil

	for k, item in items do
		if not (not goal or goal[k] ~= item) then
			continue
		end

		v = false
		break
	end

	if
		tween2
		and v
		and (tween2.PlaybackState == Enum.PlaybackState.Playing or tween2.PlaybackState == Enum.PlaybackState.Delayed)
	then
		return
	end

	if tween2 then
		tween2:Cancel()
		tween2:Destroy()
		data.Tweens[p] = nil
	end

	data.Goals[p] = items
	local v2 = false

	for k, item in items do
		local v3 = p2[k]
		local v4

		if v3 == item then
			v4 = true
		elseif type(v3) == "number" and type(item) == "number" then
			v4 = math.abs(v3 - item) <= 1e-6
		else
			v4 = false
		end

		if v4 then
			continue
		end

		v2 = true
		break
	end

	if not v2 then
		return
	end

	if data.Initialized then
		local tween3 = TweenService:Create(p2, p3, items)
		data.Tweens[p] = tween3
		tween3:Play()
	else
		for k, item in items do
			p2[k] = item
		end
	end
end

function Animator.new(refs)
	return (setmetatable({
		Refs = refs,
		Tweens = {},
		Goals = {},
		Initialized = false,
		Destroyed = false
	}, Animator))
end

function Animator:SetState(data)
	if self.Destroyed then
		return
	end

	local refs = self.Refs
	local normalScale = Theme.Motion.NormalScale
	local color = Color3.new(1, 1, 1)
	local backgroundTransparency = 1
	local v = 0
	local studBaseTransparency = refs.StudBaseTransparency
	local udim = UDim2.fromScale(0.5, 0.57)
	local transparency = 1
	local flag = false

	if data.Enabled then
		if data.Loading then
			color = Color3.fromRGB(20, 28, 34)
			backgroundTransparency = 0.76

			if data.Focused then
				transparency = 0.16
			else
				transparency = 1
			end
		elseif data.Pressed then
			normalScale = Theme.Motion.PressedScale
			color = Color3.fromRGB(13, 19, 23)
			udim = UDim2.fromScale(0.5, 0.535)
			backgroundTransparency = 0.72
		elseif data.Hovered or data.Focused then
			if data.Focused then
				normalScale = Theme.Motion.FocusScale
			else
				normalScale = Theme.Motion.HoverScale
			end

			color = Color3.new(1, 1, 1)
			flag = true
			backgroundTransparency = 0.88
		end
	else
		color = Color3.fromRGB(62, 62, 68)
		studBaseTransparency = math.min(1, refs.StudBaseTransparency + 0.22)
		backgroundTransparency = 0
		v = 0.34
	end

	if data.Locked and data.Enabled and not data.Loading then
		color = Color3.fromRGB(26, 31, 35)
		backgroundTransparency = math.min(backgroundTransparency, 0.78)
	end

	if data.Focused or data.Toggled then
		transparency = data.Focused and 0.08 or 0.2
	end

	local v2

	if flag then
		v2 = Theme.Motion.Settle
	else
		v2 = Theme.Motion.Quick
	end

	tween(self, "Scale", refs.Scale, v2, { Scale = normalScale })
	tween(self, "Overlay", refs.StateOverlay, Theme.Motion.Quick, {
		BackgroundColor3 = color,
		BackgroundTransparency = backgroundTransparency
	})
	tween(self, "Shadow", refs.Shadow, Theme.Motion.Quick, {
		Position = udim,
		BackgroundTransparency = data.Enabled and 0.2 or 0.46
	})
	tween(self, "Focus", refs.FocusStroke, Theme.Motion.Quick, {
		Transparency = transparency,
		Thickness = data.Focused and 0.052 or 0.045
	})
	tween(self, "Label", refs.Label, Theme.Motion.Quick, { TextTransparency = v })
	tween(self, "Icon", refs.Icon, Theme.Motion.Quick, { ImageTransparency = v })
	tween(self, "Glyph", refs.GamepadGlyph, Theme.Motion.Quick, {
		ImageTransparency = math.min(1, v + 0.08)
	})
	tween(self, "Stud", refs.Stud, Theme.Motion.Quick, { ImageTransparency = studBaseTransparency })
	self.Initialized = true
end

function Animator:Destroy()
	if self.Destroyed then
		return
	end

	self.Destroyed = true

	for _, tween2 in self.Tweens do
		tween2:Cancel()
		tween2:Destroy()
	end

	table.clear(self.Tweens)
	table.clear(self.Goals)
end

return Animator