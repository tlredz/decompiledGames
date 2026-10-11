local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local MobileDigConfig = require(Shared.MobileDigConfig)
local DigConfig = require(Shared.DigConfig)
local FindBlockRules = require(Shared.FindBlockRules)
local PersonalFind = require(script.Parent.PersonalFind)
return {
	new = function()
		local v = nil
		local v2 = 0
		return {
			Reset = function(_)
				v = nil
				v2 = 0
			end,
			Get = function(_)
				if os.clock() < v2 then
					return nil
				end

				v2 = os.clock() + 0.1
				local character = Players.LocalPlayer.Character
				local head = character and character:FindFirstChild("Head")
				local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
				local runtimeMap = workspace:FindFirstChild("RuntimeMap")
				local child = runtimeMap and runtimeMap:FindFirstChild(DigConfig.MineName)

				if not (head and humanoidRootPart and child) then
					v = nil
					return nil
				end

				local raycastParams = RaycastParams.new()
				raycastParams.FilterType = Enum.RaycastFilterType.Exclude
				raycastParams.FilterDescendantsInstances = PersonalFind.exclusions()

				local function diggable(part)
					local v3 = part and part.Parent and part:IsA("BasePart")

					if not v3 then
						return v3
					end

					if part:GetAttribute("Diggable") == true then
						v3 = not part:GetAttribute("TutorialHidden")

						if v3 then
							if part:GetAttribute("Health") == 0 then
								return false
							else
								return part:IsDescendantOf(child) or PersonalFind.owns(part)
							end
						end
					else
						return false
					end

					return v3
				end

				local function findHit(instance)
					if
						not diggable(instance)
						or not instance:GetAttribute("FindKind")
						or (instance.Position - humanoidRootPart.Position).Magnitude > MobileDigConfig.LootRadius
					then
						return nil
					end

					local v3 = instance.Position - head.Position

					if v3.Magnitude < 0.01 then
						return nil
					end

					local raycastResult = workspace:Raycast(head.Position, v3 + v3.Unit * 0.1, raycastParams)

					if
						raycastResult
						and raycastResult.Instance == instance
						and (raycastResult.Position - head.Position).Magnitude <= DigConfig.Reach
					then
						return raycastResult
					end

					return nil
				end

				local selected = v and findHit(v)

				if selected then
					v2 = 0
					return selected
				end

				v = nil
				local v3 = {}
				local target = PersonalFind.target()

				if target then
					table.insert(v3, target.Part)
				end

				for _, v4 in CollectionService:GetTagged(FindBlockRules.Tag) do
					if
						diggable(v4)
						and (v4.Position - humanoidRootPart.Position).Magnitude <= MobileDigConfig.LootRadius
					then
						table.insert(v3, v4)
					end
				end

				table.sort(v3, function(a, b)
					return (a.Position - humanoidRootPart.Position).Magnitude < (b.Position - humanoidRootPart.Position).Magnitude
				end)

				for _, v4 in v3 do
					local hit = findHit(v4)

					if not hit then
						continue
					end

					v = v4
					v2 = 0
					return hit
				end

				local raycastResult = workspace:Raycast(
					head.Position,
					Vector3.new(0, -MobileDigConfig.DownDistance, 0),
					raycastParams
				)

				if raycastResult and diggable(raycastResult.Instance) then
					v2 = 0
					return raycastResult
				else
					return nil
				end
			end
		}
	end
}