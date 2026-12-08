
FairyCapAt(lo, hi, ByRef cx, ByRef mass) {
	global pNoteBits, NoteW, FairyR1, FairyR2, FairyR3, FairyCore, FairyS
	lo := lo < 0 ? 0 : lo
	hi := hi > NoteW - 1 ? NoteW - 1 : hi
	p1 := pNoteBits + FairyR1, p2 := pNoteBits + FairyR2, p3 := pNoteBits + FairyR3
	sm := 0, sx := 0, w := 0, x := lo
	while (x <= hi)
		{
		o := x * 4, c := 0
		v := NumGet(p1 + o, 0, "UInt"), g := (v >> 8) & 255
		if (g - (v & 255) >= 28 and g - ((v >> 16) & 255) >= 8)
			c++
		v := NumGet(p2 + o, 0, "UInt"), g := (v >> 8) & 255
		if (g - (v & 255) >= 28 and g - ((v >> 16) & 255) >= 8)
			c++
		v := NumGet(p3 + o, 0, "UInt"), g := (v >> 8) & 255
		if (g - (v & 255) >= 28 and g - ((v >> 16) & 255) >= 8)
			c++
		if (c)
			sm += c, sx += c * x, w++
		x++
		}
	if (sm < 9 * FairyS or w < 3 * FairyS or w > 22 * FairyS)
		return false
	cx := sx / sm
	mass := sm
	o := Round(cx) * 4
	dk := 0
	for i, ro in FairyCore
		{
		v := NumGet(pNoteBits + ro + o, 0, "UInt"), b := v & 255, g := (v >> 8) & 255, r := (v >> 16) & 255
		m := b > g ? b : g
		m := m > r ? m : r
		if (m < 75)
			dk++
		}
	return dk >= 4
}

FairyStep(t) {
	global FairyReady, FairyGaps, FairyGap, FairyLastT, FairyS, FairyBx, FairyXa, FairyXb
	global FairyOn, FairyT0, FairySeenT, FairyFirstT, FairyPrevHc, FairySy, FairyDone, FairyV, FairyLastX, FairyLastXT
	if (!FairyReady)
		return
	if (FairyLastT != "")
		FairyGap := RodGapAdd(FairyGaps, t - FairyLastT)
	FairyLastT := t
	hc := -1
	hl := 0
	ok := false
	stable := false
	if (FairyHole(hc, hl) and hl >= 10 * FairyS)
		{
		if (FairyFirstT = "")
			FairyFirstT := t
		ok := (hl >= 30 * FairyS and hl <= 44 * FairyS and FairyWide(hc))
		stable := (ok and FairyPrevHc != "" and Abs(hc - FairyPrevHc) <= FairyS + 0.5)
		FairyPrevHc := ok ? hc : ""
		}
	else
		{
		FairyFirstT := ""
		FairyPrevHc := ""
		}
	if (!FairyOn)
		{
		if (stable and t - FairyFirstT >= 0.2)
			{
			if (FairySeenT = "" or t - FairySeenT >= 1.0 or !FairyDone)
				{
				FairyObsClear()
				FairyOn := true
				FairyT0 := t
				FairySy := hc
				}
			FairySeenT := t
			}
		if (!FairyOn)
			return
		}
	else if (ok)
		{
		if (Abs(hc - FairySy) <= 2.5 * FairyS + 0.5)
			{
			FairySy += 0.2 * (hc - FairySy)
			FairySeenT := t
			}
		else if (stable)
			{
			FairyObsClear()
			FairySy := hc
			FairyT0 := t
			FairySeenT := t
			}
		}
	if (t - FairySeenT > 0.35 or t - FairyT0 > 2.5)
		{
		FairyOn := false
		return
		}
	if (FairyDone or !FairyRows(FairySy))
		return
	pred := ""
	got := false
	if (FairyLastX != "")
		{
		dt := t - FairyLastXT
		dir := FairyLastX < FairyBx ? 1 : -1
		v := FairyV != "" ? FairyV : dir * 443 * FairyS
		pred := FairyLastX + v * dt
		w := 24 * FairyS + (FairyV != "" ? 0.2 : 0.8) * 443 * FairyS * dt
		xa := Round(pred - w), xb := Round(pred + w)
		xa := xa < FairyXa ? FairyXa : xa
		xb := xb > FairyXb ? FairyXb : xb
		if (xb > xa)
			got := FairyCap(xa, xb, pred, cx)
		}
	if (!got)
		got := FairyCap(FairyXa, FairyXb, pred, cx)
	if (got)
		FairyObserve(t, cx)
	FairyFire(t)
}

FairyObserve(t, x) {
	global FairyTs, FairyXs, FairyV, FairyTArr, FairyRej, FairyLastX, FairyLastXT, FairyStillT, FairyObsT, FairyBx, FairyS, FairyDone, FairyFd, FairyGap
	FairyObsT := t
	if (FairyLastX != "" and Abs(x - FairyLastX) < 0.4 * FairyS)
		{
		if (FairyStillT = "")
			FairyStillT := FairyLastXT
		sd := 2.5 * FairyFd > 0.15 ? 2.5 * FairyFd : 0.15
		if (FairyV != "" and t - FairyStillT >= sd and Abs(FairyV) * (t - FairyStillT) >= 6 * FairyS)
			FairyDone := 2
		return
		}
	FairyStillT := ""
	n := FairyTs.Length()
	if (FairyV != "" and n >= 3)
		{
		gt := 443 * FairyS * FairyFd
		if (Abs(x - (FairyBx + FairyV * (t - FairyTArr))) > (gt > 18 * FairyS ? gt : 18 * FairyS))
			{
			FairyRej++
			if (FairyRej >= 3)
				FairyTs := [], FairyXs := [], FairyV := "", FairyTArr := "", FairyRej := 0, FairyLastX := "", FairyLastXT := ""
			return
			}
		}
	else if (n)
		{
		dt := t - FairyTs[n]
		d := x - FairyXs[n]
		if (dt <= 0 or Abs(d) > 1500 * FairyS * dt + 12 * FairyS or d * (FairyBx - FairyXs[n]) <= 0)
			FairyTs := [], FairyXs := [], FairyV := "", FairyTArr := ""
		}
	FairyRej := 0
	FairyLastX := x
	FairyLastXT := t
	FairyTs.Push(t)
	FairyXs.Push(x)
	if (FairyTs.Length() > 40)
		FairyTs.RemoveAt(1), FairyXs.RemoveAt(1)
	FairyFd := RodFrame(FairyTs, FairyGap)
	FairyFit()
}
