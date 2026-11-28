
FairyTrackTop() {
	global WindowWidth, WindowHeight
	return 0.88251 * WindowHeight - 14.63 - 0.01548 * WindowWidth
}

FairyTopY() {
	global WindowWidth
	y := FairyTrackTop() - 0.2154 * WindowWidth
	return y < 0 ? 0.0 : y
}

FairyReset() {
	global WindowWidth, WindowHeight, FishBarLeft, NoteTop, NoteW, NoteFullH, pNoteBits, FairyLws, FairyLw, FairyLwKeep, FairyLfx
	global FairyReady, FairyS, FairyOx, FairyOy, FairyBx, FairyHx, FairyHy0, FairyHy1, FairyHst, FairySyE, FairyXa, FairyXb
	global FairyGaps, FairyGap, FairyLastT, FairyOn, FairyT0, FairySeenT, FairyFirstT, FairyPrevHc, FairySy, FairyRowsY
	FairyLws := []
	FairyLw := FairyLwKeep > 0 ? FairyLwKeep : 0
	FairyLfx := ""
	FairyReady := false
	FairyOn := false
	FairyFirstT := ""
	FairyPrevHc := ""
	FairyLastT := ""
	FairyRowsY := ""
	if (!pNoteBits or NoteW < 32 or NoteFullH < 32 or WindowWidth < 200 or WindowHeight < 150)
		return
	W := WindowWidth
	if (!IsObject(FairyGaps))
		FairyGaps := []
	if (FairyGap = "")
		FairyGap := 1 / 60
	FairyS := W / 2560.0
	FairyOx := Round(FishBarLeft)
	FairyOy := NoteTop
	FairyBx := W / 2.0 - 0.5 - FairyOx
	FairyHx := Round(W / 2.0 - 0.5 + 4 * FairyS) - FairyOx
	FairySyE := FairyTrackTop() - 0.15041 * W - FairyOy
	FairyHy0 := Round(FairySyE - 0.03 * W - 25 * FairyS)
	FairyHy1 := Round(FairySyE + 0.03 * W + 25 * FairyS)
	m := Ceil(19 * FairyS) + 1
	FairyHy0 := FairyHy0 < m ? m : FairyHy0
	FairyHy1 := FairyHy1 > NoteFullH - 1 - m ? NoteFullH - 1 - m : FairyHy1
	FairyHst := Round(2 * FairyS) < 1 ? 1 : Round(2 * FairyS)
	FairyXa := Round(FairyBx - 345 * FairyS)
	FairyXb := Round(FairyBx + 345 * FairyS)
	FairyXa := FairyXa < 1 ? 1 : FairyXa
	FairyXb := FairyXb > NoteW - 2 ? NoteW - 2 : FairyXb
	if (FairyHx - m < 0 or FairyHx + m > NoteW - 1 or FairyHy1 - FairyHy0 < 20 or FairyXb - FairyXa < 40)
		return
	FairyReady := true
}

FairyObsClear() {
	global FairyTs, FairyXs, FairyV, FairyTArr, FairyRej, FairyLastX, FairyLastXT, FairyStillT, FairyObsT, FairyPlanT, FairyDone, FairyFd, FairyGap
	FairyFd := FairyGap
	FairyTs := []
	FairyXs := []
	FairyV := ""
	FairyTArr := ""
	FairyRej := 0
	FairyLastX := ""
	FairyLastXT := ""
	FairyStillT := ""
	FairyObsT := ""
	FairyPlanT := ""
	FairyDone := 0
}

