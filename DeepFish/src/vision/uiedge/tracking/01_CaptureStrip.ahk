
CaptureStrip() {
	global hCaptureMemDC, hCaptureScreenDC, CaptureW, CaptureH, FishBarLeft, FishBarTop, RobloxHwnd
	global hNoteMemDC, NoteW, NoteH, NoteFullH, NoteTop
	global pNoteBits, pCaptureBits, pCaptureOwn
	global NoteIndep, NoteOriginX, NoteOriginY, NoteNeeded
	global NoteFresh, NoteBlitAt, NoteRefreshMs, QpcFreq, NoteLockX, CapExtra, SpecialRod
	RobloxClientRect(RobloxHwnd, cwx, cwy)
	if (!NoteNeeded)
		{
		pCaptureBits := pCaptureOwn
		DllCall("BitBlt", "Ptr", hCaptureMemDC, "Int", 0, "Int", 0, "Int", CaptureW, "Int", CaptureH + 38 + CapExtra
			, "Ptr", hCaptureScreenDC, "Int", cwx + Round(FishBarLeft), "Int", cwy + Round(FishBarTop) - 18, "UInt", 0x00CC0020)
		return
		}
	if (NoteIndep and hNoteMemDC)
		{
		DllCall("QueryPerformanceCounter", "Int64*", NoteNowT)
		if (SpecialRod = "Stellarwave Melody" and NoteFullH > NoteH)
			{
			NoteFresh := true
			NoteBlitAt := NoteNowT
			DllCall("BitBlt", "Ptr", hNoteMemDC, "Int", 0, "Int", 0, "Int", NoteW, "Int", NoteFullH
				, "Ptr", hCaptureScreenDC, "Int", cwx + NoteOriginX, "Int", cwy + NoteOriginY, "UInt", 0x00CC0020)
			pCaptureBits := pCaptureOwn
			DllCall("BitBlt", "Ptr", hCaptureMemDC, "Int", 0, "Int", 0, "Int", CaptureW, "Int", CaptureH + 38 + CapExtra
				, "Ptr", hNoteMemDC, "Int", Round(FishBarLeft) - NoteOriginX, "Int", Round(FishBarTop) - 18 - NoteOriginY, "UInt", 0x00CC0020)
			return
			}
		NoteRefreshMs := (NoteLockX >= 0) ? 80 : 45
		NoteFresh := (!NoteBlitAt or ((NoteNowT - NoteBlitAt) * 1000.0 / QpcFreq) >= NoteRefreshMs)
		if (NoteFresh)
			{
			NoteBlitAt := NoteNowT
			DllCall("BitBlt", "Ptr", hNoteMemDC, "Int", 0, "Int", 0, "Int", NoteW, "Int", NoteFullH
				, "Ptr", hCaptureScreenDC, "Int", cwx + NoteOriginX, "Int", cwy + NoteOriginY, "UInt", 0x00CC0020)
			}
		pCaptureBits := pCaptureOwn
		DllCall("BitBlt", "Ptr", hCaptureMemDC, "Int", 0, "Int", 0, "Int", CaptureW, "Int", CaptureH + 38 + CapExtra
			, "Ptr", hCaptureScreenDC, "Int", cwx + Round(FishBarLeft), "Int", cwy + Round(FishBarTop) - 18, "UInt", 0x00CC0020)
		return
		}
	if (hNoteMemDC and NoteFullH > CaptureH)
		{
		DllCall("BitBlt", "Ptr", hNoteMemDC, "Int", 0, "Int", 0, "Int", NoteW, "Int", NoteFullH
			, "Ptr", hCaptureScreenDC, "Int", cwx + Round(FishBarLeft), "Int", cwy + Round(NoteTop), "UInt", 0x00CC0020)
		if (NoteW = CaptureW and pNoteBits)
			pCaptureBits := pNoteBits + (NoteH * NoteW * 4)
		else
			{
			pCaptureBits := pCaptureOwn
			DllCall("BitBlt", "Ptr", hCaptureMemDC, "Int", 0, "Int", 0, "Int", CaptureW, "Int", CaptureH + 38
				, "Ptr", hNoteMemDC, "Int", 0, "Int", NoteH - 18, "UInt", 0x00CC0020)
			}
		return
		}
	pCaptureBits := pCaptureOwn
	DllCall("BitBlt", "Ptr", hCaptureMemDC, "Int", 0, "Int", 0, "Int", CaptureW, "Int", CaptureH + 38 + CapExtra
		, "Ptr", hCaptureScreenDC, "Int", cwx + Round(FishBarLeft), "Int", cwy + Round(FishBarTop) - 18, "UInt", 0x00CC0020)
}

