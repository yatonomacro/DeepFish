
NfShape(w) {
	global NfKS
	sq := 0
	Loop, 11
		if (w[A_Index] >= 1.9 and w[A_Index] <= 2.3)
			sq := sq + 1
	if (sq >= 9)
		return "SQ"
	cen := [w[4], w[5], w[6], w[7], w[8]]
	cok := 0
	for i, v in cen
		if (v >= 1.75 and v <= 2.3)
			cok := cok + 1
	cmed := NfMedian(cen)
	tnar := (w[1] >= 0.7 and w[1] <= 1.85 and w[2] >= 0.7 and w[2] <= 1.85 and cmed - (w[1] + w[2]) / 2 >= 0.3)
	bnar := (w[10] >= 0.7 and w[10] <= 1.85 and w[11] >= 0.7 and w[11] <= 1.85 and cmed - (w[10] + w[11]) / 2 >= 0.3)
	if (cok >= 3 and (tnar or bnar))
		return "CIR"
	tok := 0
	for i, v in [w[1], w[2], w[3]]
		if (v <= 1.5)
			tok := tok + 1
	bok := 0
	for i, v in [w[9], w[10], w[11]]
		if (v >= 1.9 and v <= 2.3)
			bok := bok + 1
	upm := NfMedian([w[4], w[5]])
	dnm := NfMedian([w[7], w[8]])
	topm := NfMedian([w[1], w[2], w[3]])
	botm := NfMedian([w[9], w[10], w[11]])
	if (tok >= 2 and bok >= 2 and dnm - upm >= 0.15 and botm - topm >= 0.6)
		return "TRI"
	return ""
}

NfMedian(arr) {
	a := []
	for i, v in arr
		a.Push(v)
	nA := a.Length()
	i := 1
	while (i < nA)
		{
		j := i + 1
		while (j <= nA)
			{
			if (a[j] < a[i])
				{
				t := a[i]
				a[i] := a[j]
				a[j] := t
				}
			j++
			}
		i++
		}
	if (Mod(nA, 2) = 1)
		return a[(nA + 1) // 2]
	return (a[nA // 2] + a[nA // 2 + 1]) / 2
}

NfSingle(ByRef strong, ByRef weak) {
	global pNoteBits, NoteW, NoteH, FishBarLeft, NoteTop, WindowWidth, WindowHeight, NfSP, NfSPR
	strong := false
	weak := false
	if (!pNoteBits or NoteH < 80 or NoteW < 100)
		return ""
	R := WindowHeight * 0.139
	cx := (WindowWidth * 0.5) - FishBarLeft
	cy := (WindowHeight * 0.52) - NoteTop
	if (!IsObject(NfSP) or NfSPR != R)
		NfBuildPts(R)
	gi := 0
	for i, p in NfSP.disc
		gi += NfIsGreen(cx + p[1], cy + p[2])
	gi := gi / NfSP.disc.Length()
	if (gi >= 0.7)
		{
		ge := 0
		for i, p in NfSP.edge
			ge += NfIsGreen(cx + p[1], cy + p[2])
		if (ge <= 1)
			{
			strong := (gi >= 0.85)
			return "GREEN"
			}
		}
	wi := 0
	li := 0
	for i, p in NfSP.sq
		{
		v := NfPx(cx + p[1], cy + p[2])
		pb := v & 0xFF, pg := (v >> 8) & 0xFF, pr := (v >> 16) & 0xFF
		l := (pb + pg + pr) / 3
		li += l
		mx := (pb > pg) ? pb : pg
		if (pr > mx)
			mx := pr
		mn := (pb < pg) ? pb : pg
		if (pr < mn)
			mn := pr
		if (l >= 130 and mx - mn <= 50)
			wi += 1
		}
	nS := NfSP.sq.Length()
	li := li / nS
	if (wi / nS >= 0.85)
		{
		lo := 0
		wo := 0
		for i, p in NfSP.sqo
			{
			v := NfPx(cx + p[1], cy + p[2])
			pb := v & 0xFF, pg := (v >> 8) & 0xFF, pr := (v >> 16) & 0xFF
			l := (pb + pg + pr) / 3
			lo += l
			mx := (pb > pg) ? pb : pg
			if (pr > mx)
				mx := pr
			mn := (pb < pg) ? pb : pg
			if (pr < mn)
				mn := pr
			if (l >= 130 and mx - mn <= 50)
				wo += 1
			}
		nO := NfSP.sqo.Length()
		lo := lo / nO
		if (li - lo >= 40 and wo / nO <= 0.5)
			{
			gc := 0
			gs := 0
			for i, yv in [-0.40, -0.30, -0.20]
				{
				gc += NfLum(cx, cy + yv * R)
				gs += NfLum(cx - 0.25 * R, cy + yv * R) + NfLum(cx + 0.25 * R, cy + yv * R)
				}
			if (gs / 6 - gc / 3 >= 12)
				strong := (li - lo >= 80)
			else
				weak := true
			return "WHITE"
			}
		}
	ki := 0
	m := 0
	for i, p in NfSP.tri
		{
		l := NfLum(cx + p[1], cy + p[2])
		m += l
		if (l <= 110)
			ki += 1
		}
	nT := NfSP.tri.Length()
	m := m / nT
	if (ki / nT >= 0.85)
		{
		tout := 0
		for i, p in NfSP.tout
			tout += NfLum(cx + p[1], cy + p[2])
		tout := tout / NfSP.tout.Length()
		sadd := (m * 0.5 > 20) ? m * 0.5 : 20
		if (sadd > 40)
			sadd := 40
		if ((tout >= 50 and m <= 0.70 * tout) or (tout >= 15 and m <= 0.5 * tout))
			{
			side := 0
			for i, p in NfSP.side
				if (NfLum(cx + p[1], cy + p[2]) >= m + sadd)
					side += 1
			corn := 0
			for i, p in NfSP.corn
				if (NfLum(cx + p[1], cy + p[2]) <= 110)
					corn += 1
			if (side >= 4 and corn >= 3)
				{
				gl := 0
				for i, p in NfSP.glyph
					if (NfLum(cx + p[1], cy + p[2]) >= m + 30)
						gl += 1
				if (gl >= 4)
					{
					strong := (m <= 0.55 * tout or (side >= 5 and m <= 0.70 * tout))
					return "BLACK"
					}
				}
			}
		}
	return ""
}
