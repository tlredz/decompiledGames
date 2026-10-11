local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")
local Buttons = workspace:WaitForChild("Buttons")
local LocalPlayer = Players.LocalPlayer
local hud = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("HUD", 20)
local Events = ReplicatedStorage:WaitForChild("Events", 20)

local function CanInteract()
	if UserInputService:GetLastInputType() ~= Enum.UserInputType.Touch then
		return true
	end

	local character = LocalPlayer.Character

	if not character then
		return true
	end

	local humanoid = character:FindFirstChildWhichIsA("Humanoid")
	return not humanoid or not (humanoid.MoveDirection.Magnitude > 0.5)
end

local function handleChristmasProducts()
	task.spawn(function()
		for _, child in Buttons:GetChildren() do
			if child.Name ~= "ChristmasProduct" then
				continue
			end

			local billboardPart = child:FindFirstChild("BillboardPart")

			if not billboardPart then
				continue
			end

			local billboardGui = billboardPart:FindFirstChildWhichIsA("BillboardGui")

			if not billboardGui then
				continue
			end

			local robux = billboardGui:FindFirstChild("robux")

			if robux then
				robux.Text = "" .. (MarketplaceService:GetProductInfo(child:GetAttribute("Id"), Enum.InfoType.GamePass).PriceInRobux or "29")
			end
		end
	end)
end

return {
	Init = function()
		task.spawn(function()
			for _, child in Buttons:GetChildren() do
				if child.Name ~= "ChristmasProduct" then
					continue
				end

				local billboardPart = child:FindFirstChild("BillboardPart")

				if not billboardPart then
					continue
				end

				local billboardGui = billboardPart:FindFirstChildWhichIsA("BillboardGui")

				if not billboardGui then
					continue
				end

				local robux = billboardGui:FindFirstChild("robux")

				if robux then
					robux.Text = "" .. (MarketplaceService:GetProductInfo(
						child:GetAttribute("Id"),
						Enum.InfoType.GamePass
					).PriceInRobux or "29")
				end
			end
		end)

		for _, button in ipairs(hud:GetDescendants()) do
			if not (button:IsA("TextButton") or button:IsA("ImageButton")) then
				continue
			end

			local v = button
			button.MouseButton1Down:Connect(function()
				if v:GetAttribute("DevProductId") then
					task.spawn(function()
						local playerValues = LocalPlayer:WaitForChild("PlayerValues")

						if
							not playerValues
							or v:GetAttribute("DevProductId") == 3536708438 and playerValues:FindFirstChild("Valentine")
						then
							return
						end

						Events:WaitForChild("DeveloperProduct"):FireServer(v:GetAttribute("DevProductId"))
					end)
				elseif v:GetAttribute("GamepassName") then
					Events:WaitForChild("RequestGamepass"):FireServer(v:GetAttribute("GamepassName"))
				end
			end)
		end

		task.spawn(function()
			while true do
				task.wait(60)
				task.spawn(function()
					for _, child in Buttons:GetChildren() do
						if child.Name ~= "ChristmasProduct" then
							continue
						end

						local billboardPart = child:FindFirstChild("BillboardPart")

						if not billboardPart then
							continue
						end

						local billboardGui = billboardPart:FindFirstChildWhichIsA("BillboardGui")

						if not billboardGui then
							continue
						end

						local robux = billboardGui:FindFirstChild("robux")

						if robux then
							robux.Text = "" .. (MarketplaceService:GetProductInfo(
								child:GetAttribute("Id"),
								Enum.InfoType.GamePass
							).PriceInRobux or "29")
						end
					end
				end)
			end
		end)
	end
}