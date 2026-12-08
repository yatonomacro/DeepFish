
SwStarsRead(now) {
	global pNoteBits, NoteW, NoteH, NoteOriginX, NoteOriginY, SwS, SwSB, SwSX, WindowWidth, SwPrmWh, SwPrmWhI, SwPrmStU, SwPrmStUI
	global SwStarFound, SwStarY, SwStarX0, SwStarPitch, SwStarRetryT, SwStarV, SwStarT, SwStarsValid, SwLit, SwPitch, SwSlotC0, SwPhase, SwStarOkT, SwLitRaw, SwLitRawT, SwFastClicks
	global SwClickAt, SwClickLit, SwLitFastT, SwLitFastV, SwLitRawN, SwClickSlot, FishBarLeft
	global SwPitchRef, SwPitchRefH, SwStarStableT, WindowHeight, SwStarYRef, SwStarYRefH
	if (!pNoteBits or NoteW < 40 or NoteH < 8)
		{
		SwStarsValid := false
		return
		}
	if (SwStarFound)
		{
		if (SwStarRow(SwStarY, cs, tot))
			SwStarSet(cs)
		else if (!SwPhase)
			{
			SwStarFound := false
			SwStarRetryT := now
			}
		}
	if (!SwStarFound)
		{
		if (SwStarRetryT and now - SwStarRetryT < 0.2)
			{
			SwStarsValid := false
			return
			}
		SwStarRetryT := now
		if (!SwStarFind())
			{
			SwStarsValid := false
			return
			}
		}
	nom := 0.0625 * WindowHeight
	if (SwPitchRef > 0 and SwPitchRefH = WindowHeight and (SwStarPitch < 0.95 * SwPitchRef or SwStarPitch > 1.05 * SwPitchRef) and SwStarStableT and now - SwStarStableT >= 0.3 and SwStarPitch >= 0.90 * nom and SwStarPitch <= 1.05 * nom)
		{
		SwPitchRef := -1
		SwLog("star pitch unlearned " . Round(SwStarPitch, 2))
		}
	learned := (SwPitchRef > 0 and SwPitchRefH = WindowHeight)
	pref := learned ? SwPitchRef : nom
	if (SwStarPitch < 0.95 * pref or SwStarPitch > 1.05 * pref)
		{
		if (learned or SwStarPitch < 0.90 * pref or SwStarPitch > 1.05 * pref or !SwStarStableT or now - SwStarStableT < 0.1)
			{
			SwStarsValid := false
			return
			}
		}
	Loop 12
		{
		x := Round(SwStarX0 + (A_Index - 1) * SwStarPitch) - NoteOriginX
		if (x < 1 or x >= NoteW - 1)
			continue
		p := pNoteBits + (SwStarY * NoteW + x) * 4
		r := 0
		g := 0
		b := 0
		Loop 3
			{
			px := NumGet(p + (A_Index - 2) * 4, 0, "UInt")
			b += px & 0xFF
			g += (px >> 8) & 0xFF
			r += (px >> 16) & 0xFF
			}
		r := r // 3
		g := g // 3
		b := b // 3
		mn := (r < g) ? ((r < b) ? r : b) : ((g < b) ? g : b)
		v := 0
		if (mn >= 200)
			v := 2
		else if (Abs(r - 60) <= 30 and Abs(g - 28) <= 30 and Abs(b - 96) <= 30)
			v := 1
		if (v)
			{
			SwStarV[A_Index] := v
			SwStarT[A_Index] := now
			}
		}
	valid := true
	lit := 0
	pre := true
	Loop 12
		{
		if (now - SwStarT[A_Index] > 0.15)
			valid := false
		if (SwStarV[A_Index] = 2 and pre)
			lit++
		else
			pre := false
		}
	SwStarsValid := valid
	if (valid and !(SwPitchRef > 0 and SwPitchRefH = WindowHeight) and SwStarStableT and now - SwStarStableT >= 0.3 and Abs(SwStarPitch / nom - 1) > 0.01 and SwStarPitch >= 0.95 * nom)
		{
		SwPitchRef := SwStarPitch
		SwPitchRefH := WindowHeight
		SwLog("star pitch learned " . Round(SwStarPitch, 2))
		}
	if (valid)
		{
		SwStarYRef := SwStarY
		SwStarYRefH := WindowHeight
		}
	if (valid)
		{
		if (lit != SwLitRaw)
			{
			if (SwClickAt and SwClickSlot and (lit = SwClickLit + 1 or (SwClickLit = 11 and lit = 0)))
				SwGlowAdd(Round(SwSlotX(SwClickSlot)) - Round(FishBarLeft), now)
			SwLitRaw := lit
			SwLitRawT := now
			SwLitRawN := 1
			}
		else
			SwLitRawN := SwLitRawN + 1
		if (SwLitFastT and now - SwLitFastT < 0.1 and SwLitRaw = SwLitFastV - 1)
			{
			SwLog("star revert " . SwLitFastV . "->" . SwLitRaw)
			SwLitFastT := 0
			}
		if (now - SwLitRawT >= (SwFastClicks ? 0.03 : 0.1))
			SwLit := SwLitRaw
		else if (SwClickAt and SwLitRaw = SwClickLit + 1 and SwLit != SwLitRaw and SwLitRawN >= 2)
			{
			SwLit := SwLitRaw
			SwLitFastT := now
			SwLitFastV := SwLitRaw
			}
		SwStarOkT := now
		}
	else if (SwPhase and SwStarOkT and now - SwStarOkT > 0.5)
		{
		SwStarFound := false
		SwStarRetryT := 0
		}
}

SwStarRow(y, ByRef cs, ByRef tot) {
	global pNoteBits, NoteW, NoteH, SwS, SwSB, SwSX, SwPrmWh, SwPrmWhI, SwPrmStU, SwPrmStUI
	cs := []
	tot := 0
	if (y < 0 or y >= NoteH)
		return false
	rr := []
	p := pNoteBits + y * NoteW * 4
	SwRuns(p, 0, NoteW - 1, SwPrmWh, SwPrmWhI, 2, rr)
	SwRuns(p, 0, NoteW - 1, SwPrmStU, SwPrmStUI, 2, rr)
	TryRunsMerge(rr, 2)
	wlo := Round(10 * SwS)
	whi := Round(60 * SwS)
	for i, v in rr
		{
		w := v[2] - v[1] + 1
		if (w >= wlo and w <= whi)
			{
			cs.Push((v[1] + v[2]) / 2)
			tot += w
			}
		}
	if (cs.Length() != 12)
		return false
	pitch := (cs[12] - cs[1]) / 11
	pmin := ((SwS < SwSX) ? SwS : SwSX) * 60
	pmax := ((SwS > SwSX) ? SwS : SwSX) * 120
	if (pitch < pmin or pitch > pmax)
		return false
	Loop 11
		{
		if (Abs(cs[A_Index + 1] - cs[A_Index] - pitch) > 0.08 * pitch)
			return false
		}
	return true
}
