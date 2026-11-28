
SwClickStep() {
	global SwFrStillT, SwVetoM, SwVetoZ, SwDwell, SwDwellPN, SwPressN, SwClickStall, SwFrameT, SwReactEst, SwUnsureK, SwUnsureT, SwUnsureR, SwPressK, SwWantK, SwWantT, SwLitRaw
	global SwClickSigns, SwStop, SwStopWhy, SwPhase, SwStarsValid, SwFound, SwFishX, SwLit, SwK0, SwOrder, SwSlotSt, SwSlotFirst, SwClicks, SwClickAt, SwClickLit, SwClickSlot, SwFastClicks
	global SwRetry, SwLastClick, SwLastOnset, SwTie, SwLockFail, SwBarL, SwBarW, SwS, SwSB, SwFrMiss, WindowWidth, SwPhaseT, SwStarStableT, SwPurpleN, SwFrMoveT, SwLitRaw, SwClickTook, SwLitRawT
	global SwTieWas, SwSlotGone, PrecisionDown, PrecisionDownAt, QpcFreq, SwSlotBlind, SwBarHold, MacroRunning, SwRetryClicks, SwTryAt, SwOverS
	SwPressTick()
	if (SwPhase and SwClickSigns)
		SwCursorGuard()
	if (SwPressK)
		return
	if (SwWantK)
		{
		if (SwStop or SwLockFail or !SwPhase or !SwClickSigns or !MacroRunning)
			SwWantK := 0
		else if (SwSlotWhite(SwWantK) or (SwClickAt and SwWantK = SwClickSlot and (SwLitRaw = SwClickLit + 1 or (SwClickLit = 11 and SwLitRaw = 0))))
			{
			SwLog("want dropped slot " . SwWantK)
			SwWantK := 0
			}
		else if (SwNow() - SwWantT > 0.25)
			{
			SwLog("want expired slot " . SwWantK)
			SwWantK := 0
			}
		else if ((!SwFound and !SwBarHold) or SwFishX < 0)
			return
		else if ((SwFishX < SwBarL - 10 * SwSB or SwFishX > SwBarL + SwBarW + 10 * SwSB) and !(SwFastClicks and !PrecisionDown and SwFishX < SwBarL - 10 * SwSB))
			{
			SwLog("want dropped slot " . SwWantK . " (fish outside)")
			SwWantK := 0
			}
		else
			{
			SwDoClick(SwWantK, SwWantT)
			return
			}
		}
	if (!SwClickSigns or SwStop or SwLockFail or !SwPhase or !SwStarsValid)
		return
	now := SwNow()
	if (SwClickAt and (SwLit = SwClickLit + 1 or (SwClickLit = 11 and SwLit = 0)))
		{
		if (SwDwell)
			SwReactLearn()
		SwSlotSt[SwClickSlot] := 3
		SwClickAt := 0
		SwRetry := 0
		SwPurpleN := 0
		SwPressN := 0
		SwTryAt := 0
		SwOverS := 0
		SwLog("click ok slot " . SwClickSlot . " lit " . SwLit)
		if (SwDwell)
			SwDwellEnd()
		return
		}
	if ((!SwFound and !SwBarHold) or SwFishX < 0)
		return
	if (SwClickAt)
		{
		if (SwLit != SwClickLit)
			{
			SwStop := true
			SwStopWhy := "lit " . SwClickLit . "->" . SwLit
			SwLog("stop: " . SwStopWhy)
			return
			}
		ta := (SwRetryClicks and SwTryAt > SwClickAt) ? SwTryAt : SwClickAt
		fout := (SwFishX < SwBarL - 10 * SwSB or SwFishX > SwBarL + SwBarW + 10 * SwSB) and !(SwFastClicks and !PrecisionDown and SwFishX < SwBarL - 10 * SwSB)
		left := SwRetryClicks and SwPressN + SwRetry < 3 and SwClickSlot != SwOverS
		more := left and !fout
		if (SwDwell)
			{
			if (SwLitRaw != SwClickLit or SwSlotWhite(SwClickSlot) or SwFrameT - SwClickAt >= 0.5)
				{
				if (SwLitRaw = SwClickLit + 1 or (SwClickLit = 11 and SwLitRaw = 0))
					SwReactLearn()
				SwDwellEnd()
				}
			else
				{
				SwDwellPN := (SwSlotStrokes(SwClickSlot) >= 2) ? SwDwellPN + 1 : 0
				fl := Max(0.35, 1.5 * SwReactEst) + SwClickStall
				if (SwDwellPN >= 2 and (SwRetryClicks ? more : SwPressN < 1) and fl <= 0.45 and SwFrameT - ta >= fl and !(SwFrMoveT and now - SwFrMoveT < 0.4))
					{
					SwPressN := SwPressN + 1
					SwDwellPN := 0
					SwTryAt := now
					SwLog("repress " . SwPressN . " slot " . SwClickSlot)
					SwDoClick(SwClickSlot, now)
					return
					}
				}
			}
		if (now - ta < 1.0 + SwClickTook)
			return
		if (SwSlotWhite(SwClickSlot))
			{
			if (now - SwClickAt < 1.0 or (SwLitRaw != SwClickLit and now - SwClickAt < 1.5))
				return
			SwStop := true
			SwStopWhy := "white, star not lit"
			SwLog("stop: " . SwStopWhy)
			return
			}
		if (SwSlotStrokes(SwClickSlot) >= 2)
			SwPurpleN := SwPurpleN + 1
		else
			SwPurpleN := 0
		if (SwPurpleN >= 2 and (SwRetryClicks ? more : SwRetry < 1) and !(SwFrMoveT and now - SwFrMoveT < 0.4) and now - SwLitRawT >= 0.3)
			{
			SwRetry := SwRetry + 1
			SwPurpleN := 0
			SwTryAt := now
			SwLog("retry " . SwRetry . " slot " . SwClickSlot . " (still purple)")
			SwDoClick(SwClickSlot, now)
			return
			}
		if (now - ta < 1.5 or (left and fout))
			return
		SwStop := true
		SwStopWhy := "click failed"
		SwLog("stop: " . SwStopWhy)
		return
		}
	if (SwLit != SwLitRaw)
		return
	if (SwK0 < 0)
		{
		if (now - SwStarStableT < 0.1 or now - SwLitRawT < 0.3 or !SwOrder.Length())
			return
		SwK0 := SwLit
		SwLog("k0 " . SwK0)
		}
	if (SwLit >= 12 or now - SwLastClick < (SwFastClicks ? 0.05 : 0.2))
		return
	if (SwLit < SwK0)
		{
		SwStop := true
		SwStopWhy := "lit below k0"
		SwLog("stop: " . SwStopWhy)
		return
		}
	i := SwLit - SwK0 + 1
	if (i > SwOrder.Length())
		return
	k := SwOrder[i]
	if (SwSlotSt[k] = 3)
		{
		SwStop := true
		SwStopWhy := "target already clicked"
		SwLog("stop: " . SwStopWhy . " slot " . k)
		return
		}
	if (!SwFound and (SwTie[k] or SwTieWas[k]))
		return
	fast := (SwFastClicks and !SwTie[k] and !SwTieWas[k])
	if (now - SwSlotFirst[k] < (SwFastClicks ? (SwTie[k] ? 0.2 : 0.1) : 0.35) or SwSlotWhite(k))
		return
	settled := (SwOrder.Length() >= 12 - SwK0) or (SwOrder.Length() > i) or (now - SwLastOnset >= (SwFastClicks ? 0.15 : 0.35))
	if (!settled)
		return
	if (fast)
		{
		Loop 12
			{
			if (A_Index != k and SwSlotSt[A_Index] = 1 and !SwSlotGone[A_Index] and now - SwSlotFirst[A_Index] < 0.5 and (SwSlotFirst[A_Index] <= SwSlotFirst[k] + 0.15 or Max(SwSlotBlind[A_Index], SwPhaseT) <= SwSlotFirst[k] + 0.15))
				return
			}
		}
	if (SwFrMiss or (SwFrMoveT and now - SwFrMoveT < 0.4 and now - SwFrStillT < 0.15))
		return
	if ((SwFishX < SwBarL - 10 * SwSB or SwFishX > SwBarL + SwBarW + 10 * SwSB) and !(SwFastClicks and !PrecisionDown and SwFishX < SwBarL - 10 * SwSB))
		return
	z := Mod(SwK0 + i - 1, 12)
	if (SwTie[k])
		{
		j := i + 1
		while (j <= SwOrder.Length() and SwTie[SwOrder[j]])
			j++
		if (j - 1 > i)
			{
			best := k
			bestS := -9
			secondS := -9
			nleft := 0
			lone := 0
			firstLeft := 0
			Loop % j - i
				{
				kk := SwOrder[i + A_Index - 1]
				if (z = SwVetoZ and (SwVetoM >> (kk - 1)) & 1)
					continue
				tdZ := -1
				tdS := -9
				sc := SwTplBest2(kk, z, tdZ, tdS)
				if (tdS >= 0.5 and tdZ != z and tdS >= sc + 0.2)
					{
					SwLog("tie drop slot " . kk . " looks like " . SwZodiac(tdZ) . " (" . Round(tdS, 3) . ")")
					continue
					}
				if (nleft = 0)
					firstLeft := kk
				nleft++
				lone := kk
				if (sc > bestS)
					{
					secondS := bestS
					bestS := sc
					best := kk
					}
				else if (sc > secondS)
					secondS := sc
				}
			if (nleft = 1)
				best := lone
			else if (nleft > 1 and !(bestS >= 0.5 and bestS - secondS >= 0.08))
				{
				best := firstLeft
				SwLog("tie by order slot " . best . " for " . SwZodiac(z) . " (" . Round(bestS, 3) . " vs " . Round(secondS, 3) . ")")
				}
			if (nleft = 0)
				{
				if (SwRecover(i, z))
					return
				if (now - SwLastOnset > 1.0)
					{
					SwStop := true
					SwStopWhy := "tie unresolved " . SwZodiac(z)
					SwLog("stop: " . SwStopWhy . " (" . Round(bestS, 3) . " vs " . Round(secondS, 3) . ")")
					}
				return
				}
			if (best != k)
				{
				Loop % SwOrder.Length()
					{
					if (SwOrder[A_Index] = best)
						{
						SwOrder.RemoveAt(A_Index)
						break
						}
					}
				SwOrder.InsertAt(i, best)
				SwLog("tie pick slot " . best . " for " . SwZodiac(z) . " (" . Round(bestS, 3) . ")")
				k := best
				}
			}
		SwTie[k] := 0
		}
	if (SwFastClicks and PrecisionDown)
		{
		DllCall("QueryPerformanceCounter", "Int64*", qn)
		if ((qn - PrecisionDownAt) * 1000.0 / QpcFreq < 250)
			return
		}
	if (fast)
		{
		if (SwTplOk(k, z) = 0)
			{
			if (SwRecover(i, z))
				return
			if (SwRetryClicks)
				{
				SwOverride(i, k, z, now)
				return
				}
			SwStop := true
			SwStopWhy := "shape veto " . SwZodiac(z) . " slot " . k
			SwLog("stop: " . SwStopWhy)
			return
			}
		SwDoClick(k, now)
		return
		}
	res := SwTplOk(k, z)
	if (res = 1)
		{
		SwDoClick(k, now)
		return
		}
	rearm := (SwTieWas[k] and i < SwOrder.Length() and SwTie[SwOrder[i + 1]])
	if (res = 3)
		{
		if (SwUnsureK != k * 16 + z)
			{
			SwUnsureK := k * 16 + z
			SwUnsureT := now
			}
		if ((!SwFastClicks and !SwRetryClicks) or now - SwUnsureT < 0.2)
			return
		if (rearm and SwUnsureR != k * 16 + z)
			{
			SwUnsureR := k * 16 + z
			SwTie[k] := 1
			SwLog("unsure retie slot " . k . " for " . SwZodiac(z))
			return
			}
		SwLog("unsure click slot " . k . " for " . SwZodiac(z))
		SwDoClick(k, now)
		return
		}
	if (SwRecover(i, z))
		return
	if (rearm)
		{
		if (SwVetoZ != z)
			{
			SwVetoZ := z
			SwVetoM := 0
			}
		SwVetoM := SwVetoM | (1 << (k - 1))
		SwTie[k] := 1
		SwLog("tie retry slot " . k . " not " . SwZodiac(z))
		return
		}
	if (SwRetryClicks)
		{
		SwOverride(i, k, z, now)
		return
		}
	SwStop := true
	SwStopWhy := "shape veto " . SwZodiac(z) . " slot " . k
	SwLog("stop: " . SwStopWhy)
}
