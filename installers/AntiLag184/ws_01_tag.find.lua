	local function tagHumanoid(hum, player)
		while hum:FindFirstChild("creator") do hum.creator:Destroy() end
		local tag = Instance.new("ObjectValue"); tag.Name="creator"; tag.Value=player; tag.Parent=hum
		Debris:AddItem(tag, 3)
		local icon = Instance.new("StringValue"); icon.Name="icon"; icon.Value=IconURL; icon.Parent=tag
	end
