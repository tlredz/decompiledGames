local createVector = vector.create
local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")
local module = require("../mod/tween")
local module2 = require("../mod/shape")
local module3 = require("../mod/utility")
local module4 = require("../obj/Bezier")
local module5 = require("../pkg/Promise")
require("../obj/ObjectCache")
local v = {
	Box = { Volume = module2.getPointWithinBox, Surface = module2.getPointOnBox },
	Cylinder = {
		Volume = function(p, p2, p3, p4, p5)
			return module2.getPointWithinCylinder(p, 0, p5, p2, p3, p4)
		end,
		Surface = function(p, p2, p3, p4, p5)
			return module2.getPointWithinCylinder(p, 1, p5, p2, p3, p4)
		end
	},
	Sphere = {
		Volume = function(p, p2, p3, p4, p5)
			return module2.getPointWithinSphere(p, 0, p5, p2, p3, p4)
		end,
		Surface = function(p, p2, p3, p4, p5)
			return module2.getPointWithinSphere(p, 1, p5, p2, p3, p4)
		end
	},
	Disc = {
		Volume = function(p, p2, p3, p4, p5)
			return module2.getPointWithinDisc(p, 0, p5, p2, p3, p4)
		end,
		Surface = function(p, p2, p3, p4, p5)
			return module2.getPointWithinDisc(p, 1, p5, p2, p3, p4)
		end
	}
}
local v2 = nil
local Bezier = {}

function Bezier.init(p)
	v2 = p
end

function Bezier.deinit()
	v2 = nil
end

