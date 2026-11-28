
SwSlotsScan(now, held := false) {
	global SwSlotSt, SwSlotFirst, SwSlotHits, SwSlotLvl, SwSlotGone, SwOrder, SwK0, SwLit, SwClicks, SwStop, SwStopWhy, SwTie, SwLastOnset, SwZ
	global SwSlotBlind, SwFishX, SwSB
	Loop 12
		{
		k := A_Index
		st := SwSlotSt[k]
		if (st >= 2)
			continue
		c := SwSlotStrokes(k)
		if (c >= 1)
			{
			SwSlotGone[k] := 0
			if (st = 0)
				{
				SwSlotSt[k] := 1
				SwSlotFirst[k] := now
				SwSlotLvl[k] := c
				SwSlotHits[k] := (c >= 2) ? 1 : 0
				}
			else
				SwSlotHits[k] := (c >= 2) ? SwSlotHits[k] + 1 : SwSlotHits[k]
			if (SwSlotSt[k] = 1 and (SwSlotHits[k] >= 2 or c >= 4))
				SwAssign(k, now)
			}
		else if (st = 1 and !held)
			{
			if (!SwSlotGone[k])
				SwSlotGone[k] := now
			else if (now - SwSlotGone[k] > 0.3)
				{
				SwSlotSt[k] := 0
				SwSlotHits[k] := 0
				SwSlotGone[k] := 0
				}
			}
		else if (st = 0 and !held and (SwFishX < 0 or Abs(SwFishX - SwSlotX(k)) >= 40 * SwSB))
			SwSlotBlind[k] := now
		}
}

SwAssign(k, now) {
	global SwSlotSt, SwSlotFirst, SwSlotLvl, SwOrder, SwK0, SwLit, SwClicks, SwStop, SwStopWhy, SwTie, SwLastOnset, SwZ, SwPhaseT, SwStarStableT, SwLitRaw, SwLitRawT, SwTieWas, SwSlotBlind
	SwSlotSt[k] := 2
	if (SwK0 < 0 and now - SwStarStableT >= 0.1 and SwLit = SwLitRaw and now - SwLitRawT >= 0.3)
		SwK0 := SwLit
	pos := SwOrder.Length() + 1
	i := SwOrder.Length()
	while (i >= 1)
		{
		o := SwOrder[i]
		if (SwSlotFirst[o] > SwSlotFirst[k] or (SwSlotFirst[o] = SwSlotFirst[k] and SwSlotLvl[o] < SwSlotLvl[k]))
			pos := i
		else
			break
		i--
		}
	if (pos <= SwClicks and !SwStop)
		{
		SwStop := true
		SwStopWhy := "late onset"
		SwLog("stop: late onset slot " . k)
		}
	SwOrder.InsertAt(pos, k)
	if (pos > 1 and Abs(SwSlotFirst[SwOrder[pos - 1]] - SwSlotFirst[k]) < 0.15)
		{
		SwTie[k] := 1
		SwTie[SwOrder[pos - 1]] := 1
		}
	if (pos < SwOrder.Length() and Abs(SwSlotFirst[SwOrder[pos + 1]] - SwSlotFirst[k]) < 0.15)
		{
		SwTie[k] := 1
		SwTie[SwOrder[pos + 1]] := 1
		}
	b := SwSlotBlind[k]
	if (b < SwPhaseT)
		b := SwPhaseT
	Loop % pos - 1
		{
		o := SwOrder[A_Index]
		if (o != k and SwSlotFirst[o] >= b - 0.05)
			{
			SwTie[o] := 1
			SwTie[k] := 1
			}
		}
	Loop % SwOrder.Length() - pos
		{
		o := SwOrder[pos + A_Index]
		bo := SwSlotBlind[o]
		if (bo < SwPhaseT)
			bo := SwPhaseT
		if (SwSlotFirst[k] >= bo - 0.05)
			{
			SwTie[o] := 1
			SwTie[k] := 1
			}
		}
	Loop 12
		{
		if (SwTie[A_Index] = 1)
			SwTieWas[A_Index] := 1
		}
	SwLastOnset := now
	SwLog("onset slot " . k . " rank " . pos . " t+" . Round((now - SwPhaseT) * 1000) . " lvl " . SwSlotLvl[k] . (SwTie[k] ? " tie" : ""))
}

SwZodiac(i) {
	global SwZ
	return SwZ[Mod(i, 12) + 1]
}
