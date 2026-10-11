local PlotConfig = require(script.Parent.PlotConfig)
local PlotUpgradeConfig = require(script.Parent.PlotUpgradeConfig)
local PlotPresence = {
	contains = function(player, instance)
		local character = player.Character
		local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")

		if
			not instance
			or not instance.Parent
			or not humanoidRootPart
			or not humanoid
			or humanoid.Health <= 0
			or instance:GetAttribute(PlotConfig.ClaimedUserIdAttribute) ~= player.UserId
		then
			return false
		end

		local attribute = instance:GetAttribute(PlotConfig.PlotFrameAttribute)
		local attribute2 = instance:GetAttribute(PlotConfig.SizeAttribute)

		if typeof(attribute) ~= "CFrame" or type(attribute2) ~= "number" then
			return false
		end

		local pointToObjectSpace = attribute:PointToObjectSpace(humanoidRootPart.Position)
		local bounds = PlotUpgradeConfig.bounds(attribute2)
		return math.abs(pointToObjectSpace.Y) < 12
			and pointToObjectSpace.X >= bounds.x0
			and pointToObjectSpace.X <= bounds.x1
			and pointToObjectSpace.Z >= bounds.z0
			and pointToObjectSpace.Z <= bounds.z1
	end
}

function PlotPresence.ownPlot(instance)
	local attribute = instance:GetAttribute(PlotConfig.AssignedPlotIndexAttribute)

	if type(attribute) ~= "number" then
		return false
	end

	local runtimeMap = workspace:FindFirstChild("RuntimeMap")
	local plots = runtimeMap and runtimeMap:FindFirstChild("Plots")
	return PlotPresence.contains(instance, plots and plots:FindFirstChild(string.format("Plot%02d", attribute)))
end

return PlotPresence