
MiguFishAt(fx, fy, fList, fTol, pMask) {
	global pCaptureBits, CaptureW, CaptureH
	if (fy < 0 or fy >= CaptureH)
		return false
	fOff := fy * CaptureW * 4
	fI := fx - 5
	if (fI < 0)
		fI := 0
	fE := fx + 5
	if (fE > CaptureW - 1)
		fE := CaptureW - 1
	while (fI <= fE)
		{
		if (!NumGet(pMask + 0, fI, "UChar") and ColorListHitPx(fList, NumGet(pCaptureBits + 0, fOff + (fI*4), "UInt"), fTol))
			return true
		fI++
		}
	return false
}
