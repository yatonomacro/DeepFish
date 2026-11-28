
PerfectAcquireGreenAhk() {
	global PCGreenY, PCGreenL, PCGreenR, PerfectGreenColor, PerfectGreenTolerance
	global PerfectWhiteColor, PerfectWhiteTolerance
	global PCSearchTop, PCSearchBottom, WindowLeft, WindowTop, WindowWidth
	global hPCFullDC, hPCFullBM, pPCFullBits, PCFullW, PCFullH, hPCFullOld
	global PCLastGoodY

	w := WindowWidth
	h := PCSearchBottom - PCSearchTop
	if (w < 8 or h < 8)
		return false

	if (PCFullW != w or PCFullH != h or !hPCFullDC)
		{
		if (hPCFullDC)
			{
			DllCall("SelectObject", "Ptr", hPCFullDC, "Ptr", hPCFullOld)
			DllCall("DeleteObject", "Ptr", hPCFullBM)
			DllCall("DeleteDC", "Ptr", hPCFullDC)
			}
		hSD := DllCall("GetDC", "Ptr", 0, "Ptr")
		hPCFullDC := DllCall("CreateCompatibleDC", "Ptr", hSD, "Ptr")
		VarSetCapacity(bi, 40, 0)
		NumPut(40, bi, 0, "UInt")
		NumPut(w, bi, 4, "Int")
		NumPut(-h, bi, 8, "Int")
		NumPut(1, bi, 12, "UShort")
		NumPut(32, bi, 14, "UShort")
		NumPut(0, bi, 16, "UInt")
		hPCFullBM := DllCall("CreateDIBSection", "Ptr", hPCFullDC, "Ptr", &bi, "UInt", 0, "Ptr*", pPCFullBits, "Ptr", 0, "UInt", 0, "Ptr")
		hPCFullOld := DllCall("SelectObject", "Ptr", hPCFullDC, "Ptr", hPCFullBM, "Ptr")
		DllCall("ReleaseDC", "Ptr", 0, "Ptr", hSD)
		PCFullW := w
		PCFullH := h
		}

	hSD2 := DllCall("GetDC", "Ptr", 0, "Ptr")
	DllCall("BitBlt", "Ptr", hPCFullDC, "Int", 0, "Int", 0, "Int", w, "Int", h
		, "Ptr", hSD2, "Int", WindowLeft, "Int", WindowTop + PCSearchTop, "UInt", 0x00CC0020)
	DllCall("ReleaseDC", "Ptr", 0, "Ptr", hSD2)

	bgr := ToBGR(ColMain(PerfectGreenColor))
	tB := (bgr >> 16) & 0xFF
	tG := (bgr >> 8) & 0xFF
	tR := bgr & 0xFF
	tol := PerfectGreenTolerance

	wbgr := ToBGR(ColMain(PerfectWhiteColor))
	wB := (wbgr >> 16) & 0xFF
	wG := (wbgr >> 8) & 0xFF
	wR := wbgr & 0xFF
	wtol := PerfectWhiteTolerance

	gRow := -1
	gl := -1
	gr := -1
	Loop, 2
		{
		narrow := (A_Index = 1 and PCLastGoodY >= 0)
		if (narrow)
			{
			y0 := PCLastGoodY - PCSearchTop - 70
			if (y0 < 0)
				y0 := 0
			y1 := PCLastGoodY - PCSearchTop + 70
			if (y1 > h)
				y1 := h
			}
		else
			{
			y0 := 0
			y1 := h
			}
		y := y0
		while (y < y1 and gRow < 0)
		{
		rowOff := y * w * 4
		lo := -1
		hi := -1
		runStart := -1
		runEnd := -1
		miss := 0
		x := 0
		while (x < w)
			{
			px := NumGet(pPCFullBits + 0, rowOff + (x*4), "UInt")
			b := px & 0xFF
			g := (px >> 8) & 0xFF
			r := (px >> 16) & 0xFF
			if ((g > 80 and g > r + 22 and g > b + 22)
				or (Abs(b - tB) <= tol and Abs(g - tG) <= tol and Abs(r - tR) <= tol))
				{
				if (runStart < 0)
					runStart := x
				runEnd := x
				miss := 0
				}
			else if (runStart >= 0)
				{
				miss++
				if (miss > 1)
					{
					if (runEnd - runStart + 1 > hi - lo + 1)
						{
						lo := runStart
						hi := runEnd
						}
					runStart := -1
					miss := 0
					}
				}
			x += 2
			}
		if (runStart >= 0 and runEnd - runStart + 1 > hi - lo + 1)
			{
			lo := runStart
			hi := runEnd
			}
		if (lo >= 0 and (hi - lo + 1) >= 6 and (hi - lo + 1) < 60)
			{
			gRow := y
			gl := lo
			gr := hi
			}
		else if (lo >= 0)
			{
			skip := y
			while (skip < h)
				{
				rOff := skip * w * 4
				any := false
				x2 := 0
				while (x2 < w)
					{
					p2 := NumGet(pPCFullBits + 0, rOff + (x2*4), "UInt")
					b2 := p2 & 0xFF
					g2 := (p2 >> 8) & 0xFF
					r2 := (p2 >> 16) & 0xFF
					if ((g2 > 80 and g2 > r2 + 22 and g2 > b2 + 22)
						or (Abs(b2 - tB) <= tol and Abs(g2 - tG) <= tol and Abs(r2 - tR) <= tol))
						{
						any := true
						break
						}
					x2 += 2
					}
				if (!any)
					break
				skip++
				}
			y := skip
			continue
			}
		y++
		}
		if (gRow >= 0 or !narrow)
			break
		}
	if (gRow < 0)
		return false

	PCGreenY := PCSearchTop + gRow
	PCGreenL := gl
	PCGreenR := gr
	PCLastGoodY := PCGreenY
	return true
}
