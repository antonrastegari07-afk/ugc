Workspace.DescendantAdded:Connect(function(d)
	if isBoard(d) then
		task.wait(0.3)
		initBoard(d)
	end
end)
