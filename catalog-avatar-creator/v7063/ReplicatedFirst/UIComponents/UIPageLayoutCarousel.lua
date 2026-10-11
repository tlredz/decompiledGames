local CollectionService = game:GetService("CollectionService")
game:GetService("TweenService")

local function GetClosestVisibleObjectAtPosition(p, pageHolder, p2)
	local v = 1e999
	local v2 = nil

	for _, guiObject in pairs(pageHolder:GetChildren()) do
		if not guiObject:IsA("GuiObject") then
			continue
		end

		local v3 = math.abs(p - guiObject.AbsolutePosition.X)

		if
			not (v3 <= v)
			or p2
			and (p2.Max and guiObject.AbsolutePosition.X > p2.Max or p2.Min and guiObject.AbsolutePosition.X < p2.Min)
		then
			continue
		end

		v2 = guiObject
		v = v3
	end

	return v2
end

local function GetNumItemsThatAreFullyVisibleInDisplayArea(instance)
	local count = 0

	for _, guiObject in pairs(instance.DisplayArea.PageHolder:GetChildren()) do
		if not (guiObject:IsA("GuiObject") and guiObject.AbsolutePosition.X >= instance.DisplayArea.AbsolutePosition.X) then
			continue
		end

		if not (guiObject.AbsolutePosition.X + guiObject.AbsoluteSize.X <= instance.DisplayArea.AbsolutePosition.X + instance.DisplayArea.AbsoluteSize.X) then
			continue
		end

		count += 1
	end

	return count
end

function SetupCarousel(instance)
	local displayArea = instance:WaitForChild("DisplayArea")
	local pageHolder = displayArea:WaitForChild("PageHolder")
	local uiPageLayout = pageHolder:WaitForChild("UIPageLayout")
	local nextNode = instance:WaitForChild("Next")
	local previous = instance:WaitForChild("Previous")

	local function Next()
		local closestVisibleObjectAtPosition = GetClosestVisibleObjectAtPosition(
			displayArea.AbsolutePosition.X + displayArea.AbsoluteSize.X,
			pageHolder,
			{
				Max = displayArea.AbsolutePosition.X + displayArea.AbsoluteSize.X
			}
		)

		if
			closestVisibleObjectAtPosition
			and closestVisibleObjectAtPosition.AbsolutePosition.X + closestVisibleObjectAtPosition.AbsoluteSize.X < displayArea.AbsolutePosition.X + displayArea.AbsoluteSize.X * 0.95
		then
			return
		end

		if closestVisibleObjectAtPosition then
			uiPageLayout:JumpTo(closestVisibleObjectAtPosition)
			local closestVisibleObjectAtPosition2 = GetClosestVisibleObjectAtPosition(1e999, pageHolder)
			local v = closestVisibleObjectAtPosition2.AbsolutePosition.X - closestVisibleObjectAtPosition.AbsolutePosition.X

			if displayArea.AbsolutePosition.X + v + closestVisibleObjectAtPosition2.AbsoluteSize.X < displayArea.AbsolutePosition.X + displayArea.AbsoluteSize.X * 0.95 then
				instance:SetAttribute("EndReached", true)
			else
				instance:SetAttribute("EndReached", nil)
			end
		end
	end

	local function Previous()
		local closestVisibleObjectAtPosition = GetClosestVisibleObjectAtPosition(
			displayArea.AbsolutePosition.X - displayArea.AbsoluteSize.X,
			pageHolder,
			{
				Min = displayArea.AbsolutePosition.X - displayArea.AbsoluteSize.X
			}
		)

		if closestVisibleObjectAtPosition then
			if closestVisibleObjectAtPosition ~= uiPageLayout.CurrentPage then
				uiPageLayout:JumpTo(closestVisibleObjectAtPosition)
			elseif uiPageLayout.Circular then
				for _ = 1, GetNumItemsThatAreFullyVisibleInDisplayArea(instance) do
					uiPageLayout:Previous()
				end
			end
		end
	end

	nextNode.Activated:Connect(Next)
	previous.Activated:Connect(Previous)
end

CollectionService:GetInstanceAddedSignal("UIPageLayoutCarousel"):Connect(SetupCarousel)

for _, v in pairs(CollectionService:GetTagged("UIPageLayoutCarousel")) do
	SetupCarousel(v)
end