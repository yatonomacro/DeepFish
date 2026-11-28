
LineColAvg(x, ByRef cr, ByRef cg, ByRef cb) {
	global pCaptureBits, CaptureW, CaptureH
	cr := 0
	cg := 0
	cb := 0
	if (x < 0 or x >= CaptureW)
		return false
	n := 0
	y := 0
	while (y < CaptureH)
		{
		px := NumGet(pCaptureBits + (y * CaptureW + x) * 4, 0, "UInt")
		cb += px & 0xFF
		cg += (px >> 8) & 0xFF
		cr += (px >> 16) & 0xFF
		n++
		y += 12
		}
	if (!n)
		return false
	cr /= n
	cg /= n
	cb /= n
	return true
}

LineGreenAt(x1, x2) {
	if (LineColAvg(x1, cr, cg, cb) and cg - ((cr > cb) ? cr : cb) > 30)
		return true
	if (LineColAvg(x2, cr, cg, cb) and cg - ((cr > cb) ? cr : cb) > 30)
		return true
	return false
}

LineBrownAt(x) {
	return (LineColAvg(x, cr, cg, cb) and cr > cg + 10 and cr > cb + 20)
}

VerdantBarScan() {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft, VgBarL, VgBarW, VgPrm, VgPrmReady
	if (!pCaptureBits or CaptureW < 40 or CaptureH < 6)
		return false
	if (!VgPrmReady)
		{
		PcSetPrm(VgPrm, "0x3B8113", 0, 1, 0)
		VgPrmReady := true
		}
	vgLs := []
	vgRs := []
	for vgI, vgY in [Floor(CaptureH * 0.30), Floor(CaptureH * 0.50), Floor(CaptureH * 0.70)]
		{
		vgP := pCaptureBits + vgY * CaptureW * 4
		vgA := PcFind(vgP, CaptureW, 4, VgPrm)
		if (vgA < 0)
			continue
		vgB := PcFind(vgP + (CaptureW - 1) * 4, CaptureW, -4, VgPrm)
		if (vgB < 0)
			continue
		vgB := CaptureW - 1 - vgB
		if (vgB - vgA + 1 >= CaptureW * 0.04 and vgB - vgA + 1 <= CaptureW * 0.85)
			{
			vgLs.Push(vgA)
			vgRs.Push(vgB)
			}
		}
	if (vgLs.Length() < 2)
		return false
	vgA := (vgLs.Length() = 3) ? MedianOf(vgLs) : ((vgLs[1] > vgLs[2]) ? vgLs[1] : vgLs[2])
	vgB := (vgRs.Length() = 3) ? MedianOf(vgRs) : ((vgRs[1] < vgRs[2]) ? vgRs[1] : vgRs[2])
	if (vgB - vgA + 1 < CaptureW * 0.04)
		return false
	vgO := Round(CaptureW * 0.005) + 1
	if (!LineBrownAt(vgA - vgO) and !LineBrownAt(vgB + vgO))
		return false
	VgBarL := FishBarLeft + vgA
	VgBarW := vgB - vgA + 1
	return true
}

VerdantFishX() {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft, FishColor, FishBarColorTolerance, LastFishX
	global VgPrmF, VgPrmFI
	if (!pCaptureBits or CaptureW < 40 or CaptureH < 6)
		return -1
	vfL := ColorListParse(FishColor)
	if (vfL.n < 1)
		return -1
	vfMaxW := Round(CaptureW * 0.04)
	for vfI, vfY in [Floor(CaptureH * 0.50), Floor(CaptureH * 0.30), Floor(CaptureH * 0.70)]
		{
		vfP := pCaptureBits + vfY * CaptureW * 4
		vfBest := -1
		vfBestD := 999999
		Loop, % vfL.n
			{
			vfK := A_Index
			vfHex := Format("0x{:02X}{:02X}{:02X}", vfL.r[vfK], vfL.g[vfK], vfL.b[vfK])
			PcSetPrm(VgPrmF, vfHex, FishBarColorTolerance, 0, 0)
			PcSetPrm(VgPrmFI, vfHex, FishBarColorTolerance, 0, 1)
			vfN := 0
			vfX := 0
			while (vfX < CaptureW and vfN < 24)
				{
				vfS := PcFind(vfP + vfX * 4, CaptureW - vfX, 4, VgPrmF)
				if (vfS < 0)
					break
				vfS += vfX
				vfE := PcFind(vfP + (vfS + 1) * 4, CaptureW - vfS - 1, 4, VgPrmFI)
				vfE := (vfE < 0) ? CaptureW - 1 : vfS + vfE
				vfN++
				if (vfE - vfS + 1 >= 3 and vfE - vfS + 1 <= vfMaxW)
					{
					vfC := (vfS + vfE) / 2
					vfD := (LastFishX >= 0) ? Abs(FishBarLeft + vfC - LastFishX) : 0
					if (vfD < vfBestD)
						{
						vfBestD := vfD
						vfBest := vfC
						}
					}
				vfX := vfE + 1
				}
			}
		if (vfBest >= 0)
			{
			LastFishX := FishBarLeft + vfBest
			return LastFishX
			}
		}
	return -1
}

