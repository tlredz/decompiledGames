local createVector = vector.create
local parent = script.Parent
local RunService = game:GetService("RunService")
require(parent.Types)
local v = {}

local function getValue(instance, p: string, p2)
	return instance:GetAttribute(`__moonlite_{p}`) or p2
end

local function setValue(instance, p: string, p2, p3)
	local formatted = `__moonlite_{p}`

	if p2 == p3 then
		p2 = nil
	end

	instance:SetAttribute(formatted, p2)
end

local function BoundProp(p) -- 8 equivalent calls inferred from this helper
	return function(p2, p3)
		assert(p.Get)
		return {
			Get = function()
				return p.Get(p2, p3)
			end,
			Set = function(p4)
				p.Set(p4, p2, p3)
			end
		}
	end
end

local function LazyAction(fn) -- 8 equivalent calls inferred from this helper
	return function(p)
		return {
			Default = false,
			Set = function(flag: boolean)
				if flag then
					fn(p)
				end
			end
		}
	end
end

local function setCameraActive(state, activeCamera, flag: boolean) -- 2 equivalent calls inferred from this helper
	if flag and not state._cameraRenderBound then
		local function updateCamera() -- 1 equivalent call inferred from this helper
			local cameraAttachToPart = state._cameraAttachToPart
			local cameraLookAtPart = state._cameraLookAtPart

			if cameraAttachToPart then
				local cframe = cameraAttachToPart.CFrame

				if cameraLookAtPart then
					cframe = CFrame.new(cframe.Position, cameraLookAtPart.Position)
				end

				activeCamera.CFrame = cframe
			end
		end

		RunService:BindToRenderStep("MoonliteRenderCamera", 1000, updateCamera)
		state._cameraRenderBound = true
		updateCamera() -- inferred equivalent call

		if not state.KeepCameraType then
			activeCamera.CameraType = Enum.CameraType.Scriptable
		end
	elseif not flag and state._cameraRenderBound then
		RunService:UnbindFromRenderStep("MoonliteRenderCamera")

		if not state.KeepCameraType then
			activeCamera.CameraType = Enum.CameraType.Custom
		end

		state._cameraRenderBound = false
	end
end

v.Camera = {
	AttachToPart = BoundProp({ -- inferred equivalent call
		Get = function(_, p)
			return p._cameraAttachToPart
		end,
		Set = function(cameraAttachToPart, activeCamera, state)
			if cameraAttachToPart then
				state._activeCamera = activeCamera
				state._cameraAttachToPart = cameraAttachToPart
				setCameraActive(state, activeCamera, true) -- inferred equivalent call
			else
				state._cameraAttachToPart = nil
			end
		end
	}),
	LookAtPart = BoundProp({ -- inferred equivalent call
		Get = function(_, p)
			return p._cameraLookAtPart
		end,
		Set = function(cameraLookAtPart, activeCamera, state)
			if cameraLookAtPart then
				state._activeCamera = activeCamera
				state._cameraLookAtPart = cameraLookAtPart
				setCameraActive(state, activeCamera, true) -- inferred equivalent call

				if state._updateCamera then
					state._updateCamera()
				end
			else
				state._cameraLookAtPart = nil

				if not state._cameraAttachToPart and state._cameraRenderBound then
					RunService:UnbindFromRenderStep("MoonliteRenderCamera")

					if not state.KeepCameraType then
						activeCamera.CameraType = Enum.CameraType.Custom
					end

					state._cameraRenderBound = false
				end
			end
		end
	})
}
v.Terrain = {}
local v2 = {
	Camera = { AttachToPart = true, LookAtPart = true },
	Humanoid = {
		AddAccessory = true,
		ChangeState = true,
		EquipTool = true,
		MoveTo = true,
		Move = true,
		PlayEmote = true,
		RemoveAccessories = true,
		TakeDamage = true,
		UnequipTools = true
	},
	ParticleEmitter = { Emit = true, Clear = true },
	Sound = {
		PlayOnce = true,
		SetTime = true,
		Play = true,
		Resume = true,
		Pause = true,
		Stop = true
	}
}

