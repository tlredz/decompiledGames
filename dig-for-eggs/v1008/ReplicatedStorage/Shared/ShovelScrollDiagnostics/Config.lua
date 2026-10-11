local v = {
	"t",
	"generation",
	"open",
	"x",
	"canvasX",
	"windowX",
	"layoutX",
	"windowY",
	"screenX",
	"screenY",
	"input",
	"selection",
	"touches",
	"backward",
	"forward",
	"touchAge",
	"frameDt",
	"event",
	"cards",
	"firstCardWidth",
	"scrollEnabled",
	"inventoryRevision",
	"canvasScaleX",
	"canvasOffsetX",
	"automaticCanvas",
	"elastic",
	"scrollDirection",
	"backwardAge"
}
local v2 = {}

for k, v3 in v do
	v2[v3] = k
end

return table.freeze({
	Enabled = true,
	Version = 1,
	RemoteName = "ShovelScrollDiagnostics",
	StoreName = "DAH_TempShovelScroll_v1",
	Columns = table.freeze(v),
	I = table.freeze(v2),
	Interval = 0.05,
	Before = 3,
	After = 0.5,
	MaxFrames = 160,
	MaxBytes = 32000,
	MaxReports = 3,
	Cooldown = 120,
	ServerPerMinute = 6,
	Events = table.freeze({
		Sample = 0,
		Canvas = 1,
		Window = 2,
		Selection = 3,
		Input = 4,
		Cash = 5,
		Prices = 6,
		Inventory = 7,
		Added = 8,
		Removing = 9,
		Enabled = 10,
		Touch = 11,
		OpenRequest = 12,
		Refresh = 13,
		SnapshotResponse = 14,
		PurchaseRequest = 15,
		PurchaseResponse = 16,
		Position = 17,
		Layout = 18
	}),
	Reasons = table.freeze({
		SnapBack = true,
		CanvasCollapse = true,
		CanvasTooSmall = true,
		ListRecreated = true
	})
})