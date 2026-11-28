
AqRemember() {
	global AqBtnN, AqBtnCX, AqBtnCY, AqHoverX, AqHoverY, AqHoverOk
	if (AqBtnN >= 1)
		{
		AqHoverX := AqBtnCX[1]
		AqHoverY := AqBtnCY[1]
		AqHoverOk := true
		}
}

AqShiftBetween(ox, on, nx, nn, pitch) {
	if (on < 1 or nn < 1 or pitch < 20)
		return 0
	lo := 3
	hi := Round(pitch * 0.92)
	ds := []
	i := 1
	while (i <= on)
		{
		j := 1
		while (j <= nn)
			{
			d := ox[i] - nx[j]
			if (d >= lo and d <= hi)
				ds.Push(d)
			j++
			}
		i++
		}
	n := ds.MaxIndex()
	if (!n)
		return pitch // 4
	i := 2
	while (i <= n)
		{
		v := ds[i]
		j := i - 1
		while (j >= 1 and ds[j] > v)
			{
			ds[j+1] := ds[j]
			j--
			}
		ds[j+1] := v
		i++
		}
	return ds[(n // 2) + 1]
}

AqAddBtn(s, e, ya, yb) {
	global pAqBits, AqW, AqX0, AqY0
	global AqBtnN, AqBtnCX, AqBtnCY, AqBtnKind, AqBtnW, AqBtnH
	sg := 0
	sn := 0
	x := s
	while (x < e)
		{
		pv := NumGet(pAqBits + 0, (ya*AqW*4) + (x*4), "UInt")
		vb := pv & 0xFF
		vg := (pv >> 8) & 0xFF
		vr := (pv >> 16) & 0xFF
		if (vg >= 240 and vb >= 100 and vb <= 160)
			{
			sg := sg + (vg - vr)
			sn++
			}
		x++
		}
	if (sn < 12)
		return
	gr := sg // sn
	AqBtnN++
	AqBtnCX.Push(AqX0 + ((s + e) // 2))
	AqBtnCY.Push(AqY0 + ((ya + yb) // 2))
	AqBtnKind.Push((gr > 60) ? "buy" : "use")
	if (e - s > AqBtnW)
		AqBtnW := e - s
	if (yb - ya > AqBtnH)
		AqBtnH := yb - ya
}

AqSortBtns() {
	global AqBtnN, AqBtnCX, AqBtnCY, AqBtnKind
	i := 2
	while (i <= AqBtnN)
		{
		j := i
		while (j > 1 and AqBtnCX[j-1] > AqBtnCX[j])
			{
			t := AqBtnCX[j-1]
			AqBtnCX[j-1] := AqBtnCX[j]
			AqBtnCX[j] := t
			t := AqBtnCY[j-1]
			AqBtnCY[j-1] := AqBtnCY[j]
			AqBtnCY[j] := t
			t := AqBtnKind[j-1]
			AqBtnKind[j-1] := AqBtnKind[j]
			AqBtnKind[j] := t
			j--
			}
		i++
		}
}

AqScan() {
	global AqBtnN
	if (!AqGrab())
		return 0
	AqFindAll()
	AqRemember()
	return AqBtnN
}

AqPanelOpen() {
	return (AqScan() > 0)
}

AqPanelSure() {
	tries := 0
	while (tries < 3)
		{
		tries++
		if (AqScan() > 0)
			return true
		sleep 150
		}
	return false
}

AqWheel(n, dir) {
	global AqBtnN, AqHoverX, AqHoverY, AqHoverOk
	if (AqBtnN < 1 and !AqHoverOk)
		{
		if (AqScan() < 1)
			return false
		}
	if (!AqHoverOk)
		return false
	hx := AqHoverX
	hy := AqHoverY
	MouseMove, hx, hy
	sleep 60
	Loop, %n%
		{
		if (dir > 0)
			Click, WheelDown
		else
			Click, WheelUp
		sleep 30
		}
	sleep 130
	return true
}

AqRecoverRow() {
	global WindowWidth, WindowHeight, AqHoverX, AqHoverY, AqHoverOk
	AqHoverX := Round(WindowWidth * 0.50)
	AqHoverY := Round(WindowHeight * 0.62)
	AqHoverOk := true
	spent := 0
	Loop, 6
		{
		if (!AqWheel(5, -1))
			break
		spent := spent + 5
		if (AqScan() >= 1)
			return true
		}
	if (spent > 0)
		AqWheel(spent, 1)
	AqHoverOk := false
	return false
}

AqWaitPanel(want) {
	global AquariumOpenDelay
	started := A_TickCount
	cap := AquariumOpenDelay + 3000
	Loop
		{
		sleep 150
		now := (AqScan() > 0) ? 1 : 0
		if (now = want)
			return true
		if (A_TickCount - started >= cap)
			return false
		}
}

AqTap(x, y) {
	MouseMove, %x%, %y%
	sleep 55
	Click
	return
}
