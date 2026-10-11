local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/Fusion")
local children = module.Children
local peek = module.peek
local BossController = {}
local v = {}
local scope = nil
local parent = nil

function BossController._GetTopScope()
	if scope then
		return scope
	end

	scope = module.scoped(module)
	local parent2 = scope:Value(nil)
	task.spawn(function()
		parent2:set(Players.LocalPlayer:WaitForChild("PlayerGui"))
	end)
	parent = scope:New("Frame")({
		Size = UDim2.new(0.5, 0, 0.3, 0),
		Position = UDim2.new(0.5, 0, 0.01, 0),
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
		[children] = {
			scope:New("UIAspectRatioConstraint")({ AspectRatio = 4 }),
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				Padding = UDim.new(0.025, 0)
			})
		}
	})
	scope:New("ScreenGui")({
		Name = "BossUI",
		Parent = parent2,
		[children] = { parent }
	})
	return scope
end

function BossController._BossAdded(instance)
	BossController._GetTopScope()
	local connections = scope:innerScope()
	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	local value = connections:Value(instance:GetAttribute("MaxHealth") or 100)
	local value2 = connections:Value(instance:GetAttribute("Health") or 100)
	local text = connections:Value(instance:GetAttribute("BossName") or instance.Name)

	if humanoid then
		value2:set(humanoid.Health)
		value:set(humanoid.MaxHealth)
		table.insert(connections, humanoid.HealthChanged:Connect(function(p: number)
			value2:set(p)
			value:set(humanoid.MaxHealth)
		end))
	else
		table.insert(connections, instance:GetAttributeChangedSignal("Health"):Connect(function()
			value2:set(instance:GetAttribute("Health") or 100)
		end))
		table.insert(connections, instance:GetAttributeChangedSignal("MaxHealth"):Connect(function()
			value:set(instance:GetAttribute("MaxHealth") or 100)
		end))
	end

	table.insert(connections, instance:GetAttributeChangedSignal("BossName"):Connect(function()
		text:set(instance:GetAttribute("BossName") or instance.Name)
	end))
	connections:New("Frame")({
		Parent = parent,
		Size = UDim2.new(1, 0, 0.3, 0),
		BackgroundTransparency = 1,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		[children] = {
			connections:New("TextLabel")({
				Size = UDim2.new(1, 0, 0.6, 0),
				Position = UDim2.new(0.5, 0, 0, 0),
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundTransparency = 1,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				Font = Enum.Font.SourceSansBold,
				TextScaled = true,
				Text = text,
				TextStrokeTransparency = 0.25
			}),
			connections:New("Frame")({
				Size = UDim2.new(1, 0, 0.4, 0),
				Position = UDim2.new(0, 0, 0.6, 0),
				BackgroundTransparency = 0.65,
				BackgroundColor3 = Color3.new(0, 0, 0),
				[children] = {
					connections:New("UICorner")({ CornerRadius = UDim.new(0, 4) }),
					connections:New("Frame")({
						Size = UDim2.new(1, -6, 1, -6),
						Position = UDim2.new(0.5, 0, 0.5, 0),
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						[children] = { connections:New("Frame")({
								Size = connections:Computed(function(use)
									local v2 = use(value)

									if v2 <= 0 then
										return UDim2.new(0, 0, 1, 0)
									end

									return UDim2.new(math.max(use(value2) / v2, 0), 0, 1, 0)
								end),
								BackgroundColor3 = Color3.fromRGB(255, 0, 0),
								BorderSizePixel = 0,
								[children] = { connections:New("UICorner")({
										CornerRadius = UDim.new(0, 4)
									}) }
							}) }
					})
				}
			})
		}
	})
	v[instance] = { scope = connections }
end

function BossController._BossRemoved(p)
	if v[p] then
		v[p].scope:doCleanup()
		v[p] = nil
	end

	if next(v) == nil and scope then
		scope:doCleanup()
		scope = nil
		parent = nil
	end
end

CollectionService:GetInstanceAddedSignal("Boss"):Connect(BossController._BossAdded)
CollectionService:GetInstanceRemovedSignal("Boss"):Connect(BossController._BossRemoved)

for _, v2 in CollectionService:GetTagged("Boss") do
	BossController._BossAdded(v2)
end

return BossController