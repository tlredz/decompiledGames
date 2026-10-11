local AbsoluteSize = script.Parent.Parent.Parent.SavedColors.ColorTemplate.AbsoluteSize
script.Parent.CellSize = UDim2.fromOffset(AbsoluteSize.X, AbsoluteSize.Y)
script:Destroy()