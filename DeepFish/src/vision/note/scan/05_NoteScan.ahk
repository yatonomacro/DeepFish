
NoteScan(refX) {
	global FishBarLeft, FishBarRight, NoteOriginX, NoteLockX, NoteLockN, LastNoteX, NoteDbgCalls, NoteMissN
	global NoteFresh, NoteIndep, NoteMissAt, QpcFreq
	global NoteAllX, NoteAllY, NoteAllN, NoteH, NoteHandoff
	global NoteNextX, NoteLockY, NoteNextY
	NoteDbgCalls := NoteDbgCalls + 1
	if (NoteIndep and !NoteFresh and NoteLockX >= 0)
		{
		LastNoteX := NoteLockX
		return NoteLockX
		}
	LastNoteX := -1
	NoteNextX := -1
	NoteNextY := -1
	if (NoteScanAll() < 1)
		{
		DllCall("QueryPerformanceCounter", "Int64*", NoteMissNow)
		if (!NoteMissAt)
			NoteMissAt := NoteMissNow
		if (NoteLockX >= 0 and ((NoteMissNow - NoteMissAt) * 1000.0 / QpcFreq) <= 260)
			{
			LastNoteX := NoteLockX
			return NoteLockX
			}
		NoteLockX := -1
		NoteLockN := 0
		NoteLockY := -1
		NoteMissAt := 0
		return -1
		}
	NoteMissAt := 0
	sel := 1
	matched := false
	if (NoteLockX >= 0)
		{
		i := 1
		while (i <= NoteAllN)
			{
			if (Abs((NoteOriginX + NoteAllX[i]) - NoteLockX) <= 55
				and (NoteLockY < 0 or NoteAllY[i] <= NoteLockY + 100))
				{
				sel := i
				matched := true
				break
				}
			i++
			}
		}
	hoff := NoteHandoff
	if (hoff < 0)
		hoff := 0
	if (hoff > 200)
		hoff := 200
	if (NoteAllN > sel and hoff > 0 and NoteAllY[sel] > (NoteH - 13 - hoff))
		{
		sel := sel + 1
		matched := false
		}
	newX := NoteOriginX + NoteAllX[sel]
	if (newX < FishBarLeft)
		newX := FishBarLeft
	if (newX > FishBarRight)
		newX := FishBarRight
	if (!matched)
		{
		NoteLockX := newX
		NoteLockN := 1
		}
	else
		{
		NoteLockN := NoteLockN + 1
		nAvg := (NoteLockN < 8) ? NoteLockN : 8
		NoteLockX := NoteLockX + ((newX - NoteLockX) / nAvg)
		}
	NoteLockY := NoteAllY[sel]
	LastNoteX := NoteLockX
	if (NoteAllN > sel)
		{
		NoteNextX := NoteOriginX + NoteAllX[sel + 1]
		if (NoteNextX < FishBarLeft)
			NoteNextX := FishBarLeft
		if (NoteNextX > FishBarRight)
			NoteNextX := FishBarRight
		NoteNextY := NoteAllY[sel + 1]
		}
	return NoteLockX
}
