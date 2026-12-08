
;====================================================================================================;
;
;====================================================================================================;

KbIsEdge(vb, vg, vr, kind) {
	if (kind = "enchant")
		return (vb - vg >= 35 and vr - vg >= 5 and vb > vr and vb >= 90)
	if (kind = "confirm")
		return (vg - vb >= 45 and vg - vr >= 25 and vg >= 110)
	if (kind = "red")
		return (vr - vg >= 60 and vr - vb >= 60 and vr >= 100)
	return false
}

KbRuns(ry, kind, minW, ByRef starts, ByRef ends) {
	global pAqBits, AqW, AqH
	starts := []
	ends := []
	if (ry < 0 or ry >= AqH)
		return 0
	roff := ry * AqW * 4
	runS := -1
	x := 0
	while (x <= AqW)
		{
		on := false
		if (x < AqW)
			{
			pv := NumGet(pAqBits + 0, roff + (x*4), "UInt")
			on := KbIsEdge(pv & 0xFF, (pv >> 8) & 0xFF, (pv >> 16) & 0xFF, kind)
			}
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

KbBoxes(kind, ByRef bL, ByRef bR, ByRef bT, ByRef bB) {
	global pAqBits, AqW, AqH
	bL := []
	bR := []
	bT := []
	bB := []
	if (!pAqBits or AqW < 120 or AqH < 60)
		return 0
	minW := (kind = "red") ? 24 : 45
	kstep := (kind = "red") ? 3 : 8
	maxW := Round(AqW * 0.45)
	minH := 16
	maxH := 70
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
			if (KbIsEdge(pv & 0xFF, (pv >> 8) & 0xFF, (pv >> 16) & 0xFF, kind))
				hits++
			x += kstep
			}
		if (hits >= 5)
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
	a := 1
	while (a <= lines.MaxIndex())
		{
		ya := lines[a]
		KbRuns(ya, kind, minW, sa, ea)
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
			KbRuns(yb, kind, minW, sb, eb)
			ia := 1
			while (ia <= sa.MaxIndex())
				{
				if (ea[ia] - sa[ia] > maxW)
					{
					ia++
					continue
					}
				ib := 1
				while (ib <= sb.MaxIndex())
					{
					if (Abs(sa[ia] - sb[ib]) <= 8 and Abs(ea[ia] - eb[ib]) <= 8)
						{
						bL.Push(sa[ia])
						bR.Push(ea[ia])
						bT.Push(ya)
						bB.Push(yb)
						}
					ib++
					}
				ia++
				}
			b++
			}
		a++
		}
	return bL.MaxIndex() ? bL.MaxIndex() : 0
}

KbFind(kind, ByRef fx, ByRef fy, want := "") {
	global AqX0, AqY0
	fx := -1
	fy := -1
	if (!AqGrab())
		return false
	if (!KbBoxes(kind, gL, gR, gT, gB))
		return false
	if (!KbBoxes("red", rL, rR, rT, rB))
		return false
	i := 1
	while (i <= gL.MaxIndex())
		{
		j := 1
		while (j <= rL.MaxIndex())
			{
			if (Abs(gT[i] - rT[j]) <= 5 and Abs(gB[i] - rB[j]) <= 5)
				{
				ok := (kind = "enchant") ? (rL[j] > gR[i]) : (rR[j] < gL[i])
				if (ok)
					{
					if (want = "red")
						{
						fx := AqX0 + ((rL[j] + rR[j]) // 2)
						fy := AqY0 + ((rT[j] + rB[j]) // 2)
						}
					else
						{
						fx := AqX0 + ((gL[i] + gR[i]) // 2)
						fy := AqY0 + ((gT[i] + gB[i]) // 2)
						}
					return true
					}
				}
			j++
			}
		i++
		}
	return false
}

KbWaitFor(kind, ByRef fx, ByRef fy, ms) {
	started := A_TickCount
	Loop
		{
		if (KbFind(kind, fx, fy))
			return true
		if (A_TickCount - started >= ms)
			return false
		sleep 150
		}
}
