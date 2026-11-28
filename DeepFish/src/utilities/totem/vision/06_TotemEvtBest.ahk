
TotemEvtBest(grid, ar100, hue, sat, ByRef bD, ByRef nD) {
	global TotemEvt
	per := {}
	for eI, et in TotemEvt
		{
		d := 0
		gi := 0
		while (gi < 144)
			{
			dv := grid[gi] - (SubStr(et.g, gi * 3 + 1, 3) + 0)
			d := d + ((dv < 0) ? 0 - dv : dv)
			gi++
			}
		d := d + Abs(ar100 - et.a) * 8
		if (et.h >= 0 and hue >= 0)
			{
			hd := Abs(et.h - hue)
			if (hd > 180)
				hd := 360 - hd
			d := d + hd * 20 + Abs(sat - et.s) * 15
			}
		else
			d := d + 2000
		if (!per.HasKey(et.n) or d < per[et.n])
			per[et.n] := d
		}
	bN := ""
	bD := 999999
	nD := 999999
	for pn, pd in per
		{
		if (pd < bD)
			{
			nD := bD
			bD := pd
			bN := pn
			}
		else if (pd < nD)
			nD := pd
		}
	return bN
}

TotemStripInit() {
	global hTotemMemDC, hTotemScreenDC, hTotemBM, pTotemBits
	global TotemW, TotemH, TotemX0, TotemY0, WindowWidth, WindowHeight
	nx0 := Round(WindowWidth * 0.836)
	ny0 := Round(WindowHeight * 0.876)
	nw := Round(WindowWidth * 0.162)
	nh := Round(WindowHeight * 0.048)
	if (nw < 48)
		nw := 48
	if (nh < 20)
		nh := 20
	if (hTotemMemDC and nw = TotemW and nh = TotemH)
		{
		TotemX0 := nx0
		TotemY0 := ny0
		return true
		}
	if (hTotemMemDC)
		{
		DllCall("DeleteObject", "Ptr", hTotemBM)
		DllCall("DeleteDC", "Ptr", hTotemMemDC)
		DllCall("ReleaseDC", "Ptr", 0, "Ptr", hTotemScreenDC)
		hTotemMemDC := 0
		}
	TotemX0 := nx0
	TotemY0 := ny0
	TotemW := nw
	TotemH := nh
	hTotemScreenDC := DllCall("GetDC", "Ptr", 0, "Ptr")
	hTotemMemDC := DllCall("CreateCompatibleDC", "Ptr", hTotemScreenDC, "Ptr")
	VarSetCapacity(TotemBMI, 40, 0)
	NumPut(40, TotemBMI, 0, "UInt")
	NumPut(TotemW, TotemBMI, 4, "Int")
	NumPut(-TotemH, TotemBMI, 8, "Int")
	NumPut(1, TotemBMI, 12, "UShort")
	NumPut(32, TotemBMI, 14, "UShort")
	NumPut(0, TotemBMI, 16, "UInt")
	hTotemBM := DllCall("CreateDIBSection", "Ptr", hTotemScreenDC, "Ptr", &TotemBMI, "UInt", 0, "Ptr*", pTotemBits, "Ptr", 0, "UInt", 0, "Ptr")
	if (!hTotemBM)
		{
		hTotemMemDC := 0
		return false
		}
	DllCall("SelectObject", "Ptr", hTotemMemDC, "Ptr", hTotemBM)
	return true
}

TotemCaptureStrip() {
	global hTotemMemDC, hTotemScreenDC, TotemW, TotemH, TotemX0, TotemY0, RobloxHwnd
	if (!hTotemMemDC or !RobloxHwnd)
		return false
	RobloxClientRect(RobloxHwnd, twx, twy)
	DllCall("BitBlt", "Ptr", hTotemMemDC, "Int", 0, "Int", 0, "Int", TotemW, "Int", TotemH
		, "Ptr", hTotemScreenDC, "Int", twx + TotemX0, "Int", twy + TotemY0, "UInt", 0x00CC0020)
	return true
}
