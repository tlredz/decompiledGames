local createVector = vector.create
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local PlotConfig = require(Shared.PlotConfig)
local PlotUpgradeConfig = require(Shared.PlotUpgradeConfig)
local ProgressionConfig = require(Shared.ProgressionConfig)
local OnboardingConfig = require(Shared.OnboardingConfig)
local MarketConfig = require(Shared.MarketConfig)
local TravelRules = require(Shared.TravelRules)
local DigConfig = require(Shared.DigConfig)
local PersonalFind = require(script.Parent.Parent.Digging.PersonalFind)
local GuideTargets = require(script.Parent.Parent.UI.GuideTargets)
local Menu = require(script.Parent.Parent.UI.Menu)
local PlantGuide = require(script.Parent.PlantGuide)
local LocalPlayer = Players.LocalPlayer

local function guide(text, position, button, signal) -- 20 equivalent calls inferred from this helper
	return { Text = text, Position = position, Button = button, Signal = signal }
end

local function travel(p, text, p2)
	local button = GuideTargets.get("Travel" .. p)

	if button and button.Root.Name == p then
		return guide( -- inferred equivalent call
			text,
			nil,
			button,
			p2 or ({ Plot = "PlotTravel", DigSite = "DigTravel", Surface = "SurfaceTravel" })[p]
		)
	end

	return nil
end

