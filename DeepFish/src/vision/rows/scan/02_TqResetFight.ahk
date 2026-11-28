
TqResetFight(t0) {
	global TqV, TqVs, TqNoteD, TqDs, TqNotes, TqLastRing, TqLastLive, TqStarted, TqT0, TqExpired, TqPrevT, TqDl, WindowHeight
	TqV := 0.645 * WindowHeight
	TqVs := []
	TqNoteD := 0.098 * WindowHeight
	TqDs := []
	TqNotes := [[], [], [], []]
	TqLastRing := -1
	TqLastLive := -1
	TqStarted := false
	TqT0 := t0
	TqExpired := false
	TqPrevT := -1
	TqDl := 0
}

TqMedian(arr) {
	w := []
	for i, x in arr
		w.Push(x)
	n := w.Length()
	i := 2
	while (i <= n)
		{
		x := w[i]
		j := i - 1
		while (j >= 1 and w[j] > x)
			{
			w[j + 1] := w[j]
			j--
			}
		w[j + 1] := x
		i++
		}
	if (Mod(n, 2) = 1)
		return w[(n // 2) + 1]
	return (w[n // 2] + w[(n // 2) + 1]) / 2.0
}

TqRing(cx, ByRef cc, ByRef rtop, ByRef pr, ByRef pg, ByRef pb) {
	global pNoteBits, NoteW, NoteH, WindowHeight
	hh := WindowHeight
	expect := NoteH - (hh * 0.0767)
	win := (hh * 0.0625) + (hh * 0.08)
	ya := Round(expect - win)
	yb := Round(expect + win)
	if (ya < 0)
		ya := 0
	if (yb > NoteH - 1)
		yb := NoteH - 1
	smin := hh * 0.004
	smax := (hh * 0.02 > 24) ? hh * 0.02 : 24
	gmin := hh * 0.045
	gmax := (hh * 0.12 > 150) ? hh * 0.12 : 150
	base := pNoteBits + (cx * 4)
	rowb := NoteW * 4
	rs := []
	re := []
	st := -1
	y := ya
	while (y <= yb)
		{
		v := NumGet(base + 0, y * rowb, "UInt")
		cb := v & 0xFF
		cg := (v >> 8) & 0xFF
		cr := (v >> 16) & 0xFF
		mx := (cr > cg) ? ((cr > cb) ? cr : cb) : ((cg > cb) ? cg : cb)
		mn := (cr < cg) ? ((cr < cb) ? cr : cb) : ((cg < cb) ? cg : cb)
		if (mx > 90 and (mx - mn) > 35)
			{
			if (st < 0)
				st := y
			}
		else if (st >= 0)
			{
			rs.Push(st)
			re.Push(y - 1)
			st := -1
			}
		y++
		}
	if (st >= 0)
		{
		rs.Push(st)
		re.Push(yb)
		}
	i := 1
	while (i < rs.Length())
		{
		s1 := rs[i]
		e1 := re[i]
		s2 := rs[i + 1]
		e2 := re[i + 1]
		h1 := e1 - s1 + 1
		h2 := e2 - s2 + 1
		gp := s2 - e1 - 1
		if (h1 >= smin and h1 <= smax and h2 >= smin and h2 <= smax and gp >= gmin and gp <= gmax)
			{
			nd := 0
			y := e1 + 1
			while (y < s2)
				{
				v := NumGet(base + 0, y * rowb, "UInt")
				cb := v & 0xFF
				cg := (v >> 8) & 0xFF
				cr := (v >> 16) & 0xFF
				mx := (cr > cg) ? ((cr > cb) ? cr : cb) : ((cg > cb) ? cg : cb)
				if (mx < 70)
					nd++
				y++
				}
			if (nd * 4 >= gp * 3)
				{
				c0 := (s1 + e2) / 2.0
				if (Abs(c0 - expect) <= hh * 0.0625)
					{
					v := NumGet(base + 0, ((s1 + e1) // 2) * rowb, "UInt")
					pb := v & 0xFF
					pg := (v >> 8) & 0xFF
					pr := (v >> 16) & 0xFF
					cc := c0
					rtop := s1
					return true
					}
				}
			}
		i++
		}
	return false
}

TqRings(ByRef agree) {
	global NoteW, TqHitY, TqRingTop, TqRef
	static fr := [0.1230, 0.3740, 0.6220, 0.8750]
	cs := []
	tops := []
	lns := []
	prs := []
	pgs := []
	pbs := []
	li := 1
	while (li <= 4)
		{
		if (TqRing(Round(NoteW * fr[li]), cc, rtop, pr, pg, pb))
			{
			cs.Push(cc)
			tops.Push(rtop)
			lns.Push(li)
			prs.Push(pr)
			pgs.Push(pg)
			pbs.Push(pb)
			}
		li++
		}
	agree := 0
	n := cs.Length()
	if (n >= 1)
		{
		md := TqMedian(cs)
		ac := []
		at := []
		for i, c0 in cs
			{
			if (Abs(c0 - md) <= 8)
				{
				ac.Push(c0)
				at.Push(tops[i])
				}
			}
		agree := ac.Length()
		if (agree >= 2)
			{
			c0 := TqMedian(ac)
			tp := TqMedian(at)
			TqHitY := (TqHitY < 0) ? c0 : ((TqHitY * 0.8) + (c0 * 0.2))
			TqRingTop := (TqRingTop < 0) ? tp : ((TqRingTop * 0.8) + (tp * 0.2))
			for i, c0 in cs
				{
				if (Abs(c0 - md) <= 8)
					{
					rf := TqRef[lns[i]]
					rf[1] := (rf[1] * 0.8) + (prs[i] * 0.2)
					rf[2] := (rf[2] * 0.8) + (pgs[i] * 0.2)
					rf[3] := (rf[3] * 0.8) + (pbs[i] * 0.2)
					}
				}
			}
		}
	return n
}

ManiaVisible() {
	global pNoteBits, NoteH
	if (!pNoteBits or NoteH < 120)
		return false
	TqRings(agree)
	return (agree >= 3)
}
