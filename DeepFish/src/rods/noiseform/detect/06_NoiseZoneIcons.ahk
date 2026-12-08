
NoiseZoneIcons() {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft, WindowHeight, WindowWidth
	global NoiseZWx, NoiseZGx, NoiseZKx, NfIconN, pNfIconHist, NfNativeReady, NfHist, NfHistW, NfHPrm, NfHistBuf, NfHPrmBuf
	NoiseZWx := -1
	NoiseZGx := -1
	NoiseZKx := -1
	NfIconN := 0
	if (!pCaptureBits or CaptureW < 200 or CaptureH < 12)
		return false
	if (!NfNativeReady)
		NfNativeInit()
	w := CaptureW
	if (NfHistW != w)
		{
		NfHistW := w
		VarSetCapacity(NfHistBuf, w * 6 * 4, 0)
		NfHist := &NfHistBuf
		VarSetCapacity(NfHPrmBuf, 24, 0)
		NfHPrm := &NfHPrmBuf
		}
	D := WindowHeight * 0.018
	minrun := Round(D * 0.25)
	if (minrun < 5)
		minrun := 5
	NfZoneHist(w, 0, CaptureH // 3, minrun)
	cand := []
	sumw := 0
	x := 0
	st := -1
	while (x <= w and cand.Length() < 4)
		{
		on := false
		if (x < w)
			on := (NumGet(NfHist + 0, (3 * w + x) * 4, "Int") + NumGet(NfHist + 0, (4 * w + x) * 4, "Int") + NumGet(NfHist + 0, (5 * w + x) * 4, "Int")) > 0
		if (on and st < 0)
			st := x
		else if (!on and st >= 0)
			{
			wid := x - st
			if (wid >= D * 0.45 and wid <= D * 1.7)
				{
				cand.Push([st, x - 1, -1])
				sumw += wid
				}
			st := -1
			}
		x++
		}
	if (cand.Length() < 2)
		return false
	for i, c in cand
		{
		y := CaptureH - 1
		while (y >= 0)
			{
			run := 0
			best := 0
			off := (y * w + c[1]) * 4
			k := c[1]
			while (k <= c[2])
				{
				px := NumGet(pCaptureBits + 0, off, "UInt")
				if (((px >> 16) & 0xFF) >= 200 and ((px >> 8) & 0xFF) >= 200 and (px & 0xFF) >= 200)
					{
					run += 1
					if (run > best)
						best := run
					}
				else
					run := 0
				off += 4
				k++
				}
			if (best >= minrun)
				break
			y--
			}
		c[3] := y
		}
	ybot := -1
	for i, c in cand
		{
		if (c[3] < 4)
			continue
		agree := 0
		for j, d in cand
			if (j != i and d[3] >= 0 and Abs(d[3] - c[3]) <= 3)
				agree += 1
		if (agree >= 1 and c[3] > ybot)
			ybot := c[3]
		}
	if (ybot < 4)
		return false
	rpb := Round(1.1 * (sumw / cand.Length()) / 3)
	if (rpb < 1)
		rpb := 1
	y0 := ybot - (3 * rpb) + 1
	if (y0 < 0)
		y0 := 0
	NfZoneHist(w, y0, rpb, minrun)
	for i, c in cand
		{
		if (c[3] < 4 or Abs(c[3] - ybot) > 3)
			continue
		cT := 0
		cM := 0
		cB := 0
		k := c[1]
		while (k <= c[2])
			{
			cT += NumGet(NfHist + 0, k * 4, "Int")
			cM += NumGet(NfHist + 0, (w + k) * 4, "Int")
			cB += NumGet(NfHist + 0, (2 * w + k) * 4, "Int")
			k++
			}
		cmax := (cT > cM) ? cT : cM
		if (cB > cmax)
			cmax := cB
		cmin := (cT < cM) ? cT : cM
		if (cB < cmin)
			cmin := cB
		if (cmax < 1)
			continue
		kind := ""
		if (cT <= 0.45 * cB)
			kind := "TRI"
		else if (cmin >= 0.75 * cmax)
			kind := "SQ"
		else if (cT >= 0.35 * cM and cT <= 0.75 * cM and cB >= 0.45 * cM and cB <= 0.90 * cM)
			kind := "CIR"
		cx := Round(FishBarLeft + (c[1] + c[2]) / 2)
		sep := WindowWidth * 0.035
		if ((NoiseZWx >= 0 and Abs(cx - NoiseZWx) < sep) or (NoiseZGx >= 0 and Abs(cx - NoiseZGx) < sep) or (NoiseZKx >= 0 and Abs(cx - NoiseZKx) < sep))
			continue
		if (kind = "SQ" and NoiseZWx < 0)
			NoiseZWx := cx
		else if (kind = "CIR" and NoiseZGx < 0)
			NoiseZGx := cx
		else if (kind = "TRI" and NoiseZKx < 0)
			NoiseZKx := cx
		}
	NfIconN := (NoiseZWx >= 0) + (NoiseZGx >= 0) + (NoiseZKx >= 0)
	return (NfIconN >= 2)
}

NfZoneHist(w, y0, rpb, minrun) {
	global pCaptureBits, CaptureH, pNfIconHist, NfHist, NfHPrm
	DllCall("RtlZeroMemory", "Ptr", NfHist, "Ptr", w * 6 * 4)
	NumPut(200, NfHPrm + 0, 0, "Int"), NumPut(minrun, NfHPrm + 0, 4, "Int"), NumPut(y0, NfHPrm + 0, 8, "Int"), NumPut(rpb, NfHPrm + 0, 12, "Int"), NumPut(NfHist, NfHPrm + 0, 16, "Int64")
	if (pNfIconHist)
		DllCall(pNfIconHist, "Ptr", pCaptureBits, "Int", w, "Int", CaptureH, "Ptr", NfHPrm)
	else
		NfIconHistAhk(pCaptureBits, w, CaptureH, NfHPrm)
}
