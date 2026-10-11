local Workspace = game:GetService("Workspace")
local v = {}
local v2 = nil

local function getEffect(p)
	if v2 == false then
		return nil
	end

	local v3 = v[p]

	if v3 then
		return v3
	end

	local v4 = nil

	if pcall(function()
		local hapticEffect = Instance.new("HapticEffect")
		hapticEffect.Type = Enum.HapticEffectType[p]
		hapticEffect.Parent = Workspace
		v4 = hapticEffect
	end) and v4 then
		v2 = true
		v[p] = v4
		return v4
	else
		v2 = false
		return nil
	end
end

local function play(p) -- 1 equivalent call inferred from this helper
	local v3

	if v2 == false then
		v3 = nil
	else
		v3 = v[p]

		if not v3 then
			local v4 = nil

			if pcall(function()
				local hapticEffect = Instance.new("HapticEffect")
				hapticEffect.Type = Enum.HapticEffectType[p]
				hapticEffect.Parent = Workspace
				v4 = hapticEffect
			end) and v4 then
				v2 = true
				v[p] = v4
				v3 = v4
			else
				v2 = false
				v3 = nil
			end
		end
	end

	if not v3 then
		return
	end

	pcall(function()
		v3:Play()
	end)
end

local HapticFeedback = {}

function HapticFeedback.playRollConfirm()
	local uiClick

	if v2 == false then
		uiClick = nil
	else
		uiClick = v.UIClick

		if not uiClick then
			local uiClick2 = nil
			local v3 = "UIClick"

			if pcall(function()
				local hapticEffect = Instance.new("HapticEffect")
				hapticEffect.Type = Enum.HapticEffectType[v3]
				hapticEffect.Parent = Workspace
				uiClick2 = hapticEffect
			end) and uiClick2 then
				v2 = true
				v.UIClick = uiClick2
				uiClick = uiClick2
			else
				v2 = false
				uiClick = nil
			end
		end
	end

	if not uiClick then
		return
	end

	pcall(function()
		uiClick:Play()
	end)
end

function HapticFeedback.playTowerLand()
	local gameplayCollision

	if v2 == false then
		gameplayCollision = nil
	else
		gameplayCollision = v.GameplayCollision

		if not gameplayCollision then
			local gameplayCollision2 = nil
			local v3 = "GameplayCollision"

			if pcall(function()
				local hapticEffect = Instance.new("HapticEffect")
				hapticEffect.Type = Enum.HapticEffectType[v3]
				hapticEffect.Parent = Workspace
				gameplayCollision2 = hapticEffect
			end) and gameplayCollision2 then
				v2 = true
				v.GameplayCollision = gameplayCollision2
				gameplayCollision = gameplayCollision2
			else
				v2 = false
				gameplayCollision = nil
			end
		end
	end

	if not gameplayCollision then
		return
	end

	pcall(function()
		gameplayCollision:Play()
	end)
end

function HapticFeedback.playRareSlam()
	local gameplayExplosion

	if v2 == false then
		gameplayExplosion = nil
	else
		gameplayExplosion = v.GameplayExplosion

		if not gameplayExplosion then
			local gameplayExplosion2 = nil
			local v3 = "GameplayExplosion"

			if pcall(function()
				local hapticEffect = Instance.new("HapticEffect")
				hapticEffect.Type = Enum.HapticEffectType[v3]
				hapticEffect.Parent = Workspace
				gameplayExplosion2 = hapticEffect
			end) and gameplayExplosion2 then
				v2 = true
				v.GameplayExplosion = gameplayExplosion2
				gameplayExplosion = gameplayExplosion2
			else
				v2 = false
				gameplayExplosion = nil
			end
		end
	end

	if not gameplayExplosion then
		return
	end

	pcall(function()
		gameplayExplosion:Play()
	end)
end

function HapticFeedback.playTsunamiImpact(p)
	play(p and "GameplayExplosion" or "GameplayCollision") -- inferred equivalent call
end

return HapticFeedback