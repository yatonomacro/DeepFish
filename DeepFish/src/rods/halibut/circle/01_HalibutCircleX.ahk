

HalibutCircleX() {
	global QpcFreq, HaliLastX, HaliLastT
	DllCall("QueryPerformanceCounter", "Int64*", hnow)
	hx := HalibutFindCircle()
	if (hx >= 0)
		{
		HaliLastX := hx
		HaliLastT := hnow
		return hx
		}
	if (HaliLastT and ((hnow - HaliLastT) / QpcFreq) < 0.15)
		return HaliLastX
	HaliLastT := 0
	return -1
}

HalibutBlue(px) {
	b := px & 0xFF, g := (px >> 8) & 0xFF, r := (px >> 16) & 0xFF
	return (b >= 90 and b - r >= 45 and b - g >= 45 and r <= 90 and g <= 90)
}

HalibutFindCircle() {
	global pNoteBits, NoteW, NoteH, FishBarLeft, WindowHeight
	if (!pNoteBits or NoteH < 20 or NoteW < 20)
		return -1
	D := WindowHeight * 0.040
	gapMax := Round(D * 0.3)
	for ri, fr in [0.55, 0.45, 0.65]
		{
		p := pNoteBits + (Round(NoteH * fr) * NoteW * 4)
		runS := -1
		runE := -1
		x := 0
		while (x < NoteW + gapMax + 2)
			{
			if (x < NoteW and HalibutBlue(NumGet(p + 0, x * 4, "UInt")))
				{
				if (runS < 0)
					runS := x
				runE := x
				}
			else if (runS >= 0 and (x - runE > gapMax))
				{
				w := runE - runS + 1
				if (w >= D * 0.35 and w <= D * 1.5)
					{
					cx := HalibutVerify(runS, runE, D)
					if (cx >= 0)
						return FishBarLeft + cx
					}
				runS := -1
				}
			x += 2
			}
		}
	return -1
}

HalibutVerify(s, e, D) {
	global pNoteBits, NoteW, NoteH
	x0 := s - Round(D * 0.3)
	x1 := e + Round(D * 0.3)
	if (x0 < 0)
		x0 := 0
	if (x1 > NoteW - 1)
		x1 := NoteW - 1
	n := 0, minX := 99999, maxX := -1, minY := 99999, maxY := -1
	y := 0
	while (y < NoteH)
		{
		p := pNoteBits + (y * NoteW * 4)
		x := x0
		while (x <= x1)
			{
			if (HalibutBlue(NumGet(p + 0, x * 4, "UInt")))
				{
				n++
				if (x < minX)
					minX := x
				if (x > maxX)
					maxX := x
				if (y < minY)
					minY := y
				maxY := y
				}
			x += 2
			}
		y += 2
		}
	if (n < 4)
		return -1
	w := maxX - minX + 2
	h := maxY - minY + 2
	if (w < D * 0.45 or w > D * 1.4 or h < D * 0.45 or h > D * 1.4)
		return -1
	if (Abs(w - h) > 0.3 * ((w > h) ? w : h))
		return -1
	if ((n * 4) / (0.7854 * w * h) < 0.6)
		return -1
	cy := (minY + maxY) / 2
	if (cy < NoteH * 0.3 or cy > NoteH * 0.8 or maxY >= NoteH - 3)
		return -1
	return (minX + maxX) / 2
}

NoiseGimmickTarget() {
	global QpcFreq, NoiseZoneTgt, NoiseZoneT, NoiseZoneKind
	global NoiseZScanT, NoiseZWx, NoiseZGx, NoiseZKx, NoiseZOK, NoiseZFreshT
	global NoisePendKind, NoisePendT, NoiseZPrevOK, NoiseOnZoneN
	global WindowWidth, NfIconN, NfCW, NfCG, NfCK, NfPW, NfPG, NfPK, NfGoneN
	DllCall("QueryPerformanceCounter", "Int64*", gnow)
	gk := NoiseWarnKind()
	seq := (NoisePendT > 0 and ((gnow - NoisePendT) / QpcFreq) < 2.0)
	if (gk != "")
		{
		if (gk != "BLACK")
			{
			NoisePendKind := gk
			NoisePendT := gnow
			}
		else if (NoisePendKind = "" or NoisePendKind = "BLACK" or !seq)
			{
			NoisePendKind := "BLACK"
			NoisePendT := gnow
			}
		}
	pend := (NoisePendT > 0 and ((gnow - NoisePendT) / QpcFreq) < 2.20)
	zgone := false
	gint := 1.00
	if (pend or NoiseZoneTgt >= 0)
		gint := 0.15
	if (NoiseZScanT < 1 or ((gnow - NoiseZScanT) / QpcFreq) >= gint)
		{
		NoiseZScanT := gnow
		NoiseZoneIcons()
		tolX := WindowWidth * 0.015
		one := (NfIconN = 3)
		NfCW := (NoiseZWx >= 0 and (one or (NfPW >= 0 and Abs(NoiseZWx - NfPW) <= tolX))) ? NoiseZWx : -1
		NfCG := (NoiseZGx >= 0 and (one or (NfPG >= 0 and Abs(NoiseZGx - NfPG) <= tolX))) ? NoiseZGx : -1
		NfCK := (NoiseZKx >= 0 and (one or (NfPK >= 0 and Abs(NoiseZKx - NfPK) <= tolX))) ? NoiseZKx : -1
		NfPW := NoiseZWx
		NfPG := NoiseZGx
		NfPK := NoiseZKx
		if (NfIconN >= 2)
			{
			NoiseZFreshT := gnow
			NfGoneN := 0
			}
		else if (NoiseZoneTgt >= 0 and ((gnow - NoiseZoneT) / QpcFreq) >= 1.2)
			{
			NfGoneN := NfGoneN + 1
			if (NfGoneN >= 2)
				zgone := true
			}
		}
	NoiseZPrevOK := NoiseZOK
	NoiseZOK := (NoiseZFreshT > 0 and ((gnow - NoiseZFreshT) / QpcFreq) < 0.60)
	if (NoiseZoneTgt >= 0)
		{
		zage := (gnow - NoiseZoneT) / QpcFreq
		zgap := (NoiseZFreshT > 0) ? ((gnow - NoiseZFreshT) / QpcFreq) : 99
		if (!zgone and zage < 1.85 and zgap < 1.00)
			return NoiseZoneTgt
		if (!zgone and zage < 4.00 and NoiseZOK)
			return NoiseZoneTgt
		NoiseZoneTgt := -1
		NoiseZoneKind := ""
		NoisePendKind := ""
		NoisePendT := 0
		}
	if (!pend or !NoiseZOK)
		return -1
	gz := -1
	if (NoisePendKind = "WHITE")
		gz := NfCW
	else if (NoisePendKind = "GREEN")
		gz := NfCG
	else if (NoisePendKind = "BLACK")
		gz := NfCK
	if (gz < 0)
		return -1
	NoiseZoneTgt := gz
	NoiseZoneT := gnow
	NfGoneN := 0
	NoiseZoneKind := NoisePendKind
	NoisePendT := 0
	return gz
}
