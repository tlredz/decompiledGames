local parent = script.Parent.Parent
local Enums = require(parent.Enums)
local State = require(parent.State)
local Widgets = require(parent.Widgets)
local Shared = parent.Parent.Shared
local Auras = require(Shared.Auras)
local React = require(Shared.React)
local Emotes = require(Shared.Emotes)
local Boombox = require(Shared.Boombox)
local Ownership = require(Shared.Ownership)
local EquipWheel = require(Shared.EquipWheel)
local ReactRoblox = require(Shared.ReactRoblox)
local hooks = parent.Hooks
local useAuras = require(hooks.useAuras)
local useChild = require(hooks.useChild)
local useEmotes = require(hooks.useEmotes)
local useMotion = require(hooks.useMotion)
local useTagged = require(hooks.useTagged)
local useSpring = require(hooks.useSpring)
local useAuraData = require(hooks.useAuraData)
local useUgcSkins = require(hooks.useUgcSkins)
local useKeybinds = require(hooks.useKeybinds)
local useOwnership = require(hooks.useOwnership)
local useEquipWheel = require(hooks.useEquipWheel)
local usePlayerData = require(hooks.usePlayerData)
local components = parent.Components
local AuraPreview = require(components.AuraPreview)
local EmotePreview = require(components.EmotePreview)
local BoomboxPreview = require(components.BoomboxPreview)
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local v = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local LocalPlayer = Players.LocalPlayer
local NUM_SLOTS = EquipWheel.NUM_SLOTS
local SHOP_SLOT = EquipWheel.SHOP_SLOT
local v2 = { tension = 800, friction = 40 }
local v3 = {
	{ Enum.KeyCode.One, Enum.KeyCode.KeypadOne },
	{ Enum.KeyCode.Two, Enum.KeyCode.KeypadTwo },
	{ Enum.KeyCode.Three, Enum.KeyCode.KeypadThree },
	{ Enum.KeyCode.Four, Enum.KeyCode.KeypadFour },
	{ Enum.KeyCode.Five, Enum.KeyCode.KeypadFive },
	{ Enum.KeyCode.Six, Enum.KeyCode.KeypadSix },
	{ Enum.KeyCode.Seven, Enum.KeyCode.KeypadSeven },
	{ Enum.KeyCode.Eight, Enum.KeyCode.KeypadEight }
}

local function getSlotFromPosition(point: Vector2, point2: Vector2, p: number) -- 1 equivalent call inferred from this helper
	local v4 = point2 - point
	local magnitude = v4.Magnitude

	if magnitude < p * 0.28 or p < magnitude then
		return nil
	end

	local v5 = math.atan2(v4.Y, v4.X)
	local v6 = 3.141592653589793 / NUM_SLOTS
	local v7 = v5 - -1.5707963267948966 + v6

	if v7 < 0 then
		v7 += 6.283185307179586
	end

	local v8 = math.floor(v7 / (6.283185307179586 / NUM_SLOTS)) + 1
	return NUM_SLOTS < v8 and 1 or v8
end

