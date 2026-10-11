local TweenService = game:GetService("TweenService")

local function pressInput(p)
	return p.UserInputType == Enum.UserInputType.MouseButton1
		or p.UserInputType == Enum.UserInputType.Touch
		or p.KeyCode == Enum.KeyCode.ButtonA
		or p.KeyCode == Enum.KeyCode.Return
		or p.KeyCode == Enum.KeyCode.Space
end

return {
	attach = function(data, visible)
		local v = {
			Owned = false,
			Hovered = false,
			Focused = false,
			Visible = visible,
			Tweens = {},
			Connections = {}
		}
		local v2 = nil
		local changedConnection = nil
		local flag = nil

		local function tween(p, p2, p3, p4, p5)
			local tween2 = v.Tweens[p]

			if tween2 then
				tween2:Cancel()
				tween2:Destroy()
			end

			local v3

			if p5 then
				v3 = Enum.EasingStyle.Back
			else
				v3 = Enum.EasingStyle.Quad
			end

			local v4 = TweenService:Create(p2, TweenInfo.new(p4, v3, Enum.EasingDirection.Out), p3)
			v.Tweens[p] = v4
			v4:Play()
		end

		local function refresh()
			if flag then
				return
			end

			local v3 = v.Visible() and not v.Owned
			local hovered = v3 and (v.Hovered or v.Focused)
			local v4 = v3 and v2 ~= nil
			tween("Scale", data.ArtScale, {
				Scale = v4 and 0.95 or hovered and 1.05 or 1
			}, v4 and 0.07 or 0.18, not v4)
			tween("Tilt", data.Artwork, {
				Rotation = v4 and -1 or hovered and 2 or 0
			}, 0.16, false)
			tween("Edge", data.Panel.HighlightStroke, {
				Transparency = hovered and 0.08 or 0.65,
				Thickness = hovered and 0.01 or 0.006
			}, 0.14, false)
		end

		local function release() -- 4 equivalent calls inferred from this helper
			if changedConnection then
				changedConnection:Disconnect()
				changedConnection = nil
			end

			if not v2 then
				return
			end

			v2 = nil
			refresh()
		end

		local function connect(object, p) -- 4 equivalent calls inferred from this helper
			table.insert(v.Connections, object:Connect(p))
		end

		local mouseEnter = data.Root.MouseEnter
		table.insert(v.Connections, mouseEnter:Connect(function()
			v.Hovered = true
			refresh()
		end))
		local mouseLeave = data.Root.MouseLeave
		table.insert(v.Connections, mouseLeave:Connect(function()
			v.Hovered = false
			refresh()
		end))
		local selectionGained = data.Button.Root.SelectionGained
		table.insert(v.Connections, selectionGained:Connect(function()
			v.Focused = true
			refresh()
		end))
		local selectionLost = data.Button.Root.SelectionLost

		local function fn()
			v.Focused = false
			release() -- inferred equivalent call
			refresh()
		end

		connect(selectionLost, fn) -- inferred equivalent call

		local function beginPress(p)
			if v.Owned or not (data.Button.Root.Interactable and v.Visible() and pressInput(p)) then
				return
			end

			release() -- inferred equivalent call
			v2 = p
			refresh()
			changedConnection = p.Changed:Connect(function(p2)
				if
					p2 == "UserInputState"
					and (p.UserInputState == Enum.UserInputState.End or p.UserInputState == Enum.UserInputState.Cancel)
				then
					release() -- inferred equivalent call
				end
			end)
		end

		for _, v3 in { data.Button.Root, data.Tile } do
			connect(v3.InputBegan, beginPress) -- inferred equivalent call
			local inputEnded = v3.InputEnded

			local function fn2(p)
				if v2 == p then
					release() -- inferred equivalent call
				end
			end

			connect(inputEnded, fn2) -- inferred equivalent call
		end

		function v:setOwned(owned)
			if self.Owned == owned then
				return
			end

			self.Owned = owned

			if owned then
				self:reset()
			else
				refresh()
			end
		end

		function v.enter(p)
			if flag or not p.Visible() then
				return
			end

			data.ArtScale.Scale = 0.88
			refresh()
		end

		function v:reset()
			if changedConnection then
				changedConnection:Disconnect()
				changedConnection = nil
			end

			v2 = nil
			self.Hovered = false
			self.Focused = false

			for k, tween2 in self.Tweens do
				tween2:Cancel()
				tween2:Destroy()
				self.Tweens[k] = nil
			end

			local artScale = data.ArtScale
			local artwork = data.Artwork
			artScale.Scale = 1
			artwork.Rotation = 0
			local highlightStroke = data.Panel.HighlightStroke
			local highlightStroke2 = data.Panel.HighlightStroke
			highlightStroke.Transparency = 0.65
			highlightStroke2.Thickness = 0.006
		end

		local destroying = data.Root.Destroying

		local function fn2()
			v:reset()
			flag = true

			for _, connection in v.Connections do
				connection:Disconnect()
			end
		end

		connect(destroying, fn2) -- inferred equivalent call
		return v
	end
}