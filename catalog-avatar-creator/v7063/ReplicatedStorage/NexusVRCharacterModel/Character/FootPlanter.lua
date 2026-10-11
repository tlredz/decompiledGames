local createVector = vector.create
local new = CFrame.new
local Angles = CFrame.Angles
local new2 = Vector3.new
local rad = math.rad
local atan2 = math.atan2
local acos = math.acos
local min = math.min
local max = math.max
local abs = math.abs
local log = math.log
return {
	CreateSolver = function(_, instance, p)
		local v = {}
		local parent = instance.Parent
		local v2 = 1.2
		local v3 = 0.85
		local v4 = 1.65
		local v5 = 0.6
		local v6 = 1

		local function flatten(data) -- 2 equivalent calls inferred from this helper
			local x = data.X
			local y = data.Y
			local z = data.Z
			local x2 = data.lookVector.X
			local z2 = data.lookVector.Z
			return new(x, y, z) * Angles(0, atan2(x2, z2), 0)
		end

		local p2 = nil
		local now = nil
		local flag = false

		local function getVelocity(cframe)
			if flag then
				flag = true
				tick()
				p2 = cframe.p
				return (new2())
			elseif now then
				local now2 = tick()
				local p3 = cframe.p
				local v7 = (p3 - p2) * 1 / (now2 - now)
				now = now2
				p2 = p3
				return v7
			else
				now = tick()
				p2 = cframe.p
				return (new2())
			end
		end

		local function getWalkSpeed(velocity) -- 2 equivalent calls inferred from this helper
			return new2(velocity.x, 0, velocity.z).magnitude
		end

		local function getWalkDirection(velocity) -- 1 equivalent call inferred from this helper
			if velocity.magnitude > 0 then
				return velocity.unit
			end

			return createVector(0, 0, -1)
		end

		local function isWalking(velocity) -- 1 equivalent call inferred from this helper
			return getWalkSpeed(velocity) > 2 -- inferred equivalent call
		end

		local function getBaseCFrame() -- 2 equivalent calls inferred from this helper
			return instance.CFrame * new(0, -instance.Size.Y / 2 - 2, 0)
		end

		local function getBaseRotationY() -- 1 equivalent call inferred from this helper
			local lookVector = getBaseCFrame().lookVector -- inferred equivalent call
			return (atan2(lookVector.X, lookVector.Z))
		end

		local FindCollidablePartOnRay = require(script.Parent.Parent:WaitForChild("Util"):WaitForChild("FindCollidablePartOnRay"))

		local function FindPartOnRay(ray, parent2) -- 4 equivalent calls inferred from this helper
			return FindCollidablePartOnRay(ray.Origin, ray.Direction, parent2, instance)
		end

		local otherLeg = nil
		local otherLeg2 = nil
		local v7 = {}
		local v8 = nil

		local function initLegs()
			local v9 = flatten(getBaseCFrame()) -- inferred equivalent call
			v8 = v9
			otherLeg = {
				OffsetModifier = new(-v2 / 2, 0, 0),
				Side = -1,
				StepCycle = 0,
				FootPosition = v9 * new(-v2 / 2, 0, 0).p,
				LastStepTo = v9 * new(-v2 / 2, 0, 0).p,
				Takeoff = v9 * new(-v2 / 2, 0, 0).p
			}
			otherLeg2 = {
				OffsetModifier = new(v2 / 2, 0, 0),
				Side = 1,
				StepCycle = 0,
				FootPosition = v9 * new(v2 / 2, 0, 0).p,
				LastStepTo = v9 * new(-v2 / 2, 0, 0).p,
				Takeoff = v9 * new(-v2 / 2, 0, 0).p
			}
			otherLeg.OtherLeg = otherLeg2
			otherLeg2.OtherLeg = otherLeg
			v7 = { otherLeg2, otherLeg }
		end

		local v9 = 1

		local function UpdateScaling() -- 2 equivalent calls inferred from this helper
			local value = p and p.Value or 1
			local v10 = value / v9
			v9 = value
			v2 *= v10
			v3 *= v10
			v4 *= v10
			v5 *= v10
			v6 *= v10
			otherLeg.OffsetModifier = new(-v2 / 2, 0, 0)
		end

		if p then
			p.Changed:Connect(function()
				if otherLeg then
					UpdateScaling() -- inferred equivalent call
				end
			end)
		end

		local v10 = 1
		local v11 = false

		local function getStrideForward() -- 2 equivalent calls inferred from this helper
			if v10 > 0 then
				return v3 + v3 * 1 * v10
			end

			return v3 + v3 * 0.5 * v10
		end

		local function getStrideFull() -- 5 equivalent calls inferred from this helper
			if v10 > 0 then
				return v3 + v4 + (v3 + v4) * 1.5 * v10
			end

			return v3 + v4 + (v3 + v4) * 0.5 * v10
		end

		local function snapDown(p3)
			local v12 = p3 + createVector(0, 2, 0)
			local partOnRay, v13 = FindPartOnRay(Ray.new(v12, createVector(0, -500, 0)), parent) -- inferred equivalent call

			if not partOnRay then
				return p3, createVector(0, 1, 0)
			end

			local partOnRay2, v14 = FindPartOnRay( -- inferred equivalent call
				Ray.new(v12 + createVector(0, 0, 0.01), createVector(0, -500, 0)),
				parent
			)
			local partOnRay3, v15 = FindPartOnRay( -- inferred equivalent call
				Ray.new(v12 + createVector(0, 0, -0.01), createVector(0, -500, 0)),
				parent
			)
			local partOnRay4, v16 = FindPartOnRay( -- inferred equivalent call
				Ray.new(v12 + createVector(0.01, 0, 0), createVector(0, -500, 0)),
				parent
			)
			local unit

			if partOnRay2 and partOnRay3 and partOnRay4 then
				unit = (v14 - v15):Cross(v15 - v16).unit

				if unit.Y < 0 then
					unit = -unit
				end
			end

			return v13, unit
		end

		local function fixFeetPositionsY() -- 2 equivalent calls inferred from this helper
			for _, v12 in pairs(v7) do
				local footPosition, _ = snapDown(v12.FootPosition)
				v12.FootPosition = footPosition
			end
		end

		local v12 = nil

		function v.GetFeetCFrames(_)
			if not otherLeg2 then
				initLegs()
				UpdateScaling() -- inferred equivalent call
			end

			local now2 = tick()

			if not v12 then
				v12 = now2
			end

			local stepCycle = now2 - v12
			v12 = now2
			local velocity = getVelocity(instance.CFrame)
			local walkSpeed = getWalkSpeed(velocity) -- inferred equivalent call
			local v13 = flatten(instance.CFrame) -- inferred equivalent call
			local lookVector = v13.lookVector
			local cross = lookVector:Cross(createVector(0, 1, 0))
			local walkDirection = getWalkDirection(velocity) -- inferred equivalent call
			local cross2 = walkDirection:Cross(createVector(0, 1, 0))
			v10 = max(-1, (min(1, log(walkSpeed / 16) / 0.6931471805599453)))
			local v14 = otherLeg2.StepCycle > 0
			local v15 = otherLeg.StepCycle > 0
			local function spline(p3, p4, list)
				if p4 == 1 then
					return list[1]
				end

				local v16 = 1 - p3

				for i = 1, p4 - 1 do
					list[i] = v16 * list[i] + p3 * list[i + 1]
				end

				return spline(p3, p4 - 1, list)
			end

			local function positionFootByCycle(state, lastStepTo)
				local v16 = lastStepTo - state.Takeoff
				local v17 = cross2 * state.Side
				local _magnitude = v16.magnitude
				local v18 = v17 * (v2 / 2) * 0.3
				local vector = new2(0, v5 * 1.3 * (1 / state.StepSpeedMod), 0)
				local v19 = state.Takeoff + v16 * 1 / 2 + vector + v18
				local v20 = state.Takeoff + v16 * 0.9 + vector + v18
				local v21 = state.StepCycle ^ (_G.A or 1)
				local v22 = { state.Takeoff, v19, v20, lastStepTo }
				local v23 = 1 - v21
				v22[1] = v23 * v22[1] + v21 * v22[2]
				v22[2] = v23 * v22[2] + v21 * v22[3]
				v22[3] = v23 * v22[3] + v21 * v22[4]
				local v24 = spline(v21, 3, v22)
				local magnitude = (v24 - state.FootPosition).magnitude
				local footPosition

				if stepCycle * walkSpeed * 2 < magnitude then
					local v25 = (1 - state.StepCycle) * state.FootPosition + state.StepCycle * v24
					footPosition = state.FootPosition + (v24 - state.FootPosition).unit * stepCycle * walkSpeed * 2

					if (v25 - v24).magnitude < (footPosition - v24).magnitude then
						footPosition = v25
					end
				else
					footPosition = v24
				end

				state.FootPosition = footPosition
				state.LastStepTo = lastStepTo
			end

			local walking = isWalking(velocity) -- inferred equivalent call

			if walking then
				v11 = false
			end

			if walking then
				local v16 = cross2 * (v2 / 2) * 0.5
				local p3 = (v13 * otherLeg.OffsetModifier + getStrideForward() * walkDirection - otherLeg.Side * v16).p -- inferred equivalent call
				local p4 = (v13 * otherLeg2.OffsetModifier + getStrideForward() * walkDirection - otherLeg2.Side * v16).p -- inferred equivalent call
				local aheadStep, normalHint = snapDown(p3)
				local aheadStep2, normalHint2 = snapDown(p4)

				if
					v15
					and otherLeg.AheadStep
					and not ((aheadStep - otherLeg.AheadStep).magnitude < stepCycle * walkSpeed)
				then
					otherLeg.AheadStep += (aheadStep - otherLeg.AheadStep).unit * stepCycle * walkSpeed * 2
				else
					otherLeg.AheadStep = aheadStep
				end

				otherLeg.NormalHint = normalHint

				if
					v14
					and otherLeg2.AheadStep
					and not ((aheadStep2 - otherLeg2.AheadStep).magnitude < stepCycle * walkSpeed)
				then
					otherLeg2.AheadStep += (aheadStep2 - otherLeg2.AheadStep).unit * stepCycle * walkSpeed * 2
				else
					otherLeg2.AheadStep = aheadStep2
				end

				otherLeg2.NormalHint = normalHint2
				local v17 = 0.9 - max(0, v10) * 0.3
				local v18 = walkSpeed / getStrideFull() * v17 -- inferred equivalent call

				if v14 or v15 then
					if v14 and v15 then
						for _, v19 in pairs(v7) do
							v19.StepCycle = min(1, v19.StepCycle + stepCycle * v18 * v19.StepSpeedMod)
							positionFootByCycle(v19, v19.AheadStep)

							if v19.StepCycle == 1 then
								v19.StepCycle = 0
							end
						end
					else
						for _, v19 in pairs(v7) do
							if not (v19.StepCycle > 0) then
								continue
							end

							v19.StepCycle = min(1, v19.StepCycle + stepCycle * v18 * v19.StepSpeedMod)
							positionFootByCycle(v19, v19.AheadStep)

							if v17 < v19.StepCycle then
								v19.OtherLeg.StepSpeedMod = 1
								v19.OtherLeg.StepCycle = stepCycle
								v19.OtherLeg.Takeoff = v19.OtherLeg.FootPosition
								positionFootByCycle(v19.OtherLeg, v19.AheadStep)
							end

							if v19.StepCycle ~= 1 then
								break
							end

							v19.StepCycle = 0
							break
						end
					end
				elseif (otherLeg2.FootPosition - otherLeg2.AheadStep).magnitude < (otherLeg.FootPosition - otherLeg.AheadStep).magnitude then
					local v19 = min(
						0.9,
						(max(0, (otherLeg2.FootPosition - otherLeg2.AheadStep).magnitude / getStrideFull())) -- inferred equivalent call
					)
					otherLeg2.StepSpeedMod = 1 / (1 - v19)
					otherLeg2.StepCycle = stepCycle
					otherLeg2.Takeoff = otherLeg2.FootPosition
				else
					local v19 = min(
						0.9,
						(max(0, (otherLeg.FootPosition - otherLeg.AheadStep).magnitude / getStrideFull())) -- inferred equivalent call
					)
					otherLeg.StepSpeedMod = 1 / (1 - v19)
					otherLeg.StepCycle = stepCycle
					otherLeg.Takeoff = otherLeg.FootPosition
				end
			else
				if v14 or v15 then
					for _, v16 in pairs(v7) do
						if not (v16.StepCycle > 0) then
							continue
						end

						v16.StepCycle = min(1, v16.StepCycle + stepCycle * 2)
						local p3 = (v13 * v16.OffsetModifier).p
						local v17 = v16.LastStepTo - p3
						local magnitude = v17.magnitude
						local v18

						if v6 < magnitude then
							v18 = p3 + v17.unit * v6
						else
							v18 = v16.LastStepTo
						end

						local aheadStep, normalHint = snapDown(v18)
						v16.AheadStep = aheadStep
						v16.NormalHint = normalHint
						positionFootByCycle(v16, aheadStep)

						if v16.StepCycle == 1 then
							v16.StepCycle = 0
						end
					end
				else
					fixFeetPositionsY() -- inferred equivalent call
				end

				if otherLeg.StepCycle == 0 and otherLeg2.StepCycle == 0 then
					local p3 = (v13 * otherLeg.OffsetModifier).p
					local p4 = (v13 * otherLeg2.OffsetModifier).p
					local vector = otherLeg.FootPosition - p3
					local vector2 = otherLeg2.FootPosition - p4
					local v16 = abs(vector:Dot(lookVector) - vector2:Dot(lookVector)) > 3
					local v17 = acos((min(1, (max(-1, vector.unit:Dot(vector2.unit))))))
					local v18 = abs(vector.magnitude - vector2.magnitude)
					local dot = vector:Dot(cross)

					if v2 / 4 < dot then
						v11 = false
						otherLeg.Takeoff = otherLeg.FootPosition
						otherLeg.StepCycle = stepCycle
						local v19 = vector2.unit * 0.5

						if vector2.magnitude == 0 then
							v19 = -cross * 0.5
						elseif vector2:Dot(cross) > 0 then
							v19 = (vector2 - 2 * cross * vector2:Dot(cross)).unit * 0.5
						end

						otherLeg.LastStepTo = p3 + v19

						if (otherLeg.LastStepTo - otherLeg.Takeoff).magnitude < 0.5 then
							otherLeg.StepCycle = 0
						end

						local v20 = min(
							0.9,
							(max(0, (otherLeg.FootPosition - otherLeg.LastStepTo).magnitude / getStrideFull())) -- inferred equivalent call
						)
						otherLeg.StepSpeedMod = 1 / (1 - v20)
					elseif vector2:Dot(cross) < -v2 / 4 then
						v11 = false
						otherLeg2.Takeoff = otherLeg2.FootPosition
						otherLeg2.StepCycle = stepCycle
						local v19 = vector.unit * 0.5

						if vector.magnitude == 0 then
							v19 = cross * 0.5
						elseif vector:Dot(cross) < 0 then
							v19 = (vector - 2 * cross * vector:Dot(cross)).unit * 0.5
						end

						otherLeg2.LastStepTo = p4 + v19

						if (otherLeg.LastStepTo - otherLeg.Takeoff).magnitude < 0.5 then
							otherLeg.StepCycle = 0
						end

						local v20 = min(
							0.9,
							(max(0, (otherLeg2.FootPosition - otherLeg2.LastStepTo).magnitude / getStrideFull())) -- inferred equivalent call
						)
						otherLeg2.StepSpeedMod = 1 / (1 - v20)
					elseif not v11 and (v17 < 2.6179938779914944 or v18 > 0.2 or v16) then
						v11 = true
						local v19

						if vector.magnitude > vector2.magnitude then
							v19 = otherLeg
						else
							v19 = otherLeg2
							p3 = p4
							vector2 = vector
						end

						v19.StepCycle = stepCycle
						v19.Takeoff = v19.FootPosition
						v19.StepSpeedMod = 1

						if v16 then
							v19.LastStepTo = p3 - 0.5 * vector2
						else
							v19.LastStepTo = p3 - vector2
						end

						if (v19.Takeoff - v19.LastStepTo).magnitude < 0.2 then
							v19.StepCycle = 0
						end
					end
				end

				fixFeetPositionsY() -- inferred equivalent call
			end

			local footPosition = otherLeg2.FootPosition
			local footPosition2 = otherLeg.FootPosition
			local baseRotationY = getBaseRotationY() -- inferred equivalent call
			local cframe = Angles(0, 0.08726646259971647 + baseRotationY, 0)
			local cframe2 = Angles(0, -0.08726646259971647 + baseRotationY, 0)
			return new(footPosition) * cframe, new(footPosition2) * cframe2
		end

		function v.OffsetFeet(_, p3)
			flag = true

			for _, v13 in pairs(v7) do
				v13.FootPosition += p3
				v13.LastStepTo += p3

				if v13.Takeoff then
					v13.Takeoff += p3
				end

				if v13.AheadStep then
					v13.AheadStep += p3
				end
			end

			flag = true
		end

		return v
	end
}