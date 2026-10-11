local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Fusion = require(Packages.Fusion)
local Hydrate = Fusion.Hydrate
local Cleanup = Fusion.Cleanup
local OnEvent = Fusion.OnEvent
local Observer = Fusion.Observer
local OnChange = Fusion.OnChange
return function(data)
	local scrollingFrame = data.scrollingFrame

	local function resizeCanvas()
		local uiGridStyleLayout = scrollingFrame:FindFirstChildWhichIsA("UIGridStyleLayout")
			or scrollingFrame:FindFirstChildWhichIsA("UIListLayout")

		if not uiGridStyleLayout then
			return
		end

		local v = 0
		local v2 = 0
		local count = 0

		if uiGridStyleLayout:IsA("UIListLayout") then
			local fillDirection = data.fillDirection or uiGridStyleLayout.FillDirection

			for _, guiObject in scrollingFrame:GetChildren() do
				if not guiObject:IsA("GuiObject") or data.blacklist and table.find(data.blacklist, guiObject) then
					continue
				end

				if not (not data.whitelist or table.find(data.whitelist, guiObject)) then
					continue
				end

				if fillDirection == Enum.FillDirection.Vertical then
					v2 += guiObject.AbsoluteSize.Y
				else
					v += guiObject.AbsoluteSize.X
				end

				count += 1
			end

			if fillDirection == Enum.FillDirection.Vertical then
				v2 += count * uiGridStyleLayout.Padding.Offset
			else
				v += count * uiGridStyleLayout.Padding.Offset
			end
		elseif uiGridStyleLayout:IsA("UIGridLayout") then
			local absoluteCellSize = uiGridStyleLayout.AbsoluteCellSize
			local x = uiGridStyleLayout.AbsoluteCellCount.X
			local y = uiGridStyleLayout.AbsoluteCellCount.Y
			v = x * absoluteCellSize.X + x * uiGridStyleLayout.CellPadding.X.Offset
			v2 = y * absoluteCellSize.Y + y * uiGridStyleLayout.CellPadding.Y.Offset
		end

		local uiPadding = scrollingFrame:FindFirstChildOfClass("UIPadding")

		if uiPadding then
			v2 += uiPadding.PaddingTop.Offset + uiPadding.PaddingBottom.Offset + 5
			v += uiPadding.PaddingLeft.Offset + uiPadding.PaddingRight.Offset
		end

		local v3 = data.scaleRatio and data.scaleRatio:get() or 1
		scrollingFrame.CanvasSize = UDim2.fromOffset(v / v3, v2)
	end

	local connections = {}
	local uiGridStyleLayout = scrollingFrame:FindFirstChildWhichIsA("UIGridStyleLayout")
		or scrollingFrame:FindFirstChildWhichIsA("UIListLayout")

	if uiGridStyleLayout then
		table.insert(
			connections,
			uiGridStyleLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(resizeCanvas)
		)
	end

	local v

	if data.scaleRatio then
		v = Observer(data.scaleRatio):onChange(function()
			resizeCanvas()
		end)
	else
		v = nil
	end

	resizeCanvas()
	return Hydrate(scrollingFrame)({
		[Cleanup] = function()
			for _, connection in connections do
				connection:Disconnect()
			end

			if v then
				v()
			end
		end,
		[OnEvent("ChildAdded")] = resizeCanvas,
		[OnEvent("ChildRemoved")] = resizeCanvas,
		[OnChange("AbsoluteWindowSize")] = resizeCanvas
	})
end