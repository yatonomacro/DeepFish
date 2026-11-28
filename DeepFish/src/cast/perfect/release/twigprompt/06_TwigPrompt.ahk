
TwigPrompt(ByRef lcx, ByRef rcx, ByRef labY) {
	global WindowLeft, WindowTop, WindowWidth, WindowHeight
	global hTwigDC, hTwigBM, pTwigBits, TwigW, TwigH, hTwigOld
	w := Round(WindowWidth * 0.20)
	h := Round(WindowHeight * 0.41)
	if (w < 60 or h < 60)
		return false
	x0 := Round(WindowWidth * 0.40)
	y0 := Round(WindowHeight * 0.17)
	if (TwigW != w or TwigH != h or !hTwigDC)
		{
		if (hTwigDC)
			{
			DllCall("SelectObject", "Ptr", hTwigDC, "Ptr", hTwigOld)
			DllCall("DeleteObject", "Ptr", hTwigBM)
			DllCall("DeleteDC", "Ptr", hTwigDC)
			}
		hSD := DllCall("GetDC", "Ptr", 0, "Ptr")
		hTwigDC := DllCall("CreateCompatibleDC", "Ptr", hSD, "Ptr")
		VarSetCapacity(bi, 40, 0)
		NumPut(40, bi, 0, "UInt")
		NumPut(w, bi, 4, "Int")
		NumPut(-h, bi, 8, "Int")
		NumPut(1, bi, 12, "UShort")
		NumPut(32, bi, 14, "UShort")
		NumPut(0, bi, 16, "UInt")
		hTwigBM := DllCall("CreateDIBSection", "Ptr", hTwigDC, "Ptr", &bi, "UInt", 0, "Ptr*", pTwigBits, "Ptr", 0, "UInt", 0, "Ptr")
		hTwigOld := DllCall("SelectObject", "Ptr", hTwigDC, "Ptr", hTwigBM, "Ptr")
		DllCall("ReleaseDC", "Ptr", 0, "Ptr", hSD)
		TwigW := w
		TwigH := h
		}
	hSD2 := DllCall("GetDC", "Ptr", 0, "Ptr")
	DllCall("BitBlt", "Ptr", hTwigDC, "Int", 0, "Int", 0, "Int", w, "Int", h
		, "Ptr", hSD2, "Int", WindowLeft + x0, "Int", WindowTop + y0, "UInt", 0x00CC0020)
	DllCall("ReleaseDC", "Ptr", 0, "Ptr", hSD2)

	pbH := Round(h * 0.17)
	white := 0
	y := 0
	while (y < pbH)
		{
		p := pTwigBits + (y * w * 4)
		x := 0
		while (x < w)
			{
			px := NumGet(p + 0, x * 4, "UInt")
			b := px & 0xFF
			g := (px >> 8) & 0xFF
			r := (px >> 16) & 0xFF
			mx := (r > g) ? ((r > b) ? r : b) : ((g > b) ? g : b)
			mn := (r < g) ? ((r < b) ? r : b) : ((g < b) ? g : b)
			if (mn > 225 and (mx - mn) < 30)
				white++
			x += 2
			}
		y += 2
		}
	if (white * 4 < (pbH * w) * 0.04)
		return false

	yb := Round(h * 0.878)
	half := w // 2
	lN := 0
	rN := 0
	lSum := 0
	rSum := 0
	ySum := 0
	y := yb
	while (y < h)
		{
		p := pTwigBits + (y * w * 4)
		x := 3
		while (x < w - 3)
			{
			px := NumGet(p + 0, x * 4, "UInt")
			b := px & 0xFF
			g := (px >> 8) & 0xFF
			r := (px >> 16) & 0xFF
			mx := (r > g) ? ((r > b) ? r : b) : ((g > b) ? g : b)
			if (mx > 185)
				{
				dark := false
				d := 1
				while (d <= 3)
					{
					q := NumGet(p + 0, (x - d) * 4, "UInt")
					if ((q & 0xFF) < 70 and ((q >> 8) & 0xFF) < 70 and ((q >> 16) & 0xFF) < 70)
						dark := true
					q := NumGet(p + 0, (x + d) * 4, "UInt")
					if ((q & 0xFF) < 70 and ((q >> 8) & 0xFF) < 70 and ((q >> 16) & 0xFF) < 70)
						dark := true
					d++
					}
				if (dark)
					{
					if (x < half)
						{
						lN++
						lSum += x
						}
					else
						{
						rN++
						rSum += x
						}
					ySum += y
					}
				}
			x += 2
			}
		y += 2
		}
	slot := ((h - yb) * half) * 0.035
	if (lN * 4 < slot or rN * 4 < slot)
		return false
	lcx := x0 + Round(lSum / lN)
	rcx := x0 + Round(rSum / rN)
	labY := y0 + Round(ySum / (lN + rN))
	return true
}

PcFindPixAhk(p, n, stride, tB, tG, tR, tol, mode, inv) {
	i := 0
	while (i < n)
		{
		px := NumGet(p + i * stride, 0, "UInt"), b := px & 0xFF, g := (px >> 8) & 0xFF, r := (px >> 16) & 0xFF
		hit := (Abs(b - tB) <= tol and Abs(g - tG) <= tol and Abs(r - tR) <= tol)
		if (!hit and mode = 1 and g > 80 and g - r > 22 and g - b > 22)
			hit := true
		if (!hit and mode = 2 and r > 200 and g > 200 and b > 200)
			{
			mx := r > g ? (r > b ? r : b) : (g > b ? g : b)
			mn := r < g ? (r < b ? r : b) : (g < b ? g : b)
			if (mx - mn < 32)
				hit := true
			}
		if ((hit ? 1 : 0) != inv)
			return i
		i++
		}
	return -1
}