PinMarkerX(ByRef cx) {
	global pCaptureBits, CaptureW, CaptureH, CapExtra, WindowHeight
	global PnPrmM, PnPrmMI, PnPrmC, PnPrmCI, PnPrmReady
	cx := -1
	if (!pCaptureBits or CaptureW < 40)
		return false
	if (!PnPrmReady)
		{
		PcSetPrm(PnPrmM, "0xC580FC", 36, 0, 0)
		PcSetPrm(PnPrmMI, "0xC580FC", 36, 0, 1)
		PcSetPrm(PnPrmC, "0x5AF7F9", 45, 0, 0)
		PcSetPrm(PnPrmCI, "0x5AF7F9", 45, 0, 1)
		PnPrmReady := true
		}
	PinRowsM := [Round(WindowHeight * 0.030), Round(WindowHeight * 0.034), Round(WindowHeight * 0.026), Round(WindowHeight * 0.038), Round(WindowHeight * 0.042)]
	PinRowsC := [0 - Round(WindowHeight * 0.009), 0 - Round(WindowHeight * 0.006), 0 - Round(WindowHeight * 0.012)]
	for i, rr in [PinRowsM[1], PinRowsM[2], PinRowsM[3], PinRowsM[4], PinRowsM[5], PinRowsC[1], PinRowsC[2], PinRowsC[3]]
		{
		if (rr >= CaptureH + 20 + CapExtra or rr < -17)
			continue
		p := pCaptureBits + (rr * CaptureW * 4)
		if (i <= 5)
			{
			i0 := PcFind(p, CaptureW, 4, PnPrmM)
			if (i0 < 0)
				continue
			i1 := PcFind(p + (i0 + 1) * 4, CaptureW - i0 - 1, 4, PnPrmMI)
			}
		else
			{
			i0 := PcFind(p, CaptureW, 4, PnPrmC)
			if (i0 < 0)
				continue
			i1 := PcFind(p + (i0 + 1) * 4, CaptureW - i0 - 1, 4, PnPrmCI)
			}
		w := (i1 < 0) ? (CaptureW - i0) : (i1 + 1)
		if (w < 2 or w > 30)
			continue
		cx := i0 + (w / 2)
		return true
		}
	return false
}

LineHitsAhk(pBits, w, h, pHits) {
	rowBytes := w * 4
	rows := 0
	y := 0
	while (y < h)
		{
		p := pBits + (y * rowBytes)
		pe := p + rowBytes
		px := NumGet(p + 0, 0, "UInt")
		prev := (px & 0xFF) + ((px >> 8) & 0xFF) + ((px >> 16) & 0xFF)
		p += 4, q := pHits + 4
		while (p < pe)
			px := NumGet(p + 0, 0, "UInt"), cur := (px & 0xFF) + ((px >> 8) & 0xFF) + ((px >> 16) & 0xFF), (cur - prev > 54 or prev - cur > 54) ? NumPut(NumGet(q + 0, 0, "UInt") + 1, q + 0, 0, "UInt") : 0, prev := cur, p += 4, q += 4
		rows++
		y += 3
		}
	return rows
}
