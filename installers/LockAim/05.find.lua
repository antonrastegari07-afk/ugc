		b.Visible = IsActuallyFirstPerson() -- uniquement en FP, comme sur PC
		local state = Aiming and "active" or (Extra.aimInput.mobile and "pending" or "off")