return {
	get = function(p, instance, p2)
		local plots = instance:FindFirstChild("Plots")
		local attribute = LocalPlayer:GetAttribute(PlotConfig.AssignedPlotIndexAttribute)
		local child = plots and attribute and plots:FindFirstChild(string.format("Plot%02d", attribute))

		if not child then
			return guide("Getting your plot ready...", nil, nil, nil) -- inferred equivalent call
		end

		local plotFrame = child:GetAttribute("PlotFrame")
		local plotSize = child:GetAttribute("PlotSize") or 48
		local pointToObjectSpace = plotFrame:PointToObjectSpace(p2.Position)
		local v

		if
			math.abs(pointToObjectSpace.X) < plotSize / 2
			and math.abs(pointToObjectSpace.Z - PlotUpgradeConfig.centerZ(plotSize)) < plotSize / 2
		then
			v = math.abs(pointToObjectSpace.Y) < 12
		else
			v = false
		end

		local v2 = TravelRules.mode(
			false,
			p2.Position,
			instance:GetAttribute("DigSiteTravelMin"),
			instance:GetAttribute("DigSiteTravelMax")
		) == "Plot"
		local tutorialDestinationReached = LocalPlayer:GetAttribute("TutorialDestinationReached") == true
		local marketMenu = LocalPlayer.PlayerGui:FindFirstChild("MarketMenu")
		local offlineMenu = LocalPlayer.PlayerGui:FindFirstChild("OfflineMenu")

		if offlineMenu and offlineMenu.Enabled then
			return nil
		end

		if Menu.isAnyOpen() then
			if marketMenu and marketMenu.Enabled and marketMenu:GetAttribute("TutorialSalePending") then
				return guide("Selling your treasure...", nil, nil, "SalePending") -- inferred equivalent call
			end

			if marketMenu and marketMenu.Enabled and (p == "Sell" or p == "Upgrade") then
				local markets = instance:FindFirstChild("Markets")
				local child2 = markets and markets:FindFirstChild(p == "Sell" and "SellLoot" or "Shovels")
				local promptAnchor = child2 and child2:FindFirstChild("PromptAnchor")

				if promptAnchor and (p2.Position - promptAnchor.Position).Magnitude > MarketConfig.ServerDistance then
					return guide("Move closer to the shop", nil, GuideTargets.get("CloseMarket"), "ShopTooFar") -- inferred equivalent call
				end
			end

			local button = GuideTargets.get(p == "Sell" and "SellAll" or p == "Upgrade" and "FirstShovel" or "")

			if button then
				return guide( -- inferred equivalent call
					p == "Sell" and "Sell your treasure" or "Buy your first shovel",
					nil,
					button,
					p == "Sell" and "SellButton" or "ShovelButton"
				)
			end

			return guide( -- inferred equivalent call
				"Close this menu to continue",
				nil,
				marketMenu and marketMenu.Enabled and GuideTargets.get("CloseMarket"),
				"CloseMenu"
			)
		elseif p == "Egg" or p == "Treasure" then
			if p == "Treasure" and not (v2 or tutorialDestinationReached) then
				local travelDigSite = GuideTargets.get("TravelDigSite")
				local v3 = travelDigSite
					and travelDigSite.Root.Name == "DigSite"
					and guide("Go to the dig site", nil, travelDigSite, "DigTravel") -- inferred equivalent call
					or nil

				if v3 then
					return v3
				end
			end

			local target = PersonalFind.target()

			if not target then
				return guide("Getting your find ready...", nil, nil, nil) -- inferred equivalent call
			end

			if p2.Position.Y < target.Part.Position.Y + target.Part.Size.Y / 2 - DigConfig.UndergroundUiDepth then
				local travelSurface = GuideTargets.get("TravelSurface")
				local v3 = travelSurface
					and travelSurface.Root.Name == "Surface"
					and guide("Return to the surface", nil, travelSurface, "SurfaceTravel") -- inferred equivalent call
					or nil

				if v3 then
					return v3
				end
			end

			local v3 = p == "Egg" and "Dig up your egg" or "Dig up your treasure"

			if (target.Part.Position - p2.Position).Magnitude > DigConfig.Reach then
				v3 = "Move closer to your " .. (p == "Egg" and "egg" or "treasure")
			end

			local v4 = guide( -- inferred equivalent call
				v3,
				target.Part.Position + createVector(0, 1, 0) * (target.Part.Size.Y / 2 + 0.6),
				nil,
				p == "Egg" and "EggTarget" or "TreasureTarget"
			)
			local digTarget

			if (target.Part.Position - p2.Position).Magnitude <= DigConfig.Reach then
				digTarget = target.Part
			end

			v4.DigTarget = digTarget
			return v4
		elseif p == "Plant" or p == "Hatch" then
			if v then
				if p == "Plant" then
					return PlantGuide.get(child)
				end

				local runtimeEggs = workspace:FindFirstChild("RuntimeEggs")
				local planted = runtimeEggs and runtimeEggs:FindFirstChild("Planted")

				for _, v3 in not planted and {} or planted:GetChildren() do
					if not (v3:GetAttribute("OwnerUserId") == LocalPlayer.UserId and v3.PrimaryPart) then
						continue
					end

					local hatchState = v3:GetAttribute("HatchState")
					return guide( -- inferred equivalent call
						hatchState == "Growing" and "Your egg is growing..." or hatchState == "Hatching" and "Meet your first pet!" or "Hatch your egg",
						v3.PrimaryPart.Position + createVector(0, 2, 0),
						nil,
						hatchState == "Growing" and "EggGrowing" or hatchState == "Hatching" and "EggHatching" or "EggHatch"
					)
				end

				return guide("Your pet earns Cash for you!", nil, nil, "PetIncome") -- inferred equivalent call
			else
				if p == "Hatch" or tutorialDestinationReached then
					return guide( -- inferred equivalent call
						p == "Plant" and "Return to your plot to plant your egg" or "Return to your egg",
						plotFrame.Position,
						nil,
						"PlotTravel"
					)
				end

				local travelPlot = GuideTargets.get("TravelPlot")
				local v3 = travelPlot
					and travelPlot.Root.Name == "Plot"
					and guide("Go to your plot", nil, travelPlot, "PlotTravel") -- inferred equivalent call
					or nil

				if v3 then
					return v3
				end

				return guide("Go to your plot", plotFrame.Position, nil, "PlotTravel") -- inferred equivalent call
			end
		elseif p == "Train" then
			local afkShovelZone = child:FindFirstChild("AfkShovelZone")
			local trainingDirt = afkShovelZone and afkShovelZone:FindFirstChild("TrainingDirt")
			local v3

			if trainingDirt then
				v3 = trainingDirt.Position
			else
				v3 = plotFrame:PointToWorldSpace(ProgressionConfig.TrainingOffset)
			end

			return guide( -- inferred equivalent call
				`Train Dig Power · {LocalPlayer:GetAttribute("TutorialTrainingTicks") or 0}/{OnboardingConfig.TrainingTicks}`,
				v3 + createVector(0, 1, 0),
				nil,
				"TrainingTarget"
			)
		else
			if p ~= "Sell" and p ~= "Upgrade" then
				return nil
			end

			local markets = instance:FindFirstChild("Markets")
			local child2 = markets and markets:FindFirstChild(p == "Sell" and "SellLoot" or "Shovels")
			local promptAnchor = child2 and child2:FindFirstChild("PromptAnchor")

			if p == "Sell" and not tutorialDestinationReached then
				if
					not promptAnchor
					or GuideTargets.get("TravelSurface")
					or (p2.Position - promptAnchor.Position).Magnitude > MarketConfig.PromptDistance
				then
					local travelSell = GuideTargets.get("TravelSell")
					local v3 = travelSell
						and travelSell.Root.Name == "Sell"
						and guide("Go to the sell shop", nil, travelSell, "SellTravel") -- inferred equivalent call
						or nil

					if v3 then
						return v3
					end
				end
			else
				local travelSurface = GuideTargets.get("TravelSurface")
				local v3 = travelSurface
					and travelSurface.Root.Name == "Surface"
					and guide("Return to the surface", nil, travelSurface, "SurfaceTravel") -- inferred equivalent call
					or nil

				if v3 then
					return v3
				end
			end

			if promptAnchor then
				return guide( -- inferred equivalent call
					p == "Sell" and "Open Sell Loot" or "Open the Shovel Shop",
					promptAnchor.Position,
					nil,
					p == "Sell" and "SellShop" or "ShovelShop"
				)
			end

			local digSiteDestination = instance:GetAttribute("DigSiteDestination")
			return guide("Go to the shops", digSiteDestination and digSiteDestination.Position, nil, "ShopsTravel") -- inferred equivalent call
		end
	end
}