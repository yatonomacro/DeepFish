
FairyLines() {
	global LineList, LineFishX, LineFishSeen, LineBarL, LineBarW, LineBarAge, CaptureW, FishBarLeft, WindowWidth
	global FairyLw, FairyLws, FairyLfx, MgFightMode, MgInPlay
	n := LineList.Length()
	sc := CaptureW / 1016.0
	nr := 14 * sc < 8 ? 8 : 14 * sc
	sw := FairyLw > 0 ? FairyLw : 0.2098 * WindowWidth
	learn := (MgFightMode and MgInPlay)
	if LineBarAge is not number
		LineBarAge := 99
	if LineBarW is not number
		LineBarW := -1
	pL := -1, pR := -1, pc := -1
	if (LineBarW >= 40 and LineBarAge <= 6)
		pL := LineBarL - FishBarLeft, pR := pL + LineBarW - 1, pc := (pL + pR) / 2.0
	e := []
	for j, x in LineList
		{
		if (x >= 2 and x <= CaptureW - 3)
			e.Push(x)
		}
	md := FairyPick(e, sw, pc, sc, lo, hi)
	found := (md >= 1)
	if (found)
		{
		if (learn and md = 3)
			FairyLwPush(hi - lo)
		}
	else if (e.Length() >= 1 and pL >= 0)
		{
		bd := "", sd := "", ed := -1
		for j, x in e
			{
			if (bd = "" or Abs(x - pL) < bd)
				bd := Abs(x - pL), sd := "L", ed := x
			if (Abs(x - pR) < bd)
				bd := Abs(x - pR), sd := "R", ed := x
			}
		if (bd <= CaptureW * 0.12)
			{
			if (sd = "L")
				lo := ed, hi := ed + Round(sw)
			else
				hi := ed, lo := ed - Round(sw)
			found := true
			}
		}
	if (found)
		{
		lo := lo < 0 ? 0 : lo
		hi := hi > CaptureW - 1 ? CaptureW - 1 : hi
		LineBarL := FishBarLeft + lo
		LineBarW := hi - lo + 1
		LineBarAge := 0
		}
	else
		LineBarAge := LineBarAge + 1
	bOk := (LineBarW >= 1 and LineBarAge <= 12)
	bl := -1, br := -1, bc := CaptureW / 2
	if (bOk)
		bl := LineBarL - FishBarLeft, br := bl + LineBarW - 1, bc := (bl + br) / 2.0
	cs := []
	for j, x in LineList
		{
		cs.Push([x, 15 * sc, 1])
		if (j < n and LineList[j + 1] - x >= 4 and LineList[j + 1] - x <= 20)
			cs.Push([(x + LineList[j + 1]) / 2.0, 0, 0])
		}
	best := "", bs := "", alt := "", bs2 := ""
	for k, cd in cs
		{
		c := cd[1]
		trk := (FairyLfx != "" and Abs(c - FairyLfx) <= 12 * sc + 2)
		ed := (bOk and (Abs(c - bl) <= nr or Abs(c - br) <= nr))
		if (ed and !trk)
			continue
		s := cd[2] + (FairyLfx != "" ? Abs(c - FairyLfx) : Abs(c - bc)) + (ed ? 150 * sc : 0)
		if (bOk and (c < bl or c > br))
			s += 30 * sc
		if (bOk and cd[3] and Abs(c - (bc - 8 * sc)) <= 5 * sc + 1)
			{
			if (trk and (bs2 = "" or s < bs2))
				bs2 := s, alt := c
			continue
			}
		if (bs = "" or s < bs)
			bs := s, best := c
		}
	if (best = "")
		best := alt
	if (best != "")
		{
		FairyLfx := best
		LineFishX := FishBarLeft + best
		LineFishSeen := true
		}
	return bOk
}
