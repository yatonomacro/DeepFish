
PcRowRun(rowP, w, ByRef prm, ByRef prmInv, ByRef lo, ByRef hi) {
	lo := -1
	hi := -1
	x := 0
	while (x < w)
		{
		i := PcFind(rowP + x * 4, w - x, 4, prm)
		if (i < 0)
			break
		rs := x + i
		re := rs
		Loop
			{
			j := PcFind(rowP + (re + 1) * 4, w - re - 1, 4, prmInv)
			if (j < 0)
				{
				re := w - 1
				break
				}
			re := re + j
			k := PcFind(rowP + (re + 1) * 4, (w - re - 1 < 3) ? (w - re - 1) : 3, 4, prm)
			if (k < 0 or k > 2)
				break
			re := re + 1 + k
			}
		if (re - rs + 1 > hi - lo + 1)
			{
			lo := rs
			hi := re
			}
		x := re + 2
		}
	return (lo >= 0)
}

PcCapVerify(gRow, lo, hi) {
	global pPCFullBits, PCFullW, PCFullH, WindowHeight, PCVerifyOff
	if (PCVerifyOff)
		return true
	w := PCFullW
	cx := (lo + hi) // 2
	edge := Round(w * 0.0023)
	if (edge < 4)
		edge := 4
	if (lo - edge < 0 or hi + edge >= w or hi - lo < 3)
		return false
	ok := 0
	tried := 0
	for i, fr in [0.020, 0.040, 0.070, 0.100, 0.145, 0.190]
		{
		y := gRow + Round(WindowHeight * fr)
		if (y >= PCFullH)
			break
		tried++
		p := pPCFullBits + (y * w * 4)
		li := (lo + 2 < cx) ? lo + 2 : cx
		ri := (hi - 2 > cx) ? hi - 2 : cx
		if (!PcBarPx(p, cx) or !PcBarPx(p, li) or !PcBarPx(p, ri))
			continue
		if (Abs(PcLumPx(p, lo + 1) - PcLumPx(p, lo - edge)) < 25)
			continue
		if (Abs(PcLumPx(p, hi - 1) - PcLumPx(p, hi + edge)) < 25)
			continue
		ok++
		}
	if (tried < 3)
		return (ok > 0 and ok = tried)
	return (ok >= 3)
}

PcBarPx(p, x) {
	px := NumGet(p + 0, x * 4, "UInt")
	b := px & 0xFF
	g := (px >> 8) & 0xFF
	r := (px >> 16) & 0xFF
	mx := (r > g) ? ((r > b) ? r : b) : ((g > b) ? g : b)
	mn := (r < g) ? ((r < b) ? r : b) : ((g < b) ? g : b)
	return ((mx < 100 or mn > 150) and (mx - mn) < 45)
}

PcLumPx(p, x) {
	px := NumGet(p + 0, x * 4, "UInt")
	return ((px & 0xFF) + ((px >> 8) & 0xFF) + ((px >> 16) & 0xFF)) // 3
}