for _, v3 in Enum.Material:GetEnumItems() do
	local v4 = v3

	if not pcall(function()
		workspace.Terrain:GetMaterialColor(v4)
	end) then
		continue
	end

	local v5 = v3
	local v6 = v3
	v.Terrain[`MC_{v3.Name}`] = BoundProp({ -- inferred equivalent call
		Get = function(object)
			return object:GetMaterialColor(v5)
		end,
		Set = function(color: Color3, object)
			object:SetMaterialColor(v6, color)
		end
	})
end

local color = Color3.new(1, 1, 1)
v.Model = {
	CFrame = BoundProp({ -- inferred equivalent call
		Get = function(instance)
			return instance:GetPivot()
		end,
		Set = function(cframe: CFrame, instance)
			instance:PivotTo(cframe)
		end
	}),
	Color = BoundProp({ -- inferred equivalent call
		Get = function(instance)
			return instance:GetAttribute("__moonlite_Color") or color
		end,
		Set = function(color2: Color3, folder)
			for _, part in folder:GetDescendants() do
				if not part:IsA("BasePart") then
					continue
				end

				local color3 = part.Color
				local __moonlite_Color = part:GetAttribute("__moonlite_Color") or color3

				if __moonlite_Color == color2 then
					continue
				end

				local v3

				if color2 ~= __moonlite_Color then
					v3 = color2
				end

				part:SetAttribute("__moonlite_Color", v3)
				part.Color = color2
			end

			if color2 == color then
				color2 = nil
			end

			folder:SetAttribute("__moonlite_Color", color2)
		end
	}),
	Scale = BoundProp({ -- inferred equivalent call
		Get = function(object)
			return object:GetScale()
		end,
		Set = function(p: number, instance)
			instance:ScaleTo(p)
		end
	}),
	Reflectance = BoundProp({ -- inferred equivalent call
		Get = function(instance)
			return instance:GetAttribute("__moonlite_Reflectance") or 0
		end,
		Set = function(p: number, folder)
			if (folder:GetAttribute("__moonlite_Reflectance") or 0) ~= p then
				for _, part in folder:GetDescendants() do
					if not part:IsA("BasePart") then
						continue
					end

					local reflectance = part.Reflectance
					local __moonlite_BaseReflectance = part:GetAttribute("__moonlite_BaseReflectance") or reflectance
					part.Reflectance = __moonlite_BaseReflectance + (1 - __moonlite_BaseReflectance) * p
				end

				if p == 0 then
					p = nil
				end

				folder:SetAttribute("__moonlite_Reflectance", p)
			end
		end
	}),
	Transparency = BoundProp({ -- inferred equivalent call
		Get = function(instance)
			return instance:GetAttribute("__moonlite_Transparency") or 0
		end,
		Set = function(localTransparencyModifier: number, folder)
			if (folder:GetAttribute("__moonlite_Transparency") or 0) ~= localTransparencyModifier then
				for _, part in folder:GetDescendants() do
					if part:IsA("BasePart") then
						part.LocalTransparencyModifier = localTransparencyModifier
					end
				end

				if localTransparencyModifier == 0 then
					localTransparencyModifier = nil
				end

				folder:SetAttribute("__moonlite_Transparency", localTransparencyModifier)
			end
		end
	})
}

local function fn(p)
	p.Jump = true
end

local humanoid = {
	AddAccessory = function(p)
		return {
			Default = nil,
			Set = function(p2)
				if p2 then
					pcall(p.AddAccessory, p, p2)
				end
			end
		}
	end,
	ChangeState = function(self)
		return {
			Default = Enum.HumanoidStateType.None,
			Set = function(p)
				self:ChangeState(p)
			end
		}
	end,
	EquipTool = function(p)
		return {
			Default = nil,
			Set = function(p2)
				if p2 then
					pcall(p.EquipTool, p, p2)
				end
			end
		}
	end,
	Jump = function(p)
		return {
			Default = false,
			Set = function(flag: boolean)
				if flag then
					fn(p)
				end
			end
		}
	end,
	MoveTo = function(self)
		local moveToDefault = self:GetAttribute("MoveToDefault")

		if typeof(moveToDefault) ~= "Vector3" then
			local rootPart = self.RootPart
			moveToDefault = not rootPart and createVector(0, 0, 0) or rootPart.Position
			self:SetAttribute("MoveToDefault", moveToDefault)
		end

		return {
			Default = moveToDefault,
			Set = function(position: Vector3)
				self:MoveTo(position)
			end
		}
	end,
	Move = function(self)
		local moveDefault = self:GetAttribute("MoveDefault")

		if typeof(moveDefault) ~= "Vector3" then
			local rootPart = self.RootPart
			moveDefault = not rootPart and createVector(0, 0, 0) or rootPart.CFrame.LookVector
			self:SetAttribute("MoveDefault", moveDefault)
		end

		return {
			Default = moveDefault,
			Set = function(vector: Vector3)
				self:Move(vector)
			end
		}
	end,
	PlayEmote = function(self)
		return {
			Default = "",
			Set = function(p: string)
				self:PlayEmote(p)
			end
		}
	end,
	RemoveAccessories = 0,
	Sit = 0,
	TakeDamage = 0,
	UnequipTools = 0
}

