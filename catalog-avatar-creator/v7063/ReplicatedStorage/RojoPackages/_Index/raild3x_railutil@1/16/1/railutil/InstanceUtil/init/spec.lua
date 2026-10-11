local createVector = vector.create
local TweenService = game:GetService("TweenService")
local parentModule = require(script.Parent)
local Promise = require(script.Parent.Parent.Parent.Promise)
print(debug.traceback())
local parent = parentModule.findFirstChildThatMatches(workspace, "InstanceUtil/TestObjects") or Instance.new("Folder")
parent.Name = "InstanceUtil/TestObjects - " .. os.clock()
parent.Parent = workspace

local function fn(...) end

return function()
	afterAll(function()
		parent:Destroy()
		fn("Finished Tests!")
	end)

	local function create(className: string, name: string?, p) -- 14 equivalent calls inferred from this helper
		local instance = Instance.new(className)
		instance.Name = name

		if className == "Part" then
			instance.Anchored = true
		end

		instance.Parent = p or parent
		return instance
	end

	describe("promiseChild", function()
		fn("Testing InstanceUtil.promiseChild . . .")
		local v = nil
		beforeEach(function()
			local folder = Instance.new("Folder")
			folder.Name = "TestParent"
			folder.Parent = parent
			v = folder
		end)
		afterEach(function()
			v:Destroy()
		end)
		it("should resolve when the child is found", function()
			local v2 = v
			local folder = Instance.new("Folder")
			folder.Name = "Child"
			folder.Parent = v2 or parent
			local v3, v4 = parentModule.promiseChild(v, "Child", 10):await()
			expect(v3).to.equal(true)
			expect(v4).to.equal(folder)
		end)
		it("should reject when the timeout is reached", function()
			local v2, v3 = parentModule.promiseChild(v, "NonExistentChild", 1):await()
			expect(v2).to.equal(false)
			expect(v3:find("Timed out after")).to.be.ok()
		end)
	end)
	describe("findFirstChildFromPredicate", function()
		fn("Testing InstanceUtil.findFirstChildFromPredicate . . .")
		local v = nil
		beforeEach(function()
			local folder = Instance.new("Folder")
			folder.Name = "TestParent"
			folder.Parent = parent
			v = folder
		end)
		afterEach(function()
			v:Destroy()
		end)
		it("should return the first child matching the predicate", function()
			local instance = create("Part", "Target", v) -- inferred equivalent call
			local firstChildFromPredicate = parentModule.findFirstChildFromPredicate(v, function(p)
				return p.Name == "Target"
			end)
			expect(firstChildFromPredicate).to.equal(instance)
		end)
		it("should return nil if no child matches the predicate", function()
			local firstChildFromPredicate = parentModule.findFirstChildFromPredicate(v, function(p)
				return p.Name == "NonExistent"
			end)
			expect(firstChildFromPredicate).to.equal(nil)
		end)
	end)
	describe("findFirstChildThatMatches", function()
		fn("Testing InstanceUtil.findFirstChildThatMatches . . .")
		local v = nil
		beforeEach(function()
			local folder = Instance.new("Folder")
			folder.Name = "TestParent"
			folder.Parent = parent
			v = folder
		end)
		afterEach(function()
			v:Destroy()
		end)
		it("should return the first child whose name matches the pattern", function()
			local instance = create("Part", "TargetPart", v) -- inferred equivalent call
			local firstChildThatMatches = parentModule.findFirstChildThatMatches(v, "TargetPart")
			expect(firstChildThatMatches).to.equal(instance)
		end)
		it("should return nil if no child name matches the pattern", function()
			local firstChildThatMatches = parentModule.findFirstChildThatMatches(v, "NonExistent")
			expect(firstChildThatMatches).to.equal(nil)
		end)
	end)
	describe("findFirstChildOfAncestor", function()
		fn("Testing InstanceUtil.findFirstChildOfAncestor . . .")
		local v = nil
		local v2 = nil
		local v3 = nil
		beforeEach(function()
			local folder = Instance.new("Folder")
			folder.Name = "ParentFolder"
			folder.Parent = parent
			v = folder
			local v4 = v
			local folder2 = Instance.new("Folder")
			folder2.Name = "ChildFolder"
			folder2.Parent = v4 or parent
			v2 = folder2
			v3 = create("Part", "DescendantPart", v2) -- inferred equivalent call
		end)
		afterEach(function()
			v:Destroy()
		end)
		it("should find the correct ancestor of the descendant", function()
			local firstChildOfAncestor = parentModule.findFirstChildOfAncestor(v3, v)
			expect(firstChildOfAncestor).to.equal(v2)
		end)
		it("should return nil if the descendant is not under the ancestor", function()
			local folder = Instance.new("Folder")
			folder.Name = "AnotherParentFolder"
			folder.Parent = parent
			local firstChildOfAncestor = parentModule.findFirstChildOfAncestor(v3, folder)
			expect(firstChildOfAncestor).to.equal(nil)
			folder:Destroy()
		end)
	end)
	describe("getDescendantsWhichAre", function()
		fn("Testing InstanceUtil.getDescendantsWhichAre . . .")
		local v = nil
		beforeEach(function()
			local folder = Instance.new("Folder")
			folder.Name = "TestParent"
			folder.Parent = parent
			v = folder
			create("Part", "Part1", v) -- inferred equivalent call
			create("Part", "Part2", v) -- inferred equivalent call
			create("Model", "Model1", v) -- inferred equivalent call
		end)
		afterEach(function()
			v:Destroy()
		end)
		it("should return all descendants of the specified class", function()
			local descendantsWhichAre = parentModule.getDescendantsWhichAre(v, "Part")
			expect(#descendantsWhichAre).to.equal(2)
			expect(descendantsWhichAre[1].ClassName).to.equal("Part")
			expect(descendantsWhichAre[2].ClassName).to.equal("Part")
		end)
		it("should handle multiple classes", function()
			local descendantsWhichAre = parentModule.getDescendantsWhichAre(v, { "Part", "Model" })
			expect(#descendantsWhichAre).to.equal(3)
		end)
	end)
	describe("cloneChildren", function()
		fn("Testing InstanceUtil.cloneChildren . . .")
		local v = nil
		local v2 = nil
		beforeEach(function()
			local folder = Instance.new("Folder")
			folder.Name = "SourceFolder"
			folder.Parent = parent
			v = folder
			local folder2 = Instance.new("Folder")
			folder2.Name = "TargetFolder"
			folder2.Parent = parent
			v2 = folder2
			create("Part", "Part1", v) -- inferred equivalent call
			create("Part", "Part2", v) -- inferred equivalent call
		end)
		afterEach(function()
			v:Destroy()
			v2:Destroy()
		end)
		it("should clone all children", function()
			local children = parentModule.cloneChildren(v, v2)
			expect(#children).to.equal(2)
			expect(children[1].Parent).to.equal(v2)
			expect(children[2].Parent).to.equal(v2)
		end)
		it("should clone only children that match the predicate", function()
			local children = parentModule.cloneChildren(v, v2, function(p)
				return p.Name == "Part1"
			end)
			expect(#children).to.equal(1)
			expect(children[1].Name).to.equal("Part1")
			expect(children[1].Parent).to.equal(v2)
		end)
	end)
	describe("safeDestroy", function()
		fn("Testing InstanceUtil.safeDestroy . . .")
		local v = nil
		beforeEach(function()
			local part = Instance.new("Part")
			part.Name = "PartToDestroy"
			part.Anchored = true
			part.Parent = parent
			v = part
		end)
		it("should successfully destroy an instance", function()
			local safeDestroy, v2 = parentModule.safeDestroy(v)
			expect(safeDestroy).to.equal(true)
			expect(v2).to.equal(nil)
			expect(v.Parent).to.equal(nil)
		end)
	end)
	describe("weld", function()
		fn("Testing InstanceUtil.weld . . .")
		local v = nil
		local v2 = nil
		beforeEach(function()
			local workspace2 = workspace
			v = create("Part", "Part1", workspace2) -- inferred equivalent call
			local workspace = workspace
			v2 = create("Part", "Part2", workspace) -- inferred equivalent call
		end)
		afterEach(function()
			parentModule.safeDestroy(v)
			parentModule.safeDestroy(v2)
		end)
		it("should create a WeldConstraint between two parts", function()
			local weldConstraint = parentModule.weld(v, v2)
			expect(weldConstraint:IsA("WeldConstraint")).to.equal(true)
			expect(weldConstraint.Part0).to.equal(v)
			expect(weldConstraint.Part1).to.equal(v2)
			expect(weldConstraint.Parent).to.equal(v)
		end)
	end)
	describe("weldAssembly", function()
		fn("Testing InstanceUtil.weldAssembly . . .")
		local v = nil
		local primaryPart = nil
		beforeEach(function()
			local workspace = workspace
			local model = Instance.new("Model")
			model.Name = "TestModel"
			model.Parent = workspace or parent
			v = model
			primaryPart = create("Part", "PrimaryPart", v) -- inferred equivalent call
			v.PrimaryPart = primaryPart
			local v2 = v
			local part = Instance.new("Part")
			part.Name = "Part" .. 1
			part.Anchored = true
			part.Parent = v2 or parent
			local v3 = v
			local part2 = Instance.new("Part")
			part2.Name = "Part" .. 2
			part2.Anchored = true
			part2.Parent = v3 or parent
			local v4 = v
			local part3 = Instance.new("Part")
			part3.Name = "Part" .. 3
			part3.Anchored = true
			part3.Parent = v4 or parent
		end)
		afterEach(function()
			parentModule.safeDestroy(v)
		end)
		it("should weld all parts of a model to the PrimaryPart", function()
			local weldAssembly = parentModule.weldAssembly(v)
			expect(#weldAssembly).to.equal(3)

			for _, v2 in ipairs(weldAssembly) do
				expect(v2.Part0).to.equal(primaryPart)
				expect(v2.Parent).to.equal(primaryPart)
			end
		end)
	end)
	describe("isClass", function()
		fn("Testing InstanceUtil.isClass . . .")
		local v = nil
		beforeEach(function()
			local workspace = workspace
			v = create("Part", "Part", workspace) -- inferred equivalent call
		end)
		afterEach(function()
			parentModule.safeDestroy(v)
		end)
		it("should return true for a class that matches the instance", function()
			local class = parentModule.isClass(v, "Part")
			expect(class).to.equal(true)
		end)
		it("should return true for a class that matches one of multiple classes", function()
			local class = parentModule.isClass(v, { "BasePart", "Part" })
			expect(class).to.equal(true)
		end)
		it("should return false for a class that does not match", function()
			local class = parentModule.isClass(v, "Model")
			expect(class).to.equal(false)
		end)
	end)
	describe("hasProperty", function()
		fn("Testing InstanceUtil.hasProperty . . .")
		local v = nil
		beforeEach(function()
			local workspace = workspace
			v = create("Part", "Part", workspace) -- inferred equivalent call
			v.Size = createVector(4, 4, 4)
		end)
		afterEach(function()
			parentModule.safeDestroy(v)
		end)
		it("should return true and the value if the property exists", function()
			local property, v2 = parentModule.hasProperty(v, "Size")
			expect(property).to.equal(true)
			expect(v2).to.equal(v.Size)
		end)
		it("should return false if the property does not exist", function()
			local property, _ = parentModule.hasProperty(v, "NonExistentProperty")
			expect(property).to.equal(false)
		end)
	end)
	describe("playTween", function()
		fn("Testing InstanceUtil.playTween . . .")
		local v = nil
		local tweenInfo = nil
		local v2 = nil
		local v3 = nil
		local v4 = nil
		beforeEach(function()
			local workspace = workspace
			v = create("Part", "Part", workspace) -- inferred equivalent call
			tweenInfo = TweenInfo.new(1)
			v2 = { Size = createVector(10, 10, 10) }
			v3 = TweenService:Create(v, tweenInfo, v2)
		end)
		afterEach(function()
			parentModule.safeDestroy(v)
		end)
		it("should return a promise that resolves when the tween has finished", function()
			fn("[Testing] InstanceUtil.playTween should return a promise that resolves when the tween has finished")
			v4 = parentModule.playTween(v3)
			expect(Promise.is(v4)).to.equal(true)
			v4:andThen(function(p)
				expect(p).to.equal(Enum.PlaybackState.Completed)
			end):await()
		end)
		it("should handle tween cancellation", function()
			fn("[Testing] InstanceUtil.playTween should handle tween cancellation")
			v4 = parentModule.playTween(v3)
			v3:Cancel()
			v4:andThen(function(p)
				expect(p).to.equal(Enum.PlaybackState.Cancelled)
			end):await()
		end)
		it("should handle multiple tweens being created and played", function()
			fn("[Testing] InstanceUtil.playTween should handle multiple tweens being created and played")
			local tween = TweenService:Create(v, tweenInfo, { Position = createVector(10, 10, 10) })
			local v5 = parentModule.playTween(v3)
			local v6 = parentModule.playTween(tween)
			v5:andThen(function(p)
				expect(p).to.equal(Enum.PlaybackState.Completed)
			end):await()
			v6:andThen(function(p)
				expect(p).to.equal(Enum.PlaybackState.Completed)
			end):await()
		end)
		it("should correctly resolve when tween completes normally", function()
			fn("[Testing] InstanceUtil.playTween should correctly resolve when tween completes normally")
			tweenInfo = TweenInfo.new(0.1)
			v3 = TweenService:Create(v, tweenInfo, v2)
			v4 = parentModule.playTween(v3)
			wait(0.2)
			v4:andThen(function(p)
				expect(p).to.equal(Enum.PlaybackState.Completed)
			end):await()
		end)
	end)
end