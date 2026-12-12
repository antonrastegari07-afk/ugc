		if view.nextTier ~= i then return toast("Unlock the previous tiers first!", nil, true) end
		if i == hammerInfo.i and view.hammer and view.hammer.left == 0 and not view.hammer.mine then   -- [Noel180]
			return toast(view.hammer.text or "The Shockwave Hammer is sold out!", nil, true)
		end
		if (view.coins or 0) < (tier.Cost or 0) then return toast("Not enough " .. COIN_NAME .. "!", "Do quests and collect snowflake coins.", true) end
