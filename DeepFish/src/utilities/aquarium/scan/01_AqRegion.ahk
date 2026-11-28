
;====================================================================================================;
;
;====================================================================================================;

AqRegion() {
	global hAqMemDC, hAqScreenDC, hAqBM, pAqBits, AqW, AqH, AqX0, AqY0
	global WindowWidth, WindowHeight
	nx0 := Round(WindowWidth * 0.04)
	ny0 := Round(WindowHeight * 0.33)
	nw := Round(WindowWidth * 0.92)
	nh := Round(WindowHeight * 0.65)
	if (nw < 120 or nh < 60)
		return false
	if (hAqMemDC and nw = AqW and nh = AqH and nx0 = AqX0 and ny0 = AqY0)
		return true
	if (hAqMemDC)
		{
		DllCall("DeleteObject", "Ptr", hAqBM)
		DllCall("DeleteDC", "Ptr", hAqMemDC)
		DllCall("ReleaseDC", "Ptr", 0, "Ptr", hAqScreenDC)
		hAqMemDC := 0
		}
	AqX0 := nx0
	AqY0 := ny0
	AqW := nw
	AqH := nh
	hAqScreenDC := DllCall("GetDC", "Ptr", 0, "Ptr")
	hAqMemDC := DllCall("CreateCompatibleDC", "Ptr", hAqScreenDC, "Ptr")
	VarSetCapacity(AqBMI, 40, 0)
	NumPut(40, AqBMI, 0, "UInt")
	NumPut(AqW, AqBMI, 4, "Int")
	NumPut(-AqH, AqBMI, 8, "Int")
	NumPut(1, AqBMI, 12, "UShort")
	NumPut(32, AqBMI, 14, "UShort")
	NumPut(0, AqBMI, 16, "UInt")
	hAqBM := DllCall("CreateDIBSection", "Ptr", hAqScreenDC, "Ptr", &AqBMI, "UInt", 0, "Ptr*", pAqBits, "Ptr", 0, "UInt", 0, "Ptr")
	if (!hAqBM)
		{
		hAqMemDC := 0
		return false
		}
	DllCall("SelectObject", "Ptr", hAqMemDC, "Ptr", hAqBM)
	return true
}

AqGrab() {
	global hAqMemDC, hAqScreenDC, AqW, AqH, AqX0, AqY0, RobloxHwnd
	if (!AqRegion() or !RobloxHwnd)
		return false
	RobloxClientRect(RobloxHwnd, awx, awy)
	DllCall("BitBlt", "Ptr", hAqMemDC, "Int", 0, "Int", 0, "Int", AqW, "Int", AqH
		, "Ptr", hAqScreenDC, "Int", awx + AqX0, "Int", awy + AqY0, "UInt", 0x00CC0020)
	return true
}

AqEdge(ry, x) {
	global pAqBits, AqW, AqH
	if (ry < 0 or ry >= AqH or x < 0 or x >= AqW)
		return false
	pv := NumGet(pAqBits + 0, (ry*AqW*4) + (x*4), "UInt")
	vb := pv & 0xFF
	vg := (pv >> 8) & 0xFF
	return (vg >= 240 and vb >= 100 and vb <= 160)
}

AqRowRuns(ry, minW, ByRef starts, ByRef ends) {
	global AqW
	starts := []
	ends := []
	runS := -1
	x := 0
	while (x <= AqW)
		{
		on := (x < AqW) ? AqEdge(ry, x) : false
		if (on and runS < 0)
			runS := x
		else if (!on and runS >= 0)
			{
			if (x - runS >= minW)
				{
				starts.Push(runS)
				ends.Push(x)
				}
			runS := -1
			}
		x++
		}
	return starts.MaxIndex() ? starts.MaxIndex() : 0
}

AqFindAll() {
	global pAqBits, AqW, AqH, AqX0, AqY0
	global AqBtnN, AqBtnCX, AqBtnCY, AqBtnKind, AqBtnW, AqBtnH
	AqBtnN := 0
	AqBtnCX := []
	AqBtnCY := []
	AqBtnKind := []
	AqBtnW := 0
	AqBtnH := 0
	if (!pAqBits or AqW < 120 or AqH < 60)
		return 0

	minW := 55
	maxW := Round(AqW * 0.45)
	minH := 16
	maxH := 96

	cand := []
	y := 0
	while (y < AqH)
		{
		hits := 0
		roff := y * AqW * 4
		x := 0
		while (x < AqW)
			{
			pv := NumGet(pAqBits + 0, roff + (x*4), "UInt")
			vb := pv & 0xFF
			if (vb >= 100 and vb <= 160 and ((pv >> 8) & 0xFF) >= 240)
				hits++
			x += 8
			}
		if (hits >= 6)
			cand.Push(y)
		y++
		}
	if (!cand.MaxIndex())
		return 0

	lines := []
	i := 1
	prev := -99
	while (i <= cand.MaxIndex())
		{
		if (cand[i] - prev > 2)
			lines.Push(cand[i])
		prev := cand[i]
		i++
		}

	used := {}
	a := 1
	while (a <= lines.MaxIndex())
		{
		ya := lines[a]
		AqRowRuns(ya, minW, sa, ea)
		b := a + 1
		while (b <= lines.MaxIndex())
			{
			yb := lines[b]
			gap := yb - ya
			if (gap < minH)
				{
				b++
				continue
				}
			if (gap > maxH)
				break
			AqRowRuns(yb, minW, sb, eb)
			ia := 1
			while (ia <= sa.MaxIndex())
				{
				wA := ea[ia] - sa[ia]
				if (wA > maxW)
					{
					ia++
					continue
					}
				ib := 1
				while (ib <= sb.MaxIndex())
					{
					if (Abs(sa[ia] - sb[ib]) <= 6 and Abs(ea[ia] - eb[ib]) <= 6)
						{
						key := Round((sa[ia] + ea[ia]) / 2) . "_" . ya
						if (!used.HasKey(key))
							{
							used[key] := 1
							AqAddBtn(sa[ia], ea[ia], ya, yb)
							}
						}
					ib++
					}
				ia++
				}
			b++
			}
		a++
		}
	AqSortBtns()
	return AqBtnN
}
