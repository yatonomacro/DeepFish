
PinProgress() {
	global pCaptureBits, CaptureW, PnProgRow, PnPrmW, PnPrmWI, PnPrmP, PnPrmPI
	if (!pCaptureBits or PnProgRow < 4 or CaptureW < 40)
		return -1
	best := -1
	bestN := 0
	r := PnProgRow - 4
	while (r <= PnProgRow + 4)
		{
		p := pCaptureBits + (r * CaptureW * 4)
		ww := 0
		pw := 0
		i0 := PcFind(p, CaptureW, 4, PnPrmW)
		if (i0 >= 0)
			{
			i1 := PcFind(p + (i0 + 1) * 4, CaptureW - i0 - 1, 4, PnPrmWI)
			ww := (i1 < 0) ? (CaptureW - i0) : (i1 + 1)
			j0 := PcFind(p + (i0 + ww) * 4, CaptureW - i0 - ww, 4, PnPrmP)
			if (j0 >= 0 and j0 <= 6)
				{
				js := i0 + ww + j0
				j1 := PcFind(p + (js + 1) * 4, CaptureW - js - 1, 4, PnPrmPI)
				pw := (j1 < 0) ? (CaptureW - js) : (j1 + 1)
				}
			}
		else
			{
			j0 := PcFind(p, CaptureW, 4, PnPrmP)
			if (j0 >= 0)
				{
				j1 := PcFind(p + (j0 + 1) * 4, CaptureW - j0 - 1, 4, PnPrmPI)
				pw := (j1 < 0) ? (CaptureW - j0) : (j1 + 1)
				}
			}
		if (ww + pw > bestN)
			{
			bestN := ww + pw
			best := ww / (ww + pw)
			}
		r += 2
		}
	if (bestN < CaptureW * 0.15)
		return -1
	return best
}
