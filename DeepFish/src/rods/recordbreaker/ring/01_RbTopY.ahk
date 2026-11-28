
RbTopY() {
	global WindowWidth, WindowHeight
	y := 0.32792 * WindowHeight - 1.4 * Max(0.1323 * WindowHeight, 0.0744 * WindowWidth)
	return y < 0 ? 0.0 : y
}

RbReset() {
	global WindowWidth, WindowHeight, FishBarLeft, NoteTop, NoteW, NoteFullH, pNoteBits
	global RbReady, RbOx, RbOy, RbR0, RbHs, RbMcx, RbMcy, RbGeoW, RbGeoH, RbLcx, RbLcy, RbLR, RbGaps, RbGap, RbLastT
	global RbOn, RbSeenT, RbFindN, RbParkN, RbBackN, RbBarWs, RbBarWR, RbBarC, RbFishC, RbFishT
	RbBarWs := []
	RbBarWR := 0
	RbBarC := ""
	RbFishC := ""
	RbFishT := ""
	RbReady := false
	RbOn := false
	RbLastT := ""
	RbFindN := 0
	RbParkN := 0
	RbBackN := 0
	if (!pNoteBits or NoteW < 32 or NoteFullH < 32 or WindowWidth < 200 or WindowHeight < 150)
		return
	W := WindowWidth, H := WindowHeight
	if (RbGeoW != W or RbGeoH != H)
		{
		RbGeoW := W
		RbGeoH := H
		RbLcx := ""
		RbLcy := ""
		RbLR := ""
		}
	if (!IsObject(RbGaps))
		RbGaps := []
	if (RbGap = "")
		RbGap := 1 / 60
	RbOx := Round(FishBarLeft)
	RbOy := NoteTop
	RbR0 := 0.13035 * H
	RbHs := 1.4 * Max(0.1323 * H, 0.0744 * W)
	RbMcx := 0.5 * W - 0.2 - RbOx
	RbMcy := 0.32792 * H - RbOy
	if (RbLcx != "")
		RbSetGeo(RbLcx - RbOx, RbLcy - RbOy, RbLR)
	else
		RbSetGeo(RbMcx, RbMcy, RbR0)
	RbReady := true
}

RbDiskClear() {
	global RbTs, RbUs, RbW, RbS0, RbLap, RbArcOk, RbArcPrev, RbTgt, RbPrevA, RbPrevAT, RbStillT, RbDone, RbAppT, RbReadT, RbPlanT, RbLastA, RbFd, RbGap
	global RbLearnOn, RbLearnA, RbLearnT0, RbPressS0, RbPressW
	RbFd := RbGap
	RbLearnOn := false
	RbLearnA := ""
	RbLearnT0 := ""
	RbPressS0 := ""
	RbPressW := ""
	RbTs := []
	RbUs := []
	RbW := ""
	RbS0 := ""
	RbLap := ""
	RbArcOk := false
	RbArcPrev := ""
	RbTgt := ""
	RbPrevA := ""
	RbPrevAT := ""
	RbStillT := ""
	RbDone := 0
	RbAppT := ""
	RbReadT := ""
	RbPlanT := ""
	RbLastA := ""
}

RbOff(cx, cy, r, k) {
	global NoteW, NoteFullH, RbSin, RbCos
	x := Round(cx + r * RbSin[k + 1]), y := Round(cy - r * RbCos[k + 1])
	if (x < 0 or y < 0 or x > NoteW - 1 or y > NoteFullH - 1)
		return -1
	return (y * NoteW + x) * 4
}

