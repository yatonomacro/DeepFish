
HalibutBarScan() {
	global CaptureH, FishBarTop, WindowWidth, WindowHeight, HaliBarScanned, HaliBarFound
	if (HaliBarScanned)
		return HaliBarFound
	HaliBarScanned := true
	hRows := [Floor(CaptureH * 0.28), Floor(CaptureH * 0.38), Floor(CaptureH * 0.78), Floor(CaptureH * 0.88)]
	if (HalibutBarRows(hRows))
		return true
	hB := 0.88251 * WindowHeight - 15.39 - Round(FishBarTop)
	hT := hB - 0.01548 * WindowWidth + 0.76
	hAlt := [], hNew := false
	for hI, hF in [0.20, 0.28, 0.72, 0.80]
		{
		hY := Min(Max(Round(hT + (hB - hT) * hF), -18), CaptureH + 19)
		hAlt.Push(hY)
		if (hY != hRows[hI])
			hNew := true
		}
	return hNew ? HalibutBarRows(hAlt) : false
}

HalibutBarRows(hRows) {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft
	global HaliBarFound, HaliBarL, HaliBarW, HaliFishX
	HaliBarFound := false
	HaliFishX := -1
	if (CaptureW < 40 or CaptureH < 8)
		return false
	VarSetCapacity(hBar, CaptureW, 0)
	VarSetCapacity(hDark, CaptureW, 0)
	hTrk := 0
	for hI, hY in hRows
		{
		p := pCaptureBits + (hY * CaptureW * 4)
		x := 0
		while (x < CaptureW)
			{
			px := NumGet(p + 0, x * 4, "UInt"), b := px & 0xFF, g := (px >> 8) & 0xFF, r := (px >> 16) & 0xFF
			if (Abs(r - 0x53) <= 12 and Abs(g - 0x48) <= 12 and Abs(b - 0xA0) <= 14)
				NumPut(NumGet(hBar, x, "UChar") + 1, hBar, x, "UChar")
			else if (Abs(r - 0x2A) <= 12 and Abs(g - 0x26) <= 12 and Abs(b - 0x75) <= 14)
				hTrk++
			else
				{
				mx := (r > g) ? r : g
				mx := (b > mx) ? b : mx
				mn := (r < g) ? r : g
				mn := (b < mn) ? b : mn
				if (mx < 60 and mx - mn <= 10)
					NumPut(NumGet(hDark, x, "UChar") + 1, hDark, x, "UChar")
				}
			x++
			}
		}
	if (hTrk < CaptureW * 0.6)
		return false

	hGap := Round(CaptureW * 0.03)
	if (hGap < 12)
		hGap := 12
	hBestL := -1, hBestLen := 0, hRunS := -1, hLast := -1
	x := 0
	while (x <= CaptureW)
		{
		if (x < CaptureW and NumGet(hBar, x, "UChar") >= 2)
			{
			if (hRunS < 0)
				hRunS := x
			hLast := x
			}
		else if (hRunS >= 0 and ((x - hLast) > hGap or x = CaptureW))
			{
			if ((hLast - hRunS + 1) > hBestLen)
				{
				hBestLen := hLast - hRunS + 1
				hBestL := hRunS
				}
			hRunS := -1
			}
		x++
		}

	hMaxFW := Round(CaptureW * 0.02)
	if (hMaxFW < 12)
		hMaxFW := 12
	hBestHits := 0, hRunS := -1, hHits := 0
	x := 0
	while (x <= CaptureW)
		{
		hd := (x < CaptureW) ? NumGet(hDark, x, "UChar") : 0
		if (hd >= 2)
			{
			if (hRunS < 0)
				hRunS := x, hHits := 0
			hHits += hd
			}
		else if (hRunS >= 0)
			{
			if ((x - hRunS) <= hMaxFW and hHits > hBestHits)
				{
				hBestHits := hHits
				HaliFishX := FishBarLeft + ((hRunS + x - 1) / 2)
				}
			hRunS := -1
			}
		x++
		}

	if (hBestL < 0 or hBestLen < CaptureW * 0.08 or hBestLen > CaptureW * 0.85)
		return false
	HaliBarL := FishBarLeft + hBestL
	HaliBarW := hBestLen
	HaliBarFound := true
	return true
}
