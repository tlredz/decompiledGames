local Shared = script:FindFirstAncestor("RelicsXYZ").Shared
local React = require(Shared.React)
local parent = script.Parent
local useChild = require(parent.useChild)
local useTagged = require(parent.useTagged)
local v = {
	Font = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
	Color3 = Color3.new(),
	Vector2 = Vector2.zero,
	Vector3 = vector.create(0, 0, 0),
	string = "",
	UDim2 = UDim2.new()
}

local function useStyleSheetImpl(p: string) -- 1 equivalent call inferred from this helper
	local styleSheet = useChild(useTagged("RelicsDesign")[1], p)

	if styleSheet and styleSheet:IsA("StyleSheet") then
		return styleSheet
	end

	return nil
end

local function useStyleSheet(_: string, p: string?)
	local styleSheet2 = useStyleSheetImpl("TokenOverride") -- inferred equivalent call
	local state, setState = React.useState({})

	local function readSheet(folder)
		local propertiesByName = {}

		if folder:GetAttribute("StyleCategory") == "Tokens" then
			return (folder:GetAttributes())
		end

		for _, styleRule in folder:GetDescendants() do
			if styleRule:IsA("StyleRule") then
				propertiesByName[styleRule.Name] = styleRule:GetProperties()
			end
		end

		return propertiesByName
	end

	local function readDerives(object)
		local result = {}

		local function addProperties(items) -- 2 equivalent calls inferred from this helper
			for k, item in items do
				result[k] = item
			end
		end

		local v2 = readSheet(object)

		for _, styleSheet in object:GetDerives() do
			if styleSheet:IsA("StyleSheet") then
				addProperties(readDerives(styleSheet)) -- inferred equivalent call
			end
		end

		addProperties(v2) -- inferred equivalent call
		return result
	end

	local v2 = React.useCallback(function(p2: string)
		if v[p2] == nil then
			return p2
		end

		return v[p2]
	end, {})
	local v3 = React.useMemo(function()
		return v2(p)
	end, { p })

	local function resolveToken(state2, value: string, p2: string?)
		if value:sub(1, 1) == "$" then
			value = value:sub(2)
		end

		local v4 = state2[value]

		while typeof(v4) == "string" and v4:sub(1, 1) == "$" do
			v4 = state2[v4:sub(2)]
		end

		if v4 ~= nil then
			return v4
		end

		if p2 == nil then
			return v3
		end

		return (v2(p2))
	end

	React.useEffect(function()
		if not styleSheet2 then
			setState({})
			return
		end

		local function reload() -- 1 equivalent call inferred from this helper
			setState((readDerives(styleSheet2)))
		end

		local attributeChangedConnection = styleSheet2.AttributeChanged:Connect(reload)
		reload() -- inferred equivalent call
		return function()
			attributeChangedConnection:Disconnect()
		end
	end, { styleSheet2 })
	return React.useCallback(function(p2: string, p3)
		local function fetchPattern(p4: string)
			local result = {}

			for k, _ in state do
				if string.match(k, p4) ~= nil then
					result[k] = state[k]
				end
			end

			return result
		end

		if typeof(p3) == "table" then
			return (fetchPattern(p2))
		end

		return (resolveToken(state, p2, p3))
	end, { state }), state
end

return useStyleSheet