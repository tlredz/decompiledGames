local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Visual = require(script.Visual)
local Income = require(script.Income)
local Preferences = require(script.Parent.Settings.Preferences)
local Animals = {}
local v = {}
local v2 = {}
local v3 = {}
local animalSpawns = nil
local renderSteppedConnection = nil
local flag = false
local folder = Instance.new("Folder")
local workspace2 = workspace
folder.Name = "LocalRoamingAnimals"
folder.Parent = workspace2

local function wanted(instance)
	return instance.Parent == animalSpawns
		and not Preferences.hidden(instance:GetAttribute("OwnerUserId"))
		and (not instance:GetAttribute("Stored") or workspace:GetServerTimeNow() < (instance:GetAttribute("RevealUntil") or 0))
end

local function drop(p, p2) -- 2 equivalent calls inferred from this helper
	p2.version += 1
	p2.pending = false
	local v4 = v2[p]

	if v4 then
		local v5 = v2
		local v6 = v3
		local name = p.Name
		v5[p] = nil
		v6[name] = nil
		Visual.destroy(v4)
	end

	if next(v2) == nil and renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end
end

local function render() -- 1 equivalent call inferred from this helper
	if renderSteppedConnection then
		return
	end

	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local serverTimeNow = workspace:GetServerTimeNow()

		for k, v4 in v2 do
			if wanted(k) or v4.revealing then
				Visual.update(k, v4, serverTimeNow)
			else
				local v5 = v[k]
				v5.version += 1
				v5.pending = false
				local v6 = v2[k]

				if v6 then
					local v7 = v2
					local v8 = v3
					local name = k.Name
					v7[k] = nil
					v8[name] = nil
					Visual.destroy(v6)
				end

				if next(v2) == nil and renderSteppedConnection then
					renderSteppedConnection:Disconnect()
					renderSteppedConnection = nil
				end
			end
		end
	end)
end

local function refresh(p)
	local v4 = v[p]

	if not v4 then
		return
	end

	if wanted(p) then
		if v2[p] or v4.pending then
			return
		end

		v4.pending = true
		local version = v4.version

		local function allowed() -- 1 equivalent call inferred from this helper
			return v[p] == v4 and v4.version == version and wanted(p)
		end

		task.spawn(function()
			local v5 = Visual.create(p, folder, allowed)

			if allowed() then -- inferred equivalent call
				v4.pending = false

				if not v5 then
					return
				end

				local v6 = v2
				local v7 = v3
				local name = p.Name
				v6[p] = v5
				v7[name] = v5
				render() -- inferred equivalent call
				task.spawn(Visual.animate, v5)
			elseif v5 then
				Visual.destroy(v5)
			end
		end)
	else
		drop(p, v4) -- inferred equivalent call
	end
end

local function watch(folder2)
	if v[folder2] or not folder2:IsA("Folder") then
		return
	end

	local v4 = { version = 0, pending = false, connections = {} }
	v[folder2] = v4

	for _, v5 in {
		"OwnerUserId",
		"Stored",
		"Species",
		"Variant",
		"Home",
		"PlotFrame",
		"Seed",
		"Inner",
		"Front",
		"RevealUntil"
	} do
		table.insert(v4.connections, folder2:GetAttributeChangedSignal(v5):Connect(function()
			drop(folder2, v4) -- inferred equivalent call
			refresh(folder2)
		end))
	end

	table.insert(v4.connections, folder2:GetAttributeChangedSignal("Outer"):Connect(function()
		if not v2[folder2] then
			refresh(folder2)
		end
	end))
	refresh(folder2)
end

function Animals.claimReveal(childName)
	if type(childName) ~= "string" then
		return nil
	end

	local child = ReplicatedStorage:WaitForChild("AnimalSpawns"):WaitForChild(childName, 3)

	if not (child and wanted(child)) then
		return nil
	end

	watch(child)
	refresh(child)
	local v4 = os.clock() + 5

	while v[child] and v[child].pending and wanted(child) and os.clock() < v4 do
		task.wait()
	end

	local v5 = v2[child]

	if v5 and not (v5.revealing or workspace:GetServerTimeNow() >= v5.revealUntil) then
		v5.revealing = true
		Visual.hide(v5)
		return v5.model, function()
			v5.revealing = false
			refresh(child)
		end
	else
		return nil
	end
end

function Animals.start()
	if flag then
		return
	end

	flag = true
	Preferences.start()
	animalSpawns = ReplicatedStorage:WaitForChild("AnimalSpawns")
	Preferences.Changed:Connect(function()
		for k in v do
			refresh(k)
		end
	end)
	animalSpawns.ChildAdded:Connect(watch)
	animalSpawns.ChildRemoved:Connect(function(child)
		local v4 = v[child]

		if not v4 then
			return
		end

		v4.version += 1
		v4.pending = false
		local v5 = v2[child]

		if v5 then
			local v6 = v2
			local v7 = v3
			local name = child.Name
			v6[child] = nil
			v7[name] = nil
			Visual.destroy(v5)
		end

		if next(v2) == nil and renderSteppedConnection then
			renderSteppedConnection:Disconnect()
			renderSteppedConnection = nil
		end

		for _, connection in v4.connections do
			connection:Disconnect()
		end

		v[child] = nil
	end)

	for _, child in animalSpawns:GetChildren() do
		watch(child)
	end

	task.spawn(Income.start, function(p)
		return v3[p]
	end)
end

return Animals