CaptureEdgeStrips() {
	global UiEdgeOn, pCaptureBits, pUiEdgeBits, CaptureW
	if (!UiEdgeOn or !pCaptureBits)
		return
	pUiEdgeBits := pCaptureBits - (18 * CaptureW * 4)
}

UiEdgeFrac(r, step) {
	global pUiEdgeBits, CaptureW, UiEdgeH
	if (!pUiEdgeBits or r < 2 or r > UiEdgeH - 3 or CaptureW < 8)
		return 0
	oA := (r - 2) * CaptureW * 4
	oB := (r + 2) * CaptureW * 4
	n := 0
	hit := 0
	x := 0
	while (x < CaptureW)
		{
		pa := NumGet(pUiEdgeBits + 0, oA + (x * 4), "UInt")
		pb := NumGet(pUiEdgeBits + 0, oB + (x * 4), "UInt")
		la := ((pa & 0xFF) + ((pa >> 8) & 0xFF) + ((pa >> 16) & 0xFF)) // 3
		lb := ((pb & 0xFF) + ((pb >> 8) & 0xFF) + ((pb >> 16) & 0xFF)) // 3
		d := la - lb
		if (d < 0)
			d := 0 - d
		if (d >= 20)
			hit := hit + 1
		n := n + 1
		x := x + step
		}
	return n ? (hit / n) : 0
}

UiEdgeBandMax(r0, r1, rstep, cstep, ByRef bestR) {
	best := 0
	bestR := r0
	r := r0
	while (r <= r1)
		{
		f := UiEdgeFrac(r, cstep)
		if (f > best)
			{
			best := f
			bestR := r
			}
		r := r + rstep
		}
	return best
}

TrackEdgesVisible() {
	global UiTopRows, UiBotOff, UiEdgeH, UiGateN
	UiGateN := (UiGateN >= 0 and UiGateN < 3) ? UiGateN + 1 : 0
	tM := UiEdgeBandMax(2 + Mod(UiGateN, 2), UiTopRows - 3, 2, 8, rt)
	bM := UiEdgeBandMax(UiBotOff + 2 + (UiGateN // 2), UiEdgeH - 3, 2, 8, rb)
	return ((tM >= 0.5 and bM >= 0.35) or (bM >= 0.5 and tM >= 0.35))
}

UiStartGate() {
	global UiPhantomT, QpcFreq, UiEdgesKnownGood
	if (TrackEdgesVisible())
		{
		UiPhantomT := 0
		return true
		}
	DllCall("QueryPerformanceCounter", "Int64*", gnow)
	if (!UiPhantomT)
		{
		UiPhantomT := gnow
		return false
		}
	if (((gnow - UiPhantomT) / QpcFreq) >= (UiEdgesKnownGood ? 4.0 : 0.5))
		{
		UiPhantomT := 0
		UiEdgesKnownGood := false
		return true
		}
	return false
}

UiEdgeReset() {
	global UiState, UiPhantomT, UiGoneT, UiGreenT, UiCallN, UiLearnT, UiLearnN, UiAccT, UiAccB
	global UiEdgeTY, UiEdgeBY, UiPeakT, UiPeakB, UiThr, UiCntT, UiCntB, UiEdgeLatch, UiArmT, UiFightT0, UiLastGone
	UiState := 0
	UiArmT := 0
	UiFightT0 := 0
	UiLastGone := false
	UiPhantomT := 0
	UiGoneT := 0
	UiGreenT := 0
	UiCallN := 0
	UiLearnT := 0
	UiLearnN := 0
	UiAccT := {}
	UiAccB := {}
	UiCntT := {}
	UiCntB := {}
	UiEdgeLatch := false
	UiEdgeTY := -1
	UiEdgeBY := -1
	UiPeakT := 0
	UiPeakB := 0
	UiThr := 9
}

UiEdgeStart() {
	global UiState, UiLearnT, UiLearnN, UiAccT, UiAccB, UiGoneT, UiGreenT, UiEdgeOn, UiFightT0
	UiEdgeReset()
	if (!UiEdgeOn)
		{
		UiState := 3
		return
		}
	DllCall("QueryPerformanceCounter", "Int64*", UiLearnT)
	UiFightT0 := UiLearnT
	UiState := 1
}
