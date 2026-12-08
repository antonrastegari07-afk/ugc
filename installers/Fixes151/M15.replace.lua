			if input == RightDragInput then RightDragInput=nil; RightDragLastPos=nil end
			if Extra.btnLook then Extra.btnLook[input] = nil end   -- [Fixes151]
			if input == FireTouchInput then
