
KbKey(k) {
	if (k = "")
		return false
	SetKeyDelay, 60, 90
	Send, %k%
	SetKeyDelay, -1, -1
	sleep 200
	return true
}

KbSpot(kind, ByRef fx, ByRef fy) {
	global KeeperEnchantX, KeeperEnchantY, KeeperConfirmX, KeeperConfirmY
	if (kind = "enchant")
		{
		if (Round(KeeperEnchantX) > 0 and Round(KeeperEnchantY) > 0)
			{
			fx := Round(KeeperEnchantX)
			fy := Round(KeeperEnchantY)
			return true
			}
		}
	else if (kind = "confirm")
		{
		if (Round(KeeperConfirmX) > 0 and Round(KeeperConfirmY) > 0)
			{
			fx := Round(KeeperConfirmX)
			fy := Round(KeeperConfirmY)
			return true
			}
		}
	return false
}

KbAt(kind, ByRef fx, ByRef fy) {
	if (KbSpot(kind, fx, fy))
		return true
	return KbFind(kind, fx, fy)
}

KbGone(kind, ms) {
	started := A_TickCount
	miss := 0
	Loop
		{
		if (!KbFind(kind, gx, gy))
			{
			miss++
			if (miss >= 2)
				return true
			}
		else
			miss := 0
		if (A_TickCount - started >= ms)
			return false
		sleep 120
		}
}

KbRodOn() {
	global pAqBits, AqW, AqH, AqY0, WindowHeight
	if (!AqGrab())
		return false
	y0 := Round(WindowHeight * 0.923) - AqY0
	y1 := Round(WindowHeight * 0.942) - AqY0
	if (y0 < 0)
		y0 := 0
	if (y1 >= AqH)
		y1 := AqH - 1
	hits := 0
	y := y0
	while (y <= y1)
		{
		roff := y * AqW * 4
		x := 0
		while (x < AqW)
			{
			pv := NumGet(pAqBits + 0, roff + (x*4), "UInt")
			vb := pv & 0xFF
			vg := (pv >> 8) & 0xFF
			vr := (pv >> 16) & 0xFF
			if (vb > 200 and vr > 130 and vb - vg > 90 and vr - vg > 30)
				hits++
			x += 2
			}
		y++
		}
	return (hits >= 40)
}

KbTap(x, y) {
	MouseMove, %x%, %y%
	sleep 180
	Click, Down
	sleep 90
	Click, Up
	sleep 120
	return
}

KbTapSaved(x, y) {
	global RobloxHwnd
	VarSetCapacity(KbSpt, 8, 0)
	NumPut(x, KbSpt, 0, "Int")
	NumPut(y, KbSpt, 4, "Int")
	if (RobloxHwnd)
		DllCall("ClientToScreen", "Ptr", RobloxHwnd, "Ptr", &KbSpt)
	KbSx := NumGet(KbSpt, 0, "Int")
	KbSy := NumGet(KbSpt, 4, "Int")
	CoordMode, Mouse, Screen
	MouseMove, %KbSx%, %KbSy%
	sleep 180
	Click, Down
	sleep 90
	Click, Up
	sleep 120
	CoordMode, Mouse, Client
	return
}
