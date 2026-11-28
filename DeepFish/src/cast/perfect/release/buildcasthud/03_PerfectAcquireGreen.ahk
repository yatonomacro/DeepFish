
;====================================================================================================;

PerfectAcquireGreen() {
	global PCGreenY, PCGreenL, PCGreenR, PerfectGreenColor, PerfectGreenTolerance
	global PCSearchTop, PCSearchBottom, WindowLeft, WindowTop, WindowWidth
	global hPCFullDC, hPCFullBM, pPCFullBits, PCFullW, PCFullH, hPCFullOld
	global PCLastGoodY, PCPrmG, PCPrmGI

	pFn := PcFindPixFn()
	if (!pFn)
		return PerfectAcquireGreenAhk()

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

	PcSetPrm(PCPrmG, PerfectGreenColor, PerfectGreenTolerance, 1, 0)
	PcSetPrm(PCPrmGI, PerfectGreenColor, PerfectGreenTolerance, 1, 1)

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
		while (y < y1)
			{
			if (DllCall(pFn, "Ptr", pPCFullBits + y * w * 4, "Int", w, "Int", 4, "Ptr", &PCPrmG, "Int") < 0)
				{
				y++
				continue
				}
			if (!PcRowRun(pPCFullBits + y * w * 4, w, PCPrmG, PCPrmGI, lo, hi))
				{
				y++
				continue
				}
			if ((hi - lo + 1) >= 6 and (hi - lo + 1) < 60 and PcCapVerify(y, lo, hi))
				{
				gRow := y
				gl := lo
				gr := hi
				break
				}
			y++
			while (y < h and PcFind(pPCFullBits + y * w * 4, w, 4, PCPrmG) >= 0)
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
