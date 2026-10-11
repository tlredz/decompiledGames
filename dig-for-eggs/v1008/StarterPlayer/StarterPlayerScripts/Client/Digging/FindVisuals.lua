local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local FindBlockRules = require(Shared.FindBlockRules)
local EggModel = require(Shared.EggModel)
local ArtifactModels = require(Shared.ArtifactModels)
local PotionModel = require(Shared.PotionModel)
local Styles = require(script.Parent.Parent.Potions.Styles)
local FitFindToCell = require(Shared.FitFindToCell)
local Glow = require(script.Parent.Parent.Eggs.Glow)
local Aura = require(script.Parent.Parent.Artifacts.Aura)
local WorldLabel = require(script.Parent.Parent.UI.WorldLabel)
local FindTile = require(script.Parent.FindTile)
local DiscoveryVFX = require(script.Parent.Parent.DiscoveryVFX)
local FindVisuals = {}
local v = true

function FindVisuals.refresh()
	v = true
end

function FindVisuals.start()
	local v2 = {}
	local v3 = {}
	local v4 = {}
	local v5 = 0

	local function clear(state)
		if state.aura then
			state.aura.destroy()
			state.aura = nil
		end

		if state.glow then
			state.glow.destroy()
			state.glow = nil
		end

		if state.model then
			v3[state] = nil
			v5 -= 1
			state.model:Destroy()
			state.model = nil
		end

		if state.tile then
			state.tile:Destroy()
			state.tile = nil
		end

		state.glow = nil
		state.label = nil
	end

	local function add(part)
		if part:IsA("BasePart") and not v2[part] then
			v2[part] = {
				Changed = part.AttributeChanged:Connect(function(p)
					if p == "FindKind" or p == "FindId" or p == "TutorialHidden" then
						FindVisuals.refresh()
					end
				end)
			}
			v = true
		end
	end

	CollectionService:GetInstanceAddedSignal(FindBlockRules.Tag):Connect(add)
	CollectionService:GetInstanceRemovedSignal(FindBlockRules.Tag):Connect(function(p)
		if v2[p] then
			clear(v2[p])
			v2[p].Changed:Disconnect()
			v2[p] = nil
			v = true
		end
	end)

	for _, v6 in CollectionService:GetTagged(FindBlockRules.Tag) do
		add(v6)
	end

	local function build(block, state)
		local findKind = block:GetAttribute("FindKind")
		local findId = block:GetAttribute("FindId")
		local definition = FindBlockRules.definition(findKind, findId)

		if not definition then
			return
		end

		local v6

		if findKind == "Egg" then
			v6 = EggModel.create(findId)
		elseif findKind == "Potion" then
			v6 = PotionModel.create(findId)
		else
			v6 = ArtifactModels.create(findId)
		end

		FitFindToCell(v6, block.CFrame, block.Size.X)
		v6.Parent = block
		state.model = v6
		v3[state] = block
		v5 += 1
		state.tile = FindTile(block)
		local bottomDivineEgg = block:GetAttribute("BottomDivineEgg") == true
		local worldAnchorAbove = WorldLabel.worldAnchorAbove(v6, v6.PrimaryPart, bottomDivineEgg and 3 or 0.4)
		local item = WorldLabel.item
		local effectText

		if findKind == "Potion" then
			effectText = definition.Label
		end

		local effectColor

		if findKind == "Potion" then
			effectColor = Color3.fromRGB(table.unpack(definition.Color))
		end

		state.label = item({
			Name = "FindInfo",
			Parent = v6,
			Adornee = worldAnchorAbove,
			MaxDistance = 55,
			EffectText = effectText,
			EffectColor = effectColor,
			ItemName = block:GetAttribute("FindName") or definition.Name,
			Rarity = definition.Rarity,
			SellPrice = definition.SellPrice
		})

		if bottomDivineEgg then
			local size = state.label.Size
			state.label.Size = UDim2.fromScale(size.X.Scale * 1.8, size.Y.Scale * 1.8)
		end

		state.label.AlwaysOnTop = false

		if findKind == "Egg" then
			state.glow = Glow.attach(v6, findId, { Reveal = false })
		elseif findKind == "Potion" then
			state.aura = DiscoveryVFX.attach(v6, v6.PrimaryPart, Styles[findId], {
				Reveal = not state.revealed,
				Prime = true
			})
		else
			state.aura = Aura.attach(v6, v6.PrimaryPart, definition, {
				Reveal = not state.revealed,
				Prime = true
			})
		end

		if state.glow then
			state.glow.show(true, true)
		end

		if state.aura then
			state.aura.show(true, true)
		end

		state.revealed = true
	end

	local total = 0
	RunService.Heartbeat:Connect(function(dt)
		total += dt
		local currentCamera = workspace.CurrentCamera

		if not currentCamera then
			return
		end

		local v6 = total

		if (v and 0.05 or 0.18) <= v6 then
			total = 0
			v = false
			local v7 = {}

			for k, state in v2 do
				state.selected = false

				if
					not k.Parent
					or k:GetAttribute("TutorialHidden")
					or not FindBlockRules.definition(k:GetAttribute("FindKind"), k:GetAttribute("FindId"))
				then
					continue
				end

				local magnitude = (k.Position - currentCamera.CFrame.Position).Magnitude
				table.insert(v7, {
					Block = k,
					State = state,
					Distance = magnitude,
					Rank = magnitude - (state.model and 6 or 0)
				})
			end

			table.sort(v7, function(a, b)
				return a.Rank < b.Rank
			end)
			table.clear(v4)

			for i = 1, math.min(90, #v7) do
				local v8 = v7[i]
				v8.State.selected = true
				table.insert(v4, v8)
			end
		end

		local lastTime = os.clock()
		local count = 0

		for k, v7 in v3 do
			if count >= 2 or os.clock() - lastTime >= 0.0015 then
				break
			end

			if not (not k.selected or not v7.Parent or v7:GetAttribute("TutorialHidden")) then
				continue
			end

			clear(k)
			count += 1
		end

		for _, v7 in v4 do
			local block = v7.Block
			local state = v7.State

			if v2[block] ~= state or not block.Parent or block:GetAttribute("TutorialHidden") then
				continue
			end

			if not state.model and v5 < 90 and count < 2 and os.clock() - lastTime < 0.0015 then
				build(block, state)
				count += 1
			end

			if not state.label then
				continue
			end

			local label = state.label
			label.Enabled = v7.Distance < 55 and not block:GetAttribute("EggEventId")
		end
	end)
end

return FindVisuals