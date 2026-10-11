local createVector = vector.create
local Players = game:GetService("Players")
local Targeting = require(script.Parent.Targeting)
local PersonalFind = require(script.Parent.PersonalFind)
return {
	sample = function(p, p2, p3, p4, callback)
		if PersonalFind.isObserving() then
			return nil
		end

		local character = Players.LocalPlayer.Character
		local head = character and character:FindFirstChild("Head")

		if not head then
			return nil
		end

		local v, position, v2

		if p4 then
			local v3
			v, v3 = callback()

			if not v3 then
				return nil
			end

			position = head.Position
			v2 = createVector(0, -1, 0)
		elseif p3 then
			v = Targeting.confirm(p3, true)
			local currentCamera = workspace.CurrentCamera

			if v and currentCamera then
				position = currentCamera.CFrame.Position
				v2 = v.Position - position
			else
				return nil
			end
		else
			v, v2, position = Targeting.get(p, p2, true)
		end

		if v and PersonalFind.owns(v.Instance) then
			return nil, v, true
		end

		if v and v.Instance:GetAttribute("MineBoundary") then
			return nil, v
		end

		if not position or not v2 or v2.Magnitude < 0.01 then
			return nil
		end

		local v3 = {
			Origin = position,
			Direction = v2.Unit,
			Mode = not p4 and "Aim" or v and v.Instance:GetAttribute("FindKind") and "Find" or "Down",
			Selected = 0
		}
		local selected

		if p4 and v and v.Instance:GetAttribute("FindKind") then
			selected = v.Instance
		end

		v3.Selected = selected
		return v3, v
	end
}