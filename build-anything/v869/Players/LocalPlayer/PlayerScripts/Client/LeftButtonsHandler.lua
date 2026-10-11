local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local LocalPlayer = Players.LocalPlayer
local hud = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("HUD", 20)
local shop = hud:WaitForChild("Shop", 20)
local trolls = hud:WaitForChild("Trolls", 20)
local blockPacks = hud:WaitForChild("BlockPacks", 20)
local leftButtons = hud:WaitForChild("LeftButtons", 20)
local hide = leftButtons:WaitForChild("Hide", 20)
local unhide = hud:WaitForChild("Unhide", 20)
local Quad = Enum.EasingStyle.Quad
local Out = Enum.EasingDirection.Out
local flag = false
local position = leftButtons.Position
local udim = UDim2.new(-0.1, 0, position.Y.Scale, position.Y.Offset)

local function CanInteract() -- 2 equivalent calls inferred from this helper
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

local function tweenObject(leftButtons2, position2)
	local tween = TweenService:Create(leftButtons2, TweenInfo.new(0.3, Quad, Out), {
		Position = position2
	})
	tween:Play()
	return tween
end

local function handleHiding() -- 2 equivalent calls inferred from this helper
	if flag then
		flag = false
		unhide.Visible = false
		tweenObject(leftButtons, position)
	else
		flag = true
		unhide.Visible = true
		tweenObject(leftButtons, udim)
	end
end

local function loadPriceLabels()
	task.spawn(function()
		for _, button in pairs(blockPacks:GetDescendants()) do
			if not (button:IsA("TextButton") or button:IsA("ImageButton")) then
				continue
			end

			if button:GetAttribute("GamepassName") then
				local textLabel = button:FindFirstChildWhichIsA("TextLabel")
				textLabel.Text = "" .. (MarketplaceService:GetProductInfo(
					button:GetAttribute("Id"),
					Enum.InfoType.GamePass
				).PriceInRobux or " ???")
			elseif button:GetAttribute("DevProductId") then
				local textLabel = button:FindFirstChildWhichIsA("TextLabel")
				textLabel.Text = "" .. (MarketplaceService:GetProductInfo(
					button:GetAttribute("DevProductId"),
					Enum.InfoType.Product
				).PriceInRobux or " ???")
			end
		end

		for _, button in pairs(shop:GetDescendants()) do
			if not ((button:IsA("TextButton") or button:IsA("ImageButton")) and button:GetAttribute("GamepassName") and button:GetAttribute("Id")) then
				continue
			end

			local textLabel = button:FindFirstChildWhichIsA("TextLabel")
			textLabel.Text = "" .. (MarketplaceService:GetProductInfo(
				button:GetAttribute("Id"),
				Enum.InfoType.GamePass
			).PriceInRobux or " ???")
		end

		for _, button in pairs(trolls:GetDescendants()) do
			if not ((button:IsA("TextButton") or button:IsA("ImageButton")) and button:GetAttribute("DevProductId")) then
				continue
			end

			local textLabel = button:FindFirstChildWhichIsA("TextLabel")
			textLabel.Text = "" .. (MarketplaceService:GetProductInfo(
				button:GetAttribute("DevProductId"),
				Enum.InfoType.Product
			).PriceInRobux or " ???")
		end
	end)
end

return {
	Init = function()
		hide.MouseButton1Down:Connect(function()
			if not CanInteract() then -- inferred equivalent call
				return
			end

			if not flag then
				handleHiding() -- inferred equivalent call
			end
		end)
		unhide.MouseButton1Down:Connect(function()
			if not CanInteract() then -- inferred equivalent call
				return
			end

			if flag then
				handleHiding() -- inferred equivalent call
			end
		end)
		task.spawn(function()
			for _, button in pairs(blockPacks:GetDescendants()) do
				if not (button:IsA("TextButton") or button:IsA("ImageButton")) then
					continue
				end

				if button:GetAttribute("GamepassName") then
					local textLabel = button:FindFirstChildWhichIsA("TextLabel")
					textLabel.Text = "" .. (MarketplaceService:GetProductInfo(
						button:GetAttribute("Id"),
						Enum.InfoType.GamePass
					).PriceInRobux or " ???")
				elseif button:GetAttribute("DevProductId") then
					local textLabel = button:FindFirstChildWhichIsA("TextLabel")
					textLabel.Text = "" .. (MarketplaceService:GetProductInfo(
						button:GetAttribute("DevProductId"),
						Enum.InfoType.Product
					).PriceInRobux or " ???")
				end
			end

			for _, button in pairs(shop:GetDescendants()) do
				if not ((button:IsA("TextButton") or button:IsA("ImageButton")) and button:GetAttribute("GamepassName") and button:GetAttribute("Id")) then
					continue
				end

				local textLabel = button:FindFirstChildWhichIsA("TextLabel")
				textLabel.Text = "" .. (MarketplaceService:GetProductInfo(
					button:GetAttribute("Id"),
					Enum.InfoType.GamePass
				).PriceInRobux or " ???")
			end

			for _, button in pairs(trolls:GetDescendants()) do
				if not ((button:IsA("TextButton") or button:IsA("ImageButton")) and button:GetAttribute("DevProductId")) then
					continue
				end

				local textLabel = button:FindFirstChildWhichIsA("TextLabel")
				textLabel.Text = "" .. (MarketplaceService:GetProductInfo(
					button:GetAttribute("DevProductId"),
					Enum.InfoType.Product
				).PriceInRobux or " ???")
			end
		end)
		blockPacks:GetPropertyChangedSignal("Visible"):Connect(function()
			if blockPacks.Visible == true then
				for _, button in pairs(blockPacks:GetDescendants()) do
					if not (button:IsA("TextButton") or button:IsA("ImageButton")) then
						continue
					end

					if button:GetAttribute("GamepassName") then
						local textLabel = button:FindFirstChildWhichIsA("TextLabel")
						textLabel.Text = "" .. (MarketplaceService:GetProductInfo(
							button:GetAttribute("Id"),
							Enum.InfoType.GamePass
						).PriceInRobux or " ???")
					elseif button:GetAttribute("DevProductId") then
						local textLabel = button:FindFirstChildWhichIsA("TextLabel")
						textLabel.Text = "" .. (MarketplaceService:GetProductInfo(
							button:GetAttribute("DevProductId"),
							Enum.InfoType.Product
						).PriceInRobux or " ???")
					end
				end
			end
		end)
		shop:GetPropertyChangedSignal("Visible"):Connect(function()
			if shop.Visible == true then
				for _, button in pairs(shop:GetDescendants()) do
					if not ((button:IsA("TextButton") or button:IsA("ImageButton")) and button:GetAttribute("GamepassName") and button:GetAttribute("Id")) then
						continue
					end

					local textLabel = button:FindFirstChildWhichIsA("TextLabel")
					textLabel.Text = "" .. (MarketplaceService:GetProductInfo(
						button:GetAttribute("Id"),
						Enum.InfoType.GamePass
					).PriceInRobux or " ???")
				end
			end
		end)
		trolls:GetPropertyChangedSignal("Visible"):Connect(function()
			if trolls.Visible == true then
				for _, button in pairs(trolls:GetDescendants()) do
					if not ((button:IsA("TextButton") or button:IsA("ImageButton")) and button:GetAttribute("DevProductId")) then
						continue
					end

					local textLabel = button:FindFirstChildWhichIsA("TextLabel")
					textLabel.Text = "" .. (MarketplaceService:GetProductInfo(
						button:GetAttribute("DevProductId"),
						Enum.InfoType.Product
					).PriceInRobux or " ???")
				end
			end
		end)
	end
}