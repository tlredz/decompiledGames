local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local AdminShovelConfig = require(Shared.AdminShovelConfig)
local ShovelCatalog = require(Shared.ShovelCatalog)
local ProgressionConfig = require(Shared.ProgressionConfig)
local ProductPrices = require(script.Parent.Parent.ProductPrices)
local WorldLabel = require(script.Parent.Parent.UI.WorldLabel)
local IconRow = require(script.Parent.Parent.StarterPack.IconRow)
local Theme = require(script.Parent.Parent.UI.Theme)
local Billboard = {}

function Billboard.create(prompt)
	local gui = WorldLabel.create({
		Name = "AdminShovelLabel",
		Adornee = prompt.Parent,
		Enabled = true,
		Offset = createVector(0, 8.2, 0),
		MaxDistance = 85,
		Lines = {
			{ Name = "Title", Text = "ADMIN SHOVEL", Color = Color3.fromRGB(255, 227, 115) },
			{ Name = "MultiplierPlaceholder", Text = "" },
			{ Name = "EquipStatus", Text = "Unequipped", Color = Color3.fromRGB(102, 255, 68) }
		}
	})
	gui.AlwaysOnTop = false
	gui.Size = UDim2.fromScale(10.5, 3.4)
	gui.MultiplierPlaceholder:Destroy()
	IconRow.create(gui, {
		Name = "Multiplier",
		Icon = ProgressionConfig.PowerIcon,
		Text = `{AdminShovelConfig.Multiplier}x`,
		Position = UDim2.fromScale(0, 1 / 3),
		Size = UDim2.fromScale(1, 1 / 3),
		Font = Enum.Font.FredokaOne,
		Color = Color3.fromRGB(64, 255, 0),
		StrokeColor = Color3.new(0, 0, 0)
	})
	gui.EquipStatus.Visible = false
	local uiStroke = gui.EquipStatus:FindFirstChildOfClass("UIStroke")
	uiStroke.Color = Color3.new(0, 0, 0)
	return {
		Gui = gui,
		Prompt = prompt,
		Price = IconRow.create(gui, {
			Name = "Price",
			Icon = Theme.Assets.Robux,
			Text = "...",
			Position = UDim2.fromScale(0, 2 / 3),
			Size = UDim2.fromScale(1, 1 / 3),
			Font = Enum.Font.FredokaOne,
			Color = Color3.fromRGB(255, 246, 210),
			StrokeColor = Color3.fromRGB(20, 17, 25)
		}),
		Status = gui.EquipStatus
	}
end

function Billboard.refresh(data, instance)
	local v = ProductPrices.get(AdminShovelConfig.Product)
	local adminShovelOwned = instance:GetAttribute("AdminShovelOwned") == true
	local v2 = adminShovelOwned
		and instance:GetAttribute("ShovelLevel") == ShovelCatalog.index(AdminShovelConfig.ShovelId)
	data.Price:SetText(not v and "..." or tostring(v))
	local root = data.Price.Root
	local status = data.Status
	root.Visible = not adminShovelOwned
	status.Visible = adminShovelOwned
	data.Status.Text = v2 and "Equipped" or "Unequipped"
	data.Prompt.ActionText = adminShovelOwned and "Equip" or "Buy"
	data.Prompt.Enabled = instance:GetAttribute("CurrenciesReady") == true
end

return Billboard