local function sanitize(e)
	return {
		id = e.id, u = tonumber(e.u), a = tonumber(e.a),
		n  = tostring(e.n or ("Player_" .. tostring(e.u))),
		an = tostring(e.an or ("UGC " .. tostring(e.a))),
	}
end
