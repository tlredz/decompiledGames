local parent = script.Parent.Parent
local parent2 = script.Parent.Parent.Parent
local JestGlobals = require(parent2.Dev.JestGlobals)
local expect = JestGlobals.expect
local jest = JestGlobals.jest
local beforeEach = JestGlobals.beforeEach
local describe = JestGlobals.describe
local it = JestGlobals.it
local LuauPolyfill = require(parent2.LuauPolyfill)
local Object = LuauPolyfill.Object
local Shared = require(parent2.Shared)
local set = Shared.ReactInstanceMap.set
local ReactWorkTags = require(parent.ReactWorkTags)
local ClassComponent = ReactWorkTags.ClassComponent
local HostRoot = ReactWorkTags.HostRoot
local FunctionComponent = ReactWorkTags.FunctionComponent
local SuspenseComponent = ReactWorkTags.SuspenseComponent
local ReactFiberFlags = require(parent.ReactFiberFlags)
local NoFlags = ReactFiberFlags.NoFlags
local Placement = ReactFiberFlags.Placement
local Hydrating = ReactFiberFlags.Hydrating
local ReactFiberLane = require(parent.ReactFiberLane)
local v = nil
describe("ReactFiberTreeReflection", function()
	beforeEach(function()
		jest.resetModules()
		local ReactFiberTreeReflection = require(parent.ReactFiberTreeReflection)
		v = ReactFiberTreeReflection
	end)
	describe("getSuspenseInstanceFromFiber", function()
		local getSuspenseInstanceFromFiber = nil
		beforeEach(function()
			getSuspenseInstanceFromFiber = v.getSuspenseInstanceFromFiber
		end)

		local function mockFiber(p) -- 2 equivalent calls inferred from this helper
			return Object.assign({ tag = SuspenseComponent, alternate = nil, memoizedState = nil }, p)
		end

		it("returns the dehydrated memoized state from the fiber", function()
			local dehydrated = {}
			local v2 = Object.assign({
				tag = SuspenseComponent,
				alternate = nil,
				memoizedState = nil
			}, {
				memoizedState = { dehydrated = dehydrated }
			})
			expect(getSuspenseInstanceFromFiber(v2)).toBe(dehydrated)
		end)
		it("returns the dehydrated memoized state from the alternate fiber", function()
			local dehydrated = {}
			local v2 = mockFiber({ -- inferred equivalent call
				alternate = Object.assign({
					tag = SuspenseComponent,
					alternate = nil,
					memoizedState = nil
				}, {
					memoizedState = { dehydrated = dehydrated }
				})
			})
			expect(getSuspenseInstanceFromFiber(v2)).toBe(dehydrated)
		end)
		it("returns null if the fiber does not have the SuspenseComponent tag", function()
			local v2 = mockFiber({ tag = FunctionComponent }) -- inferred equivalent call
			expect(getSuspenseInstanceFromFiber(v2)).toBe(nil)
		end)
	end)
	describe("getContainerFromFiber", function()
		local getContainerFromFiber = nil
		beforeEach(function()
			getContainerFromFiber = v.getContainerFromFiber
		end)

		local function mockFiber(p) -- 1 equivalent call inferred from this helper
			return Object.assign({ tag = HostRoot }, p)
		end

		it("returns a container if fiber is a host root", function()
			local containerInfo = {}
			local v2 = Object.assign({ tag = HostRoot }, {
				stateNode = { containerInfo = containerInfo }
			})
			expect(getContainerFromFiber(v2)).toBe(containerInfo)
		end)
		it("returns null if the fiber is not a host root", function()
			local v2 = mockFiber({ tag = FunctionComponent }) -- inferred equivalent call
			expect(getContainerFromFiber(v2)).toBe(nil)
		end)
	end)
	describe("different fiber states", function()
		local function mockFiber(p) -- 18 equivalent calls inferred from this helper
			return Object.assign({
				alternate = nil,
				return_ = nil,
				tag = FunctionComponent,
				flags = NoFlags,
				subtreeFlags = NoFlags,
				lanes = ReactFiberLane.NoLanes,
				childLanes = ReactFiberLane.NoLanes
			}, p)
		end

		local current = nil

		local function generateIsFiberMounted(p)
			it(string.format("isFiberMounted() is %s", (tostring(p))), function()
				expect(v.isFiberMounted(current)).toBe(p)
			end)
		end

		local function generateIsMounted(p)
			it(string.format("isMounted() is %s", (tostring(p))), function()
				local v2 = {}
				set(v2, current)
				expect(v.isMounted(v2)).toBe(p)
			end)
		end

		describe("with an alternate fiber", function()
			describe("last return node has the HostRoot tag", function()
				beforeEach(function()
					local return_ = mockFiber({ -- inferred equivalent call
						return_ = mockFiber({ tag = HostRoot }) -- inferred equivalent call
					})
					current = mockFiber({ alternate = mockFiber(nil), return_ = return_ }) -- inferred equivalent call
				end)
				local v2 = true
				it(string.format("isFiberMounted() is %s", (tostring(true))), function()
					expect(v.isFiberMounted(current)).toBe(v2)
				end)
				local v3 = true
				it(string.format("isMounted() is %s", (tostring(true))), function()
					local v4 = {}
					set(v4, current)
					expect(v.isMounted(v4)).toBe(v3)
				end)
				it("getNearestMountedFiber() returns the same fiber", function()
					expect(v.getNearestMountedFiber(current)).toBe(current)
				end)
			end)
			describe("last return node does not have the HostRoot tag", function()
				beforeEach(function()
					local return_ = mockFiber(nil) -- inferred equivalent call
					current = mockFiber({ alternate = mockFiber(nil), return_ = return_ }) -- inferred equivalent call
				end)
				it("getNearestMountedFiber() returns null", function()
					expect(v.getNearestMountedFiber(current)).toBe(nil)
				end)
				it("findCurrentFiberUsingSlowPath() throws", function()
					expect(function()
						v.findCurrentFiberUsingSlowPath(current)
					end).toThrow("Unable to find node on an unmounted component")
				end)
				local v2 = false
				it(string.format("isFiberMounted() is %s", (tostring(false))), function()
					expect(v.isFiberMounted(current)).toBe(v2)
				end)
				local v3 = false
				it(string.format("isMounted() is %s", (tostring(false))), function()
					local v4 = {}
					set(v4, current)
					expect(v.isMounted(v4)).toBe(v3)
				end)
			end)
			describe("fiber has the RootHost tag", function()
				beforeEach(function()
					current = mockFiber({ alternate = mockFiber(nil), tag = HostRoot }) -- inferred equivalent call
				end)
				it("getNearestMountedFiber() returns the same fiber", function()
					expect(v.getNearestMountedFiber(current)).toBe(current)
				end)
				it(
					"findCurrentFiberUsingSlowPath() returns the same fiber if the stateNode.current is the fiber",
					function()
						current.stateNode = { current = current }
						expect(v.findCurrentFiberUsingSlowPath(current)).toBe(current)
					end
				)
				it(
					"findCurrentFiberUsingSlowPath() returns the alternate fiber if the stateNode.current is not the given fiber",
					function()
						current.stateNode = { current = nil }
						expect(v.findCurrentFiberUsingSlowPath(current)).toBe(current.alternate)
					end
				)
				local v2 = true
				it(string.format("isFiberMounted() is %s", (tostring(true))), function()
					expect(v.isFiberMounted(current)).toBe(v2)
				end)
				local v3 = true
				it(string.format("isMounted() is %s", (tostring(true))), function()
					local v4 = {}
					set(v4, current)
					expect(v.isMounted(v4)).toBe(v3)
				end)
			end)
		end)
		describe("without an alternate fiber", function()
			describe("all its return nodes do not have the placement or hydrating flag", function()
				beforeEach(function()
					current = mockFiber({ -- inferred equivalent call
						return_ = mockFiber({ -- inferred equivalent call
							return_ = mockFiber({ tag = HostRoot }) -- inferred equivalent call
						})
					})
				end)
				it("getNearestMountedFiber() returns the same fiber", function()
					expect(v.getNearestMountedFiber(current)).toBe(current)
				end)
				it("findCurrentFiberUsingSlowPath() returns the same fiber", function()
					expect(v.findCurrentFiberUsingSlowPath(current)).toBe(current)
				end)
				local v2 = true
				it(string.format("isFiberMounted() is %s", (tostring(true))), function()
					expect(v.isFiberMounted(current)).toBe(v2)
				end)
				local v3 = true
				it(string.format("isMounted() is %s", (tostring(true))), function()
					local v4 = {}
					set(v4, current)
					expect(v.isMounted(v4)).toBe(v3)
				end)
			end)

			for k, v2 in { placement = Placement, hydrating = Hydrating } do
				local flags = v2
				describe(string.format("one of the return node has the %s flag", k), function()
					local return_ = nil
					beforeEach(function()
						return_ = mockFiber({ tag = HostRoot }) -- inferred equivalent call
						current = mockFiber({ -- inferred equivalent call
							return_ = mockFiber({ return_ = return_, flags = flags }) -- inferred equivalent call
						})
					end)
					it("getNearestMountedFiber() returns the parent fiber", function()
						expect(v.getNearestMountedFiber(current)).toBe(return_)
					end)
					it("findCurrentFiberUsingSlowPath() returns null", function()
						expect(v.findCurrentFiberUsingSlowPath(current)).toBe(nil)
					end)
					local v3 = false
					it(string.format("isFiberMounted() is %s", (tostring(false))), function()
						expect(v.isFiberMounted(current)).toBe(v3)
					end)
					local v4 = false
					it(string.format("isMounted() is %s", (tostring(false))), function()
						local v5 = {}
						set(v5, current)
						expect(v.isMounted(v5)).toBe(v4)
					end)
				end)
				local flags2 = v2
				describe(
					string.format("the return node of the fiber where it has the %s ", k) .. "flag does not have the HostRoot tags",
					function()
						beforeEach(function()
							current = mockFiber({ -- inferred equivalent call
								return_ = mockFiber({ return_ = mockFiber(nil), flags = flags2 }) -- inferred equivalent call
							})
						end)
						it("getNearestMountedFiber() returns null", function()
							expect(v.getNearestMountedFiber(current)).toBe(nil)
						end)
						it("findCurrentFiberUsingSlowPath() throws", function()
							expect(function()
								v.findCurrentFiberUsingSlowPath(current)
							end).toThrow("Unable to find node on an unmounted component")
						end)
						local v3 = false
						it(string.format("isFiberMounted() is %s", (tostring(false))), function()
							expect(v.isFiberMounted(current)).toBe(v3)
						end)
						local v4 = false
						it(string.format("isMounted() is %s", (tostring(false))), function()
							local v5 = {}
							set(v5, current)
							expect(v.isMounted(v5)).toBe(v4)
						end)
					end
				)
			end
		end)
	end)
	describe("isFiberSuspenseAndTimedOut", function()
		local isFiberSuspenseAndTimedOut = nil
		beforeEach(function()
			isFiberSuspenseAndTimedOut = v.isFiberSuspenseAndTimedOut
		end)
		it("is true for a SuspenseComponent fiber when memoizedState.dehydrated is null", function()
			expect(isFiberSuspenseAndTimedOut({
				tag = SuspenseComponent,
				memoizedState = { dehydrated = nil }
			})).toBe(true)
		end)
		it("is false if the fiber is not tagged as SuspenseComponent", function()
			expect(isFiberSuspenseAndTimedOut({
				tag = ClassComponent,
				memoizedState = { dehydrated = nil }
			})).toBe(false)
		end)
		it("is false if the fiber does not have memoizedState", function()
			expect(isFiberSuspenseAndTimedOut({ tag = SuspenseComponent, memoizedState = nil })).toBe(false)
		end)
		it("is false if the fiber memoizedState.dehydrated is not null", function()
			expect(isFiberSuspenseAndTimedOut({
				tag = SuspenseComponent,
				memoizedState = { dehydrated = "foo" }
			})).toBe(false)
		end)
	end)
	describe("doesFiberContain", function()
		local doesFiberContain = nil
		beforeEach(function()
			doesFiberContain = v.doesFiberContain
		end)

		local function mockFiber(options) -- 6 equivalent calls inferred from this helper
			return Object.assign({ return_ = nil, alternate = nil }, options or {})
		end

		it("is true if the parent and the child are the same fiber", function()
			local v2 = mockFiber() -- inferred equivalent call
			expect(doesFiberContain(v2, v2)).toBe(true)
		end)
		it("is true if the parent alternate and the child are the same fiber", function()
			local alternate = mockFiber() -- inferred equivalent call
			local v2 = Object.assign({ return_ = nil, alternate = nil }, { alternate = alternate } or {})
			expect(doesFiberContain(v2, alternate)).toBe(true)
		end)
		it("is true if the child return node and the parent are the same fiber", function()
			local return_ = mockFiber() -- inferred equivalent call
			local v2 = Object.assign({ return_ = nil, alternate = nil }, { return_ = return_ } or {})
			expect(doesFiberContain(return_, v2)).toBe(true)
		end)
		it("is true if the child return node and the parent alternate are the same fiber", function()
			local v2 = mockFiber() -- inferred equivalent call
			local v3 = Object.assign({ return_ = nil, alternate = nil }, { alternate = v2 } or {})
			local v4 = Object.assign({ return_ = nil, alternate = nil }, { return_ = v2 } or {})
			expect(doesFiberContain(v3, v4)).toBe(true)
		end)
		it("is false if none of the child parents are the parent fiber", function()
			local v2 = mockFiber() -- inferred equivalent call
			local v3 = mockFiber() -- inferred equivalent call
			expect(doesFiberContain(v2, v3)).toBe(false)
		end)
	end)
end)