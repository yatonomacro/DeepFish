
CaptureNoteRegion() {
	global hNoteMemDC, hNoteScreenDC, NoteW, NoteFullH, NoteOriginX, NoteOriginY, RobloxHwnd
	if (!hNoteMemDC)
		return
	RobloxClientRect(RobloxHwnd, nwx, nwy)
	DllCall("BitBlt", "Ptr", hNoteMemDC, "Int", 0, "Int", 0, "Int", NoteW, "Int", NoteFullH
		, "Ptr", hNoteScreenDC, "Int", nwx + NoteOriginX, "Int", nwy + NoteOriginY, "UInt", 0x00CC0020)
}

NoteParseColors() {
	global NoteColor, NoteColorCached, NoteColR, NoteColG, NoteColB, NoteColN
	if (NoteColor = NoteColorCached)
		return NoteColN
	NoteColorCached := NoteColor
	NoteColR := []
	NoteColG := []
	NoteColB := []
	NoteColN := 0
	Loop, Parse, NoteColor, `,; , %A_Space%%A_Tab%
		{
		s := A_LoopField
		if (s = "")
			continue
		if (SubStr(s, 1, 2) = "0x")
			s := SubStr(s, 3)
		if (!RegExMatch(s, "^[0-9a-fA-F]{6}$"))
			continue
		v := "0x" . s
		NoteColN := NoteColN + 1
		NoteColR.Push((v >> 16) & 0xFF)
		NoteColG.Push((v >> 8) & 0xFF)
		NoteColB.Push(v & 0xFF)
		}
	return NoteColN
}

NoteScanFind(lockX) {
	global pNoteBits, NoteW, NoteH, NoteColorTolerance
	global NoteColR, NoteColG, NoteColB, NoteColN
	global NoteDbgPx, NoteDbgRun, NoteDbgBest
	NoteDbgPx := 0
	NoteDbgRun := 0
	NoteDbgBest := "-"
	if (!pNoteBits)
		return -1
	if (NoteParseColors() < 1)
		return -1
	tol := NoteColorTolerance
	if (tol < 6)
		tol := 6
	if (tol > 25)
		tol := 25
	yStep := (lockX >= 0) ? 8 : 16
	xFrom := 0
	xTo := NoteW
	if (lockX >= 0)
		{
		xFrom := Round(lockX) - 80
		xTo := Round(lockX) + 80
		if (xFrom < 0)
			xFrom := 0
		if (xTo > NoteW)
			xTo := NoteW
		}
	y := NoteH - 13
	while (y >= 0)
		{
		off := y * NoteW * 4
		runs := []
		runStart := -1
		x := xFrom
		while (x < xTo)
			{
			v := NumGet(pNoteBits + 0, off + (x*4), "UInt")
			b := v & 0xFF
			g := (v >> 8) & 0xFF
			r := (v >> 16) & 0xFF
			ok := false
			ci := 1
			while (ci <= NoteColN)
				{
				if (Abs(r - NoteColR[ci]) <= tol and Abs(g - NoteColG[ci]) <= tol and Abs(b - NoteColB[ci]) <= tol)
					{
					ok := true
					break
					}
				ci++
				}
			if (ok)
				{
				NoteDbgPx := NoteDbgPx + 1
				if (runStart < 0)
					runStart := x
				}
			else if (runStart >= 0)
				{
				if (x - runStart > NoteDbgRun)
					{
					NoteDbgRun := x - runStart
					NoteDbgBest := "x" . runStart . "y" . y
					}
				if (x - runStart >= 8)
					runs.Push(runStart, x - 1)
				runStart := -1
				}
			x += 4
			}
		if (runStart >= 0 and xTo - runStart >= 8)
			runs.Push(runStart, xTo - 1)

		n := runs.Length() // 2
		if (n > 0)
			{
			gi := 1
			while (gi <= n)
				{
				gl := runs[(gi-1)*2 + 1]
				gr := runs[(gi-1)*2 + 2]
				gj := gi + 1
				while (gj <= n)
					{
					nl := runs[(gj-1)*2 + 1]
					if (nl - gr > 45)
						break
					gr := runs[(gj-1)*2 + 2]
					gj++
					}
				w := gr - gl + 1
				if (w >= 8 and w <= 120)
					{
					cx := gl + (w / 2)
					if (lockX < 0 or Abs(cx - lockX) <= 55)
						return cx
					}
				gi := gj
				}
			}
		y -= yStep
		}
	return -1
}

LullRing(rr) {
	global pNoteBits, NoteW, NoteFullH, NoteTop, FishBarTop, CaptureW, LullPivotUp
	out := []
	if (!pNoteBits or rr < 20)
		return out
	bx := Round(CaptureW / 2)
	by := Round((FishBarTop - LullPivotUp) - NoteTop)
	d := 180
	while (d <= 360)
		{
		th := d * 0.01745329252
		x := Round(bx + (rr * Cos(th)))
		y := Round(by + (rr * Sin(th)))
		if (x >= 0 and x < NoteW and y >= 0 and y < NoteFullH)
			{
			px := NumGet(pNoteBits + 0, ((y * NoteW) + x) * 4, "UInt")
			out[d] := ((px & 0xFF) + ((px >> 8) & 0xFF) + ((px >> 16) & 0xFF)) // 3
			}
		else
			out[d] := -1
		d := d + 2
		}
	return out
}

LullCalStep() {
	global CaptureW, LullCalN, LullCalLt, LullCalDk, LullCalLs, LullRadiusPct
	i := 0
	while (i < 14)
		{
		rr := Round(CaptureW * (7 + (i * 1.2)) / 100)
		v := LullRing(rr)
		d := 180
		while (d <= 360)
			{
			if (v[d] != "" and v[d] >= 0)
				{
				ky := (i * 1000) + d
				if (v[d] >= 140)
					{
					LullCalLt[ky] := ((LullCalLt[ky] = "") ? 0 : LullCalLt[ky]) + 1
					LullCalLs[ky] := ((LullCalLs[ky] = "") ? 0 : LullCalLs[ky]) + v[d]
					}
				else if (v[d] < 40)
					LullCalDk[ky] := ((LullCalDk[ky] = "") ? 0 : LullCalDk[ky]) + 1
				}
			d := d + 2
			}
		i := i + 1
		}
	LullCalN := LullCalN + 1
}
