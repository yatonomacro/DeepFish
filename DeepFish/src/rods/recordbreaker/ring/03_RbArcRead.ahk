
RbArcRead(na) {
	global pNoteBits, RbTArc, RbArcOk, RbArcPrev, RbTgt
	pb := pNoteBits
	cl := []
	k := 1
	while (k <= 720)
		{
		c := 0
		o := RbTArc[k]
		if (o >= 0)
			{
			v := NumGet(pb + o, 0, "UInt")
			if ((v & 255) >= 150 or ((v >> 8) & 255) >= 150 or ((v >> 16) & 255) >= 150)
				c := RbArcCls(v)
			}
		cl.Push(c)
		k += 2
		}
	runs := RbRuns(cl, 1)
	arc := ""
	for i, rn in runs
		{
		if (rn[2] >= 20 and rn[2] <= 80)
			{
			if (arc != "")
				return
			arc := rn
			}
		}
	if (arc = "")
		{
		RbArcPrev := ""
		return
		}
	RbArcEdge(arc, 1, lo, hi)
	wd := hi - lo
	if (na >= 0 and RodWrap(na - lo) >= -8 and RodWrap(na - hi) <= 8)
		return
	if (wd < 36 or wd > 44)
		{
		RbArcPrev := ""
		return
		}
	tg := Mod(lo + wd / 2.0 + 360.0, 360.0)
	yn := 0
	for i, rn in RbRuns(cl, 2)
		{
		if (rn[2] >= 3 and Mod(rn[1] - arc[1] + 360, 360) < arc[2])
			{
			yn++
			yrun := rn
			}
		}
	if (yn = 1)
		{
		RbArcEdge(yrun, 2, ylo, yhi)
		tg := Mod(ylo + (yhi - ylo) / 2.0 + 360.0, 360.0)
		}
	if (RbArcPrev != "" and Abs(RodWrap(tg - RbArcPrev)) <= 2)
		{
		RbArcOk := true
		RbTgt := tg
		}
	RbArcPrev := tg
}

RbArcCls(v) {
	b := v & 255, g := (v >> 8) & 255, r := (v >> 16) & 255
	mx := b > g ? b : g
	mx := mx > r ? mx : r
	mn := b < g ? b : g
	mn := mn < r ? mn : r
	d := mx - mn
	if (mx < 150 or d * 255 < 90 * mx)
		return 0
	if (mx = r)
		h := 60.0 * (g - b) / d
	else if (mx = g)
		h := 120.0 + 60.0 * (b - r) / d
	else
		h := 240.0 + 60.0 * (r - g) / d
	return (h >= 40 and h <= 75) ? 2 : 1
}

RbArcEdge(rn, lvl, ByRef lo, ByRef hi) {
	global pNoteBits, RbTArc
	a := 2 * rn[1]
	e := 2 * (rn[1] + rn[2] - 1)
	o := RbTArc[Mod(a + 719, 720) + 1]
	if (o >= 0 and RbArcCls(NumGet(pNoteBits + o, 0, "UInt")) >= lvl)
		a--
	o := RbTArc[Mod(e + 1, 720) + 1]
	if (o >= 0 and RbArcCls(NumGet(pNoteBits + o, 0, "UInt")) >= lvl)
		e++
	lo := a * 0.5 - 0.25
	hi := (e + 1) * 0.5 - 0.25
}

RbRuns(cl, lvl) {
	n := cl.Length()
	s0 := -1
	Loop, %n%
		{
		if (cl[A_Index] < lvl)
			{
			j := A_Index
			nx := j = n ? 1 : j + 1
			pv := j = 1 ? n : j - 1
			if (!(cl[nx] >= lvl and cl[pv] >= lvl))
				{
				s0 := j - 1
				break
				}
			}
		}
	out := []
	if (s0 < 0)
		return out
	rs := -1, k := 1
	while (k <= n)
		{
		j := Mod(s0 + k, n)
		on := cl[j + 1] >= lvl
		if (!on and rs >= 0)
			{
			nx := Mod(j + 1, n)
			if (k < n and cl[nx + 1] >= lvl)
				on := true
			}
		if (on and rs < 0)
			rs := k
		else if (!on and rs >= 0)
			{
			out.Push([Mod(s0 + rs, n), k - rs])
			rs := -1
			}
		k++
		}
	if (rs >= 0)
		out.Push([Mod(s0 + rs, n), n + 1 - rs])
	return out
}