local function fn2(object)
	object:RemoveAccessories()
end

humanoid.RemoveAccessories = LazyAction(fn2) -- inferred equivalent call

function humanoid:Sit()
	return {
		Set = function(sit: boolean)
			self.Sit = sit
		end
	}
end

function humanoid:TakeDamage()
	return {
		Set = function(p: number)
			self:TakeDamage(p)
		end
	}
end

local function fn3(object)
	object:UnequipTools()
end

humanoid.UnequipTools = LazyAction(fn3) -- inferred equivalent call
v.Humanoid = humanoid

local function fn4(object)
	object:Clear()
end

v.ParticleEmitter = {
	Clear = LazyAction(fn4), -- inferred equivalent call
	Emit = function(self)
		local emitCount = self:GetAttribute("EmitCount")
		return {
			Default = type(emitCount) ~= "number" and 0 or emitCount,
			Set = function(p: number)
				if p > 0 then
					self:Emit(p)
				end
			end
		}
	end
}

local function fn5(instance)
	local clone = instance:Clone()
	clone.Parent = instance.Parent
	clone.PlayOnRemove = true
	clone:Destroy()
end

local sound = {
	PlayOnce = LazyAction(fn5), -- inferred equivalent call
	SetTime = function(self)
		return {
			Default = 0,
			Set = function(timePosition: number)
				self.TimePosition = timePosition
			end
		}
	end,
	Play = 0,
	Resume = 0,
	Pause = 0,
	Stop = 0
}

local function fn6(object)
	object:Play()
end

sound.Play = LazyAction(fn6) -- inferred equivalent call

local function fn7(object)
	object:Resume()
end

sound.Resume = LazyAction(fn7) -- inferred equivalent call

local function fn8(object)
	object:Pause()
end

sound.Pause = LazyAction(fn8) -- inferred equivalent call

local function fn9(object)
	object:Stop()
end

sound.Stop = LazyAction(fn9) -- inferred equivalent call
v.Sound = sound
local v3 = {}
local v4 = {}
local v5 = {}
local v6 = {
	__index = function(p, p2: string)
		local target = p._target
		local className = target.ClassName
		local v6 = v4[className]

		if v6 == nil then
			v6 = {}

			for className2, v7 in v do
				if not target:IsA(className2) then
					continue
				end

				for k, v8 in v7 do
					v6[k] = v8
				end
			end

			v4[className] = v6
		end

		local v7 = v6[p2]
		local v8

		if v7 then
			v8 = v7(target, p._work)
			rawset(p, p2, v8)
		end

		return v8
	end
}

local function get(work, instance, p: string)
	local v7 = v5[instance]

	if not v7 then
		v7 = setmetatable({ _target = instance, _work = work }, v6)
		instance.Destroying:Connect(function()
			if v5[instance] == v7 then
				v5[instance] = nil
			end
		end)
		v5[instance] = assert(v7)
	end

	return v7[p]
end

local function static(instance, p: string)
	local className = instance.ClassName

	if v3[className] then
		return v3[className][p] == true
	end

	local v7 = {}

	for className2, v8 in pairs(v2) do
		if not instance:IsA(className2) then
			continue
		end

		for k, v9 in v8 do
			v7[k] = v9
		end
	end

	v3[className] = v7
	return v3[className][p] == true
end

return { Get = get, Static = static, Index = v }