RbSetGeo(cx, cy, R) {
	global NoteW, NoteFullH, RbSin, RbCos, RbGeoX, RbGeoY, RbGeoR, RbGeoNW, RbGeoNH, RbTNc, RbTNf1, RbTNf2, RbTArc
	if (!IsObject(RbSin))
		{
		RbSin := [], RbCos := []
		Loop, 720
			{
			a := (A_Index - 1) * 0.5 * 0.017453292519943295
			RbSin.Push(Sin(a)), RbCos.Push(Cos(a))
			}
		}
	if (RbGeoX = cx and RbGeoY = cy and RbGeoR = R and RbGeoNW = NoteW and RbGeoNH = NoteFullH and IsObject(RbTArc))
		return
	RbGeoX := cx, RbGeoY := cy, RbGeoR := R, RbGeoNW := NoteW, RbGeoNH := NoteFullH
	RbTNc := [], RbTNf1 := [], RbTNf2 := [], RbTArc := []
	Loop, 180
		RbTNc.Push(RbOff(cx, cy, 0.80 * R, (A_Index - 1) * 4))
	Loop, 720
		{
		k := A_Index - 1
		RbTNf1.Push(RbOff(cx, cy, 0.78 * R, k))
		RbTNf2.Push(RbOff(cx, cy, 0.84 * R, k))
		RbTArc.Push(RbOff(cx, cy, 0.91 * R, k))
		}
}

RbIsDisk() {
	global RbGeoX, RbGeoY, RbGeoR
	return RbIsDiskAt(RbGeoX, RbGeoY, RbGeoR)
}

RbIsDiskAt(cx, cy, R) {
	global pNoteBits, RbSin
	if (!IsObject(RbSin))
		RbSetGeo(cx, cy, R)
	pb := pNoteBits
	dk := 0, bad := 0
	Loop, 32
		{
		odd := A_Index & 1
		o := RbOff(cx, cy, odd ? 0.45 * R : 0.62 * R, Mod((A_Index - 1) // 2 * 45 + (odd ? 0 : 22), 720))
		if (o < 0)
			{
			if (++bad > 4)
				return false
			continue
			}
		v := NumGet(pb + o, 0, "UInt")
		if ((v & 255) < 80 and ((v >> 8) & 255) < 80 and ((v >> 16) & 255) < 80)
			dk++
		else if (++bad > 4)
			return false
		}
	if (dk < 28)
		return false
	lt := 0
	Loop, 8
		{
		o := RbOff(cx, cy, 0.18 * R, (A_Index - 1) * 90 + 20)
		if (o < 0)
			continue
		v := NumGet(pb + o, 0, "UInt")
		if ((v & 255) > 90 or ((v >> 8) & 255) > 90 or ((v >> 16) & 255) > 90)
			lt++
		}
	return lt >= 5
}

RbSearch() {
	global pNoteBits, NoteW, NoteFullH, RbMcx, RbMcy, RbHs, RbR0, RbBackN
	if (RbBackN > 0)
		{
		RbBackN--
		return false
		}
	g := Round(0.2 * RbR0)
	g := g < 2 ? 2 : g
	x0 := Round(RbMcx - RbHs), x1 := Round(RbMcx + RbHs), y0 := Round(RbMcy - RbHs), y1 := Round(RbMcy + RbHs)
	x0 := x0 < 0 ? 0 : x0
	y0 := y0 < 0 ? 0 : y0
	x1 := x1 > NoteW - 1 ? NoteW - 1 : x1
	y1 := y1 > NoteFullH - 1 ? NoteFullH - 1 : y1
	n := 0, sx := 0, sy := 0
	y := y0
	while (y <= y1)
		{
		pr := pNoteBits + y * NoteW * 4
		x := x0
		while (x <= x1)
			{
			v := NumGet(pr + x * 4, 0, "UInt")
			if ((v & 255) < 50 and ((v >> 8) & 255) < 50 and ((v >> 16) & 255) < 50)
				n++, sx += x, sy += y
			x += g
			}
		y += g
		}
	if (n * g * g < 1.6 * RbR0 * RbR0)
		return false
	cx := sx / n, cy := sy / n, R := RbR0
	ok := RbRing(cx, cy, R) and RbRing(cx, cy, R)
	if (!ok or R < 0.6 * RbR0 or R > 1.6 * RbR0 or !RbIsDiskAt(cx, cy, R))
		{
		RbBackN := 16
		return false
		}
	RbSetGeo(cx, cy, R)
	return true
}
