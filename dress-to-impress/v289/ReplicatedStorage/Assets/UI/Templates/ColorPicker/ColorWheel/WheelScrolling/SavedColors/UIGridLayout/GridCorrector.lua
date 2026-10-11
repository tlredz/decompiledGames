local absoluteSize = script.Parent.Parent:WaitForChild("ColorTemplate").AbsoluteSize
script.Parent.CellSize = UDim2.fromOffset(absoluteSize.X, absoluteSize.Y)
script:Destroy()