FairyHole(ByRef hc, ByRef hl) {
	global pNoteBits, NoteW, FairyHx, FairyHy0, FairyHy1, FairyHst
	pb := pNoteBits + FairyHx * 4
	rw := NoteW * 4
	st := FairyHst
	y := FairyHy0
	best := 0
	bs := -1
	rs := -1
	while (y <= FairyHy1)
		{
		v := NumGet(pb + y * rw, 0, "UInt")
		if ((v & 255) < 16 and ((v >> 8) & 255) < 16 and ((v >> 16) & 255) < 16)
			{
			if (rs < 0)
				rs := y
			}
		else if (rs >= 0)
			{
			if (y - rs > best)
				best := y - rs, bs := rs
			rs := -1
			}
		y += st
		}
	if (rs >= 0 and y - rs > best)
		best := y - rs, bs := rs
	if (best < 2 * st)
		return false
	top := bs
	be := bs + best - st
	lim := bs - st + 1
	while (top - 1 >= lim and top - 1 >= 0)
		{
		v := NumGet(pb + (top - 1) * rw, 0, "UInt")
		if (!((v & 255) < 16 and ((v >> 8) & 255) < 16 and ((v >> 16) & 255) < 16))
			break
		top--
		}
	lim := be + st - 1
	while (be + 1 <= lim)
		{
		v := NumGet(pb + (be + 1) * rw, 0, "UInt")
		if (!((v & 255) < 16 and ((v >> 8) & 255) < 16 and ((v >> 16) & 255) < 16))
			break
		be++
		}
	hl := be - top + 1
	hc := (top + be) / 2.0
	return true
}

FairyWide(hc) {
	global pNoteBits, NoteW, FairyHx, FairyS
	pb := pNoteBits + FairyHx * 4 + Round(hc) * NoteW * 4
	for i, dx in [-8, -4, 4, 8]
		{
		v := NumGet(pb + Round(dx * FairyS) * 4, 0, "UInt")
		if (!((v & 255) < 20 and ((v >> 8) & 255) < 20 and ((v >> 16) & 255) < 20))
			return false
		}
	for i, dx in [-18, 18]
		{
		v := NumGet(pb + Round(dx * FairyS) * 4, 0, "UInt")
		if ((v & 255) < 50 and ((v >> 8) & 255) < 50 and ((v >> 16) & 255) < 50)
			return false
		}
	return true
}

FairyRows(sy) {
	global NoteW, NoteFullH, FairyS, FairyRowsY, FairyR1, FairyR2, FairyR3, FairyCore
	y := Round(sy)
	if (FairyRowsY = y)
		return true
	FairyRowsY := ""
	r1 := Round(sy - 68 * FairyS), r2 := Round(sy - 64 * FairyS), r3 := Round(sy - 60 * FairyS)
	if (r1 < 0 or r3 > NoteFullH - 1)
		return false
	FairyR1 := r1 * NoteW * 4, FairyR2 := r2 * NoteW * 4, FairyR3 := r3 * NoteW * 4
	FairyCore := []
	for i, dy in [-34, -24, -14, -4, 6, 16]
		{
		cy := Round(sy + dy * FairyS)
		if (cy < 0 or cy > NoteFullH - 1)
			return false
		FairyCore.Push(cy * NoteW * 4)
		}
	FairyRowsY := y
	return true
}

FairyCap(xa, xb, pred, ByRef cx) {
	global pNoteBits, FairyR2, FairyS, FairyHst
	pb := pNoteBits + FairyR2
	st := FairyHst
	x := xa
	rs := -1
	best := ""
	bd := 0
	while (x <= xb + st)
		{
		grn := false
		if (x <= xb)
			{
			v := NumGet(pb + x * 4, 0, "UInt"), g := (v >> 8) & 255
			grn := (g - (v & 255) >= 28 and g - ((v >> 16) & 255) >= 8)
			}
		if (grn)
			{
			if (rs < 0)
				rs := x
			}
		else if (rs >= 0)
			{
			if (FairyCapAt(rs - st - Ceil(3 * FairyS), x + Ceil(3 * FairyS), c, mass))
				{
				d := pred = "" ? -mass : Abs(c - pred)
				if (best = "" or d < bd)
					best := c, bd := d
				}
			rs := -1
			}
		x += st
		}
	if (best = "")
		return false
	cx := best
	return true
}
