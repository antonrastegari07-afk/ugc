	quickBtn(6, "🧹 Clear test log", Color3.fromRGB(90, 90, 110), C.BORDER_BRIGHT,
		function() adminEvent:FireServer("clearflytestlog", uname); toast("Cleared test log", true) end)
end