function Bezier.emit(instance, instance2, list, flag: boolean?)
	local points = instance:FindFirstChild("Points")

	if not (points and points:IsA("Attachment") and v2) then
		return
	end

	local attribute = module3.getAttribute(instance, "EmitDelay", 0)
	local attribute2 = module3.getAttribute(instance, "EmitCount", 1)
	local attribute3 = module3.getAttribute(instance, "EmitDuration", 0)
	local attribute4 = module3.getAttribute(instance, "DestroyDelay", 0)
	local rangeAttribute = module3.getRangeAttribute(
		instance,
		"Duration",
		NumberRange.new(1, 1),
		NumberRange.new(0, 1e999)
	)
	local enumAttribute = module3.getEnumAttribute(instance, "ShapeFace", "Outward", {
		"InAndOut",
		"Inward",
		"Outward"
	})
	local attribute5 = module3.getAttribute(instance, "SpreadAngle", createVector(0, 0, 0))
	local attribute6 = module3.getAttribute(instance, "SyncPosition", false)
	local attribute7 = module3.getAttribute(instance, "MirrorPaths", true)
	local attribute8 = module3.getAttribute(instance, "MirrorRotation", createVector(0, 0, 180))
	local attribute9 = module3.getAttribute(instance, "FacePath", false)
	local attribute10 = module3.getAttribute(instance, "ArcSpace", false)
	local attribute11 = module3.getAttribute(instance, "ShapePartial", 1)
	local enumAttribute2 = module3.getEnumAttribute(instance, "Shape", "Box", {
		"Box",
		"Cylinder",
		"Sphere",
		"Disc"
	})
	local enumAttribute3 = module3.getEnumAttribute(instance, "ShapeStyle", "Volume", { "Volume", "Surface" })
	local v3 = Enum.NormalId[module3.getEnumAttribute(instance, "EmissionDirection", "Top", {
		"Top",
		"Bottom",
		"Left",
		"Right",
		"Front",
		"Back"
	})]
	local attribute12 = module3.getAttribute(instance, "ProjectileEnabled", false)
	local attribute13 = module3.getAttribute(instance, "MatchEndDirection", false)
	local attribute14 = module3.getAttribute(instance, "ProjectileSpeed", 30)
	local rangeAttribute2 = module3.getRangeAttribute(
		instance,
		"ProjectileLifetime",
		NumberRange.new(1, 1),
		NumberRange.new(0, 1e999)
	)
	local attribute15 = module3.getAttribute(instance, "HitboxEnabled", false)
	local attribute16 = module3.getAttribute(instance, "HitboxCollisionGroup", "Default")
	local attribute17 = module3.getAttribute(instance, "HitboxFilterTag", "")
	local attribute18 = module3.getAttribute(instance, "HitboxFilterType", "Exclude")
	local attribute19 = module3.getAttribute(instance, "HitboxIgnoreCanCollide", false)
	local rangeAttribute3 = module3.getRangeAttribute(instance, "RotSpeed_Start", NumberRange.new(0, 0))
	local rangeAttribute4 = module3.getRangeAttribute(instance, "RotSpeed_End", NumberRange.new(0, 0))
	local attribute20 = module3.getAttribute(instance, "MinInitRot", createVector(0, 0, 0))
	local attribute21 = module3.getAttribute(instance, "MaxInitRot", createVector(0, 0, 0))
	local attribute22 = module3.getAttribute(instance, "Speed_Start", 1)
	local attribute23 = module3.getAttribute(instance, "Speed_End", 1)
	local v4 = v[enumAttribute2] and v[enumAttribute2][enumAttribute3]

	if not v4 then
		return
	end

	local v5 = {}
	local v6 = attribute3 > 0
	task.wait(attribute)

	if v6 and not flag then
		instance:SetAttribute("Enabled", true)

		if attribute22 ~= attribute23 then
			instance:SetAttribute("SpeedTweening", true)
			table.insert(
				list,
				module.fromParams(
					module3.getAttribute(instance, "Speed_Curve", module3.default_bezier),
					module3.getAttribute(instance, "Speed_Duration", 0.1),
					function(p, p2)
						instance:SetAttribute("SpeedOverride", module3.lerp(attribute22, attribute23, p))
						return p2
					end,
					nil,
					function()
						instance:SetAttribute("SpeedTweening", nil)
					end
				)
			)
		end

		task.wait(attribute3)
		instance:SetAttribute("Enabled", false)
		instance:SetAttribute("SpeedOverride", nil)
	elseif attribute2 > 0 then
		local size = nil
		local cframe = nil
		local parent = instance.Parent

		if not parent then
			return
		end

		if not (parent:IsA("BasePart") or parent:IsA("Attachment")) then
			parent = instance
		end

		if parent:IsA("BasePart") then
			size = parent.Size
			cframe = parent.CFrame
		elseif parent:IsA("Attachment") then
			cframe = parent.WorldCFrame
			size = createVector(0, 0, 0)
		end

		if not cframe then
			return
		end

		local attachment = instance:FindFirstChild("End")
		local t1 = attachment and attachment:FindFirstChild("T1")

		if attachment and not attachment:IsA("Attachment") then
			attachment = nil
		end

		if t1 and not t1:IsA("Attachment") then
			t1 = nil
		end

		local bezierPoints = module3.getBezierPoints(points)
		local random = Random.new()
		local v7 = not attachment and module4.new(bezierPoints)
		local overlapParams = OverlapParams.new()
		overlapParams.MaxParts = 1
		overlapParams.FilterType = Enum.RaycastFilterType[attribute18]
		overlapParams.CollisionGroup = attribute16
		overlapParams.RespectCanCollide = not attribute19
		overlapParams:AddToFilter(CollectionService:GetTagged(attribute17))

		if attribute18 == "Exclude" then
			overlapParams:AddToFilter({ workspace.Terrain, parent, points:FindFirstAncestorOfClass("Part") })
		end

		for _ = 1, attribute2 do
			local number = random:NextNumber(rangeAttribute3.Min, rangeAttribute3.Max)
			local number2 = random:NextNumber(rangeAttribute4.Min, rangeAttribute4.Max)
			local vector = vector.create(
				random:NextNumber(attribute20.x, attribute21.x),
				random:NextNumber(attribute20.y, attribute21.y),
				random:NextNumber(attribute20.z, attribute21.z)
			)
			local number3 = random:NextNumber(rangeAttribute.Min, rangeAttribute.Max)
			local v8 = attribute12 and random:NextNumber(rangeAttribute2.Min, rangeAttribute2.Max)
			table.insert(v5, module5.new(function(callback)
				local v9

				if parent:IsA("Attachment") then
					v9 = cframe * CFrame.new(createVector(0, 0, 0), Vector3.FromNormalId(v3)).Rotation
				else
					v9 = v4(nil, cframe, size, v3, attribute11)
				end

				local vector2 = Vector3.FromNormalId(v3)
				local cross = vector2:Cross(cframe.LookVector)

				if cross.Magnitude < 0.001 then
					cross = vector2:Cross(cframe.UpVector)
				end

				local v10 = v9 * (CFrame.fromAxisAngle(
					vector2,
					(math.rad((random:NextNumber(-attribute5.x, attribute5.x))))
				) * CFrame.fromAxisAngle(cross, (math.rad((random:NextNumber(-attribute5.y, attribute5.y))))))

				if enumAttribute == "Inward" or enumAttribute == "InAndOut" and random:NextInteger(0, 1) == 1 then
					v10 *= CFrame.fromOrientation(0, 3.141592653589793, 0)
				end

				if
					attachment
					and attribute7
					and (v10.Position - attachment.WorldPosition).Unit:Dot(v10.RightVector) >= 0
				then
					local v11 = attribute8 * module3.DEG_TO_RAD
					v10 *= CFrame.fromOrientation(v11.x, v11.y, v11.z)
				end

				local v11 = v7

				if attachment then
					local worldPositions = {}

					for k, bezierPoint in bezierPoints do
						local worldPosition

						if k == #bezierPoints - 1 then
							worldPosition = t1 and t1.WorldPosition or attachment.WorldPosition
						elseif k == #bezierPoints then
							worldPosition = attachment.WorldPosition
						else
							worldPosition = v10 * (bezierPoint - bezierPoints[1])
						end

						table.insert(worldPositions, worldPosition)
					end

					v11 = module4.new(worldPositions)
				end

				local function getPos(p: number) -- 3 equivalent calls inferred from this helper
					local v12 = attribute10 and v11:getPositionArcSpace(p) or v11:getPosition(p)

					if attachment then
						return v12
					end

					return v10 * (v12 - bezierPoints[1])
				end

				local guid = HttpService:GenerateGUID(false)

				if not v2 then
					callback()
					return
				end

				local v12 = v2:get(guid)
				v12.CFrame = CFrame.new(getPos(0)) -- inferred equivalent call
				local real = v12._getReal()
				module3.copyProperties(instance2, real, module3.COPY_PART_PROPERTIES)
				module3.copyProperties(instance2, real, module3.COPY_EXTENDED_PART_PROPERTIES)
				local clone = instance2:Clone()

				for _, child in clone:GetChildren() do
					child.Parent = real
				end

				clone:Destroy()
				local emitOnFinish = real:FindFirstChild("EmitOnFinish")

				if emitOnFinish then
					emitOnFinish.Parent = nil
					table.insert(list, emitOnFinish)
				end

				if shared.vfx and #real:GetChildren() ~= 0 then
					local v13 = shared.vfx.emit(real)
					table.insert(v5, v13.Finished)
				end

				table.insert(list, function()
					if v2 then
						v2:free(guid)
					end
				end)
				local v13 = createVector(0, 0, 0)
				local v14 = createVector(0, 0, 0)
				local flag2 = false

				local function onFinish()
					if flag2 then
						return
					end

					flag2 = true
					local children = emitOnFinish and emitOnFinish:GetChildren()

					if not children or #children == 0 then
						callback()
						return
					end

					for _, v15 in children do
						v15.Parent = real
					end

					shared.vfx.emit(table.unpack(children)).Finished:finally(function()
						callback()
					end)
				end

				local function shapecast() -- 2 equivalent calls inferred from this helper
					if not attribute15 then
						return
					end

					if workspace:GetPartsInPart(real, overlapParams)[1] then
						return true
					end

					return false
				end

				local function getOriginCFrame() -- 3 equivalent calls inferred from this helper
					local worldCFrame = cframe

					if parent:IsA("BasePart") then
						return parent.CFrame
					end

					if parent:IsA("Attachment") then
						worldCFrame = parent.WorldCFrame
					end

					return worldCFrame
				end

				local v15 = false
				local identity = CFrame.identity
				local lerped = attribute22
				local lerped2 = number
				local cframe2 = CFrame.fromOrientation(vector.x, vector.y, vector.z)
				local v16

				if attribute22 == attribute23 or instance:GetAttribute("SpeedOverride") then
					v16 = nil
				else
					v16 = module.fromParams(
						module3.getAttribute(instance, "Speed_Curve", module3.default_bezier),
						module3.getAttribute(instance, "Speed_Duration", 0.1),
						function(p, p2)
							lerped = module3.lerp(attribute22, attribute23, p)
							return p2
						end
					)
					table.insert(list, v16)
				end

				if number ~= number2 then
					table.insert(
						list,
						module.fromParams(
							module3.getAttribute(instance, "RotSpeed_Curve", module3.default_bezier),
							number3,
							function(p, p2)
								lerped2 = module3.lerp(number, number2, p)
								return p2 * (instance:GetAttribute("SpeedOverride") or lerped)
							end,
							v16
						)
					)
				end

				table.insert(
					list,
					module.fromParams(
						module3.getAttribute(instance, "Easing_Curve", module3.linear_bezier),
						number3,
						function(p, p2, p3)
							local pos = getPos(p) -- inferred equivalent call
							local cframe3 = CFrame.new(pos)

							if attribute9 then
								local pos2 = getPos(math.clamp((p3 + 1 / 60) / number3, 0, 1)) -- inferred equivalent call

								if pos == pos2 then
									cframe3 *= identity.Rotation
								else
									cframe3 = CFrame.lookAt(pos, pos2)
								end
							end

							local v17 = vector:Sign() * lerped2 * module3.DEG_TO_RAD * p2
							cframe2 *= CFrame.fromOrientation(v17.x, v17.y, v17.z)
							identity = cframe3
							local cframe4 = cframe3 * cframe2

							if attribute6 then
								v12.CFrame = getOriginCFrame() * cframe:ToObjectSpace(cframe4) -- inferred equivalent call
							else
								v12.CFrame = cframe4
							end

							v14 = (pos - v13) / p2
							v13 = pos

							if shapecast() then -- inferred equivalent call
								onFinish()
								v15 = true
								return nil
							else
								local speedOverride = instance:GetAttribute("SpeedOverride") or lerped
								lerped = speedOverride

								if speedOverride == 0 then
									local v18

									if v16 then
										v18 = not v16.Connected
									else
										v18 = not instance:GetAttribute("SpeedTweening")
									end

									if v18 then
										return nil
									end
								end

								if attribute12 and p * number3 < v8 or not attribute12 then
									return p2 * speedOverride
								end

								onFinish()
								return nil
							end
						end,
						v16,
						function(p)
							if attribute12 and not v15 then
								local lookVector

								if attribute13 and attachment then
									lookVector = attachment.WorldCFrame.LookVector
								else
									lookVector = v14.Unit
								end

								v14 = (lookVector ~= lookVector and createVector(0, 0, 0) or lookVector) * attribute14
								local position = real.Position
								local originCFrame = getOriginCFrame() -- inferred equivalent call
								module.timer(v8, function(p2, p3)
									if attribute6 then
										v12.CFrame = getOriginCFrame() * originCFrame:ToObjectSpace(CFrame.new(position + v14 * p3)) -- inferred equivalent call
									else
										v12.CFrame = CFrame.new(position + v14 * p3) * real.CFrame.Rotation
									end

									if shapecast() then -- inferred equivalent call
										onFinish()
										v15 = true
										return nil
									else
										local speedOverride = instance:GetAttribute("SpeedOverride") or lerped
										lerped = speedOverride

										if speedOverride > 0 then
											return p2 * speedOverride
										end

										if p3 > 0 then
											local v17

											if v16 then
												v17 = v16.Connected
											else
												v17 = instance:GetAttribute("SpeedTweening")
											end

											if v17 then
												return p2 * speedOverride
											end
										end

										return nil
									end
								end, v16, list, module3.RENDER_PRIORITY + list.depth)

								if not v15 then
									onFinish()
								end
							elseif p then
								onFinish()
							end
						end,
						true,
						module3.RENDER_PRIORITY + list.depth
					)
				)
			end))
		end

		module5.all(v5):await()
		task.wait(attribute4)
	end
end

return Bezier