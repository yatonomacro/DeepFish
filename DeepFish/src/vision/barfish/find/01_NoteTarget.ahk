
NoteTarget() {
	global SpecialRod, RunLeft, RunWidth, NoteDbgRod, HalibutPlayMinigame
	NoteDbgRod := NoteDbgRod + 1
	if (SpecialRod = "Noiseform")
		return NoiseGimmickTarget()
	if (SpecialRod = "Halibut Harpoon")
		return HalibutPlayMinigame ? HalibutCircleX() : -1
	if (SpecialRod != "Pinions Aria")
		return -1
	ref := (RunWidth > 0) ? RunLeft + (RunWidth / 2) : -1
	return NoteScan(ref)
}

FindBarRelative() {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft, BarScanRow
	global RunLeft, RunWidth, RelBarL, RelBarR, RelBarRow
	row := BarScanRow
	if (row < 0 or row >= CaptureH)
		row := CaptureH // 2
	rowOff := row * CaptureW * 4
	sum := 0
	mx := 0
	x := 0
	while (x < CaptureW)
		{
		px := NumGet(pCaptureBits + 0, rowOff + (x*4), "UInt")
		l := ((px & 0xFF) + ((px >> 8) & 0xFF) + ((px >> 16) & 0xFF)) // 3
		sum += l
		if (l > mx)
			mx := l
		x++
		}
	avg := sum // CaptureW
	thr := (mx - avg) * 35 // 100
	if (thr < 30)
		thr := 30
	thr += avg
	if (mx < thr)
		return false
	bestW := 0
	bestS := -1
	bestE := -1
	runS := -1
	runE := -1
	gap := 0
	x := 0
	while (x < CaptureW)
		{
		px := NumGet(pCaptureBits + 0, rowOff + (x*4), "UInt")
		l := ((px & 0xFF) + ((px >> 8) & 0xFF) + ((px >> 16) & 0xFF)) // 3
		if (l >= thr)
			{
			if (runS < 0)
				runS := x
			runE := x
			gap := 0
			}
		else if (runS >= 0)
			{
			gap++
			if (gap > 4)
				{
				if (runE - runS + 1 > bestW)
					{
					bestW := runE - runS + 1
					bestS := runS
					bestE := runE
					}
				runS := -1
				gap := 0
				}
			}
		x++
		}
	if (runS >= 0 and runE - runS + 1 > bestW)
		{
		bestW := runE - runS + 1
		bestS := runS
		bestE := runE
		}
	if (bestW < 8 or bestW > CaptureW * 0.6)
		return false
	RunLeft := FishBarLeft + bestS
	RunWidth := bestW
	RelBarL := bestS
	RelBarR := bestE
	RelBarRow := row
	return true
}

FindFishRelative() {
	global pCaptureBits, CaptureW, FishBarLeft, RelBarL, RelBarR, RelBarRow, LastFishX
	if (RelBarR - RelBarL < 20)
		return -1
	rowOff := RelBarRow * CaptureW * 4
	sumB := 0
	sumG := 0
	sumR := 0
	n := 0
	x := RelBarL
	while (x <= RelBarR)
		{
		px := NumGet(pCaptureBits + 0, rowOff + (x*4), "UInt")
		sumB += px & 0xFF
		sumG += (px >> 8) & 0xFF
		sumR += (px >> 16) & 0xFF
		n++
		x++
		}
	mB := sumB // n
	mG := sumG // n
	mR := sumR // n
	madSum := 0
	x := RelBarL
	while (x <= RelBarR)
		{
		px := NumGet(pCaptureBits + 0, rowOff + (x*4), "UInt")
		madSum += Abs((px & 0xFF) - mB) + Abs(((px >> 8) & 0xFF) - mG) + Abs(((px >> 16) & 0xFF) - mR)
		x++
		}
	thr := (madSum // n) * 3
	if (thr < 16)
		thr := 16
	bestScore := 0
	bestS := -1
	bestE := -1
	runS := -1
	runE := -1
	runSum := 0
	x := RelBarL
	while (x <= RelBarR)
		{
		px := NumGet(pCaptureBits + 0, rowOff + (x*4), "UInt")
		d := Abs((px & 0xFF) - mB) + Abs(((px >> 8) & 0xFF) - mG) + Abs(((px >> 16) & 0xFF) - mR)
		if (d >= thr)
			{
			if (runS < 0)
				{
				runS := x
				runSum := 0
				}
			runE := x
			runSum += d
			}
		else if (runS >= 0)
			{
			if (runE - runS + 1 <= 25 and runSum > bestScore)
				{
				bestScore := runSum
				bestS := runS
				bestE := runE
				}
			runS := -1
			}
		x++
		}
	if (runS >= 0 and runE - runS + 1 <= 25 and runSum > bestScore)
		{
		bestScore := runSum
		bestS := runS
		bestE := runE
		}
	if (bestS < 0)
		return -1
	fx := FishBarLeft + ((bestS + bestE) / 2)
	LastFishX := fx
	return fx
}

BarWPush(w) {
	global BarWRing, BarWMed
	if (!IsObject(BarWRing))
		BarWRing := []
	BarWRing.Push(w)
	if (BarWRing.MaxIndex() > 5)
		BarWRing.RemoveAt(1)
	n := BarWRing.MaxIndex()
	srt := []
	Loop, %n%
		srt.Push(BarWRing[A_Index])
	i := 2
	while (i <= n)
		{
		v := srt[i]
		j := i - 1
		while (j >= 1 and srt[j] > v)
			{
			srt[j+1] := srt[j]
			j--
			}
		srt[j+1] := v
		i++
		}
	BarWMed := srt[(n // 2) + 1]
}
