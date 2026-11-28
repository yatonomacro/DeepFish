
NfIconHistAhk(pBits, w, h, pPrm) {
	thr := NumGet(pPrm + 0, 0, "Int")
	minrun := NumGet(pPrm + 0, 4, "Int")
	y0 := NumGet(pPrm + 0, 8, "Int")
	rpb := NumGet(pPrm + 0, 12, "Int")
	pOut := NumGet(pPrm + 0, 16, "Int64")
	band := 0
	while (band < 3)
		{
		pRaw := pOut + band * w * 4
		pSol := pOut + (3 + band) * w * 4
		r := 0
		while (r < rpb)
			{
			y := y0 + band * rpb + r
			q := pBits + y * w * 4
			runS := -1
			x := 0
			while (x < w)
				{
				o := x * 4
				wh := (NumGet(q + 0, o, "UChar") >= thr and NumGet(q + 0, o + 1, "UChar") >= thr and NumGet(q + 0, o + 2, "UChar") >= thr)
				if (wh)
					{
					NumPut(NumGet(pRaw + 0, o, "Int") + 1, pRaw + 0, o, "Int")
					if (runS < 0)
						runS := x
					}
				else if (runS >= 0)
					{
					if (x - runS >= minrun)
						{
						k := runS
						while (k < x)
							{
							NumPut(NumGet(pSol + 0, k * 4, "Int") + 1, pSol + 0, k * 4, "Int")
							k++
							}
						}
					runS := -1
					}
				x++
				}
			if (runS >= 0 and w - runS >= minrun)
				{
				k := runS
				while (k < w)
					{
					NumPut(NumGet(pSol + 0, k * 4, "Int") + 1, pSol + 0, k * 4, "Int")
					k++
					}
				}
			r++
			}
		band++
		}
}

NoiseWarnKind() {
	global pNoteBits, NoteW, NoteH, FishBarLeft, NoteTop, WindowWidth, WindowHeight, QpcFreq
	global NoiseWNow, NfRing, NfRingT, NfRingN, NfRingIdx, NfRowBytes, NfN, NfKS
	global NfNativeReady, NfLatchKind, NfLatchT, NfWhy
	NoiseWNow := ""
	if (!pNoteBits or NoteH < 80 or NoteW < 100)
		return ""
	if (!NfNativeReady)
		NfNativeInit()
	if (!IsObject(NfKS))
		NfKS := [-0.9, -0.8, -0.6, -0.4, -0.2, 0.0, 0.2, 0.4, 0.6, 0.8, 0.9]
	cx := (WindowWidth * 0.5) - FishBarLeft
	cy := (WindowHeight * 0.52) - NoteTop
	R := WindowHeight * 0.139
	x0 := Round(cx - 1.7 * R)
	x1 := Round(cx + 1.7 * R)
	if (x0 < 0)
		x0 := 0
	if (x1 > NoteW - 1)
		x1 := NoteW - 1
	n := (x1 - x0) // 2
	if (n < 60)
		return ""
	rowBytes := n * 8
	if (NfRowBytes != rowBytes or !IsObject(NfRingT))
		{
		NfRowBytes := rowBytes
		VarSetCapacity(NfRing, 32 * 11 * rowBytes, 0)
		NfRingT := []
		NfRingN := 0
		NfRingIdx := 0
		NfLatchKind := ""
		NfLatchT := 0
		}
	now := NfNow()
	slot := NfRingIdx
	if (NfRingN > 0)
		{
		prevSlot := Mod(slot + 31, 32)
		if (((now - NfRingT[prevSlot]) / QpcFreq) < 0.040)
			slot := prevSlot
		}
	i := 0
	while (i < 11)
		{
		y := Round(cy + R * NfKS[i + 1])
		if (y < 0)
			y := 0
		if (y > NoteH - 1)
			y := NoteH - 1
		DllCall("RtlMoveMemory", "Ptr", &NfRing + ((slot * 11 + i) * rowBytes), "Ptr", pNoteBits + ((y * NoteW + x0) * 4), "Ptr", rowBytes)
		i++
		}
	if (slot = NfRingIdx)
		{
		NfRingT[slot] := now
		NfRingIdx := Mod(slot + 1, 32)
		if (NfRingN < 32)
			NfRingN := NfRingN + 1
		}
	kind := NfSingle(strong, weak)
	if (kind != "")
		NfWhy := "single " . kind
	for ri, lo in [0.12, 0.80]
		{
		if (kind != "")
			break
		ref := -1
		s := 0
		while (s < NfRingN)
			{
			if (s != slot)
				{
				age := (now - NfRingT[s]) / QpcFreq
				if (age >= lo and age <= lo + 0.45 and (ref < 0 or NfRingT[s] > NfRingT[ref]))
					ref := s
				}
			s++
			}
		if (ref < 0)
			continue
		kind := NfClassify(slot, ref, n, R, cx - x0, strong)
		if (kind != "")
			break
		}
	if (kind = "")
		return ""
	if (weak)
		{
		if (NfLatchKind != kind or ((now - NfLatchT) / QpcFreq) > 0.4)
			return ""
		NfLatchT := now
		NoiseWNow := kind
		return kind
		}
	latched := strong or (NfLatchKind = kind and ((now - NfLatchT) / QpcFreq) <= 0.4)
	NfLatchKind := kind
	NfLatchT := now
	if (!latched)
		return ""
	NoiseWNow := kind
	return kind
}
