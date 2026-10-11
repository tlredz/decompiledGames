local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local GearConfig = require(ReplicatedStorage.Shared.GearConfig)
local DigConfig = require(ReplicatedStorage.Shared.DigConfig)
local GearPlacementGrid = require(ReplicatedStorage.Shared.GearPlacementGrid)
local GearModel = require(ReplicatedStorage.Shared.GearModel)
local Targeting = require(script.Parent.Parent.Digging.Targeting)
local TouchGuard = require(script.Parent.Parent.Digging.TouchGuard)
local UI = require(script.Parent.Parent.UI)
local WorldLabel = require(script.Parent.Parent.UI.WorldLabel)
local InputMode = require(script.Parent.Parent.UI.InputMode)
local MoonTarget = require(script.Parent.MoonTarget)
local TNTTarget = require(script.Parent.TNTTarget)
local PlacementBase = require(script.Parent.PlacementBase)
return {
	start = function(object, callback)
		local localPlayer = Players.LocalPlayer
		local now = -1e999
		local total = 0
		local folder = nil
		local v = nil
		local v2 = nil
		local v3 = nil
		local v4 = nil
		local v5 = {}

		local function held()
			local character = localPlayer.Character
			local tool = character and character:FindFirstChildOfClass("Tool")
			local gearId = tool and tool:GetAttribute("GearId")

			if tool and tool:GetAttribute("ItemId") == "Gear" and GearConfig.Types[gearId] then
				return gearId
			end

			return nil
		end

		local function blocked() -- 2 equivalent calls inferred from this helper
			return UI.Menu.blocksWorldInput() or GuiService.MenuIsOpen or UserInputService:GetFocusedTextBox()
		end

		local function clear() -- 2 equivalent calls inferred from this helper
			if folder then
				folder:Destroy()
			end

			folder = nil
			v = nil
			v3 = nil
			v4 = nil
		end

		local function target(p, p2)
			local character = localPlayer.Character
			local tool = character and character:FindFirstChildOfClass("Tool")
			local gearId = tool and tool:GetAttribute("GearId")

			if not tool or tool:GetAttribute("ItemId") ~= "Gear" or not GearConfig.Types[gearId] then
				gearId = nil
			end

			if gearId == "MoonTotem" then
				return MoonTarget.get(p, p2)
			end

			if GearConfig.Types[gearId] and GearConfig.Types[gearId].Kind == "TNT" then
				return TNTTarget.get(p, p2)
			end

			local v6 = Targeting.get(p2, p)
			local head = localPlayer.Character and localPlayer.Character:FindFirstChild("Head")

			if not v6 or not head or v6.Normal.Y < 0.65 then
				return nil
			end

			local runtimeMap = workspace:FindFirstChild("RuntimeMap")
			local child = runtimeMap and runtimeMap:FindFirstChild(DigConfig.MineName)
			local digFrame = child and child:GetAttribute("DigFrame")

			if typeof(digFrame) ~= "CFrame" then
				return nil
			end

			local snapped = GearPlacementGrid.snap(digFrame, v6.Position)

			if snapped and (snapped - head.Position).Magnitude <= GearConfig.Reach then
				return snapped
			end

			return nil
		end

		local function place(p, p2)
			local character = localPlayer.Character
			local tool = character and character:FindFirstChildOfClass("Tool")
			local gearId = tool and tool:GetAttribute("GearId")

			if not tool or tool:GetAttribute("ItemId") ~= "Gear" or not GearConfig.Types[gearId] then
				gearId = nil
			end

			if not gearId or blocked() or os.clock() - now < 0.3 then -- inferred equivalent call
				return
			end

			local mouseLocation

			if p then
				mouseLocation = p
			elseif UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then
				mouseLocation = UserInputService:GetMouseLocation()
			else
				mouseLocation = false
			end

			if mouseLocation and not TouchGuard.isWorld(mouseLocation) then
				return
			end

			now = os.clock()
			local v6, v7 = target(p, p2)

			if v6 and v7 ~= false then
				object:FireServer(gearId, v6)
			else
				callback(gearId == "MoonTotem" and "Place the Moon Totem on your own plot's nearby grass" or GearConfig.Types[gearId].Kind == "TNT" and "Aim at a clear floor block inside the digsite" or "Aim at a nearby floor block inside the digsite")
			end
		end

		local function remove(p) -- 1 equivalent call inferred from this helper
			local v6 = v5[p]

			if not v6 then
				return
			end

			v5[p] = nil

			for _, connection in v6 do
				connection:Disconnect()
			end
		end

		local function watch(tool)
			if tool:IsA("Tool") and not v5[tool] then
				v5[tool] = {
					tool.Activated:Connect(function()
						if
							tool.Parent == localPlayer.Character
							and UserInputService.PreferredInput ~= Enum.PreferredInput.Touch
						then
							place()
						end
					end),
					tool.Destroying:Connect(function()
						remove(tool) -- inferred equivalent call
					end)
				}
			end
		end

		CollectionService:GetInstanceAddedSignal("GearTool"):Connect(watch)
		CollectionService:GetInstanceRemovedSignal("GearTool"):Connect(remove)

		for _, v6 in CollectionService:GetTagged("GearTool") do
			watch(v6)
		end

		UserInputService.TouchTapInWorld:Connect(function(p, p2)
			if not p2 then
				place(p)
			end
		end)
		ContextActionService:BindActionAtPriority("PlaceGear", function(_, p)
			local character = localPlayer.Character
			local tool = character and character:FindFirstChildOfClass("Tool")
			local gearId = tool and tool:GetAttribute("GearId")

			if not tool or tool:GetAttribute("ItemId") ~= "Gear" or not GearConfig.Types[gearId] then
				gearId = nil
			end

			if not gearId then
				return Enum.ContextActionResult.Pass
			end

			if p == Enum.UserInputState.Begin then
				place(nil, true)
			end

			return Enum.ContextActionResult.Sink
		end, false, 2200, Enum.KeyCode.ButtonR2)
		RunService.RenderStepped:Connect(function(dt)
			total += dt

			if total < 0.05 then
				return
			end

			total = 0
			local character = localPlayer.Character
			local tool = character and character:FindFirstChildOfClass("Tool")
			local gearId = tool and tool:GetAttribute("GearId")

			if not tool or tool:GetAttribute("ItemId") ~= "Gear" or not GearConfig.Types[gearId] then
				gearId = nil
			end

			if gearId and not blocked() then -- inferred equivalent call
				local v6, v7 = target()

				if v6 then
					if v ~= gearId then
						clear() -- inferred equivalent call
						folder = GearModel.placed(gearId)
						v = gearId
						local boundingBox, v8 = folder:GetBoundingBox()
						v2 = v8.Y / 2 - boundingBox.Position.Y + 0.04

						for _, part in folder:GetDescendants() do
							if part:IsA("BasePart") and part.Transparency < 1 then
								part.Transparency = 0.6
							end
						end

						if GearConfig.Types[gearId].Kind == "TNT" then
							v4 = PlacementBase.new(folder, boundingBox, v8)
						end

						v3 = WorldLabel.create({
							Name = "PlaceGearHint",
							Parent = folder,
							Adornee = folder.PrimaryPart,
							Enabled = true,
							Offset = WorldLabel.topOffset(folder, folder.PrimaryPart, 1),
							MaxDistance = 30,
							Lines = {
								{ Name = "Action", Text = "", Height = 0.7 }
							}
						})
						v3.AlwaysOnTop = false
						local imageLabel = Instance.new("ImageLabel")
						local fit = Enum.ScaleType.Fit
						imageLabel.Name = "Glyph"
						imageLabel.BackgroundTransparency = 1
						imageLabel.ScaleType = fit
						local udim = UDim2.fromScale(0.19, 0.9)
						local udim2 = UDim2.fromScale(0.09, 0.05)
						local parent = v3
						imageLabel.Size = udim
						imageLabel.Position = udim2
						imageLabel.Parent = parent
						folder.Parent = workspace
					end

					local visible = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
					local v8 = GearConfig.Types[gearId].Kind == "TNT"

					if v4 then
						local v9 = UserInputService.PreferredInput ~= Enum.PreferredInput.KeyboardAndMouse
							or TouchGuard.isWorld(UserInputService:GetMouseLocation())
						v4(v7 and v9)
					end

					v3.Glyph.Visible = visible
					v3.Glyph.Image = not visible and "" or InputMode.getGamepadGlyph(Enum.KeyCode.ButtonR2)
					v3.Glyph.Position = UDim2.fromScale(v8 and 0.405 or 0.09, 0.05)
					v3.Action.Text = v8 and ""
						or UserInputService.PreferredInput == Enum.PreferredInput.Touch and "TAP TO PLACE"
						or visible and "PLACE"
						or "CLICK TO PLACE"
					v3.Action.Position = UDim2.fromScale(visible and 0.6 or 0.5, 0)
					v3.Action.Size = UDim2.fromScale(visible and 0.7 or 1, 1)
					folder:PivotTo(CFrame.new(v6 + Vector3.new(0, v2, 0)))
					return
				end
			end

			clear() -- inferred equivalent call
		end)
		localPlayer.CharacterRemoving:Connect(clear)
	end
}