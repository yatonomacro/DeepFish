
RbLeadNow() {
	global RecordKeyMs, RbGap, RbFd, RbLags
	p := RodKeyLead(0, RbGap, RbFd)
	km := RodKeyLead(RecordKeyMs, RbGap, RbFd) - p
	if (!IsObject(RbLags) or !RbLags.Length())
		return p + km
	s := []
	for i, v in RbLags
		s.Push(v)
	while (s.Length() < 3)
		s.Push(p)
	return RbMed(s) + km
}

RbLearn(t, pres) {
	global RbPressT, RbPressS0, RbPressW, RbLastA, RbLearnOn, RbLearnA, RbLearnT0, RbFd, RbGap
	if (!RbLearnOn)
		return
	if (RbPressW = "" or RbPressS0 = "" or t - RbPressT > 0.25)
		{
		RbLearnOn := false
		return
		}
	if (!pres)
		return
	a := RbNeedle(RbLearnA != "" ? RbLearnA : RbLastA)
	if (a < 0)
		return
	RbLastA := a
	gp := RbFd > 1.3 * RbGap ? RbFd : 0.0167
	if (RodWrap(RbPressW * (t - RbPressS0) - a) >= RbPressW * gp + 3)
		{
		RbLearnOn := false
		RbLagAdd(a)
		return
		}
	if (RbLearnA != "")
		{
		d := RodWrap(a - RbLearnA)
		m := 0.4 * RbPressW * (t - RbLearnT0)
		if (Abs(d) <= (m < 1.2 ? m : 1.2))
			{
			if (t - RbLearnT0 < gp)
				return
			RbLearnOn := false
			RbLagAdd(a)
			return
			}
		if (d < -1.2 or d > RbPressW * (t - RbLearnT0) + 8)
			{
			RbLearnOn := false
			return
			}
		}
	RbLearnA := a
	RbLearnT0 := t
}

RbLagAdd(a) {
	global RbPressT, RbPressS0, RbPressW, RbLags
	k := Round(((RbPressT + 0.03 - RbPressS0) * RbPressW - a) / 360.0)
	lam := RbPressS0 + (a + 360.0 * k) / RbPressW - RbPressT
	if (lam < -0.01 or lam > 0.15)
		return
	if (!IsObject(RbLags))
		RbLags := []
	RbLags.Push(lam)
	if (RbLags.Length() > 9)
		RbLags.RemoveAt(1)
}

RbCursorCheck() {
	global RbParkN, RbGeoX, RbGeoY, RbGeoR, RbOx, RbOy
	if (RbParkN >= 3)
		return
	MouseGetPos, mx, my
	if (mx = "" or my = "")
		return
	dx := mx - (RbGeoX + RbOx), dy := my - (RbGeoY + RbOy)
	if (dx * dx + dy * dy <= (1.75 * RbGeoR) ** 2)
		{
		RbParkN++
		RbCursorPark()
		}
}

RbCursorPark() {
	global WindowWidth, WindowHeight, RbLcx, RbLcy, RbLR, RbGeoW, RbGeoH
	W := WindowWidth, H := WindowHeight
	if (W < 200 or H < 150)
		return
	if (RbLcx != "" and RbGeoW = W and RbGeoH = H)
		cx := RbLcx, cy := RbLcy, R := RbLR
	else
		cx := 0.5 * W, cy := 0.32792 * H, R := 0.1306 * H
	x := Round(cx + 2.1 * R), y := Round(cy)
	x := x > W - 3 ? W - 3 : (x < 2 ? 2 : x)
	y := y > H - 2 ? H - 2 : (y < 1 ? 1 : y)
	MouseMove, x, y, 0
	PreciseSleep(20)
	MouseMove, x + 1, y, 0
	PreciseSleep(20)
	MouseMove, x, y, 0
}

