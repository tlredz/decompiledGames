local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VerificationConfig = require(ReplicatedStorage.Shared.VerificationConfig)
local VerificationRules = require(ReplicatedStorage.Shared.VerificationRules)
local WindowStyle = require(script.Parent.Parent.UI.Menu.WindowStyle)
local Style = require(script.Parent.Parent.PetIndex.Style)
local Row = require(script.Parent.Row)
local View = { Geometry = WindowStyle.Geometry }

function View.new(data, p)
	WindowStyle.apply(data, VerificationRules.title(0), "Blue")
	local v = { Rows = {} }
	v.Summary = Style.label({
		Parent = data.Body,
		Name = "Status",
		Text = "",
		Position = UDim2.fromScale(0.02, 0.006),
		Size = UDim2.fromScale(0.96, 0.064),
		TextColor = Color3.fromRGB(221, 226, 244),
		ZIndex = 30
	})
	local summary = v.Summary
	local summary2 = v.Summary
	summary.BackgroundColor3 = Color3.fromRGB(22, 22, 29)
	summary2.BackgroundTransparency = 0.08
	v.Summary.Visible = false

	for k, v2 in VerificationConfig.Order do
		v.Rows[v2] = Row.new(data.Body, v2, VerificationConfig.Rewards[v2], k, p)
	end

	for k, v2 in VerificationConfig.Order do
		local row = v.Rows[v2]
		local row2 = v.Rows[VerificationConfig.Order[k - 1]]
		local row3 = v.Rows[VerificationConfig.Order[k + 1]]

		for _, v3 in { row.Button.Root, row.Input } do
			local nextSelectionUp

			if row2 then
				nextSelectionUp = row2.Input or row2.Button.Root
			else
				nextSelectionUp = data.Close.Root
			end

			v3.NextSelectionUp = nextSelectionUp
			local nextSelectionDown

			if row3 then
				nextSelectionDown = row3.Input or row3.Button.Root
			else
				nextSelectionDown = data.Close.Root
			end

			v3.NextSelectionDown = nextSelectionDown
		end
	end

	function v.Refresh(p2, p3, p4)
		data.Title.Text = VerificationRules.title(VerificationRules.count(p3.Claims))

		for k, row in p2.Rows do
			Row.refresh(row, p3.Claims and p3.Claims[k] == true, p4)
		end
	end

	function v.Message(p2, p3, value)
		local row = p2.Rows[p3]

		if row then
			local status = row.Status
			local status2 = row.Status
			local color = Color3.fromRGB(255, 151, 135)
			status.Text = value or ""
			status2.TextColor3 = color
		else
			p2.Summary.Text = value or ""
			local summary3 = p2.Summary
			summary3.Visible = value ~= nil and value ~= ""
		end
	end

	function v.First(p2, p3)
		for _, v2 in VerificationConfig.Order do
			if p3.Claims and p3.Claims[v2] then
				continue
			end

			local row = p2.Rows[v2]
			return row.Input or row.Button.Root
		end

		return data.Close.Root
	end

	return v
end

return View