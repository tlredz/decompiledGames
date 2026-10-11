local module = require("./init")
local function shallowCompare(items, items2)
	if type(items) ~= type(items2) then
		return false
	end

	if type(items) ~= "table" then
		return items == items2
	end

	for k, item in pairs(items) do
		if not shallowCompare(item, items2[k]) then
			return false
		end
	end

	for k, item in pairs(items2) do
		if not shallowCompare(item, items[k]) then
			return false
		end
	end

	return true
end

return function(data)
	local describe = data.describe
	local test = data.test
	local expect = data.expect
	describe("Append", function()
		test("should append values and maintain order", function()
			local v = module.new()
			v:Append(11)
			v:Append(12)
			v:Append(13)
			expect((shallowCompare(v:ToArray(), { 11, 12, 13 })))
		end)
	end)
	describe("Prepend", function()
		test("should prepend values correctly", function()
			local v = module.new()
			v:Append(2)
			v:Prepend(1)
			v:Append(3)
			expect((shallowCompare(v:ToArray(), { 1, 2, 3 })))
		end)
	end)
	describe("Pop", function()
		test("should pop values in FIFO order", function()
			local v = module.new()
			v:Append("a")
			v:Append("b")
			v:Append("c")
			expect(v:Pop()).is("a")
			expect(v:Pop()).is("b")
			expect(v:Pop()).is("c")
			expect(v:Pop()).is(nil)
		end)
	end)
	describe("Size", function()
		test("should return correct size", function()
			local v = module.new()
			expect(v:Size()).is(0)
			v:Append(5)
			expect(v:Size()).is(1)
			v:Append(10)
			expect(v:Size()).is(2)
		end)
	end)
	describe("Has", function()
		test("should check if it contains a value", function()
			local v = module.new()
			v:Append(42)
			v:Append(100)
			expect(v:Has(42)).is(true)
			expect(v:Has(99)).is(false)
		end)
	end)
	describe("Peek", function()
		test("should peek at the first value without removing it", function()
			local v = module.new()
			v:Append(7)
			v:Append(9)
			expect(v:Peek()).is(7)
			v:Pop()
			expect(v:Peek()).is(9)
		end)
		test("should peek at a value at a specific index", function()
			local v = module.new()
			v:Append(1)
			v:Append(2)
			v:Append(3)
			expect(v:Peek(1)).is(1)
			expect(v:Peek(2)).is(2)
			expect(v:Peek(3)).is(3)
		end)
	end)
	describe("RemoveFirstOccurence", function()
		test("should remove the first occurrence of a value", function()
			local v = module.new()
			v:Append(1)
			v:Append(2)
			v:Append(3)
			v:Append(2)
			expect(v:RemoveFirstOccurence(2)).is(true)
			expect((shallowCompare(v:ToArray(), { 1, 3, 2 })))
			expect(v:RemoveFirstOccurence(2)).is(true)
			expect(v:RemoveFirstOccurence(2)).is(false)
		end)
	end)
	describe("RemoveValueAt", function()
		test("should remove an item at a specific index", function()
			local v = module.new()
			v:Append("x")
			v:Append("y")
			v:Append("z")
			local v2, v3 = v:RemoveValueAt(2)
			expect(v2).is(true)
			expect(v3).is("y")
			expect((shallowCompare(v:ToArray(), { "x", "z" })))
		end)
	end)
	describe("__iter", function()
		test("should iterate over all values", function()
			local v = module.new()
			v:Append(1)
			v:Append(2)
			v:Append(3)
			v:Append(4)
			v:Pop()
			local v2 = {}

			for k in v do
				table.insert(v2, k)
			end

			expect((shallowCompare(v2, { 2, 3, 4 })))
		end)
	end)
	describe("__tostring", function()
		test("should return a string representation of the queue", function()
			local v = module.new()
			v:Append(1)
			v:Append(2)
			v:Append(3)
			print(v)
			expect((tostring(v))).is("<Queue> {1, 2, 3}")
		end)
	end)
end