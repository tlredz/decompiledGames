local parent = script.Parent.Parent
local TblUtil = require(parent.TblUtil)
return function()
	describe("GreedyMesh2D", function()
		it("should find a single large rectangle in a full grid", function()
			local greedyMesh2D = TblUtil.GreedyMesh2D({
				{ true, true, true },
				{ true, true, true },
				{ true, true, true }
			})
			expect(#greedyMesh2D).to.equal(1)
			expect(greedyMesh2D[1].Position).to.equal(Vector2.new(1, 1))
			expect(greedyMesh2D[1].Size).to.equal(Vector2.new(3, 3))
		end)
		it("should find two separate rectangles", function()
			local greedyMesh2D = TblUtil.GreedyMesh2D({
				{ true, true, false, false },
				{ true, true, false, false },
				{ false, false, true, true },
				{ false, false, true, true }
			})
			expect(#greedyMesh2D).to.equal(2)
			expect(greedyMesh2D[1].Position).to.equal(Vector2.new(1, 1))
			expect(greedyMesh2D[1].Size).to.equal(Vector2.new(2, 2))
			expect(greedyMesh2D[2].Position).to.equal(Vector2.new(3, 3))
			expect(greedyMesh2D[2].Size).to.equal(Vector2.new(2, 2))
		end)
		it("should correctly handle a non-rectangular shape", function()
			local greedyMesh2D = TblUtil.GreedyMesh2D({
				{ true, true, false },
				{ true, false, false },
				{ true, true, true }
			})
			expect(#greedyMesh2D).to.be.greaterThanOrEqual(2)
		end)
		it("should return an empty array for an empty grid", function()
			local greedyMesh2D = TblUtil.GreedyMesh2D({
				{ false, false },
				{ false, false }
			})
			expect(#greedyMesh2D).to.equal(0)
		end)
		it("should respect the isValid callback function", function()
			local greedyMesh2D = TblUtil.GreedyMesh2D({
				{ 1, 2, 0 },
				{ 1, 0, 0 },
				{ 1, 2, 2 }
			}, function(p)
				return p > 1
			end)
			expect(#greedyMesh2D).to.equal(1)
			expect(greedyMesh2D[1].Position).to.equal(Vector2.new(3, 2))
			expect(greedyMesh2D[1].Size).to.equal(Vector2.new(2, 2))
		end)
	end)
end