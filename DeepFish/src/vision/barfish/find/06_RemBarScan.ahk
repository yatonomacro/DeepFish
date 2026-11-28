
;
RemBarScan() {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft, RemembranceMode
	global RemBarScanned, RemBarFound, RemBarL, RemBarW, RemBarRing
	if (RemBarScanned)
		return RemBarFound
	RemBarScanned := true
	RemBarFound := false
	if (CaptureW < 40 or CaptureH < 6)
		return false
	if (RemembranceMode = "Departed")
		{
		bLo := 55
		bHi := 110
		}
	else
		{
		bLo := 145
		bHi := 235
		}
	bRows := [Floor(CaptureH * 0.2), Floor(CaptureH * 0.5), Floor(CaptureH * 0.8)]
	VarSetCapacity(bHits, CaptureW, 0)
	for bI, bY in bRows
		{
		bOff := bY * CaptureW * 4
		bX := 0
		while (bX < CaptureW)
			{
			bP := NumGet(pCaptureBits + 0, bOff + (bX*4), "UInt")
			bB := bP & 0xFF
			bG := (bP >> 8) & 0xFF
			bR := (bP >> 16) & 0xFF
			if (Abs(bR - bG) <= 10 and Abs(bG - bB) <= 10)
				{
				bLum := (bR + bG + bB) // 3
				if (bLum >= bLo and bLum <= bHi)
					NumPut(NumGet(bHits, bX, "UChar") + 1, bHits, bX, "UChar")
				}
			bX++
			}
		}
	bMinRef := Round(CaptureW * 0.08)
	bMaxRef := Round(CaptureW * 0.35)
	if (!IsObject(RemBarRing))
		RemBarRing := []
	bHaveRef := (RemBarRing.MaxIndex() >= 3)
	bRef := bHaveRef ? Round(MedianOf(RemBarRing)) : Round(CaptureW * 0.206)
	bAccLo := bHaveRef ? Round(bRef * 0.7) : bMinRef
	bAccHi := bHaveRef ? Round(bRef * 1.3) : bMaxRef
	bGap := Round(CaptureW * 0.018)
	if (bGap < 6)
		bGap := 6
	bBestL := -1
	bBestLen := 0
	bRunS := -1
	bLast := -1
	bX := 0
	while (bX <= CaptureW)
		{
		bOn := false
		if (bX < CaptureW)
			bOn := (NumGet(bHits, bX, "UChar") >= 2)
		if (bOn)
			{
			if (bRunS < 0)
				bRunS := bX
			bLast := bX
			}
		else if (bRunS >= 0 and ((bX - bLast) > bGap or bX = CaptureW))
			{
			if ((bLast - bRunS + 1) > bBestLen)
				{
				bBestLen := bLast - bRunS + 1
				bBestL := bRunS
				}
			bRunS := -1
			}
		bX++
		}
	if (bBestL >= 0 and bBestLen >= bAccLo and bBestLen <= bAccHi)
		{
		RemBarL := FishBarLeft + bBestL
		RemBarW := bBestLen
		RemBarRing.Push(bBestLen)
		if (RemBarRing.MaxIndex() > 5)
			RemBarRing.RemoveAt(1)
		RemBarFound := true
		return true
		}
	bSum := 0
	bBest := -1
	bBestSum := 0
	bX := 0
	while (bX < CaptureW)
		{
		bSum := bSum + NumGet(bHits, bX, "UChar")
		if (bX >= bRef)
			bSum := bSum - NumGet(bHits, bX - bRef, "UChar")
		if (bX >= bRef - 1 and bSum > bBestSum)
			{
			bBestSum := bSum
			bBest := bX - bRef + 1
			}
		bX++
		}
	if (bBest < 0 or bBestSum < bRef * 3 * 0.45)
		return false
	RemBarL := FishBarLeft + bBest
	RemBarW := bRef
	RemBarFound := true
	return true
}
