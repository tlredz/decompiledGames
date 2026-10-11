local parent = script.Parent.Parent
local Shared = parent.Parent.Shared
local hooks = parent.Hooks
local Util = require(parent.Util)
local Enums = require(parent.Enums)
local State = require(parent.State)
local React = require(Shared.React)
local useAuras = require(hooks.useAuras)
local useAuraData = require(hooks.useAuraData)
local useOwnership = require(hooks.useOwnership)
local components = parent.Components
local Button = require(components.Button)
local ItemTile = require(components.ItemTile)
local ItemPage = require(components.ItemPage)
local Confetti = require(components.Confetti)
local TextButton = require(components.TextButton)
local Auras = require(Shared.Auras)
local RunContext = require(Shared.RunContext)
local Players = game:GetService("Players")
local Marketplace = require(Shared.Marketplace)
local v = {
	"OOF!",
	"MISS!",
	"NOPE!",
	"SORRY!",
	"ALMOST!",
	"NO DICE!",
	"UNLUCKY!",
	"SO CLOSE!",
	"TRY AGAIN!",
	"NOT QUITE!"
}

local function RollForAuras(_)
	local v2 = React.useContext(State.Context)
	local status = v2.Status
	local v3 = v2.WindowState == Enums.WindowState.Compact
	local v4, v5 = useAuraData()
	local v6 = useAuras()
	local rollsPerDay = v5.RollsPerDay or 0
	local v7 = (v5.RollsWithProduct or 0) - rollsPerDay
	local v8 = {
		v6,
		(React.useMemo(function()
			local count = 0

			for _ in v4.Unlocks do
				count += 1
			end

			return count
		end, { v4.Unlocks }))
	}
	local v9 = React.useMemo(function()
		local v9 = {}
		local v10 = {}

		for _, v11 in v6 do
			if v4.Unlocks[v11.Name] then
				table.insert(v9, v11)
			else
				table.insert(v10, v11)
			end
		end

		table.sort(v9, function(a, b)
			return a.Chance < b.Chance
		end)
		local result = {}

		for _, v11 in v10 do
			table.insert(result, v11)
		end

		for _, v11 in v9 do
			table.insert(result, v11)
		end

		if #result >= 3 then
			return { result[1], result[2], result[3] }
		end

		return result
	end, v8)
	local ref = React.useRef(false)
	local ref2 = React.useRef(0)
	local count = 0
	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(nil)
	local children = {}
	local children2 = {}

	if not v3 then
		for k, v10 in v9 do
			local formatted = `Aura{k}`
			children2[formatted] = React.createElement(ItemTile, {
				[React.Tag] = "ofRollForAuras",
				LayoutOrder = k,
				Target = { Type = "AURA", Id = v10.Name },
				OverrideStrokeColor = v10.TitleColor
			})
		end
	end

	local v10 = useOwnership({
		{
			Id = v5.RollAssetId or 0,
			InfoType = Enum.InfoType.Asset
		},
		{
			Id = v5.RollGamePass or 0,
			InfoType = Enum.InfoType.GamePass
		}
	})
	local v11 = React.useState(function()
		local result = {}

		for _ = 1, 2 do
			local clone = table.clone(v)

			while #clone > 0 do
				local v11 = math.random(1, #clone)
				table.insert(result, assert((table.remove(clone, v11))))
			end
		end

		return result
	end)

	for i = -3.05, 1, 0.05 do
		local text = v11[(count - 1) % #v11 + 1]
		local richText

		if count % 20 == 1 then
			text = "AURA REVEAL!\n<font size=\"4\" weight=\"400\" color=\"#4E059E\">5% CHANCE</font>"
			richText = true
		else
			richText = false
		end

		local formatted = `Label_{count}`
		children[formatted] = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0, i * 20),
			BackgroundTransparency = 1
		}, {
			Text = React.createElement("TextLabel", {
				[React.Tag] = "AuraRollLabel",
				Text = text,
				RichText = richText,
				TextScaled = true,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, richText and 1.1 or 0.7),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5)
			})
		})
		count += 1
	end

	React.useEffect(function()
		local current = ref4.current

		if not current then
			return
		end

		local thread = task.spawn(function()
			while true do
				if v4.Rolls < 1 then
					local v12 = math.clamp(86400 - (os.time() - v4.LastRenew), 0, 86400)
					local v13 = math.floor(v12 / 3600)
					local v14 = math.floor(v12 % 3600 / 60)
					local v15 = v12 % 60
					current.Text = string.format(
						"<font size=\"4\" weight=\"600\">ROLLS RENEW IN:</font>\n<b>%02d:%02d:%02d</b>",
						v13,
						v14,
						v15
					)

					if v12 == 0 then
						Auras.RenewRolls()
					end
				end

				task.wait(1)
			end
		end)
		return function()
			task.cancel(thread)
		end
	end, { v4 })
	React.useEffect(function()
		if status ~= Enums.UserStatus.BoomboxPurchased then
			v2.SetWindowTab(Enums.WindowTab.Upsell)
		end
	end, { status })

	if status ~= Enums.UserStatus.BoomboxPurchased then
		return nil
	end

	local createElement = React.createElement
	local fragment = React.Fragment
	local v12 = {
		List = React.createElement("UIListLayout", {
			Padding = UDim.new(0, 10),
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center
		}),
		Padding = React.createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10),
			PaddingLeft = UDim.new(0, 10),
			PaddingTop = UDim.new(0, 10)
		}),
		View = 0
	}
	local createElement2 = React.createElement
	local v13 = { Size = UDim2.new(1, -16, 0, 0), Transparency = 1, LayoutOrder = -1 }
	local children3 = {
		List = React.createElement("UIListLayout", {
			Wraps = true,
			Padding = UDim.new(0.025, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalFlex = Enum.UIFlexAlignment.SpaceEvenly,
			HorizontalFlex = Enum.UIFlexAlignment.SpaceBetween,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Left
		}),
		SlotDisplay = React.createElement("Frame", {
			[React.Tag] = "AuraRollSlot",
			Size = UDim2.fromScale(v3 and 0.741 or 1, 0.206),
			SizeConstraint = Enum.SizeConstraint.RelativeXX,
			ClipsDescendants = true,
			LayoutOrder = 5
		}, {
			LeftWave = React.createElement("ImageLabel", {
				[React.Tag] = "AuraRollWave isLeft",
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(0.6, 0.3),
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0, 0.5),
				SizeConstraint = Enum.SizeConstraint.RelativeYY
			}),
			RightWave = React.createElement("ImageLabel", {
				[React.Tag] = "AuraRollWave isRight",
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(0.6, 0.3),
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.fromScale(1, 0.5),
				SizeConstraint = Enum.SizeConstraint.RelativeYY
			}),
			RollTable = React.createElement("Frame", {
				Size = UDim2.fromScale(1, 0.2),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				ref = ref3
			}, children, {
				Scale = React.createElement("UIScale", { Scale = 2.5 })
			})
		}),
		AddRolls = React.createElement(Button, {
			[React.Tag] = Util.ClassNames("AuraRollAddButton", v10 and "isOwned" or nil),
			Size = UDim2.fromScale(0.225, 0.206),
			SizeConstraint = Enum.SizeConstraint.RelativeXX,
			ScaleType = Enum.ScaleType.Crop,
			BackgroundTransparency = 1,
			LayoutOrder = 4,
			HoverScale = 1.05,
			PressScale = 0.95,
			OnActivated = not v10 and function()
				local localPlayer = Players.LocalPlayer
				local rollAssetId = v5.RollAssetId
				local rollGamePass = v5.RollGamePass

				if localPlayer then
					if rollAssetId and rollAssetId > 0 then
						Marketplace.PromptPurchase(rollAssetId, Enum.InfoType.Asset)
					elseif rollGamePass then
						Marketplace.PromptPurchase(rollGamePass, Enum.InfoType.GamePass)
					end
				end
			end or nil
		}, {
			Text = React.createElement("TextLabel", {
				[React.Tag] = "AuraRollAddText",
				Text = `ADD {v7}\nROLLS\nPER DAY`,
				TextScaled = true,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 0.6),
				Position = UDim2.fromScale(0.5, 0.35),
				AnchorPoint = Vector2.new(0.5, 0.5),
				LayoutOrder = 1
			}),
			ButtonLabel = React.createElement("Frame", {
				[React.Tag] = Util.ClassNames("AuraRollBuyChip", v10 and "isOwned" or nil),
				Position = UDim2.new(0.5, 0, 1, -18),
				Size = UDim2.fromOffset(60, 15),
				AnchorPoint = Vector2.new(0.5, 0),
				LayoutOrder = 2,
				ZIndex = 2
			}, {
				Text = React.createElement("TextLabel", {
					[React.Tag] = Util.ClassNames("AuraRollBuyText", v10 and "isOwned" or nil),
					Text = v10 and "OWNED" or "BUY",
					TextScaled = true,
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 0.75),
					Position = UDim2.fromScale(0.5, 0.5),
					AnchorPoint = Vector2.new(0.5, 0.5)
				})
			})
		}),
		SlotCountdown = 0,
		Flex = 0
	}
	local createElement3 = React.createElement
	local v14 = {
		[React.Tag] = "AuraRollCountdown",
		Size = UDim2.fromScale(1, 0.206),
		SizeConstraint = Enum.SizeConstraint.RelativeXX,
		BackgroundTransparency = 1,
		ImageTransparency = 1,
		LayoutOrder = 6
	}
	local createElement4 = React.createElement
	local v15 = {
		Padding = UDim.new(0.1, 0),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalFlex = 0,
		FillDirection = 0,
		VerticalAlignment = 0,
		HorizontalAlignment = 0
	}
	local horizontalFlex

	if v4.Rolls > 0 then
		horizontalFlex = Enum.UIFlexAlignment.SpaceEvenly
	else
		horizontalFlex = Enum.UIFlexAlignment.Fill
	end

	v15.HorizontalFlex = horizontalFlex
	v15.FillDirection = Enum.FillDirection.Horizontal
	v15.VerticalAlignment = Enum.VerticalAlignment.Center
	v15.HorizontalAlignment = Enum.HorizontalAlignment.Center
	local children4 = {
		List = createElement4("UIListLayout", v15),
		Padding = React.createElement("UIPadding", {
			PaddingRight = UDim.new(0.1, 0),
			PaddingLeft = UDim.new(0.1, 0),
			PaddingBottom = UDim.new(),
			PaddingTop = UDim.new()
		}),
		Roll = 0,
		RollInfo = 0
	}
	local roll

	if v4.Rolls > 0 then
		roll = React.createElement(TextButton, {
			[React.Tag] = "ofRollForAuras",
			Text = "ROLL",
			OnActivated = function()
				local current = ref3.current

				if ref.current or not current then
					return
				end

				local rollForAura = Auras.RollForAura()
				ref.current = not RunContext.IsEdit
				local v16, v17 = rollForAura:await()

				if RunContext.IsEdit and v16 then
					print(v17)
				end

				if not (v16 and v17.Rolled) then
					ref.current = false
					return
				end

				local current3 = math.ceil(assert(v17.Roll) * 20) - 1
				local current2 = ref2.current or 0
				current.Position = UDim2.fromScale(0.5, 0.5 - current2 / 2)
				ref2.current = current3
				current.Position += UDim2.fromScale(0, 30)

				if v17.UnlockedAura then
					local unlockedAura = v17.UnlockedAura
					local sound = Instance.new("Sound")
					sound.SoundId = "rbxassetid://1842442567"
					sound.Parent = current
					task.delay(2, function()
						sound:Play()
						sound.Ended:Connect(function()
							sound:Destroy()
						end)
					end)
					task.delay(5, function()
						local widget = v2.Widget
						local sound2 = Instance.new("Sound")
						sound2.Parent = current:FindFirstAncestorWhichIsA("LayerCollector")
						sound2.SoundId = "rbxassetid://1843648200"
						sound2.Playing = true
						sound2.Ended:Once(function()
							sound2:Destroy()
						end)
						v2.SetWidget({
							ReturnText = `{v17.UnlockedAura:upper()} UNLOCKED! 🎉`,
							HideBackground = true,
							ReturnFunc = function()
								v2.SetWidget(widget)
							end,
							Widget = function(props)
								return React.createElement(ItemPage, {
									Size = props.Size,
									Position = props.Position,
									AnchorPoint = props.AnchorPoint,
									Target = {
										RenderContext = "ItemPage",
										Type = "AURA",
										Id = unlockedAura
									}
								})
							end,
							ExtraComponents = { Confetti = React.createElement(Confetti) }
						})
					end)
				end

				current:TweenPosition(
					UDim2.fromScale(0.5, 0.5 - current3 / 2),
					Enum.EasingDirection.Out,
					Enum.EasingStyle.Quint,
					6,
					true,
					function(_)
						ref.current = false
					end
				)
			end
		})
	else
		roll = false
	end

	children4.Roll = roll
	children4.RollInfo = React.createElement(
		"Frame",
		{
			[React.Tag] = "AuraRollInfo",
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			Size = UDim2.fromScale(1.2, 0.6),
			LayoutOrder = 2
		},
		{
			Rolls = React.createElement("TextLabel", {
				[React.Tag] = "AuraRollsLeftLabel",
				RichText = true,
				Text = not (v4.Rolls > 0) and "" or `<b><font size="20">{v4.Rolls}</font></b>\n<b>ROLLS LEFT</b>`,
				LineHeight = 1,
				TextScaled = true,
				Size = UDim2.fromScale(1, 0.75),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				ref = ref4
			})
		}
	)
	children3.SlotCountdown = createElement3("ImageLabel", v14, children4)
	children3.Flex = React.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill })
	v12.View = createElement2("Frame", v13, children3, children2)
	return createElement(fragment, nil, v12)
end

return RollForAuras