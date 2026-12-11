-- Boucle 1s : fait avancer le timer ET re-trouve le panneau après un swap de map
task.spawn(function()
	while true do
		updateSign()
		task.wait(1)
	end
end)