RbBox(o, tol) {
	b := [999, -999, 999, -999, 999, -999]
	Loop, % o.n
		{
		b[1] := Min(b[1], o.r[A_Index] - tol), b[2] := Max(b[2], o.r[A_Index] + tol)
		b[3] := Min(b[3], o.g[A_Index] - tol), b[4] := Max(b[4], o.g[A_Index] + tol)
		b[5] := Min(b[5], o.b[A_Index] - tol), b[6] := Max(b[6], o.b[A_Index] + tol)
		}
	return b
}

RbStop(v) {
	r := (v >> 16) & 255, g := (v >> 8) & 255, b := v & 255
	return (r <= 30 and g <= 30 and b <= 30 and Abs(r - g) <= 5 and Abs(r - b) <= 5 and Abs(g - b) <= 5)
}

RbEdge(o, tol, bx, y, x0, dir, gm, cw, ByRef cap) {
	global pCaptureBits, CaptureW
	p := pCaptureBits + y * CaptureW * 4
	last := -1, gap := 0, x := x0
	cap := false
	while (x >= 0 and x < CaptureW)
		{
		v := NumGet(p + x * 4, 0, "UInt"), r := (v >> 16) & 255, g := (v >> 8) & 255, b := v & 255
		if ((r >= 40 and r - g >= 22 and r - b >= 22) or (o.n and r >= bx[1] and r <= bx[2] and g >= bx[3] and g <= bx[4] and b >= bx[5] and b <= bx[6] and ColorListHitPx(o, v, tol)))
			last := x, gap := 0
		else
			{
			if (last >= 0 and r <= 30 and g <= 30 and b <= 30 and Abs(r - g) <= 5 and Abs(r - b) <= 5 and Abs(g - b) <= 5)
				break
			gap += 2
			if (gap > gm)
				break
			}
		x += 2 * dir
		}
	if (last < 0)
		return -1
	x := last + dir
	if (x >= 0 and x < CaptureW)
		{
		v := NumGet(p + x * 4, 0, "UInt"), r := (v >> 16) & 255, g := (v >> 8) & 255, b := v & 255
		if ((r >= 40 and r - g >= 22 and r - b >= 22) or (o.n and r >= bx[1] and r <= bx[2] and g >= bx[3] and g <= bx[4] and b >= bx[5] and b <= bx[6] and ColorListHitPx(o, v, tol)))
			last := x
		}
	k := 1
	while (k <= cw)
		{
		x := last + k * dir
		if (x < 0 or x >= CaptureW or RbStop(NumGet(p + x * 4, 0, "UInt")))
			{
			cap := true
			break
			}
		k++
		}
	return last
}

RbLongest(o, tol, bx, y, gm, ByRef rl, ByRef rr) {
	global pCaptureBits, CaptureW
	p := pCaptureBits + y * CaptureW * 4
	bl := -1, bn := 0, rs := -1, re := -1, st := false, x := 0
	while (x < CaptureW)
		{
		v := NumGet(p + x * 4, 0, "UInt"), r := (v >> 16) & 255, g := (v >> 8) & 255, b := v & 255
		if ((r >= 40 and r - g >= 22 and r - b >= 22) or (o.n and r >= bx[1] and r <= bx[2] and g >= bx[3] and g <= bx[4] and b >= bx[5] and b <= bx[6] and ColorListHitPx(o, v, tol)))
			{
			if (rs < 0 or st or x - re > gm)
				{
				if (rs >= 0 and re - rs + 1 > bn)
					bn := re - rs + 1, bl := rs
				rs := x
				}
			re := x
			st := false
			}
		else if (rs >= 0 and r <= 30 and g <= 30 and b <= 30 and Abs(r - g) <= 5 and Abs(r - b) <= 5 and Abs(g - b) <= 5)
			st := true
		x += 2
		}
	if (rs >= 0 and re - rs + 1 > bn)
		bn := re - rs + 1, bl := rs
	if (bl < 0)
		return false
	rl := bl
	rr := bl + bn - 1
	return true
}
