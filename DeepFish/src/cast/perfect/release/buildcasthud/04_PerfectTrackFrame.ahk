
PerfectTrackFrame() {
	global PCGreenY, PCGreenL, PCGreenR, PCWhiteTop, PCWhiteBottom, PCSearchBottom, PCCapT
	global PerfectGreenColor, PerfectWhiteColor, PerfectGreenTolerance, PerfectWhiteTolerance
	global WindowLeft, WindowTop, WindowWidth
	global hPCColDC, hPCColBM, pPCColBits, PCColW, PCColH, hPCColOld
	global PCPrmG, PCPrmGI, PCPrmW, PCPrmWI

	if (!PcFindPixFn())
		return PerfectTrackFrameAhk()

	w := 160
	mid := Round((PCGreenL + PCGreenR) / 2)
	sx := mid - 80
	if (sx < 0)
		sx := 0
	if (sx + w > WindowWidth)
		sx := WindowWidth - w
	if (sx < 0)
		return 0

	sy := PCGreenY - 50
	if (sy < 0)
		sy := 0
	h := PCSearchBottom - sy
	if (h < 8)
		return 0

	if (PCColW != w or PCColH != h or !hPCColDC)
		{
		if (hPCColDC)
			{
			DllCall("SelectObject", "Ptr", hPCColDC, "Ptr", hPCColOld)
			DllCall("DeleteObject", "Ptr", hPCColBM)
			DllCall("DeleteDC", "Ptr", hPCColDC)
			}
		hSD := DllCall("GetDC", "Ptr", 0, "Ptr")
		hPCColDC := DllCall("CreateCompatibleDC", "Ptr", hSD, "Ptr")
		VarSetCapacity(bi, 40, 0)
		NumPut(40, bi, 0, "UInt")
		NumPut(w, bi, 4, "Int")
		NumPut(-h, bi, 8, "Int")
		NumPut(1, bi, 12, "UShort")
		NumPut(32, bi, 14, "UShort")
		NumPut(0, bi, 16, "UInt")
		hPCColBM := DllCall("CreateDIBSection", "Ptr", hPCColDC, "Ptr", &bi, "UInt", 0, "Ptr*", pPCColBits, "Ptr", 0, "UInt", 0, "Ptr")
		hPCColOld := DllCall("SelectObject", "Ptr", hPCColDC, "Ptr", hPCColBM, "Ptr")
		DllCall("ReleaseDC", "Ptr", 0, "Ptr", hSD)
		PCColW := w
		PCColH := h
		}

	hSD2 := DllCall("GetDC", "Ptr", 0, "Ptr")
	DllCall("QueryPerformanceCounter", "Int64*", PCCapT)
	DllCall("BitBlt", "Ptr", hPCColDC, "Int", 0, "Int", 0, "Int", w, "Int", h
		, "Ptr", hSD2, "Int", WindowLeft + sx, "Int", WindowTop + sy, "UInt", 0x00CC0020)
	DllCall("ReleaseDC", "Ptr", 0, "Ptr", hSD2)

	PcSetPrm(PCPrmG, PerfectGreenColor, PerfectGreenTolerance, 1, 0)
	PcSetPrm(PCPrmGI, PerfectGreenColor, PerfectGreenTolerance, 1, 1)
	PcSetPrm(PCPrmW, PerfectWhiteColor, PerfectWhiteTolerance, 2, 0)
	PcSetPrm(PCPrmWI, PerfectWhiteColor, PerfectWhiteTolerance, 2, 1)

	scanTo := (h < 110) ? h : 110
	gRow := -1
	gl := -1
	gr := -1
	yPrev := PCGreenY - sy
	for i, y in [yPrev, yPrev - 1, yPrev + 1, yPrev - 2, yPrev + 2]
		{
		if (y < 0 or y >= scanTo)
			continue
		if (PcRowRun(pPCColBits + y * w * 4, w, PCPrmG, PCPrmGI, lo, hi) and (hi - lo + 1) >= 6 and (hi - lo + 1) < 60)
			{
			gRow := y
			gl := lo
			gr := hi
			break
			}
		}
	if (gRow < 0)
		{
		y := 0
		while (y < scanTo)
			{
			if (PcRowRun(pPCColBits + y * w * 4, w, PCPrmG, PCPrmGI, lo, hi) and (hi - lo + 1) >= 6 and (hi - lo + 1) < 60)
				{
				gRow := y
				gl := lo
				gr := hi
				break
				}
			y++
			}
		}
	if (gRow < 0)
		return 0

	PCGreenY := sy + gRow
	PCGreenL := sx + gl
	PCGreenR := sx + gr

	cx := (gl + gr) // 2
	x0 := cx - 6
	if (x0 < 0)
		x0 := 0
	x1 := cx + 5
	if (x1 > w - 1)
		x1 := w - 1
	top := -1
	x := x0
	while (x <= x1)
		{
		k := PcFind(pPCColBits + (gRow * w + x) * 4, h - gRow, w * 4, PCPrmW)
		if (k >= 0 and (top < 0 or gRow + k < top))
			top := gRow + k
		x++
		}
	if (top < 0)
		return 1

	bot := top
	x := x0
	while (x <= x1)
		{
		cb := top - 1
		y := top
		Loop
			{
			k := PcFind(pPCColBits + (y * w + x) * 4, (h - y < 17) ? (h - y) : 17, w * 4, PCPrmW)
			if (k < 0 or k > 16)
				break
			y := y + k
			j := PcFind(pPCColBits + ((y + 1) * w + x) * 4, h - y - 1, w * 4, PCPrmWI)
			if (j < 0)
				{
				cb := h - 1
				break
				}
			cb := y + j
			y := cb + 1
			}
		if (cb > bot)
			bot := cb
		x++
		}

	PCWhiteTop := sy + top
	PCWhiteBottom := sy + bot
	return 2
}

; ---- pixel finder -------------------------------------------------------------------------------------

PcSetPrm(ByRef prm, rgbHex, tol, mode, inv) {
	bgr := ToBGR(ColMain(rgbHex))
	VarSetCapacity(prm, 24, 0)
	NumPut((bgr >> 16) & 0xFF, prm, 0, "Int")
	NumPut((bgr >> 8) & 0xFF, prm, 4, "Int")
	NumPut(bgr & 0xFF, prm, 8, "Int")
	NumPut(tol, prm, 12, "Int")
	NumPut(mode, prm, 16, "Int")
	NumPut(inv, prm, 20, "Int")
}

PcFind(p, n, stride, ByRef prm) {
	if (n <= 0)
		return -1
	pFn := PcFindPixFn()
	if (pFn)
		return DllCall(pFn, "Ptr", p, "Int", n, "Int", stride, "Ptr", &prm, "Int")
	return PcFindPixAhk(p, n, stride, NumGet(prm, 0, "Int"), NumGet(prm, 4, "Int"), NumGet(prm, 8, "Int"), NumGet(prm, 12, "Int"), NumGet(prm, 16, "Int"), NumGet(prm, 20, "Int"))
}
