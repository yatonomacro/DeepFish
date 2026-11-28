
MiguScan() {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft, FishColor, FishBarColorTolerance
	global MiguFishX, MiguLastX, MiguScanned, MiguFound
	if (MiguScanned)
		return MiguFound
	MiguScanned := true
	MiguFound := false
	MiguFishX := -1
	if (CaptureW < 40 or CaptureH < 6)
		return false

	gkRows := [Floor(CaptureH * 0.30), Floor(CaptureH * 0.55), Floor(CaptureH * 0.85)]
	VarSetCapacity(gkBuf, CaptureW, 0)
	for gkI, gkY in gkRows
		{
		gkOff := gkY * CaptureW * 4
		gkX := 0
		while (gkX < CaptureW)
			{
			gkP := NumGet(pCaptureBits + 0, gkOff + (gkX*4), "UInt")
			if (((gkP >> 16) & 0xFF) < 110 and ((gkP >> 8) & 0xFF) < 35 and (gkP & 0xFF) < 40)
				NumPut(1, gkBuf, gkX, "UChar")
			gkX++
			}
		}
	gkMinW := Round(CaptureW * 0.005)
	if (gkMinW < 3)
		gkMinW := 3
	gkMaxW := Round(CaptureW * 0.034)
	if (gkMaxW < 12)
		gkMaxW := 12
	gkGap := Round(CaptureW * 0.006)
	if (gkGap < 3)
		gkGap := 3
	gkPad := Round(CaptureW * 0.004)
	if (gkPad < 2)
		gkPad := 2
	VarSetCapacity(gkMask, CaptureW, 0)
	gkX := 0
	while (gkX < CaptureW)
		{
		if (!NumGet(gkBuf, gkX, "UChar"))
			{
			gkX++
			continue
			}
		gkA := gkX
		gkLast := gkX
		while (gkX < CaptureW and (NumGet(gkBuf, gkX, "UChar") or (gkX - gkLast) <= gkGap))
			{
			if (NumGet(gkBuf, gkX, "UChar"))
				gkLast := gkX
			gkX++
			}
		gkW := gkLast - gkA + 1
		if (gkW < gkMinW or gkW > gkMaxW)
			continue
		gkM := gkA - gkPad
		if (gkM < 0)
			gkM := 0
		while (gkM <= gkLast + gkPad and gkM < CaptureW)
			{
			NumPut(1, gkMask, gkM, "UChar")
			gkM++
			}
		}

	gkList := ColorListParse(FishColor)
	if (gkList.n < 1)
		return false
	gkTol := FishBarColorTolerance
	if (gkTol < 6)
		gkTol := 6
	gkMinR := 255
	gkMinG := 255
	gkI := 1
	while (gkI <= gkList.n)
		{
		if (gkList.r[gkI] < gkMinR)
			gkMinR := gkList.r[gkI]
		if (gkList.g[gkI] < gkMinG)
			gkMinG := gkList.g[gkI]
		gkI++
		}
	gkMinR := gkMinR - gkTol
	gkMinG := gkMinG - gkTol
	gkFRows := []
	Loop, 5
		{
		gkY := Floor(CaptureH * (A_Index*2 - 1) / 10)
		if (gkY >= CaptureH)
			gkY := CaptureH - 1
		gkFRows.Push(gkY)
		}
	gkFW := Round(CaptureW * 0.03)
	if (gkFW < 8)
		gkFW := 8
	gkCandX := []
	gkCandV := []
	for gkPass, gkRi in [3, 2, 4]
		{
		gkOff := gkFRows[gkRi] * CaptureW * 4
		gkS := -1
		gkX := 0
		while (gkX <= CaptureW)
			{
			gkHit := false
			if (gkX < CaptureW and !NumGet(gkMask, gkX, "UChar"))
				{
				gkP := NumGet(pCaptureBits + 0, gkOff + (gkX*4), "UInt")
				if (((gkP >> 16) & 0xFF) >= gkMinR and ((gkP >> 8) & 0xFF) >= gkMinG)
					gkHit := ColorListHitPx(gkList, gkP, gkTol)
				}
			if (gkHit)
				{
				if (gkS < 0)
					gkS := gkX
				}
			else if (gkS >= 0)
				{
				gkRw := gkX - gkS
				if (gkRw >= 2 and gkRw <= gkFW)
					{
					gkCx := gkS + (gkRw // 2)
					gkV := 0
					for gkI, gkY in gkFRows
						{
						if (MiguFishAt(gkCx, gkY, gkList, gkTol, &gkMask))
							gkV++
						}
					if (gkV >= 4)
						{
						gkCandX.Push(gkCx)
						gkCandV.Push(gkV)
						}
					}
				gkS := -1
				}
			gkX++
			}
		if (gkCandX.MaxIndex())
			break
		}
	if (!gkCandX.MaxIndex())
		return false
	gkBestV := 0
	for gkI, gkV in gkCandV
		{
		if (gkV > gkBestV)
			gkBestV := gkV
		}
	gkBestX := -1
	gkNear := 999999
	for gkI, gkCx in gkCandX
		{
		if (gkCandV[gkI] < gkBestV)
			continue
		if (MiguLastX >= 0)
			{
			gkD := Abs((FishBarLeft + gkCx) - MiguLastX)
			if (gkD < gkNear and gkD <= CaptureW * 0.25)
				{
				gkNear := gkD
				gkBestX := gkCx
				}
			}
		}
	if (gkBestX < 0)
		{
		for gkI, gkCx in gkCandX
			{
			if (gkCandV[gkI] >= gkBestV and (gkBestX < 0 or gkCx < gkBestX))
				gkBestX := gkCx
			}
		}
	MiguFishX := FishBarLeft + gkBestX
	MiguLastX := MiguFishX
	MiguFound := true
	return true
}
