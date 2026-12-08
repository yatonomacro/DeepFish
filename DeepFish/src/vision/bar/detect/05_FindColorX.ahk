
FindColorX(targetHex, tol) {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft
	tB := (targetHex >> 16) & 0xFF
	tG := (targetHex >> 8) & 0xFF
	tR := targetHex & 0xFF
	Loop, 5
		{
		y := Floor(CaptureH * (A_Index*2 - 1) / 10)
		if (y < 0)
			y := 0
		if (y >= CaptureH)
			y := CaptureH - 1
		rowOffset := y * CaptureW * 4
		Loop, % CaptureW
			{
			x := A_Index - 1
			px := NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt")
			b := px & 0xFF
			g := (px >> 8) & 0xFF
			r := (px >> 16) & 0xFF
			if (Abs(r-tR) <= tol and Abs(g-tG) <= tol and Abs(b-tB) <= tol)
				return FishBarLeft + x
			}
		}
	return -1
}
