local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TopBarPlus = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("TopBarPlus"))
local AudioGroups = require(script.Parent.AudioGroups)
local Audio = require(script.Parent.Audio)
local Preferences = require(script.Preferences)
local HeldPets = require(script.HeldPets)
local Dropdown = require(script.Dropdown)
local flag = false
return {
	start = function()
		if flag then
			return
		end

		flag = true
		Preferences.start()
		HeldPets.start()
		AudioGroups.setMusicMuted(false)
		local v = TopBarPlus.new():setName("Settings"):setImage(6031280882):setImageScale(0.62):setCaption("Settings"):setOrder(2):setLeft()

		local function toggle(p, p2, p3, p4, fn)
			local autoDeselect = TopBarPlus.new():setName(p):setLabel(p2, "Deselected"):setLabel(p3, "Selected"):setWidth(210):setOrder(p4):autoDeselect(false)
			autoDeselect.toggled:Connect(function(p5, p6)
				if p6 ~= "User" then
					return
				end

				Audio.play("Click")
				fn(p5)
			end)
			return autoDeselect
		end

		local v2 = toggle("Music", "Music: Off", "Music: On  ✓", 1, function(p)
			AudioGroups.setMusicMuted(not p)
		end)
		v2:select("SettingsSync")
		local hideMyPets = toggle("HideMyPets", "Hide My Pets", "Hide My Pets  ✓", 2, function(p)
			Preferences.set("HideMyPets", p)
		end)
		local hideOtherPets = toggle("HideOtherPets", "Hide Other's Pets", "Hide Other's Pets  ✓", 3, function(p)
			Preferences.set("HideOtherPets", p)
		end)

		local function refresh()
			for k, v3 in { HideMyPets = hideMyPets, HideOtherPets = hideOtherPets } do
				if Preferences.get(k) then
					v3:select("SettingsSync")
				else
					v3:deselect("SettingsSync")
				end

				if Preferences.isReady() and not Preferences.isPending(k) then
					v3:unlock()
				else
					v3:lock()
				end
			end
		end

		Preferences.Changed:Connect(refresh)
		refresh()
		v:setDropdown({ v2, hideMyPets, hideOtherPets })
		Dropdown.bind(v)
	end
}