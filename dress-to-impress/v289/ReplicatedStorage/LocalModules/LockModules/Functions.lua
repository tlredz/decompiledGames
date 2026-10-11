return {
	getHover = function(_, p, p2)
		local hit = p.Hit
		local position = workspace.CurrentCamera.CFrame.Position
		local unit = (hit.Position - position).Unit
		local raycastResult = workspace:Raycast(workspace.CurrentCamera.CFrame.Position, unit * 500, p2)

		if raycastResult then
			return raycastResult.Instance, raycastResult.Position, raycastResult.Normal
		end
	end
}