local function EquipWheelOverlay(props)
	local v4 = React.useContext(State.Context)
	local v5 = useEquipWheel()
	local v6 = useTagged("RelicsDesign")[1]
	local v7 = useChild(v6, "StyleSheetOverride")
	local v8 = useChild(v6, "MainWindow")
	local v9 = useAuraData()
	local v10 = usePlayerData("UGCSkin/Skin")
	local v11 = useAuras()
	local v12 = useEmotes()
	local v13 = useUgcSkins()
	local v14 = useKeybinds()
	local v15, v16 = React.useBinding(props.Visible and 1 or 0)
	local scale = useSpring(v15, v2)
	v16(props.Visible and 1 or 0)
	local state, setState = React.useState(nil)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(false)
	local ref5 = React.useRef(false)
	local ref6 = React.useRef(-90)
	local rotation, v17 = useMotion(-90)
	local v18 = useOwnership((Ownership.BulkGet(v12, function(p)
		return p.Name
	end)))
	local current2 = state
	React.useEffect(function()
		if current2 then
			local current3 = (current2 - 1) * 45 - 90

			if ref2.current == nil then
				ref6.current = current3
				v17:immediate(current3)
			else
				local current = ref6.current
				local v19 = current3 - current

				while v19 > 180 do
					v19 -= 360
				end

				while v19 < -180 do
					v19 += 360
				end

				local current4 = current + v19
				ref6.current = current4
				v17:spring(current4, v2)
			end
		end

		ref2.current = current2
	end, { state })
	local v19 = React.useCallback(function(p)
		local current = ref3.current

		if not current then
			return
		end

		if v18 then
			local absolutePosition = current.AbsolutePosition
			local absoluteSize = current.AbsoluteSize
			local v19 = absolutePosition + absoluteSize / 2
			local v20 = math.min(absoluteSize.X, absoluteSize.Y) / 2
			local slotFromPosition = getSlotFromPosition(v19, Vector2.new(p.Position.X, p.Position.Y), v20) -- inferred equivalent call
			ref.current = slotFromPosition
			setState(slotFromPosition)
		else
			setState(SHOP_SLOT)
			ref.current = nil
		end
	end, { v18 })
	local v20 = React.useCallback(function(p: number)
		if v18 and p ~= SHOP_SLOT then
			local v20 = v5[p]

			if not v20 then
				return
			end

			local kind = v20.Type
			local id = v20.Id

			if kind == "AURA" then
				if v9.Aura == id then
					Auras.EquipAura(nil)
				else
					Auras.EquipAura(id)
				end
			elseif kind == "EMOTE" then
				local v21 = Emotes.GetEmotes()[id]

				if v21 then
					Emotes.PlayEmoteLocal(v21, v4)
				end
			elseif kind == "SKIN" then
				if v10.UGCSkin.Skin == id then
					Boombox.EquipSkin(nil)
				else
					Boombox.EquipSkin(id)
				end
			elseif kind == "PLAYLIST" then
				print("PLAYLIST", id)
			end

			props.OnClose()
		else
			v4.SetWindowState(Enums.WindowState.Full)
			v4.SetWindowTab(Enums.WindowTab.Collect)
			v4.SetWidget({ Widget = Widgets.Collect, Context = "Dances" })
			props.OnClose()
		end
	end, { v18, v5, v9, v10, v12, v11, v13, props })
	local v21 = React.useCallback(function(_, p)
		local userInputType = p.UserInputType

		if userInputType ~= Enum.UserInputType.Touch and userInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end

		v19(p)
		ref4.current = true
		ref5.current = false
		task.delay(0.25, function()
			if not ref4.current then
				return
			end

			local current = ref.current

			if not current then
				return
			end

			ref4.current = false
			ref5.current = true
			props.OnEditSlot(current)
		end)
	end, { v19, props })
	local v22 = React.useCallback(function(_, p)
		local userInputType = p.UserInputType

		if userInputType ~= Enum.UserInputType.Touch and userInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end

		if ref5.current then
			ref5.current = false
			ref4.current = false
		else
			ref4.current = false
			local current = ref.current

			if current or not v18 then
				v20(current)
			else
				props.OnClose()
			end
		end
	end, { v20, v18, props })
	local v23 = React.useCallback(function(_, p)
		v19(p)
	end, { v19 })
	local children = {}

	for k, v24 in pairs(v3) do
		local children2 = {}

		for _, keyCode in pairs(v24) do
			children2[keyCode.Name] = React.createElement("InputBinding", { KeyCode = keyCode })
		end

		local formatted = `Slot{k}`
		local createElement = React.createElement
		local v25 = { Type = Enum.InputActionType.Bool }
		local v26 = k

		v25[React.Event.Pressed] = function()
			v20(v26)
		end

		children[formatted] = createElement("InputAction", v25, children2)
	end

	local name = ""
	local v24 = ""
	local v25 = state and v5[state]
	local text

	if state == SHOP_SLOT or not v18 then
		text = "OPEN DANCE\nSHOP"
	elseif v25 then
		local kind = v25.Type
		local id = v25.Id

		if kind == "AURA" then
			name = id or "Aura"
		elseif kind == "EMOTE" then
			local v26 = id and v12[id]
			name = v26 and v26.Name or id or "Emote"
		elseif kind == "SKIN" then
			local v26 = id and v13[id]
			name = v26 and v26.DisplayName or id or "Skin"
		end

		text = `Slot {state}\n{name}`
	elseif state then
		text = `Slot {state}\n(Unassigned)`
	else
		v24 = v and "Tap Center - Toggle Music Player" or `[{v14.EquipWheel.Name}] Toggle Music Player`
		text = "Equip Wheel"
	end

	local text2 = state and v18 and (v and "Click and Hold to Customize" or "Hold to Customize") or v24
	local children2 = {}

	for i = 1, NUM_SLOTS do
		local skinPreview = v5[i]
		local v26 = i == SHOP_SLOT
		local v27 = -1.5707963267948966 + 6.283185307179586 * (i - 1) / NUM_SLOTS
		local v28 = math.cos(v27) * 0.35 + 0.5
		local v29 = math.sin(v27) * 0.35 + 0.5
		local image = ""
		local animation = nil
		local kind, id

		if skinPreview and not v26 then
			kind = skinPreview.Type
			id = skinPreview.Id

			if kind == "AURA" then
				local v30 = id and v11[id]
				image = v30 and v30.Image or ""
			elseif kind == "EMOTE" then
				local v30 = id and v12[id]
				animation = v30 and v30.Animation
			end
		end

		local formatted = `Item{i}`
		local createElement = React.createElement
		local v30 = { [React.Tag] = "EquipWheelOverlaySlot", Position = UDim2.fromScale(v28, v29) }
		local children3

		if v26 then
			children3 = { ShopText = 0 }
			children3.ShopText = React.createElement("TextLabel", {
				[React.Tag] = "EquipWheelShopIcon"
			})
		else
			children3 = {
				SlotNumber = 0,
				SlotLock = 0,
				AuraImage = 0,
				AuraPreview = 0,
				EmotePreview = 0,
				SkinPreview = 0
			}
			local slotNumber = v18 and not skinPreview

			if slotNumber then
				slotNumber = React.createElement("TextLabel", {
					[React.Tag] = "EquipWheelSlotNumber",
					Text = tostring(i)
				})
			end

			children3.SlotNumber = slotNumber
			local slotLock = not v18

			if slotLock then
				slotLock = React.createElement("ImageLabel", { [React.Tag] = "EquipWheelSlotLock" })
			end

			children3.SlotLock = slotLock
			local auraImage

			if skinPreview then
				if kind == "AURA" and image ~= "" then
					auraImage = React.createElement("ImageLabel", {
						[React.Tag] = "EquipWheelSlotImage",
						Image = image
					})
				else
					auraImage = false
				end
			else
				auraImage = skinPreview
			end

			children3.AuraImage = auraImage
			local auraPreview

			if skinPreview then
				if kind == "AURA" and image == "" then
					auraPreview = id and React.createElement(AuraPreview, {
						Aura = id,
						Size = UDim2.fromScale(1, 1),
						Position = UDim2.fromScale(0.5, 0.5),
						AnchorPoint = Vector2.new(0.5, 0.5),
						ZIndex = 50
					})
				else
					auraPreview = false
				end
			else
				auraPreview = skinPreview
			end

			children3.AuraPreview = auraPreview
			local emotePreview

			if skinPreview then
				if kind == "EMOTE" then
					emotePreview = animation and React.createElement(EmotePreview, {
						Size = UDim2.fromScale(1, 1),
						Position = UDim2.fromScale(0.5, 0.5),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Emote = animation,
						NoMask = true,
						BackgroundTransparency = 1,
						ZIndex = 50
					})
				else
					emotePreview = false
				end
			else
				emotePreview = skinPreview
			end

			children3.EmotePreview = emotePreview

			if skinPreview then
				if kind == "SKIN" then
					skinPreview = id and React.createElement(BoomboxPreview, {
						Size = UDim2.fromScale(0.9, 0.9),
						Position = UDim2.fromScale(0.5, 0.5),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Skin = id,
						ViewportScale = 0.9,
						BackgroundTransparency = 1,
						ZIndex = 50
					})
				else
					skinPreview = false
				end
			end

			children3.SkinPreview = skinPreview
		end

		children2[formatted] = createElement("Frame", v30, children3)
	end

	local v26 = {
		StyleLink = React.createElement("StyleLink", {
			StyleSheet = v7 or v8
		}),
		SlotInputContext = React.createElement(
			"InputContext",
			{ Sink = true, Priority = 2000, Enabled = props.Visible },
			children
		),
		Overlay = 0
	}
	local createElement = React.createElement
	local v27 = {
		[React.Tag] = "EquipWheelOverlayRoot",
		Visible = scale:map(function(p)
			return p > 0
		end)
	}
	local createElement2 = React.createElement
	local v28 = { [React.Tag] = "EquipWheelOverlayWheel", ref = ref3 }
	local children3 = {
		AspectRatio = React.createElement("UIAspectRatioConstraint", { AspectRatio = 1 }),
		Scale = React.createElement("UIScale", { Scale = scale }),
		SelectedGradient = 0,
		SegmentedCircle = 0,
		CircleBackground = 0,
		SelectedLine = 0,
		CenterContent = 0,
		WheelClickDetector = 0
	}
	local selectedGradient

	if state then
		selectedGradient = React.createElement("ImageLabel", {
			[React.Tag] = "EquipWheelHighlight",
			Rotation = (state - 1) * 45 - 90
		})
	else
		selectedGradient = state
	end

	children3.SelectedGradient = selectedGradient
	children3.SegmentedCircle = React.createElement("ImageLabel", {
		[React.Tag] = "EquipWheelSegments"
	})
	children3.CircleBackground = React.createElement("ImageLabel", {
		[React.Tag] = "EquipWheelCenterRing"
	})

	if state then
		state = React.createElement("ImageLabel", {
			[React.Tag] = "EquipWheelPointer",
			Rotation = rotation
		})
	end

	children3.SelectedLine = state
	local createElement3 = React.createElement
	local v29 = { [React.Tag] = "EquipWheelOverlayLabel" }
	local v30 = {
		EmotePreview = not v18 and React.createElement(
			EmotePreview,
			{ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, NoMask = true, ZIndex = 0 },
			{
				Corner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
			}
		),
		MainText = 0,
		KeybindHints = 0
	}
	local createElement4 = React.createElement
	local v31 = { [React.Tag] = "EquipWheelOverlayTitle" }
	local size

	if text2 == "" then
		size = UDim2.fromScale(1, 1)
	else
		size = UDim2.fromScale(1, 0.5)
	end

	v31.Size = size
	v31.Position = UDim2.fromScale(0.5, text2 == "" and 0.5 or 0.35)
	v31.Text = text
	v30.MainText = createElement4("TextLabel", v31)
	local keybindHints

	if text2 == "" then
		keybindHints = false
	else
		keybindHints = React.createElement("TextLabel", {
			[React.Tag] = "EquipWheelOverlayHint",
			Text = text2
		})
	end

	v30.KeybindHints = keybindHints
	children3.CenterContent = createElement3("Frame", v29, v30)
	children3.WheelClickDetector = React.createElement("TextButton", {
		[React.Event.InputBegan] = v21,
		[React.Event.InputChanged] = v23,
		[React.Event.InputEnded] = v22,
		[React.Tag] = "EquipWheelOverlayButton"
	})
	v26.Overlay = createElement("Frame", v27, {
		WheelContainer = createElement2("Frame", v28, children3, children2)
	})
	local root = props.Root or LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")

	if not root then
		return nil
	end

	if root:IsA("BasePlayerGui") then
		return (ReactRoblox.createPortal({
			EquipWheelOverlay = React.createElement(
				"ScreenGui",
				{
					[React.Tag] = "EquipWheelOverlayScreenGui",
					ResetOnSpawn = false,
					IgnoreGuiInset = true,
					ZIndexBehavior = Enum.ZIndexBehavior.Sibling
				},
				v26
			)
		}, root))
	else
		return (ReactRoblox.createPortal({
			EquipWheelOverlay = React.createElement("Folder", {
				[React.Tag] = "EquipWheelOverlayFolder"
			}, v26)
		}, root))
	end
end

return EquipWheelOverlay