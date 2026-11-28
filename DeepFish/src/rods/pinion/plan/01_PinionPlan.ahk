PinionPlan(fishX, noteX, ByRef isNote) {
	global RunLeft, RunWidth, WindowWidth, WindowHeight, QpcFreq, NoteBias
	global NoteLockY, NoteH, NoteFresh, NoteAllN
	global PnState, PnImpactAt, PnCoverX, PnNoteX, PnFall, PnFallN, PnPrevY, PnPrevT, PnPrevX, PnProg, PnWhy
	global PnRes, PnGlueAt, PnGlueLo, PnGlueHi, PnAwayAt, PnTwoN, PnResBlockUntil
	global PnSeenY, PnSeenAt, PnLandAt, PnLeaveAt, PnGone, NoteMissAt, NoteAllX, NoteAllY, NoteOriginX
	isNote := false
	DllCall("QueryPerformanceCounter", "Int64*", pnNow)
	p := PinProgress()
	if (p >= 0)
		PnProg := p
	if (RunWidth <= 0)
		return fishX
	halfW := RunWidth / 2
	barC := RunLeft + halfW
	margin := RunWidth * 0.30
	if (margin < 14)
		margin := 14
	reach := halfW - margin
	if (reach < 4)
		reach := 4
	if (fishX >= 0)
		{
		if (Abs(fishX - barC) <= WindowWidth * 0.010)
			{
			if (!PnGlueAt)
				{
				PnGlueAt := pnNow
				PnGlueLo := barC
				PnGlueHi := barC
				}
			if (barC < PnGlueLo)
				PnGlueLo := barC
			if (barC > PnGlueHi)
				PnGlueHi := barC
			}
		else
			PnGlueAt := 0
		if (Abs(fishX - barC) > WindowWidth * 0.06)
			{
			if (!PnAwayAt)
				PnAwayAt := pnNow
			}
		else
			PnAwayAt := 0
		}
	if (NoteFresh)
		{
		vDrop := (PnFallN >= 3 and PnFall > 0) ? PnFall : (WindowHeight * 0.60)
		twoOk := (NoteAllN >= 2)
		if (twoOk and fishX >= 0)
			{
			twoI := 1
			while (twoI <= NoteAllN)
				{
				if (NoteAllY[twoI] >= NoteH - WindowHeight * 0.07 and Abs((NoteOriginX + NoteAllX[twoI]) - fishX) <= WindowWidth * 0.02)
					twoOk := false
				twoI++
				}
			}
		PnTwoN := twoOk ? (PnTwoN + 1) : 0
		if ((PnState = 1 or PnRes) and PnNoteX >= 0)
			{
			if (!NoteMissAt and NoteLockY >= 0 and noteX >= 0 and Abs(noteX - PnNoteX) <= 60 and NoteLockY > PnSeenY)
				{
				PnGone := false
				PnSeenY := NoteLockY
				PnSeenAt := pnNow
				PnPrevY := NoteLockY
				PnPrevT := pnNow
				PnPrevX := noteX
				PnLandAt := pnNow + Round(((NoteH - NoteLockY) / vDrop) * QpcFreq)
				PnLeaveAt := PnLandAt + Round(0.08 * QpcFreq)
				landAt := PnLandAt + Round(0.15 * QpcFreq)
				if (landAt > PnImpactAt)
					PnImpactAt := landAt
				}
			else if (NoteMissAt or noteX < 0 or Abs(noteX - PnNoteX) > 60 or NoteLockY < PnSeenY or (pnNow - PnSeenAt) >= 0.06 * QpcFreq)
				PnGone := true
			}
		}
	if (!PnRes)
		{
		if (PnGlueAt and ((pnNow - PnGlueAt) / QpcFreq) >= 0.30 and (PnGlueHi - PnGlueLo) >= WindowWidth * 0.08)
			PnRes := 1
		else if (PnTwoN >= 3 and fishX >= 0 and Abs(fishX - barC) <= WindowWidth * 0.03 and pnNow >= PnResBlockUntil)
			PnRes := 1
		if (PnRes)
			{
			PnState := 0
			PnNoteX := -1
			PnGone := false
			}
		}
	else if (PnAwayAt and ((pnNow - PnAwayAt) / QpcFreq) >= 0.25)
		{
		PnRes := 0
		PnGlueAt := 0
		PnTwoN := 0
		PnNoteX := -1
		PnGone := false
		PnResBlockUntil := pnNow + Round(1.5 * QpcFreq)
		}
	if (PnRes)
		{
		if (noteX >= 0)
			{
			if (NoteFresh and !NoteMissAt and NoteLockY >= 0 and (PnNoteX < 0 or Abs(noteX - PnNoteX) > 60 or NoteLockY < PnSeenY))
				{
				PnNoteX := noteX
				PnSeenY := NoteLockY
				PnSeenAt := pnNow
				PnLandAt := pnNow + Round(((NoteH - NoteLockY) / vDrop) * QpcFreq)
				PnLeaveAt := PnLandAt + Round(0.08 * QpcFreq)
				PnGone := false
				}
			if (!PnGone or pnNow < PnLeaveAt)
				{
				isNote := true
				PnWhy := "resonance: note"
				return noteX
				}
			PnWhy := "resonance: no note"
			return (fishX >= 0) ? fishX : barC
			}
		PnNoteX := -1
		PnGone := false
		PnWhy := "resonance: no note"
		return (fishX >= 0) ? fishX : barC
		}
	if (PnState = 1)
		{
		if (pnNow >= PnImpactAt or (PnGone and pnNow >= PnLeaveAt))
			PnState := 0
		else
			{
			if (fishX >= 0)
				{
				if (fishX >= PnNoteX - reach and fishX <= PnNoteX + reach)
					PnCoverX := fishX
				else
					PnCoverX := PnNoteX
				}
			isNote := (PnCoverX != fishX and Abs(barC - PnCoverX) <= NoteHoldZone(RunWidth))
			PnWhy := "hold"
			return PnCoverX
			}
		}
	if (noteX < 0 or NoteBias <= 0)
		{
		PnWhy := "no note"
		return fishX
		}
	if (NoteFresh and NoteLockY >= 0 and !(NoteMissAt and Abs(noteX - PnNoteX) <= 60 and pnNow >= PnLeaveAt))
		{
		if (PnPrevT and Abs(noteX - PnPrevX) <= 60 and NoteLockY > PnPrevY)
			{
			dtS := (pnNow - PnPrevT) / QpcFreq
			if (dtS > 0.02 and dtS < 0.4)
				{
				v := (NoteLockY - PnPrevY) / dtS
				if (v < WindowHeight * 0.45)
					v := WindowHeight * 0.45
				if (v > WindowHeight * 0.80)
					v := WindowHeight * 0.80
				PnFall := (PnFall > 0) ? (PnFall * 0.8 + v * 0.2) : v
				PnFallN := PnFallN + 1
				}
			}
		PnPrevY := NoteLockY
		PnPrevT := pnNow
		PnPrevX := noteX
		}
	if (NoteLockY < 0 or !PnPrevT)
		return fishX
	vFall := (PnFallN >= 3 and PnFall > 0) ? PnFall : (WindowHeight * 0.60)
	tti := (NoteH - NoteLockY) / vFall - ((pnNow - PnPrevT) / QpcFreq)
	if (tti < -0.05)
		{
		PnWhy := "no note"
		return fishX
		}
	if (fishX >= 0 and fishX >= noteX - reach and fishX <= noteX + reach)
		cover := fishX
	else
		cover := noteX
	vBar := WindowWidth * 0.30
	tGo := Abs(cover - barC) / vBar
	if (tGo + 0.15 > tti + 0.05)
		{
		PnWhy := "skip: too far"
		return fishX
		}
	tTravel := tGo + 0.90
	if (fishX >= 0 and cover != fishX)
		{
		tOff := tti + Abs(cover - fishX) / vBar + 0.10
		floor := 0.12 + (100 - NoteBias) * 0.005
		if (PnProg >= 0)
			{
			if (PnProg - 0.092 * tOff < floor)
				{
				PnWhy := "skip: progress " . Round(PnProg * 100) . "%"
				return fishX
				}
			}
		else if (tOff > 1.6)
			{
			PnWhy := "skip: progress unknown"
			return fishX
			}
		}
	if (tti > tTravel + 0.10)
		{
		PnWhy := "wait " . Round(tti - tTravel, 1) . "s"
		return fishX
		}
	PnState := 1
	PnNoteX := noteX
	PnCoverX := cover
	PnSeenY := NoteLockY
	PnSeenAt := PnPrevT
	PnGone := false
	PnLandAt := pnNow + Round(tti * QpcFreq)
	PnLeaveAt := PnLandAt + Round(0.08 * QpcFreq)
	PnImpactAt := PnLandAt + Round(0.15 * QpcFreq)
	isNote := (cover != fishX and Abs(barC - cover) <= NoteHoldZone(RunWidth))
	PnWhy := "go " . Round(Abs(cover - barC)) . "px"
	return cover
}
